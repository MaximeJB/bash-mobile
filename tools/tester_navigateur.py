#!/usr/bin/env python3
"""Teste l'app dans un vrai navigateur (Chrome ou WebKit, écran d'iPhone 375 px).

Sans serveur : les fichiers du dépôt sont servis par Playwright lui-même (page.route), sous
https://bash-mobile.test/bash-mobile/ ; avec --url, teste le site publié (GitHub Pages).

Usage : python3 tools/tester_navigateur.py [--webkit] [--url https://maximejb.github.io/bash-mobile/] [--complet]
  --complet : passe chaque exercice de chaque cours (Vérifier avec la solution), plus long.
"""
import argparse
import json
import mimetypes
import os
import sys
import time

from playwright.sync_api import sync_playwright

RACINE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BASE_LOCALE = 'https://bash-mobile.test/bash-mobile/'

p = argparse.ArgumentParser()
p.add_argument('--webkit', action='store_true')
p.add_argument('--url', default=None)
p.add_argument('--complet', action='store_true')
p.add_argument('--cours', default=None, help='seulement ces cours (séparés par des virgules)')
args = p.parse_args()
base = args.url or BASE_LOCALE

erreurs = []
def note(ok, quoi):
    print(('  OK    ' if ok else '  ECHEC ') + quoi, flush=True)
    if not ok:
        erreurs.append(quoi)


def servir(route):
    url = route.request.url
    if not url.startswith(BASE_LOCALE):
        return route.abort()
    chemin = url[len(BASE_LOCALE):].split('?')[0].split('#')[0] or 'index.html'
    f = os.path.join(RACINE, chemin)
    if not os.path.isfile(f):
        return route.fulfill(status=404, body='introuvable')
    type_ = mimetypes.guess_type(f)[0] or 'application/octet-stream'
    if f.endswith('.mjs'):
        type_ = 'text/javascript'
    with open(f, 'rb') as fh:
        route.fulfill(status=200, body=fh.read(), headers={'content-type': type_})


with sync_playwright() as pw:
    nav = (pw.webkit if args.webkit else pw.chromium).launch(**({} if args.webkit else {'executable_path': '/usr/bin/google-chrome'} if os.path.exists('/usr/bin/google-chrome') else {}))
    ctx = nav.new_context(viewport={'width': 375, 'height': 740}, device_scale_factor=2, is_mobile=not args.webkit, has_touch=True,
                          proxy={'server': os.environ['HTTPS_PROXY']} if args.url and os.environ.get('HTTPS_PROXY') else None,
                          ignore_https_errors=True, service_workers='allow' if args.url else 'block')
    page = ctx.new_page()
    messages = []
    page.on('console', lambda m: messages.append(m.type + ': ' + m.text) if m.type in ('error',) else None)
    page.on('pageerror', lambda e: messages.append('pageerror: ' + str(e)))
    if not args.url:
        page.route('https://bash-mobile.test/**', servir)

    t0 = time.time()
    page.goto(base, wait_until='domcontentloaded')
    page.wait_for_selector('#etatBash.pret', timeout=30000)
    note(True, 'bash prêt en %.1f s' % (time.time() - t0))
    # la bienvenue
    try:
        page.wait_for_selector('#dialogue .dialogue', timeout=8000)
        page.locator('.dialogue [data-r="1"]').click()
    except Exception:
        pass
    page.wait_for_selector('.liste, .cours-page', timeout=10000)
    largeur = page.evaluate('document.documentElement.scrollWidth')
    note(largeur <= 376, 'pas de défilement horizontal (%d px)' % largeur)

    # le menu des cours
    page.goto(base + '#cours')
    page.wait_for_selector('.cours-page')
    n_cours = page.locator('.cours-item').count()
    note(n_cours == 15, '15 cours dans le menu (%d)' % n_cours)

    cours = json.load(open(os.path.join(RACINE, 'data/cours.json'), encoding='utf-8'))
    choisis = [c for c in cours if not args.cours or c['id'] in args.cours.split(',')]

    def ouvrir(cid, iid):
        page.goto(base + '#' + cid + ':' + iid)
        # attendre le bon cours (sur le site publié, l'ancienne page reste affichée le temps du chargement)
        page.wait_for_function('(c) => window.__bm && window.__bm.cours && window.__bm.cours.id === c', arg=cid, timeout=20000)
        page.wait_for_selector('.exercice-page', timeout=15000)
        page.wait_for_timeout(50)

    def editer(texte):
        z = page.locator('.zone-code').first
        z.fill(texte)
        z.dispatch_event('input')

    # 1. un script du kit : squelette → échec ; solution → tous les tests
    kit = json.load(open(os.path.join(RACINE, 'data/scripts-s0.json'), encoding='utf-8'))
    it = kit['items'][0]
    ouvrir('scripts-s0', it['id'])
    page.locator('[data-a="verifier"]').click()
    page.wait_for_selector('.zone-resultats .resultats', timeout=15000)
    note('rien écrit' in page.locator('.zone-resultats').inner_text(), 'kit : « tu n\'as encore rien écrit » sur le squelette')
    editer(it['solution'])
    t1 = time.time()
    page.locator('[data-a="verifier"]').click()
    page.wait_for_selector('.titre-res.ok', timeout=20000)
    note(True, 'kit s0 ex1 : solution → tous les tests (%.1f s)' % (time.time() - t1))
    # une erreur de syntaxe est montrée avec sa ligne
    editer('#!/usr/bin/env bash\nif [ -z "$1" ]; then\n  echo vide\n')
    page.locator('[data-a="verifier"]').click()
    page.wait_for_selector('.liste-erreurs', timeout=15000)
    note(page.locator('.liste-erreurs li').count() >= 1, 'kit : erreur de syntaxe expliquée')
    txs = page.locator('.liste-erreurs').inner_text()
    note('syntax error: unexpected end of file' in txs and 'jamais fermé' in txs, 'kit : erreur de syntaxe au format bash, bloc non fermé trouvé')

    # 2. le script libre : lancer, une erreur avec sa ligne
    page.goto(base + '#libre')
    page.wait_for_selector('.libre')
    editer('#!/bin/bash\necho "bonjour $1"\nls fantome\n')
    page.locator('input[data-c="args"]').fill('Nas')
    page.locator('[data-a="lancer"]').click()
    page.wait_for_selector('.zone-resultats .resultats')
    txt = page.locator('.zone-resultats').inner_text()
    note('bonjour Nas' in txt and 'cannot access' in txt, 'script libre : sortie et erreur')
    page.locator('.terminal input').fill('ls -l')
    page.locator('.terminal input').press('Enter')
    page.wait_for_selector('.echange')
    note('script.sh' in page.locator('.echange').first.inner_text(), 'script libre : terminal')
    page.locator('.terminal input').fill('mkdir -p rep; cd rep; x=5')
    page.locator('.terminal input').press('Enter')
    page.wait_for_function("document.querySelectorAll('.echange').length >= 2")
    page.locator('.terminal input').fill('echo "$x"; pwd')
    page.locator('.terminal input').press('Enter')
    page.wait_for_function("document.querySelectorAll('.echange').length >= 3")
    te = page.locator('.echange').first.inner_text()
    note('5' in te and '/home/maxime/rep' in te and '~/rep$' in te, 'script libre : le terminal garde le dossier courant et les variables')
    page.locator('.terminal input').fill('cd ~')
    page.locator('.terminal input').press('Enter')
    page.wait_for_function("document.querySelectorAll('.echange').length >= 4")
    editer('#!/bin/bash\necho avant\nfor i in 1 2\necho $i\ndone\n')
    page.locator('[data-a="lancer"]').click()
    page.wait_for_selector('.zone-resultats .liste-erreurs')
    txt = page.locator('.zone-resultats').inner_text()
    note('avant' in txt and "./script.sh: line 4: syntax error near unexpected token `echo'" in txt, 'script libre : erreur de syntaxe comme bash, lignes d\'avant lancées')

    # 3. une fiche : commande juste / fausse, prédiction, script de fiche, clavier
    f1 = json.load(open(os.path.join(RACINE, 'data/flux-1.json'), encoding='utf-8'))
    ouvrir('flux-1', 'ex01')
    editer(f1['items'][0]['solution'])
    page.locator('[data-a="verifier"]').click()
    page.wait_for_selector('.titre-res.ok', timeout=15000)
    note(True, 'flux-1 ex1 : la solution est acceptée')
    editer('wc stock.txt')
    page.locator('[data-a="verifier"]').click()
    page.wait_for_selector('.titre-res.ko', timeout=15000)
    note(True, 'flux-1 ex1 : une commande fausse est refusée')
    ouvrir('flux-1', 'ex03')
    editer('wc -l')
    page.locator('[data-a="verifier"]').click()
    page.wait_for_selector('.titre-res.ok', timeout=15000)
    note(True, 'flux-1 ex3 : saisie au clavier')
    m5 = json.load(open(os.path.join(RACINE, 'data/mix-5.json'), encoding='utf-8'))
    it17 = m5['items'][16]
    ouvrir('mix-5', 'ex17')
    note(page.locator('.fichiers [data-o]').count() == 2, 'mix-5 ex17 : onglets mot2.sh + Terminal')
    editer(it17['scripts'][0]['solution'])
    page.locator('.fichiers [data-o="1"]').click()
    editer(it17['commandes'])
    page.locator('[data-a="verifier"]').click()
    page.wait_for_selector('.titre-res', timeout=20000)
    ok17 = 'Bravo' in page.locator('.zone-resultats').inner_text()
    note(ok17, 'mix-5 ex17 : script écrit dans son onglet → réussi')
    if not ok17:
        print(page.locator('.zone-resultats').inner_text()[:1200])
    # une erreur de syntaxe dans l'onglet du script mène à cet onglet
    page.locator('.fichiers [data-o="0"]').click()
    editer('#!/bin/bash\nif [ -n "$1" ]\n  echo "$1"\nfi\n')
    page.locator('.fichiers [data-o="1"]').click()
    page.locator('[data-a="lancer"]').click()
    page.wait_for_selector('.zone-resultats .liste-erreurs', timeout=20000)
    page.wait_for_timeout(300)
    actif = page.locator('.fichiers [data-o].actif').inner_text()
    note(actif == it17['scripts'][0]['nom'], 'mix-5 ex17 : une erreur de syntaxe ouvre l\'onglet du script (%s)' % actif)
    # un exercice à faire sur le PC : les commandes pour préparer le dossier
    m3 = json.load(open(os.path.join(RACINE, 'data/mix-3.json'), encoding='utf-8'))
    itpc = next(x for x in m3['items'] if x.get('pc') and x['kind'] == 'commande')
    ouvrir('mix-3', itpc['id'])
    page.locator('.prepa-pc summary').click()
    page.wait_for_selector('.prepa-pc pre.code', timeout=20000)
    note('mkdir -p' in page.locator('.prepa-pc pre.code').inner_text(), 'mix-3 %s (sur ton PC) : commandes pour préparer le dossier' % itpc['id'])
    ouvrir('flux-1', 'ex11')
    editer('rayon epicerie')
    page.locator('[data-a="verifier"]').click()
    page.wait_for_selector('.titre-res.ok', timeout=15000)
    note(True, 'flux-1 ex11 : bonne prédiction')

    # 4. parcours complet : chaque exercice de chaque cours, avec la solution
    if args.complet:
        for c in choisis:
            serie = json.load(open(os.path.join(RACINE, c['fichier']), encoding='utf-8'))
            ok = ko = 0
            for it in serie['items']:
                if it.get('pc') or it.get('prediction'):
                    continue
                ouvrir(c['id'], it['id'])
                if it['kind'] == 'script':
                    editer(it['solution'])
                elif it.get('scripts'):
                    for i, x in enumerate(it['scripts']):
                        page.locator('.fichiers [data-o="%d"]' % i).click()
                        editer(x['solution'])
                    page.locator('.fichiers [data-o="%d"]' % len(it['scripts'])).click()
                    editer(it['commandes'] or ':')
                else:
                    editer(it.get('solution_verif') or it['solution'] or ':')
                page.locator('[data-a="verifier"]').click()
                page.wait_for_selector('.zone-resultats .titre-res', timeout=60000)
                if 'Bravo' in page.locator('.zone-resultats').inner_text():
                    ok += 1
                else:
                    ko += 1
                    erreurs.append('%s %s : la solution n\'est pas acceptée' % (c['id'], it['id']))
                    print('  ECHEC %s %s' % (c['id'], it['id']), flush=True)
            note(ko == 0, '%s : %d/%d solutions acceptées' % (c['id'], ok, ok + ko))

    # 5. hors connexion (site en ligne seulement) : le service worker garde l'app et les cours
    if args.url and not args.webkit:
        page.goto(base)
        page.wait_for_function("navigator.serviceWorker && navigator.serviceWorker.controller !== null", timeout=30000)
        page.wait_for_function("caches.keys().then(k => k.some(x => x.startsWith('bash-mobile-')))", timeout=30000)
        page.wait_for_timeout(3000)
        ctx.set_offline(True)
        page.reload()
        page.wait_for_selector('#etatBash.pret', timeout=30000)
        ouvrir('flux-2', 'ex01')
        f2 = json.load(open(os.path.join(RACINE, 'data/flux-2.json'), encoding='utf-8'))
        editer(f2['items'][0].get('solution_verif') or f2['items'][0]['solution'])
        page.locator('[data-a="verifier"]').click()
        page.wait_for_selector('.titre-res', timeout=20000)
        note('Bravo' in page.locator('.zone-resultats').inner_text(), 'hors connexion : l\'app s\'ouvre et un autre cours marche')
        ctx.set_offline(False)

    note(not messages, 'aucune erreur JavaScript' + ('' if not messages else ' : ' + ' | '.join(messages[:5])))
    nav.close()

print('\n%d échec(s)' % len(erreurs))
sys.exit(1 if erreurs else 0)
