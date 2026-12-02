#!/usr/bin/env python3
"""Construit data/*.json à partir des fichiers d'entraînement d'origine (dossier sources/).

  - sources/kits/scripts-sN/ : les kits de scripts (squelettes, solutions, verifier.sh, solutions-scripts-sN.md)
  - sources/fiches/*.md      : les fiches flux et mix (Consigne, Résultat attendu, Rappel, Indice, Solution)

Rien n'est réécrit à la main ici : le texte vient des fichiers d'origine. Les seuls ajouts sont
dans tools/ajustements.json (exercices à faire sur le PC, saisie au clavier, notes), appliqués à la fin.
Usage : python3 tools/construire_donnees.py   (depuis la racine du dépôt), puis node tools/calculer.mjs
"""
import json
import os
import re
import sys

RACINE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(RACINE, 'sources')
DATA = os.path.join(RACINE, 'data')
MAISON = '/home/maxime'

KITS = [
    # id, dossier, court, titre, desc
    ('scripts-s0', 'scripts-s0', 'Scripts 0', 'Scripts · série 0', 'quel_type, chemin, bak, taches… (≈ 70 à 88 % de corbeille.sh)'),
    ('scripts-s1', 'scripts-s1', 'Scripts 1', 'Scripts · série 1', 'renommer, purge, doublons, rotation… (≈ 100 à 140 %)'),
    ('scripts-s2', 'scripts-s2', 'Scripts 2', 'Scripts · série 2', 'liens cassés, getopts, trap, declare -A… (64 à 140 %)'),
]
FICHES = [
    # id, fichier, court, groupe, pastille, description
    ('mix-5', 'linux-mix-5-scripts-bases.md', 'Mix 5', 'Écrire des scripts', 'M5', 'arguments, read, if, case, codes de retour, set -eu'),
    ('mix-6', 'linux-mix-6-boucles-calculs-fonctions.md', 'Mix 6', 'Écrire des scripts', 'M6', 'boucles, calculs, fonctions, tableaux'),
    ('mix-1', 'linux-mix-1-fichiers-droits-recherche.md', 'Mix 1', 'Fiches mix', 'M1', 'fichiers, liens, droits, umask, find'),
    ('mix-2', 'linux-mix-2-flux-analyse-texte.md', 'Mix 2', 'Fiches mix', 'M2', 'flux, tubes, grep, cut, sort, uniq, tee'),
    ('mix-3', 'linux-mix-3-environnement-vi.md', 'Mix 3', 'Fiches mix', 'M3', 'variables, PATH, .bashrc, alias (vi : sur ton PC)'),
    ('mix-4', 'linux-mix-4-archives-cron.md', 'Mix 4', 'Fiches mix', 'M4', 'tar, gzip (cron : sur ton PC)'),
    ('flux-1', 'linux-flux-serie-1.md', 'Flux 1', 'Flux et filtres', 'F1', '> >> 2> 2>&1 &> /dev/null, le clavier'),
    ('flux-1p', 'linux-flux-serie-1-plus40.md', 'Flux 1 +40 %', 'Flux et filtres', 'F1+', '<<, noclobber, les pièges des redirections'),
    ('flux-2', 'linux-flux-serie-2.md', 'Flux 2', 'Flux et filtres', 'F2', 'tubes, head, tail, tee'),
    ('flux-2p', 'linux-flux-serie-2-plus40.md', 'Flux 2 +40 %', 'Flux et filtres', 'F2+', 'tubes et affichage, plus loin'),
    ('flux-3', 'linux-flux-serie-3.md', 'Flux 3', 'Flux et filtres', 'F3', 'sort, cut, uniq'),
    ('flux-4', 'linux-flux-serie-4.md', 'Flux 4', 'Flux et filtres', 'F4', 'grep et ses options'),
]
MAISON_SKEL = {'mix-3'}
# fichiers système lus par certaines fiches (copiés depuis un Ubuntu 24.04)
SYSTEME = {
    'flux-2': ['/usr/share/common-licenses/GPL-3', '/usr/share/common-licenses/Apache-2.0'],
    'flux-2p': ['/usr/share/common-licenses/GPL-3', '/usr/share/common-licenses/Apache-2.0'],
}


def lire(p):
    with open(p, encoding='utf-8') as f:
        return f.read()


def ecrire_json(nom, obj):
    with open(os.path.join(DATA, nom), 'w', encoding='utf-8') as f:
        json.dump(obj, f, ensure_ascii=False, separators=(',', ':'))


# ------------------------------------------------------------------ kits de scripts
def entete_squelette(texte):
    """Les commentaires d'en-tête du squelette, sans le shebang ni les #."""
    lignes = []
    for l in texte.split('\n')[1:]:
        if not l.startswith('#'):
            break
        lignes.append(re.sub(r'^# ?', '', l))
    return lignes


def consigne_kit(lignes, enonce):
    """Consigne lisible sur téléphone : l'énoncé en une ligne, l'usage, les règles testées."""
    usage, regles, notion, competences = None, [], [], None
    zone = None
    for l in lignes:
        if l.startswith('Usage :'):
            usage = l[len('Usage :'):].strip()
            zone = None
        elif l.startswith('Regles') or l.startswith('Règles'):
            zone = 'regles'
        elif l.startswith('AU-DELA DU COURS') or l.startswith('Notion'):
            zone = 'notion'
            notion.append(l)
        elif l.startswith('Competences :'):
            competences = l[len('Competences :'):].strip()
            zone = None
        elif l.startswith('Verifier :'):
            zone = None
        elif zone == 'regles' and l.strip():
            if re.match(r'^\s*- ', l):
                regles.append(re.sub(r'^\s*- ', '', l).strip())
            elif regles:
                regles[-1] += ' ' + l.strip()
        elif zone == 'notion':
            notion.append(l)
    md = enonce + '\n'
    if usage:
        md += '\n**Usage :**\n```bash\n' + usage + '\n```\n'
    md += '\n**Règles (ce que vérifient les tests) :**\n' + '\n'.join('- ' + r for r in regles) + '\n'
    md += '\nTon script part du fichier ci-dessous : les commentaires en tête rappellent ces règles, comme dans le kit.'
    notion_md = None
    if notion:
        notion_md = '```text\n' + '\n'.join(notion).rstrip() + '\n```'
    return md, notion_md, competences


def sections_solutions_md(texte):
    """solutions-scripts-sN.md : {num: {enonce, solution, points}}"""
    res = {}
    for bloc in re.split(r'\n(?=## Ex \d+)', texte)[1:]:
        m = re.match(r'## Ex (\d+) · (\S+)', bloc)
        n = int(m.group(1))
        en = re.search(r"\*\*L'énoncé en une ligne :\*\* (.*)", bloc)
        sol = re.search(r'```bash\n(.*?)```', bloc, re.S)
        pts = re.search(r'\*\*Points clés\*\*\n(.*?)(?:\n</details>|\Z)', bloc, re.S)
        res[n] = {
            'enonce': en.group(1).strip() if en else '',
            'solution': sol.group(1) if sol else None,
            'points': pts.group(1).strip() if pts else '',
        }
    return res


def tests_du_verifier(verif):
    """Les noms des tests de chaque exercice : les lignes  cas "nom" tNN_x  de la fonction exNN."""
    res = {}
    for m in re.finditer(r'^ex(\d+)\(\) \{\n(.*?)^\}', verif, re.S | re.M):
        res[int(m.group(1))] = re.findall(r'^\s*cas "([^"]*)"', m.group(2), re.M)
    return res


def titre_kit(enonce, titre_fichier):
    """Le titre d'un script de kit : le début de l'énoncé (« Créer des dossiers dans une base »), en français accentué,
    plutôt que le nom du fichier sans accents (« creer dossiers »)."""
    propres = {   # quand le début de l'énoncé ne fait pas un bon titre
        'quel_type': 'Quel type de chemin ?', 'attendus': 'Vérifier une liste de fichiers attendus',
        'version': 'Numéroter les versions d\'un fichier', 'doublons': 'Regrouper les fichiers identiques',
        'rotation': 'Faire tourner un journal', 'plus_recent': 'Le fichier modifié le plus récemment',
        'utilisateurs': 'Le tableau des comptes humains', 'chercher': 'Chercher des fichiers selon des options',
        'config': 'Lire et modifier un fichier cle=valeur', 'verifier_liste': 'Vérifier une liste de fichiers attendus',
        'chemin': 'Découper un chemin', 'carnet': 'Un carnet de notes à sous-commandes',
    }
    if titre_fichier in propres:
        return propres[titre_fichier]
    t = (enonce or '').strip().split('\n')[0]
    t = re.split(r'\s*[:,.;]\s|\s\(|\s+—\s', t + ' ')[0].strip().rstrip('.')
    t = re.sub(r'`', '', t)
    if not t or len(t) > 60:
        return titre_fichier.replace('_', ' ')
    return t[0].upper() + t[1:]


def construire_kit(cid, dossier, court, titre, desc):
    base = os.path.join(SRC, 'kits', dossier)
    verif = lire(os.path.join(base, 'verifier.sh'))
    tests = tests_du_verifier(verif)
    k = dossier.split('-')[1]
    sols_md = sections_solutions_md(lire(os.path.join(base, 'solutions-scripts-%s.md' % k)))
    items = []
    for nom in sorted(os.listdir(os.path.join(base, 'squelettes'))):
        num = int(nom[2:4])
        squelette = lire(os.path.join(base, 'squelettes', nom))
        solution = lire(os.path.join(base, 'solutions', nom))
        lignes = entete_squelette(squelette)
        m = re.match(r'Ex \d+ · (\S+) — (.*)', lignes[0])
        info = sols_md.get(num, {})
        enonce = info.get('enonce') or (m.group(2) if m else '')
        consigne, notion, competences = consigne_kit(lignes[1:], enonce)
        titre_ex = m.group(1).replace('.sh', '') if m else nom
        if info.get('solution') and info['solution'].strip() != solution.strip():
            print('  attention : solution du .md différente du fichier pour', cid, nom, file=sys.stderr)
        items.append({
            'id': 'ex%02d' % num, 'kind': 'script', 'num': num, 'titre': titre_kit(enonce, titre_ex),
            'palier': 'p', 'fichier': nom, 'consigne': consigne, 'notion': notion,
            'competences': ('**Compétences :** ' + competences) if competences else None,
            'tests_noms': tests[num], 'squelette': squelette, 'solution': solution,
            'explication': ('**Points clés**\n' + info['points']) if info.get('points') else None,
        })
    msg = lire(os.path.join(base, [f for f in os.listdir(base) if f.startswith('kit-')][0]))
    intro = ('Le kit **%s** : 10 scripts à écrire. Pour chacun, complète le squelette (les commentaires en tête '
             'donnent l\'usage et les règles), puis **Vérifier** lance les tests de `verifier.sh`, les mêmes que '
             'sur ton PC. **Essayer** lance ton script avec tes propres arguments.') % titre
    serie = {
        'id': cid, 'titre': titre, 'intro': intro,
        'paliers': [{'id': 'p', 'titre': '10 scripts, du plus simple au plus complet'}],
        'items': items, 'verifier': verif,
        'memo': None, 'je_sais': None,
    }
    ecrire_json(cid + '.json', serie)
    return {'id': cid, 'titre': titre, 'court': court, 'pastille': 'S' + k[1], 'groupe': 'Écrire des scripts',
            'desc': desc, 'fichier': 'data/%s.json' % cid, 'total': len(items)}


# ------------------------------------------------------------------ fiches flux et mix
def blocs_details(corps):
    """[(résumé, contenu)] des <details> de l'exercice, et le texte avant le premier."""
    parts = re.split(r'<details><summary>(.*?)</summary>\n', corps)
    avant = parts[0]
    res = []
    for i in range(1, len(parts), 2):
        contenu = parts[i + 1]
        contenu = contenu[:contenu.rfind('</details>')] if '</details>' in contenu else contenu
        res.append((parts[i].strip(), contenu.strip('\n')))
    return avant, res


def nettoyer_md(t):
    """Retire les marqueurs restés vides (@@FR@@ : message français non régénéré)."""
    t = re.sub(r'\n?[^\n]*@@FR@@[^\n]*', '', t)
    return t.strip('\n')


def code_blocs(t, langue=None):
    return [m.group(2) for m in re.finditer(r'```(\w*)\n(.*?)```', t, re.S) if langue is None or m.group(1) == langue]


def separer_solution(contenu):
    """Le premier bloc bash = la solution ; le reste (texte, Décomposition, Erreur classique…) tel quel."""
    m = re.search(r'```bash\n(.*?)```', contenu, re.S)
    if not m:
        return None, contenu.strip()
    avant = contenu[:m.start()].strip()
    suite = contenu[m.end():].strip()
    if avant:
        suite = (avant + '\n\n' + suite).strip()
    return m.group(1).rstrip('\n'), suite


def scripts_heredoc(sol):
    """Les scripts créés dans la solution par  cat > x.sh << 'EOF' … EOF  : [(nom, contenu)] et les commandes restantes."""
    fichiers = []
    reste = []
    lignes = sol.split('\n')
    i = 0
    while i < len(lignes):
        l = lignes[i]
        m = re.match(r"^cat > (\S+\.sh) << ?'?(\w+)'?\s*$", l)
        if m:
            fin = m.group(2)
            j = i + 1
            contenu = []
            while j < len(lignes) and lignes[j] != fin:
                contenu.append(lignes[j])
                j += 1
            fichiers.append((m.group(1), '\n'.join(contenu) + '\n'))
            i = j + 1
            continue
        reste.append(l)
        i += 1
    return fichiers, '\n'.join(reste).strip('\n')


def bloc_preparation(texte, n):
    m = re.search(r'### 0\.\d+ Bloc %d[^\n]*\n(.*?)```bash\n(.*?)```' % n, texte, re.S)
    return m.group(2) if m else ''


def construire_fiche(cid, fichier, court, groupe, pastille, desc):
    texte = lire(os.path.join(SRC, 'fiches', fichier))
    titre_h1 = re.match(r'# (.*)', texte).group(1)
    titre = re.sub(r'^Linux · ', '', titre_h1)
    titre = re.sub(r'^Flux et filtres — ', '', titre)
    notions = re.search(r'\*\*Notions couvertes :\*\* (.*)', texte)
    prep1 = bloc_preparation(texte, 1)
    prep3 = bloc_preparation(texte, 3)
    donnees = lire(os.path.join(SRC, 'donnees', fichier.replace('.md', '.bloc3.sh')))
    if donnees.strip() != prep3.strip():
        print('  attention : bloc 3 du .md différent de donnees/ pour', cid, file=sys.stderr)
    dossier = re.search(r'mkdir -p (~/\S+)', prep1).group(1)
    # sections : paliers, mémo, je sais faire
    sections = re.split(r'\n(?=## )', texte)
    paliers, items = [], []
    memo = je_sais = None
    for s in sections:
        tete = s.split('\n', 1)[0]
        if tete.startswith('## Palier'):
            pid = 'p%d' % (len(paliers) + 1)
            ptitre = re.sub(r'^## ', '', tete).strip()
            corps = s.split('\n', 1)[1]
            intro = corps.split('\n### Ex')[0].strip()
            intro = re.sub(r'\n---\s*$', '', intro).strip()
            paliers.append({'id': pid, 'titre': ptitre, 'intro': nettoyer_md(intro) or None})
            for ex in re.split(r'\n(?=### Ex )', corps)[1:]:
                items.append(lire_exercice(ex, pid, dossier))
        elif tete.startswith('## Mémo'):
            memo = nettoyer_md(s.split('\n', 1)[1].strip())
        elif tete.startswith('## Je sais faire'):
            corps = s.split('\n', 1)[1]
            corps = corps.split('\n---')[0]
            je_sais = corps.strip().replace('- [ ] ', '- ')
    nums = [i['num'] for i in items]
    assert nums == list(range(1, len(nums) + 1)), (cid, nums)
    systeme = {}
    for p in SYSTEME.get(cid, []):
        systeme[p] = lire(p)
    # les fichiers de démarrage d'un compte Ubuntu (copiés de /etc/skel), pour la fiche sur l'environnement
    maison = None
    if cid in MAISON_SKEL:
        maison = {MAISON + '/' + n: lire('/etc/skel/' + n) for n in ('.bashrc', '.profile', '.bash_logout')}
    intro = ('**%s.** %s\n\nLes fichiers de la préparation (bloc 3 de la fiche) sont déjà créés dans `%s` : '
             'tu n\'as rien à copier-coller. Chaque exercice part du dossier tel qu\'il serait si tu avais fait les '
             'exercices précédents dans l\'ordre.') % (titre, ('Notions : ' + notions.group(1)) if notions else '', dossier)
    serie = {
        'id': cid, 'titre': titre, 'intro': intro, 'paliers': paliers, 'items': items,
        'dossier': dossier, 'dossier_affiche': dossier,
        'preparation': prep1.strip() + '\n' + prep3.strip() + '\n',
        'systeme': systeme or None,
        'maison': maison,
        'memo': memo, 'je_sais': je_sais,
    }
    return serie, {'id': cid, 'titre': titre, 'court': court, 'pastille': pastille,
                   'groupe': groupe, 'desc': desc, 'fichier': 'data/%s.json' % cid, 'total': len(items)}


def lire_exercice(ex, palier, dossier_serie):
    tete, corps = ex.split('\n', 1)
    m = re.match(r'### Ex (\d+) · (P\d) · (.*)', tete)
    num, niveau, titre = int(m.group(1)), m.group(2), m.group(3).strip()
    prediction = '(prédiction)' in titre
    titre = titre.replace(' (prédiction)', '').strip()
    corps = re.sub(r'\n---\s*$', '', corps.rstrip())
    avant, details = blocs_details(corps)
    dossier = re.search(r'\*\*Dossier :\*\* `([^`]*)`', avant).group(1)
    cons = re.search(r'\*\*Consigne :\*\* ?(.*?)(?=\*\*Résultat attendu :\*\*)', avant, re.S).group(1).strip()
    att = avant[avant.index('**Résultat attendu :**') + len('**Résultat attendu :**'):].strip()
    d = dict(details)
    if 'Résultat attendu' in d:
        prediction = True
        att_md = d['Résultat attendu']
        att_note = att  # « replié ci-dessous… »
    else:
        att_md = att
        att_note = None
    sol, suite = separer_solution(d.get('Solution', ''))
    att_md = nettoyer_md(att_md)
    blocs_texte = code_blocs(att_md, 'text')
    it = {
        'id': 'ex%02d' % num, 'kind': 'commande', 'num': num, 'niveau': niveau, 'titre': titre, 'palier': palier,
        'dossier': dossier, 'dossier_affiche': dossier,
        'consigne': nettoyer_md(cons),
        'attendu_md': att_md,
        'attendu': '\n'.join(b.rstrip('\n') for b in blocs_texte) if blocs_texte else '',
        'prediction': prediction or None,
        'rappel': nettoyer_md(d['Rappel']) if 'Rappel' in d else None,
        'indice': nettoyer_md(d['Indice']) if 'Indice' in d else None,
        'solution': sol,
        'solution_suite': nettoyer_md(suite) if suite else None,
    }
    if '@@OUT@@' in att_md or '@@CAT' in att_md:
        it['attendu_absent'] = True
        # les trous laissés par la fiche (@@OUT@@ = la sortie, @@CAT:f@@ = le contenu de f) : calculer.mjs les remplit
        # avec le résultat du moteur quand l'exercice se fait dans l'app
        it['attendu_trous'] = re.findall(r'```text\n@@([A-Z]+(?::[^\n@]*)?)@@\n```', att_md)
        it['attendu_md'] = re.sub(r'```text\n@@[A-Z:]+[^\n]*@@\n```', '```text\n(résultat non disponible : il dépend d\'un outil que l\'app n\'a pas)\n```', att_md)
        it['attendu'] = ''
    # « Prépare … » : les commandes de la consigne (hors prédiction) sont la mise en place de l'exercice ;
    # l'app les lance avant, comme si tu les avais copiées dans ton terminal
    if not it['prediction']:
        blocs = code_blocs(it['consigne'], 'bash')
        if blocs:
            it['prepa'] = '\n'.join(b.rstrip('\n') for b in blocs)
    return it


def onglets_scripts(it):
    """Les scripts écrits par la solution (cat > x.sh << 'EOF') deviennent des onglets, si la solution les écrit
    d'abord, une seule fois chacun, puis les lance : sinon l'exercice reste une suite de commandes à taper."""
    it.pop('scripts', None)
    it.pop('commandes', None)
    sol = it.get('solution_verif') or it.get('solution')
    if not sol or it.get('prediction'):
        return
    fichiers, reste = scripts_heredoc(sol)
    if not fichiers:
        return
    noms = [n for n, _ in fichiers]
    if len(set(noms)) != len(noms):
        return
    # les écritures de scripts doivent précéder les autres commandes
    premiere_autre = None
    lignes = sol.split('\n')
    vu_heredoc_apres = False
    dans = None
    for l in lignes:
        if dans:
            if l == dans:
                dans = None
            continue
        m = re.match(r"^cat > (\S+\.sh) << ?'?(\w+)'?\s*$", l)
        if m:
            if premiere_autre is not None:
                vu_heredoc_apres = True
            dans = m.group(2)
        elif l.strip() and premiere_autre is None:
            premiere_autre = l
    if vu_heredoc_apres:
        return
    it['scripts'] = [{'nom': n, 'solution': c} for n, c in fichiers]
    it['commandes'] = reste


# ------------------------------------------------------------------ assemblage
def main():
    os.makedirs(DATA, exist_ok=True)
    aj = json.loads(lire(os.path.join(RACINE, 'tools', 'ajustements.json')))
    cours = []
    for k in KITS:
        cours.append(construire_kit(*k))
    for cid, fichier, court, groupe, pastille, desc in FICHES:
        serie, c = construire_fiche(cid, fichier, court, groupe, pastille, desc)
        for num, champs in aj.get(cid, {}).items():
            if num.startswith('_'):
                continue
            it = next(i for i in serie['items'] if i['num'] == int(num))
            for cle, val in champs.items():
                if val is None:
                    it.pop(cle, None)
                else:
                    it[cle] = val
        # les exercices de vi (à faire sur le PC) laissent un fichier modifié dont les exercices suivants ont besoin :
        # le contenu attendu est réécrit tel quel pour préparer la suite (rejeu), comme si tu l'avais fait dans vi
        for it in serie['items']:
            onglets_scripts(it)
        for it in serie['items']:
            m = re.match(r'^vim? (\S+)$', (it.get('solution') or '').strip())
            if m and it.get('pc') and it.get('attendu') and not it.get('solution_verif'):
                it['solution_verif'] = "cat > %s << '__BM_VI__'\n%s\n__BM_VI__" % (m.group(1), it['attendu'])
        ecrire_json(cid + '.json', serie)
        cours.append(c)
    # les cours de scripts d'abord : kits, puis mix 5 et 6
    ordre = {'Écrire des scripts': 0, 'Fiches mix': 1, 'Flux et filtres': 2}
    cours.sort(key=lambda c: ordre[c['groupe']])
    for c in cours:
        c['version'] = 1
    ecrire_json('cours.json', cours)
    n = sum(c['total'] for c in cours)
    print('%d cours, %d exercices' % (len(cours), n))


if __name__ == '__main__':
    main()
