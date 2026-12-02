/* bash-mobile : interface (cours, exercices de scripts, exercices de commandes, script libre, mémo). */
import { charger, executer, syntaxe, court, MAISON } from './moteur.mjs?v=3';
import { expliquerTout, ABSENTES } from './erreurs.mjs?v=3';
import { etatDepart, lancer as lancerFiche, normaliser, changements, signature, absolu } from './fiches.mjs?v=3';

const { Editeur, BarreSymboles } = window;

const PREFIXE = 'bm1:';
const S = {
  lire(cle, defaut) {
    try { const v = localStorage.getItem(PREFIXE + cle); return v === null ? defaut : JSON.parse(v); } catch (e) { return defaut; }
  },
  ecrire(cle, val) { try { localStorage.setItem(PREFIXE + cle, JSON.stringify(val)); } catch (e) { /* stockage plein ou interdit */ } },
  effacer(cle) { try { localStorage.removeItem(PREFIXE + cle); } catch (e) { /* rien */ } },
};

let COURS = [];          // data/cours.json
let cours = null;        // le cours ouvert
const C = {               // stockage du cours ouvert : bm1:<cours>/<clé>
  lire(cle, defaut) { return S.lire(cours.id + '/' + cle, defaut); },
  ecrire(cle, val) { S.ecrire(cours.id + '/' + cle, val); },
  effacer(cle) { S.effacer(cours.id + '/' + cle); },
};
function lien(id) { return cours.id + ':' + id; }

const vue = document.getElementById('vue');
let serie = null;
let items = [];
let etat = {};           // id -> 'reussi' | 'essaye'
const donnees = {};

/* ------------------------------------------------------------ utilitaires */
const esc = (s) => String(s == null ? '' : s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

function enLigne(t) {
  return esc(t)
    .replace(/`([^`]+)`/g, '<code>$1</code>')
    .replace(/\*\*([^*]+)\*\*/g, '<b>$1</b>')
    .replace(/(^|[\s(])\*([^*\s][^*]*)\*(?=[\s).,;:!?]|$)/g, '$1<i>$2</i>');
}

function md(texte) {
  if (!texte) return '';
  const blocs = [];
  const t = texte.replace(/```(\w*)\n([\s\S]*?)```/g, (_, l, code) => { blocs.push({ l, code: code.replace(/\n$/, '') }); return `\u0000${blocs.length - 1}\u0000`; });
  let html = '';
  let liste = null;
  const fermer = () => { if (liste) { html += liste === 'ol' ? '</ol>' : '</ul>'; liste = null; } };
  for (const l of t.split('\n')) {
    const bm = l.match(/^\u0000(\d+)\u0000$/);
    if (bm) { fermer(); const b = blocs[+bm[1]]; html += `<pre class="${b.l === 'text' ? 'sortie' : 'code'}">${esc(b.code)}</pre>`; continue; }
    const li = l.match(/^\s*[-*] (.*)$/);
    if (li) { if (liste !== 'ul') { fermer(); html += '<ul>'; liste = 'ul'; } html += `<li>${enLigne(li[1])}</li>`; continue; }
    const ol = l.match(/^\s*\d+\. (.*)$/);
    if (ol) { if (liste !== 'ol') { fermer(); html += '<ol>'; liste = 'ol'; } html += `<li>${enLigne(ol[1])}</li>`; continue; }
    fermer();
    const h = l.match(/^#{2,4} (.*)$/);
    if (h) { html += `<h3>${enLigne(h[1])}</h3>`; continue; }
    const q = l.match(/^> ?(.*)$/);
    if (q) { html += `<p class="citation">${enLigne(q[1])}</p>`; continue; }
    if (l.trim()) html += `<p>${enLigne(l)}</p>`;
  }
  fermer();
  return html;
}

function el(html) { const d = document.createElement('div'); d.innerHTML = html.trim(); return d.firstElementChild; }
function sauverEtat() { C.ecrire('etat', etat); }

function dialogue(message, oui, non) {
  return new Promise((resoudre) => {
    const fond = document.getElementById('dialogue');
    fond.innerHTML = `<div class="dialogue" role="dialog" aria-modal="true"><p>${enLigne(message)}</p>
      <div class="dialogue-boutons">${non ? `<button type="button" class="btn secondaire" data-r="0">${esc(non)}</button>` : ''}
      <button type="button" class="btn principal" data-r="1">${esc(oui)}</button></div></div>`;
    fond.hidden = false;
    const fin = (r) => { fond.hidden = true; fond.innerHTML = ''; resoudre(r); };
    fond.onclick = (e) => { const b = e.target.closest('button'); if (b) fin(b.dataset.r === '1'); else if (e.target === fond && non) fin(false); };
    fond.querySelector('[data-r="1"]').focus();
  });
}

function occuper(b, oui) {
  b.disabled = oui;
  b.classList.toggle('occupe', oui);
}

/* ------------------------------------------------------------ état du moteur */
const pastille = document.getElementById('etatBash');
let moteurPret = false;
charger().then(() => {
  moteurPret = true;
  pastille.textContent = 'Bash prêt';
  pastille.classList.add('pret');
}).catch(() => {
  pastille.textContent = '⚠ Bash n\'a pas pu se charger';
  pastille.classList.add('erreur');
});
pastille.addEventListener('click', () => {
  if (!moteurPret) location.reload();
  else dialogue('Le bash de cette app tourne dans ton navigateur (just-bash) : tes scripts et tes fichiers restent sur ton téléphone. Chaque lancement part d\'un bac à sable propre.', 'OK');
});

/* ------------------------------------------------------------ affichage d'une exécution */
function lignesNumerotees(n) { return n ? ` <button type="button" class="btn lien lien-ligne" data-ligne="${n}">ligne ${n}</button>` : ''; }

/* r : résultat de executer ; code : le script (pour trouver les lignes) ; surLigne(n) : aller à la ligne n */
function blocExecution(r, code, surLigne, opts) {
  const o = opts || {};
  const box = el('<div class="resultats"></div>');
  const ok = r.code === 0 && !r.erreurs.trim();
  const titre = r.arrete ? '✗ Arrêté : le script tournait trop longtemps'
    : r.code === 0 ? (r.erreurs.trim() ? '⚠ Terminé (code 0), avec des messages d\'erreur' : '✓ Terminé (code de retour 0)')
      : `✗ Terminé avec le code de retour ${r.code}`;
  if (o.titre) box.appendChild(el(`<h4 class="sous-titre-res">${esc(o.titre)}</h4>`));
  box.appendChild(el(`<h3 class="titre-res ${ok ? 'ok' : 'ko'}">${titre}<span class="ms">${r.ms} ms</span></h3>`));
  box.appendChild(el(`<div class="flux"><div class="flux-nom">Sortie</div><pre class="sortie">${r.sortie ? esc(r.sortie) : '<span class="vide">(rien)</span>'}</pre></div>`));
  if (r.erreurs.trim()) {
    const errs = expliquerTout(r.erreurs, code);
    const b = el(`<div class="flux erreurs"><div class="flux-nom">Erreurs (sortie d'erreur)</div><ul class="liste-erreurs">${errs.map((e, i) => `<li data-i="${i}"><code class="brut">${esc(e.texte)}</code>${lignesNumerotees(e.ligne)}${e.explication ? `<p>${enLigne(e.explication)}</p>` : ''}</li>`).join('')}</ul></div>`);
    b.addEventListener('click', (e) => {
      const x = e.target.closest('[data-ligne]');
      const li = e.target.closest('[data-i]');
      if (x && surLigne) surLigne(+x.dataset.ligne, false, li ? errs[+li.dataset.i].texte : '');
    });
    box.appendChild(b);
    const premiere = errs.find((e) => e.ligne);
    if (premiere && surLigne && o.marquer !== false) surLigne(premiere.ligne, true, premiere.texte);
  }
  if (o.avant) {
    const ch = changements(o.avant, r);
    if (ch.length) {
      const b = el(`<details class="flux fichiers-changes"><summary>Fichiers créés ou modifiés (${ch.length})</summary><ul>${ch.map((c) => `<li><code>${esc(court(c.chemin))}</code> ${c.quoi}${c.texte != null ? `<pre class="sortie">${esc(c.texte.length > 3000 ? c.texte.slice(0, 3000) + '\n…' : c.texte)}</pre>` : ''}</li>`).join('')}</ul></details>`);
      box.appendChild(b);
    }
  }
  return box;
}

/* ------------------------------------------------------------ navigation */
function aller(cible) {
  if (location.hash !== '#' + cible) location.hash = cible;
  else rendre();
}
window.addEventListener('hashchange', () => rendre());
document.getElementById('onglets').addEventListener('click', (e) => {
  const b = e.target.closest('button');
  if (b) aller(b.dataset.vue);
});
function marquerOnglet(v) {
  document.querySelectorAll('#onglets button').forEach((b) => b.classList.toggle('actif', b.dataset.vue === v));
}

let vueCourante = null;
let rendus = 0;
async function rendre() {
  if (!serie) return;
  const jeton = ++rendus;
  let h = decodeURIComponent(location.hash.replace(/^#/, '')) || 'liste';
  const m = h.match(/^([\w-]+):(.+)$/);
  if (vueCourante === 'liste') { try { sessionStorage.setItem('bm-liste-y:' + cours.id, String(window.scrollY)); } catch (e) { /* rien */ } }
  if (m && COURS.some((c) => c.id === m[1])) {
    if (m[1] !== cours.id) {
      try {
        const ok = await chargerCours(m[1]);
        if (!ok || jeton !== rendus) return;
      } catch (e) {
        if (jeton !== rendus) return;
        vue.innerHTML = '<section class="page"><p class="ko">Ce cours n\'a pas pu se charger : vérifie ta connexion, puis réessaie.</p><p><a class="btn principal" href="#cours">Choisir un cours</a></p></section>';
        return;
      }
    }
    h = m[2];
  }
  vueCourante = (['libre', 'aide', 'cours'].includes(h) || items.some((i) => i.id === h)) ? h : 'liste';
  if (BarreSymboles.el) BarreSymboles.el.hidden = true;
  document.body.classList.remove('clavier');
  vue.innerHTML = '';
  window.scrollTo(0, 0);
  if (h === 'libre') { marquerOnglet('libre'); rendreLibre(); }
  else if (h === 'aide') { marquerOnglet('aide'); rendreAide(); }
  else if (h === 'cours') { marquerOnglet('liste'); rendreCours(); }
  else {
    marquerOnglet('liste');
    const it = items.find((i) => i.id === h);
    if (it) {
      C.ecrire('dernier', it.id);
      if (it.kind === 'script') rendreScript(it);
      else rendreCommande(it);
    } else rendreListe();
  }
}

/* ------------------------------------------------------------ cours */
let demandeCours = 0;
async function chargerCours(id) {
  const n = ++demandeCours;
  const c = COURS.find((x) => x.id === id) || COURS[0];
  if (!donnees[c.id]) {
    const r = await fetch(c.fichier + '?v=' + (c.version || 1), { cache: 'no-cache' });
    if (!r.ok) throw new Error('cours introuvable');
    donnees[c.id] = await r.json();
  }
  if (n !== demandeCours) return false;
  cours = c;
  serie = donnees[c.id];
  items = serie.items;
  etat = C.lire('etat', {});
  S.ecrire('cours', c.id);
  document.getElementById('marqueCours').textContent = '· ' + c.court;
  document.title = 'Bash mobile · ' + c.court;
  window.__bm = { serie, items, S, C, cours, chargerCours, executer, etatDepart, lancerFiche };
  return true;
}

function reussisDans(c) {
  const e = S.lire(c.id + '/etat', {});
  return Object.keys(e).filter((k) => e[k] === 'reussi').length;
}

function rendreCours() {
  const carte = (c) => {
    const n = reussisDans(c);
    const actif = c.id === cours.id;
    const debut = !Object.keys(S.lire(c.id + '/etat', {})).length;
    return `<li><button type="button" class="item cours-item ${actif ? 'actif' : ''} ${n >= c.total ? 'reussi' : ''}" data-c="${c.id}">
      <span class="pastille-item">${esc(c.pastille)}</span>
      <span class="txt"><span class="t">${esc(c.titre)}</span>
      ${c.desc ? `<span class="s desc">${esc(c.desc)}</span>` : ''}
      <span class="s">${esc(c.court)} · ${debut ? 'pas commencé' : n + ' / ' + c.total + ' réussis'}${actif ? ' · <b>ouvert</b>' : ''}</span>
      <span class="jauge mini"><span style="width:${Math.round(100 * n / c.total)}%"></span></span></span></button></li>`;
  };
  const groupes = [];
  for (const c of COURS) { if (!groupes.includes(c.groupe)) groupes.push(c.groupe); }
  const page = el(`<section class="page cours-page">
    <h1>Choisis ton cours</h1>
    <p class="note">Chaque cours garde ton code et ta progression : tu peux passer de l'un à l'autre quand tu veux.</p>
    ${groupes.map((g) => `<h2 class="palier">${esc(g)}</h2><ul class="items">${COURS.filter((c) => c.groupe === g).map(carte).join('')}</ul>`).join('')}
  </section>`);
  page.addEventListener('click', async (e) => {
    const b = e.target.closest('[data-c]');
    if (!b) return;
    b.disabled = true;
    try {
      if (!(await chargerCours(b.dataset.c))) return;
      aller('liste');
    } catch (err) {
      b.disabled = false;
      dialogue('Impossible de charger ce cours : vérifie ta connexion, puis réessaie.', 'OK');
    }
  });
  vue.appendChild(page);
}

/* ------------------------------------------------------------ liste */
function libelle(i) { return 'Ex ' + i.num + ' · ' + i.titre; }

function sousTitre(i) {
  let s = i.kind === 'script' ? 'Script · ' + i.fichier : i.scripts && i.scripts.length ? 'Script · ' + i.scripts.map((x) => x.nom).join(', ') : (i.prediction ? 'Prédire le résultat' : 'Commande');
  if (i.pc) s += ' · à faire sur ton PC';
  return esc(s);
}

function rendreListe() {
  const exs = items;
  const faits = exs.filter((i) => etat[i.id] === 'reussi').length;
  const dernier = C.lire('dernier', null);
  const it = dernier && items.find((i) => i.id === dernier);
  let html = `<section class="page liste">
    <a class="changer-cours" href="#cours"><span class="cc-txt"><span class="cc-s">${esc(cours.court)}</span><span class="cc-t">${esc(cours.titre)}</span></span><span class="cc-b">Changer de cours ›</span></a>
    <div class="progres"><div class="progres-txt"><b>${faits}</b> / ${exs.length} exercices réussis</div>
    <div class="jauge"><span style="width:${exs.length ? Math.round(100 * faits / exs.length) : 0}%"></span></div></div>`;
  if (it) html += `<button type="button" class="btn principal reprendre" data-id="${it.id}">Reprendre : ${esc(libelle(it))}</button>`;
  else if (serie.intro) html += `<div class="bloc intro-serie">${md(serie.intro)}</div>`;
  for (const p of serie.paliers) {
    html += `<h2 class="palier">${esc(p.titre)}</h2>`;
    if (p.intro) html += `<div class="intro">${md(p.intro)}</div>`;
    html += '<ul class="items">';
    for (const i of items.filter((x) => x.palier === p.id)) {
      const st = etat[i.id];
      const marque = st === 'reussi' ? '✓' : st === 'essaye' ? '•' : String(i.num);
      html += `<li><a href="#${lien(i.id)}" class="item exercice ${st || ''} ${i.pc ? 'pc' : ''}"><span class="pastille-item">${marque}</span>
        <span class="txt"><span class="t">${esc(i.titre)}</span><span class="s">${sousTitre(i)}</span></span></a></li>`;
    }
    html += '</ul>';
  }
  html += '</section>';
  vue.innerHTML = html;
  const r = vue.querySelector('.reprendre');
  if (r) r.addEventListener('click', () => aller(lien(r.dataset.id)));
  let y = 0;
  try { y = parseInt(sessionStorage.getItem('bm-liste-y:' + cours.id) || '0', 10) || 0; } catch (e) { y = 0; }
  if (y) requestAnimationFrame(() => window.scrollTo(0, y));
}

function enTete(it) {
  const idx = items.indexOf(it);
  const prec = items[idx - 1], suiv = items[idx + 1];
  const p = serie.paliers.find((x) => x.id === it.palier);
  return el(`<div class="entete-item">
    <div class="nav-item">
      <a class="btn lien" href="#liste">‹ Liste</a>
      <span class="fleches">
        <a class="btn rond ${prec ? '' : 'inactif'}" ${prec ? `href="#${lien(prec.id)}"` : ''} aria-label="Précédent">‹</a>
        <a class="btn rond ${suiv ? '' : 'inactif'}" ${suiv ? `href="#${lien(suiv.id)}"` : ''} aria-label="Suivant">›</a>
      </span>
    </div>
    <div class="sur-titre">${esc(cours.court)} · ${esc(p ? p.titre : '')}</div>
    <h1>${esc(libelle(it))}</h1></div>`);
}

function navBas(it) {
  const idx = items.indexOf(it);
  const suiv = items[idx + 1];
  return el(`<div class="nav-bas">${suiv ? `<a class="btn secondaire" href="#${lien(suiv.id)}">Exercice suivant ›</a>` : '<a class="btn secondaire" href="#liste">Retour à la liste</a>'}</div>`);
}

function blocPC(it) {
  const b = el(`<div class="bloc note-pc"><p><b>À faire sur ton PC.</b> ${enLigne(it.pc)}</p>
    <p class="note">Tu peux quand même écrire ta commande ici et la lancer, mais le résultat ne sera pas celui de ton terminal Ubuntu. Une fois l'exercice fait sur ton PC, coche-le :</p>
    <button type="button" class="btn secondaire" data-pc>${etat[it.id] === 'reussi' ? '✓ Fait sur mon PC' : 'Je l\'ai fait sur mon PC'}</button></div>`);
  const bouton = b.querySelector('[data-pc]');
  bouton.addEventListener('click', () => {
    const fait = etat[it.id] !== 'reussi';
    marquerFait(it, fait);
    bouton.textContent = fait ? '✓ Fait sur mon PC' : 'Je l\'ai fait sur mon PC';
  });
  return b;
}

/* Petite barre au-dessus de l'éditeur : couper les longues lignes, taille du code. */
function barreEditeur() {
  const b = el(`<div class="barre-editeur">
    <button type="button" class="btn secondaire mini" data-pref="retour" aria-pressed="false">↔ Lignes entières</button>
    <button type="button" class="btn secondaire mini" data-taille="-1" aria-label="Code plus petit">A−</button>
    <button type="button" class="btn secondaire mini" data-taille="1" aria-label="Code plus grand">A+</button></div>`);
  b.querySelector('[data-pref]').addEventListener('click', () => {
    const p = S.lire('prefs', {});
    p.retour = !p.retour;
    S.ecrire('prefs', p);
    appliquerPrefs();
  });
  b.querySelectorAll('[data-taille]').forEach((x) => x.addEventListener('click', () => changerTaille(+x.dataset.taille)));
  setTimeout(appliquerPrefs, 0);
  return b;
}

/* Les aides, une de plus à chaque appui. aides : [{titre, html}] ; la dernière (la solution) demande confirmation. */
function brancherAide(bouton, zone, cle, aides) {
  const montrer = (n, defiler) => {
    const a = aides[n - 1];
    const b = el(`<div class="bloc aide aide-${n}"><h3>${esc(a.titre)}</h3>${a.html}${n < aides.length ? `<p class="note">Encore bloqué ? Appuie à nouveau sur « Aide » : ${esc(aides[n].titre.toLowerCase())}.</p>` : ''}</div>`);
    zone.appendChild(b);
    if (a.apres) a.apres(b);
    if (defiler) b.scrollIntoView({ behavior: 'smooth', block: 'start' });
  };
  bouton.addEventListener('click', async () => {
    const niveau = C.lire(cle, 0);
    if (niveau >= aides.length) { zone.lastElementChild && zone.lastElementChild.scrollIntoView({ behavior: 'smooth' }); return; }
    if (niveau === aides.length - 1 && !(await dialogue('Voir la solution ? Essaie encore un peu : on retient mieux ce qu\'on trouve soi-même.', 'Voir la solution', 'Je continue'))) return;
    C.ecrire(cle, niveau + 1);
    montrer(niveau + 1, true);
  });
  const niveau = Math.min(C.lire(cle, 0), aides.length);
  for (let n = 1; n <= niveau; n++) montrer(n, false);
}

/* ------------------------------------------------------------ exercice : écrire un script */
function rendreScript(it) {
  const page = el('<section class="page exercice-page"></section>');
  page.appendChild(enTete(it));
  page.appendChild(el(`<div class="bloc consigne">${md(it.consigne)}</div>`));
  if (it.notion) page.appendChild(el(`<details class="bloc notion-bloc"><summary>Notion nouvelle (hors cours)</summary>${md(it.notion)}</details>`));
  if (it.pc) page.appendChild(blocPC(it));
  page.appendChild(el(`<details class="bloc tests-prevus"><summary>Ce que vérifient les tests (${it.tests_noms.length})</summary><ul>${it.tests_noms.map((n) => `<li>${esc(n)}</li>`).join('')}</ul></details>`));
  page.appendChild(el(`<div class="fichiers" role="tablist"><button type="button" class="actif" role="tab">${esc(it.fichier)}</button></div>`));
  page.appendChild(barreEditeur());
  const boite = el('<div class="panneau"></div>');
  page.appendChild(boite);
  let minuteur = null;
  const ed = new Editeur(boite, {
    valeur: C.lire('code:' + it.id, it.squelette), etiquette: it.fichier, lignes: 18,
    surChangement: (v) => {
      clearTimeout(minuteur);
      minuteur = setTimeout(() => { C.ecrire('code:' + it.id, v); if (!etat[it.id]) { etat[it.id] = 'essaye'; sauverEtat(); } }, 250);
    },
  });
  const surLigne = (n, sansDefiler) => { ed.marquer([n]); if (!sansDefiler) ed.allerLigne(n); };

  const actions = el(`<div class="actions barre-actions">
    <button type="button" class="btn principal grand" data-a="verifier">Vérifier</button>
    <button type="button" class="btn secondaire" data-a="essayer">Essayer</button>
    <button type="button" class="btn secondaire" data-a="aide">Aide</button>
    <button type="button" class="btn secondaire" data-a="reinit" aria-label="Recommencer l'exercice">↺</button></div>`);
  page.appendChild(actions);
  const zoneEssai = el('<div class="zone-essai" hidden></div>');
  page.appendChild(zoneEssai);
  const zoneAide = el('<div class="zone-aide"></div>');
  page.appendChild(zoneAide);
  const zoneRes = el('<div class="zone-resultats" aria-live="polite"></div>');
  page.appendChild(zoneRes);
  page.appendChild(navBas(it));
  vue.appendChild(page);

  const bVerif = actions.querySelector('[data-a="verifier"]');
  bVerif.addEventListener('click', async () => {
    const code = ed.valeur;
    C.ecrire('code:' + it.id, code);
    zoneRes.innerHTML = '';
    if (code.trim() === it.squelette.trim()) {
      zoneRes.appendChild(el(`<div class="resultats"><h3 class="titre-res">Tu n'as encore rien écrit</h3>
        <p>Écris ton script sous les commentaires (les lignes qui commencent par <code>#</code> rappellent la consigne), puis appuie à nouveau sur « Vérifier ». « Essayer » le lance avec tes propres arguments ; « Aide » donne une piste.</p></div>`));
      return;
    }
    occuper(bVerif, true);
    try {
      const r = await verifierScript(it, code);
      afficherTests(it, r, zoneRes, code, surLigne);
    } catch (e) {
      zoneRes.appendChild(el(`<div class="resultats"><p class="ko">Le bash de l'app n'a pas pu lancer les tests : ${esc(e.message || e)}</p></div>`));
    } finally {
      occuper(bVerif, false);
      zoneRes.scrollIntoView({ behavior: 'smooth', block: 'start' });
    }
  });

  actions.querySelector('[data-a="essayer"]').addEventListener('click', () => {
    zoneEssai.hidden = !zoneEssai.hidden;
    if (!zoneEssai.hidden && !zoneEssai.firstChild) zoneEssai.appendChild(panneauEssai(it, () => ed.valeur, surLigne));
    if (!zoneEssai.hidden) zoneEssai.scrollIntoView({ behavior: 'smooth', block: 'start' });
  });

  actions.querySelector('[data-a="reinit"]').addEventListener('click', async () => {
    if (!(await dialogue('Remettre le script de départ ? Ce que tu as écrit dans cet exercice sera effacé.', 'Remettre', 'Annuler'))) return;
    C.effacer('code:' + it.id);
    C.effacer('aide:' + it.id);
    C.effacer('essai:' + it.id);
    rendre();
  });

  const aides = [];
  if (it.competences) aides.push({ titre: 'Ce qu\'il faut savoir', html: md(it.competences) });
  if (it.indice) aides.push({ titre: 'Indice', html: md(it.indice) });
  aides.push({ titre: 'Solution', html: `<pre class="code">${esc(it.solution)}</pre>${it.explication ? md(it.explication) : ''}<button type="button" class="btn secondaire" data-copier>Copier la solution dans l'éditeur</button>`,
    apres: (b) => b.querySelector('[data-copier]').addEventListener('click', async () => {
      if (!(await dialogue('Remplacer ton script par la solution ?', 'Remplacer', 'Annuler'))) return;
      ed.valeur = it.solution;
      C.ecrire('code:' + it.id, it.solution);
    }) });
  brancherAide(actions.querySelector('[data-a="aide"]'), zoneAide, 'aide:' + it.id, aides);
}

/* Lance le verifier.sh d'origine (celui des kits) sur le script de l'élève. */
async function verifierScript(it, code) {
  const fichiers = { ['verif/' + it.fichier]: code, 'verif/verifier.sh': serie.verifier };
  const syn = await syntaxe(code);
  const r = await executer({ commande: 'bash verif/verifier.sh ' + it.num, fichiers, executables: Object.keys(fichiers) });
  return { r, tests: lireTests(r.sortie), syntaxe: syn };
}

/* « OK     nom » / « ECHEC  nom » suivis de leurs détails (lignes en retrait). */
export function lireTests(sortie) {
  const tests = [];
  for (const l of sortie.split('\n')) {
    const m = l.match(/^ {2}(OK|ECHEC) +(.*)$/);
    if (m) { tests.push({ ok: m[1] === 'OK', nom: m[2], details: [] }); continue; }
    if (tests.length && /^ {5,}\S/.test(l)) tests[tests.length - 1].details.push(l.replace(/^ {11}/, ''));
  }
  return tests;
}

function afficherTests(it, res, zone, code, surLigne) {
  const { r, tests, syntaxe } = res;
  const box = el('<div class="resultats"></div>');
  const nOk = tests.filter((t) => t.ok).length;
  const syntaxeKo = syntaxe && !syntaxe.ok;
  if (syntaxeKo) {
    box.appendChild(el('<h3 class="titre-res ko">✗ Ton script ne peut pas démarrer : erreur de syntaxe</h3>'));
    const errs = expliquerTout(syntaxe.erreurs, code);
    const b = el(`<ul class="liste-erreurs">${errs.map((e) => `<li><code class="brut">${esc(e.texte)}</code>${lignesNumerotees(e.ligne)}${e.explication ? `<p>${enLigne(e.explication)}</p>` : ''}</li>`).join('')}</ul>`);
    b.addEventListener('click', (e) => { const x = e.target.closest('[data-ligne]'); if (x) surLigne(+x.dataset.ligne); });
    box.appendChild(b);
    const l = errs.find((e) => e.ligne);
    if (l) surLigne(l.ligne, true);
  }
  if (!tests.length) {
    box.appendChild(el(`<p class="ko">Les tests n'ont pas pu se lancer.</p><pre class="sortie">${esc((r.sortie + r.erreurs).slice(0, 3000))}</pre>`));
    zone.appendChild(box);
    return;
  }
  if (nOk === tests.length) {
    box.appendChild(el(`<h3 class="titre-res ok">✓ Bravo, exercice réussi : ${nOk}/${tests.length} tests</h3>`));
    etat[it.id] = 'reussi';
    sauverEtat();
  } else if (!syntaxeKo) {
    box.appendChild(el(`<h3 class="titre-res ko">${nOk}/${tests.length} tests réussis</h3>`));
    if (etat[it.id] !== 'reussi') { etat[it.id] = 'essaye'; sauverEtat(); }
  }
  const ul = el('<ul class="tests"></ul>');
  for (const t of tests) {
    ul.appendChild(el(`<li class="${t.ok ? 'ok' : 'ko'}"><span class="icone">${t.ok ? '✓' : '✗'}</span><span class="nom">${esc(t.nom)}</span>${t.details.length ? `<pre class="details">${esc(traduireDetails(t.details).join('\n'))}</pre>` : ''}</li>`));
  }
  box.appendChild(ul);
  if (nOk === tests.length) {
    const idx = items.indexOf(it);
    const suiv = items[idx + 1];
    if (suiv) box.appendChild(el(`<p><a class="btn principal" href="#${lien(suiv.id)}">Continuer : ${esc(libelle(suiv))} ›</a></p>`));
  }
  zone.appendChild(box);
}

/* Les tests d'origine écrivent sans accents (pour tous les terminaux) : on les rend plus lisibles. */
function traduireDetails(lignes) {
  return lignes.map((l) => l
    .replace(/sortie d'erreur/g, 'sortie d\'erreur')
    .replace(/\betait\b/g, 'était').replace(/\bdevrait\b/g, 'devrait')
    .replace(/^bash: trap: command not found$/, ''))
    .filter((l) => l !== '');
}

/* « Essayer » : lancer son script soi-même, avec des arguments, une entrée, et des fichiers préparés. */
function panneauEssai(it, lireCode, surLigne) {
  const cle = 'essai:' + it.id;
  const e = C.lire(cle, { args: '', entree: '', prep: '' });
  const p = el(`<div class="bloc essai">
    <h3>Essayer ton script</h3>
    <label class="champ"><span>Préparer des fichiers (commandes lancées avant, facultatif)</span>
      <textarea class="petit-code" rows="2" data-c="prep" placeholder="touch 'Mon Fichier.TXT'"></textarea></label>
    <label class="champ"><span>Arguments</span>
      <input type="text" class="petit-code" data-c="args" placeholder="fichier1.txt &quot;Mon fichier.txt&quot;" autocapitalize="off" autocorrect="off" spellcheck="false"></label>
    <label class="champ"><span>Entrée (ce que tu taperais au clavier pour read)</span>
      <textarea class="petit-code" rows="2" data-c="entree"></textarea></label>
    <button type="button" class="btn principal">Lancer ./${esc(it.fichier)}</button>
    <div class="sortie-essai"></div></div>`);
  for (const k of ['prep', 'args', 'entree']) {
    const x = p.querySelector(`[data-c="${k}"]`);
    x.value = e[k] || '';
    for (const a of ['autocapitalize', 'autocorrect', 'spellcheck']) x.setAttribute(a, a === 'spellcheck' ? 'false' : 'off');
    x.addEventListener('input', () => { e[k] = x.value; C.ecrire(cle, e); });
  }
  const b = p.querySelector('button');
  const zone = p.querySelector('.sortie-essai');
  b.addEventListener('click', async () => {
    occuper(b, true);
    zone.innerHTML = '';
    try {
      const code = lireCode();
      let base = { fichiers: { [it.fichier]: code }, dossiers: [], modes: {} };
      if (e.prep.trim()) {
        const pr = await executer({ commande: e.prep, fichiers: base.fichiers });
        if (pr.code !== 0 || pr.erreurs.trim()) zone.appendChild(el(`<p class="note ko">La préparation a donné une erreur : <code>${esc(pr.erreurs.trim() || 'code ' + pr.code)}</code></p>`));
        base = { fichiers: pr.fichiers, dossiers: pr.dossiers, modes: pr.modes };
      }
      const r = await executer({ commande: `./${it.fichier} ${e.args}`, fichiers: base.fichiers, dossiers: base.dossiers.map(court), modes: base.modes, executables: [it.fichier], entree: e.entree ? e.entree.replace(/\n?$/, '\n') : '' });
      zone.appendChild(blocExecution(r, code, surLigne, { avant: base }));
    } finally {
      occuper(b, false);
    }
  });
  return p;
}

/* ------------------------------------------------------------ exercice d'une fiche (commande, prédiction, script) */

/* Le clavier : une ligne « ^D » = Ctrl+D (fin d'une saisie) ; Ctrl+D final automatique. */
const clavierVersTexte = (t) => (t ? t.replace(/\r/g, '').split('\n').map((l) => (/^\s*(\^D|ctrl\+d)\s*$/i.test(l) ? '\x04' : l)).join('\n').replace(/\x04\n/g, '\x04').replace(/\n?$/, '\n') : '');
const texteVersClavier = (t) => (t || '').replace(/\x04\n?/g, '\n^D\n').replace(/\n+$/, '');

function marquerFait(it, oui) {
  if (oui) etat[it.id] = 'reussi'; else delete etat[it.id];
  sauverEtat();
}

/* Les fichiers du dossier au début de l'exercice, dépliables. */
function arbre(etat0, dossier) {
  const racine = absolu(dossier);
  const fichiers = Object.keys(etat0.fichiers).filter((p) => p.startsWith(racine + '/')).sort();
  const binaires = Object.keys(etat0.binaires || {}).filter((p) => p.startsWith(racine + '/')).sort();
  const liens = Object.keys(etat0.liens || {}).filter((p) => p.startsWith(racine + '/')).sort();
  const dossiers = (etat0.dossiers || []).filter((d) => d.startsWith(racine + '/')).sort();
  const box = el(`<div class="bloc arbre"><h3>Les fichiers de <code>${esc(court(racine).replace(/^(?!~)/, '~/'))}</code></h3>
    <p class="note">Le dossier tel qu'il est au début de cet exercice. Touche un fichier pour voir son contenu.</p></div>`);
  const ul = el('<ul class="arbre-liste"></ul>');
  const tous = [...fichiers, ...binaires, ...liens];
  for (const d of dossiers) if (!tous.some((f) => f.startsWith(d + '/')) && !dossiers.some((x) => x.startsWith(d + '/'))) ul.appendChild(el(`<li class="dossier-vide"><code>${esc(d.slice(racine.length + 1))}/</code> <span class="taille">(vide)</span></li>`));
  for (const f of tous.sort()) {
    const nom = esc(f.slice(racine.length + 1));
    const m = etat0.modes && etat0.modes[f] ? ' · ' + etat0.modes[f] : '';
    if (f in (etat0.liens || {})) { ul.appendChild(el(`<li><code>${nom}</code> <span class="taille">→ ${esc(etat0.liens[f])}</span></li>`)); continue; }
    if (f in (etat0.binaires || {})) { ul.appendChild(el(`<li><code>${nom}</code> <span class="taille">fichier binaire${m}</span></li>`)); continue; }
    const t = etat0.fichiers[f];
    ul.appendChild(el(`<li><details><summary><code>${nom}</code> <span class="taille">${t.length} o${m}</span></summary><pre class="sortie">${t.length ? esc(t.length > 4000 ? t.slice(0, 4000) + '\n…' : t) : '<span class="vide">(fichier vide)</span>'}</pre></details></li>`));
  }
  if (!ul.children.length) ul.appendChild(el('<li class="dossier-vide">(dossier vide)</li>'));
  box.appendChild(ul);
  return box;
}

/* Les scripts qu'un exercice de fiche fait écrire (cat > x.sh << 'EOF' dans la solution) */
function scriptsDe(it) { return it.scripts || []; }

function rendreCommande(it) {
  const idx = items.indexOf(it);
  const scripts = scriptsDe(it);
  const page = el('<section class="page exercice-page commande-page"></section>');
  page.appendChild(enTete(it));
  const att = it.attendu_md ? md(it.attendu_md) : '';
  const cons = el(`<div class="bloc consigne">
    <p class="dossier">Dossier : <code>${esc(it.dossier_affiche || it.dossier)}</code></p>
    ${md(it.consigne)}
    ${it.prediction ? `<h3>Résultat attendu</h3><p class="note">${it.attendu_note ? enLigne(it.attendu_note) : 'Écris ta prédiction ci-dessous : le résultat s\'affiche quand tu vérifies.'}</p>` : `<h3>Résultat attendu</h3><div class="attendu">${att || '<p class="note">(rien ne s\'affiche)</p>'}</div>`}
  </div>`);
  page.appendChild(cons);
  if (it.prepa) {
    const pr = el(`<details class="bloc prepa"><summary>Préparation de la consigne : déjà faite dans l'app</summary>
      <p class="note">Ces commandes ont été lancées pour toi au début de l'exercice, comme si tu les avais tapées. Leur affichage :</p><pre class="code">${esc(it.prepa)}</pre><div class="prepa-sortie"></div></details>`);
    pr.addEventListener('toggle', async () => {
      if (!pr.open || pr.dataset.vu) return;
      pr.dataset.vu = '1';
      const d = await etatDepart(serie, idx);
      const z = pr.querySelector('.prepa-sortie');
      if (d.prepa) z.appendChild(el(`<pre class="sortie">${d.prepa.sortie || d.prepa.erreurs ? esc(d.prepa.sortie + d.prepa.erreurs) : '<span class="vide">(rien ne s\'affiche)</span>'}</pre>`));
    });
    page.appendChild(pr);
  }
  if (it.note_app) page.appendChild(el(`<div class="bloc note-app"><p><b>Dans l'app.</b> ${enLigne(it.note_app)}</p></div>`));
  if (it.pc) page.appendChild(blocPC(it));

  // les onglets : les scripts à écrire, puis le terminal (les commandes)
  const onglets = scripts.length ? [...scripts.map((x) => ({ nom: x.nom, cle: 'code:' + it.id + ':' + x.nom, defaut: '#!/usr/bin/env bash\n' })), { nom: 'Terminal', cle: 'code:' + it.id, defaut: '' }]
    : [{ nom: it.prediction ? 'Ce que tu prédis' : 'Ta commande', cle: 'code:' + it.id, defaut: '' }];
  let actif = scripts.length ? 0 : 0;
  const barre = el(`<div class="fichiers" role="tablist">${onglets.map((o, i) => `<button type="button" role="tab" data-o="${i}" class="${i === actif ? 'actif' : ''}">${esc(o.nom)}</button>`).join('')}</div>`);
  page.appendChild(barre);
  if (scripts.length) page.appendChild(el(`<p class="note onglets-note">Écris ${scripts.length > 1 ? 'les scripts' : 'le script'} dans ${scripts.length > 1 ? 'leurs onglets' : 'son onglet'}, puis, dans <b>Terminal</b>, les commandes qui ${scripts.length > 1 ? 'les' : 'le'} lancent (par exemple <code>chmod u+x ${esc(scripts[0].nom)}</code> puis <code>./${esc(scripts[0].nom)}</code>). Pas besoin de <code>cat &gt; ${esc(scripts[0].nom)} &lt;&lt; 'EOF'</code> : l'onglet est le fichier.</p>`));
  page.appendChild(barreEditeur());
  const boite = el('<div class="panneau"></div>');
  page.appendChild(boite);
  const lire = (o) => C.lire(o.cle, o.defaut);
  let minuteur = null;
  const ed = new Editeur(boite, {
    valeur: lire(onglets[actif]), etiquette: onglets[actif].nom, lignes: scripts.length ? 12 : 3,
    surChangement: (v) => {
      clearTimeout(minuteur);
      const o = onglets[actif];
      minuteur = setTimeout(() => { C.ecrire(o.cle, v); if (!etat[it.id]) { etat[it.id] = 'essaye'; sauverEtat(); } }, 250);
    },
  });
  const sauverOnglet = () => { clearTimeout(minuteur); C.ecrire(onglets[actif].cle, ed.valeur); };
  const changerOnglet = (i) => {
    if (i === actif) return;
    sauverOnglet();
    actif = i;
    barre.querySelectorAll('[data-o]').forEach((b) => b.classList.toggle('actif', +b.dataset.o === i));
    ed.valeur = lire(onglets[i]);
  };
  barre.addEventListener('click', (e) => { const b = e.target.closest('[data-o]'); if (b) changerOnglet(+b.dataset.o); });
  /* aller à la ligne n d'un onglet (un message « ./mot2.sh: line 3: » mène au script) */
  const surLigne = (n, sansDefiler, nomFichier) => {
    if (nomFichier) { const i = onglets.findIndex((o) => o.nom === nomFichier); if (i >= 0) changerOnglet(i); }
    ed.marquer([n]);
    if (!sansDefiler) ed.allerLigne(n);
  };

  // le clavier (read, cat > f…) : ce que tu taperais, une ligne par ligne
  let champClavier = null;
  if (it.clavier != null && !it.prediction) {
    const cleC = 'clavier:' + it.id;
    const bloc = el(`<div class="bloc saisie-clavier"><label class="champ"><span>Ce que tu tapes au clavier pendant la commande (une ligne = une réponse ; <code>^D</code> seul sur une ligne = <kbd>Ctrl+D</kbd>, fin d'une saisie ; le dernier Ctrl+D est automatique)</span>
      <textarea class="petit-code" rows="3"></textarea></label></div>`);
    champClavier = bloc.querySelector('textarea');
    champClavier.value = C.lire(cleC, texteVersClavier(it.clavier));
    for (const at of ['autocapitalize', 'autocorrect']) champClavier.setAttribute(at, 'off');
    champClavier.setAttribute('spellcheck', 'false');
    champClavier.addEventListener('input', () => C.ecrire(cleC, champClavier.value));
    page.appendChild(bloc);
  }
  const entree = () => (champClavier ? clavierVersTexte(champClavier.value) : '');

  const actions = el(`<div class="actions barre-actions">
    ${it.prediction ? '' : '<button type="button" class="btn secondaire" data-a="lancer">Lancer</button>'}
    <button type="button" class="btn principal grand" data-a="verifier">Vérifier</button>
    <button type="button" class="btn secondaire" data-a="aide">Aide</button>
    <button type="button" class="btn secondaire" data-a="fichiers" aria-label="Voir les fichiers du dossier">📂</button></div>`);
  page.appendChild(actions);
  const zoneFichiers = el('<div class="zone-fichiers"></div>');
  page.appendChild(zoneFichiers);
  const zoneAide = el('<div class="zone-aide"></div>');
  page.appendChild(zoneAide);
  const zoneRes = el('<div class="zone-resultats" aria-live="polite"></div>');
  page.appendChild(zoneRes);
  page.appendChild(navBas(it));
  vue.appendChild(page);

  /* ce que l'élève a écrit : les scripts (fichiers) et les commandes du terminal */
  const travail = () => {
    sauverOnglet();
    const fichiers = {};
    for (const x of scripts) fichiers[absolu(it.dossier) + '/' + x.nom] = C.lire('code:' + it.id + ':' + x.nom, '#!/usr/bin/env bash\n');
    return { fichiers, commande: C.lire('code:' + it.id, '') };
  };
  const vide = (w) => !w.commande.trim();
  const messageVide = () => (scripts.length
    ? 'Écris ton script, puis, dans l\'onglet <b>Terminal</b>, les commandes qui le lancent (par exemple <code>chmod u+x ' + esc(scripts[0].nom) + '</code> puis <code>./' + esc(scripts[0].nom) + '</code>).'
    : (it.prediction ? 'Écris ce que la commande va afficher, ligne par ligne, puis « Vérifier ».' : 'Tape ta commande, puis « Lancer » pour voir ce qu\'elle fait, ou « Vérifier » pour la comparer avec la solution.'));

  const bLancer = actions.querySelector('[data-a="lancer"]');
  if (bLancer) bLancer.addEventListener('click', async () => {
    const w = travail();
    zoneRes.innerHTML = '';
    if (vide(w)) { zoneRes.appendChild(el(`<div class="resultats"><p>${messageVide()}</p></div>`)); return; }
    occuper(bLancer, true);
    try {
      const { r, avant } = await lancerFiche(serie, it, w.commande, { entree: entree(), fichiers: w.fichiers });
      zoneRes.appendChild(blocExecution(r, w.commande, surLigneErreur(surLigne, scripts), { avant, codeScripts: w }));
    } catch (e) {
      zoneRes.appendChild(el(`<div class="resultats"><p class="ko">Le bash de l'app n'a pas pu lancer la commande : ${esc(e.message || e)}</p></div>`));
    } finally {
      occuper(bLancer, false);
      zoneRes.scrollIntoView({ behavior: 'smooth', block: 'start' });
    }
  });

  const bVerif = actions.querySelector('[data-a="verifier"]');
  bVerif.addEventListener('click', async () => {
    const w = travail();
    zoneRes.innerHTML = '';
    if (vide(w)) { zoneRes.appendChild(el(`<div class="resultats"><h3 class="titre-res">Tu n'as encore rien écrit</h3><p>${messageVide()}</p></div>`)); return; }
    occuper(bVerif, true);
    try {
      if (it.prediction) afficherPrediction(it, w.commande, zoneRes);
      else await verifierCommande(it, w, zoneRes, surLigneErreur(surLigne, scripts), entree());
    } catch (e) {
      zoneRes.appendChild(el(`<div class="resultats"><p class="ko">Le bash de l'app n'a pas pu lancer la vérification : ${esc(e.message || e)}</p></div>`));
    } finally {
      occuper(bVerif, false);
      zoneRes.scrollIntoView({ behavior: 'smooth', block: 'start' });
    }
  });

  actions.querySelector('[data-a="fichiers"]').addEventListener('click', async () => {
    if (zoneFichiers.firstChild) { zoneFichiers.innerHTML = ''; return; }
    zoneFichiers.appendChild(el('<p class="note">Chargement du dossier…</p>'));
    const d = await etatDepart(serie, idx);
    zoneFichiers.innerHTML = '';
    zoneFichiers.appendChild(arbre(d, it.dossier));
  });

  const aides = [];
  if (it.rappel) aides.push({ titre: 'Rappel', html: md(it.rappel) });
  if (it.indice) aides.push({ titre: 'Indice', html: md(it.indice) });
  aides.push({ titre: 'Solution', html: `${it.solution ? `<pre class="code">${esc(it.solution)}</pre>` : ''}${it.solution_suite ? md(it.solution_suite) : ''}` });
  brancherAide(actions.querySelector('[data-a="aide"]'), zoneAide, 'aide:' + it.id, aides);
}

/* Un message « ./mot2.sh: line 3: … » renvoie à la ligne 3 de l'onglet mot2.sh ; sinon au terminal. */
function surLigneErreur(surLigne, scripts) {
  return (n, sansDefiler, texte) => {
    const m = texte && /^(?:\.\/)?([\w.-]+\.sh): line \d+/.exec(texte);
    const s = m && scripts.find((x) => x.nom === m[1]);
    surLigne(n, sansDefiler, s ? s.nom : (scripts.length ? 'Terminal' : null));
  };
}

/* Compare le résultat de l'élève avec celui de la solution, lancés au même point de départ. */
async function verifierCommande(it, w, zone, surLigne, entree) {
  const eleve = await lancerFiche(serie, it, w.commande, { entree, fichiers: w.fichiers });
  const sol = await lancerFiche(serie, it, it.solution_verif || it.solution, { entree });
  const r = eleve.r, s = sol.r;
  const memeSortie = normaliser(r.sortie) === normaliser(s.sortie);
  const sauf = scriptsDe(it).map((x) => absolu(it.dossier) + '/' + x.nom);
  const chE = signature(eleve.avant, r, sauf);
  const chS = signature(sol.avant, s, sauf);
  const memesFichiers = JSON.stringify(chE) === JSON.stringify(chS);
  const box = el('<div class="resultats"></div>');
  const erreursEleve = r.erreurs.trim() && !s.erreurs.trim();
  const memesErreurs = normaliser(r.erreurs) === normaliser(s.erreurs);
  if (memeSortie && memesFichiers && !erreursEleve && (memesErreurs || !s.erreurs.trim() || r.erreurs.trim())) {
    box.appendChild(el('<h3 class="titre-res ok">✓ Bravo : même résultat que la solution</h3>'));
    etat[it.id] = 'reussi';
    sauverEtat();
    box.appendChild(blocExecution(r, w.commande, surLigne, { avant: eleve.avant }));
    if (!scriptsDe(it).length && normaliser(w.commande) !== normaliser(it.solution)) box.appendChild(el(`<details class="flux"><summary>La solution de la fiche, pour comparer</summary><pre class="code">${esc(it.solution)}</pre></details>`));
    const suiv = items[items.indexOf(it) + 1];
    if (suiv) box.appendChild(el(`<p><a class="btn principal" href="#${lien(suiv.id)}">Continuer : ${esc(libelle(suiv))} ›</a></p>`));
  } else {
    box.appendChild(el('<h3 class="titre-res ko">✗ Pas encore le résultat attendu</h3>'));
    const pourquoi = [];
    if (!memeSortie) pourquoi.push('ce qui s\'affiche n\'est pas pareil');
    if (!memesFichiers) pourquoi.push('les fichiers ne sont pas dans le même état qu\'avec la solution');
    if (erreursEleve) pourquoi.push('ta commande affiche une erreur');
    box.appendChild(el(`<p>Différence : ${pourquoi.join(' ; ') || 'les messages d\'erreur ne sont pas les mêmes'}.</p>`));
    if (!memeSortie) {
      box.appendChild(el(`<div class="comparaison"><div><div class="flux-nom">Attendu (la solution, ici)</div><pre class="sortie">${s.sortie ? esc(s.sortie) : '<span class="vide">(rien)</span>'}</pre></div>
        <div><div class="flux-nom">Obtenu</div><pre class="sortie">${r.sortie ? esc(r.sortie) : '<span class="vide">(rien)</span>'}</pre></div></div>`));
    }
    if (!memesFichiers) {
      const lister = (ch) => ch.length ? ch.map((c) => `<li><code>${esc(court(c.split('|')[0]))}</code> ${esc(c.split('|')[1])}</li>`).join('') : '<li>aucun changement</li>';
      box.appendChild(el(`<div class="comparaison"><div><div class="flux-nom">Fichiers, avec la solution</div><ul>${lister(chS)}</ul></div><div><div class="flux-nom">Avec ta commande</div><ul>${lister(chE)}</ul></div></div>`));
    }
    box.appendChild(blocExecution(r, w.commande, surLigne, { avant: eleve.avant, titre: 'Ce que donne ta commande' }));
    if (etat[it.id] !== 'reussi') { etat[it.id] = 'essaye'; sauverEtat(); }
  }
  zone.appendChild(box);
}

/* Prédiction : on compare avec la fiche ; si ce n'est pas mot pour mot, tu juges toi-même. */
function afficherPrediction(it, texte, zone) {
  const box = el('<div class="resultats"></div>');
  const plat = (t) => normaliser(t).split('\n').map((l) => l.trim().replace(/\s+/g, ' ')).filter(Boolean).join('\n');
  const bon = it.attendu && plat(texte) === plat(it.attendu);
  box.appendChild(el(`<h3 class="titre-res ${bon ? 'ok' : ''}">${bon ? '✓ Bonne prédiction' : 'Compare avec le résultat réel'}</h3>`));
  box.appendChild(el(`<div class="comparaison"><div><div class="flux-nom">Ta prédiction</div><pre class="sortie">${esc(texte)}</pre></div>
    <div><div class="flux-nom">Ce qui se passe vraiment (la fiche)</div><div class="attendu">${md(it.attendu_md) || '<p class="note">(rien ne s\'affiche)</p>'}</div></div></div>`));
  if (bon) { etat[it.id] = 'reussi'; sauverEtat(); }
  else {
    const choix = el(`<div class="actions"><button type="button" class="btn principal" data-j="1">J'avais bon</button><button type="button" class="btn secondaire" data-j="0">Je me suis trompé</button></div>`);
    choix.addEventListener('click', (e) => {
      const b = e.target.closest('[data-j]');
      if (!b) return;
      if (b.dataset.j === '1') { etat[it.id] = 'reussi'; sauverEtat(); choix.replaceWith(el('<p class="ok">✓ Noté comme réussi.</p>')); }
      else { if (etat[it.id] !== 'reussi') { etat[it.id] = 'essaye'; sauverEtat(); } choix.replaceWith(el('<p class="note">Relis l\'explication (Aide → Solution), puis passe à la suite ou réessaie.</p>')); }
    });
    box.appendChild(choix);
  }
  if (it.prediction && blocsBashConsigne(it)) box.appendChild(el(`<p class="note">Tu peux aussi lancer ces commandes dans le <a href="#libre">Script libre</a> pour les voir tourner.</p>`));
  zone.appendChild(box);
}
const blocsBashConsigne = (it) => /```bash/.test(it.consigne || '');

/* ------------------------------------------------------------ script libre */
const MODELES = [
  { nom: 'Bonjour', code: '#!/bin/bash\n# Mon premier script\necho "Bonjour, $USER !"\necho "Nous sommes le $(date +%d/%m/%Y)."\n' },
  { nom: 'Arguments', code: '#!/bin/bash\n# Lance-le avec des arguments, par exemple : un "deux trois"\necho "Nombre d\'arguments : $#"\necho "Le premier : $1"\nfor a in "$@"; do\n    echo "- $a"\ndone\n' },
  { nom: 'Lire au clavier', code: '#!/bin/bash\n# Mets ton prénom dans « Entrée »\nread -r -p "Ton prénom ? " prenom\necho "Salut $prenom"\n' },
  { nom: 'if et fichiers', code: '#!/bin/bash\nfichier="${1:-notes.txt}"\nif [[ -f "$fichier" ]]; then\n    echo "$fichier existe : $(wc -l < "$fichier") lignes"\nelse\n    echo "$fichier n\'existe pas" >&2\n    exit 1\nfi\n' },
  { nom: 'Boucle et calcul', code: '#!/bin/bash\ntotal=0\nfor (( i = 1; i <= 10; i++ )); do\n    total=$(( total + i ))\ndone\necho "1 + 2 + … + 10 = $total"\n' },
  { nom: 'case', code: '#!/bin/bash\ncase "${1:-}" in\n    start)\n        echo "Démarrage"\n        ;;\n    stop)\n        echo "Arrêt"\n        ;;\n    *)\n        echo "usage : $0 start|stop" >&2\n        exit 80\n        ;;\nesac\n' },
  { nom: 'Fonction', code: '#!/bin/bash\ncarre() {\n    local n=$1\n    echo $(( n * n ))\n}\n\nfor x in 2 3 4; do\n    echo "$x au carré = $(carre "$x")"\ndone\n' },
  { nom: 'Lire un fichier ligne par ligne', code: '#!/bin/bash\n# Crée d\'abord notes.txt dans « Fichiers »\nn=0\nwhile IFS= read -r ligne; do\n    n=$(( n + 1 ))\n    echo "$n : $ligne"\ndone < notes.txt\n' },
];

function lireLibre() {
  return S.lire('libre', { script: MODELES[0].code, args: '', entree: '', fichiers: { 'notes.txt': 'lundi\nmardi\nmercredi\n' }, dossiers: [], modes: {} });
}
function ecrireLibre(o) { S.ecrire('libre', o); }

function rendreLibre() {
  const L = lireLibre();
  const page = el(`<section class="page libre">
    <h1>Script libre</h1>
    <p class="note">Écris n'importe quel script, lance-le, regarde la sortie et les erreurs. Il tourne dans ton dossier <code>~</code> : les fichiers qu'il crée restent là pour le lancement suivant, comme sur ton PC.</p>
    <label class="champ modele"><span>Partir d'un modèle</span><select><option value="">Choisir…</option>${MODELES.map((m, i) => `<option value="${i}">${esc(m.nom)}</option>`).join('')}</select></label>
  </section>`);
  page.appendChild(el('<div class="fichiers"><button type="button" class="actif">script.sh</button></div>'));
  page.appendChild(barreEditeur());
  const boite = el('<div class="panneau"></div>');
  page.appendChild(boite);
  let minuteur = null;
  const ed = new Editeur(boite, {
    valeur: L.script, etiquette: 'script.sh', lignes: 16,
    surChangement: (v) => { clearTimeout(minuteur); minuteur = setTimeout(() => { const o = lireLibre(); o.script = v; ecrireLibre(o); }, 250); },
  });
  const surLigne = (n, sansDefiler) => { ed.marquer([n]); if (!sansDefiler) ed.allerLigne(n); };
  const opts = el(`<div class="bloc options-lancer">
    <label class="champ"><span>Arguments (<code>$1</code>, <code>$2</code>…)</span><input type="text" class="petit-code" data-c="args" placeholder='un "deux trois"'></label>
    <label class="champ"><span>Entrée (ce que tu taperais au clavier pour <code>read</code>, une réponse par ligne)</span><textarea class="petit-code" rows="2" data-c="entree"></textarea></label>
  </div>`);
  page.appendChild(opts);
  for (const k of ['args', 'entree']) {
    const x = opts.querySelector(`[data-c="${k}"]`);
    x.value = L[k] || '';
    for (const a of ['autocapitalize', 'autocorrect']) x.setAttribute(a, 'off');
    x.setAttribute('spellcheck', 'false');
    x.addEventListener('input', () => { const o = lireLibre(); o[k] = x.value; ecrireLibre(o); });
  }
  const actions = el(`<div class="actions barre-actions">
    <button type="button" class="btn principal grand" data-a="lancer">Lancer ./script.sh</button>
    <button type="button" class="btn secondaire" data-a="syntaxe">Vérifier la syntaxe</button></div>`);
  page.appendChild(actions);
  const zoneRes = el('<div class="zone-resultats" aria-live="polite"></div>');
  page.appendChild(zoneRes);

  // un terminal pour regarder le dossier : ls -l, cat, chmod…
  const term = el(`<div class="bloc terminal"><h3>Terminal (dans ton dossier <code>~</code>)</h3>
    <div class="ligne-terminal"><span class="invite">$</span><input type="text" class="petit-code" placeholder="ls -l" aria-label="Commande"></div>
    <div class="sortie-terminal"></div></div>`);
  page.appendChild(term);
  const zoneFichiers = el('<div class="bloc fichiers-libre"></div>');
  page.appendChild(zoneFichiers);
  vue.appendChild(page);

  page.querySelector('select').addEventListener('change', async (e) => {
    const i = e.target.value;
    e.target.value = '';
    if (i === '') return;
    if (ed.valeur.trim() && !(await dialogue('Remplacer ton script par le modèle « ' + MODELES[+i].nom + ' » ?', 'Remplacer', 'Annuler'))) return;
    ed.valeur = MODELES[+i].code;
    const o = lireLibre(); o.script = ed.valeur; ecrireLibre(o);
  });

  async function lancer(commande, entree) {
    const o = lireLibre();
    o.script = ed.valeur;
    const fichiers = Object.assign({}, o.fichiers, { 'script.sh': o.script });
    const avant = { fichiers: {}, dossiers: (o.dossiers || []).map((d) => MAISON + '/' + d), modes: {} };
    for (const [p, t] of Object.entries(fichiers)) avant.fichiers[MAISON + '/' + p] = t;
    const r = await executer({ commande, fichiers, dossiers: o.dossiers || [], modes: o.modes || {}, executables: ['script.sh'], entree });
    // les fichiers restent pour la suite (sauf script.sh, qui est l'éditeur)
    const nouv = {};
    for (const [p, t] of Object.entries(r.fichiers)) {
      if (!p.startsWith(MAISON + '/')) continue;
      const k = p.slice(MAISON.length + 1);
      if (k !== 'script.sh') nouv[k] = t;
    }
    o.fichiers = nouv;
    o.dossiers = r.dossiers.filter((d) => d.startsWith(MAISON + '/')).map((d) => d.slice(MAISON.length + 1));
    o.modes = {};
    for (const [p, m] of Object.entries(r.modes)) if (p.startsWith(MAISON + '/')) o.modes[p.slice(MAISON.length + 1)] = m;
    delete o.modes['script.sh'];
    ecrireLibre(o);
    majFichiers();
    return { r, avant };
  }

  const bLancer = actions.querySelector('[data-a="lancer"]');
  bLancer.addEventListener('click', async () => {
    occuper(bLancer, true);
    zoneRes.innerHTML = '';
    try {
      const o = lireLibre();
      const { r, avant } = await lancer('./script.sh ' + (o.args || ''), o.entree ? o.entree.replace(/\n?$/, '\n') : '');
      zoneRes.appendChild(blocExecution(r, ed.valeur, surLigne, { avant }));
    } finally {
      occuper(bLancer, false);
      zoneRes.scrollIntoView({ behavior: 'smooth', block: 'start' });
    }
  });
  actions.querySelector('[data-a="syntaxe"]').addEventListener('click', async () => {
    zoneRes.innerHTML = '';
    const r = await syntaxe(ed.valeur);
    if (r.ok) zoneRes.appendChild(el('<div class="resultats"><h3 class="titre-res ok">✓ Pas d\'erreur de syntaxe</h3><p class="note">Le script peut démarrer. Les erreurs qui n\'apparaissent qu\'en le lançant (commande introuvable, fichier absent…) se voient avec « Lancer ».</p></div>'));
    else zoneRes.appendChild(blocExecution({ sortie: '', erreurs: r.erreurs, code: 2, ms: 0, arrete: false }, ed.valeur, surLigne));
  });

  const champ = term.querySelector('input');
  for (const a of ['autocapitalize', 'autocorrect']) champ.setAttribute(a, 'off');
  champ.setAttribute('spellcheck', 'false');
  champ.setAttribute('enterkeyhint', 'go');
  const sortieT = term.querySelector('.sortie-terminal');
  champ.addEventListener('keydown', async (e) => {
    if (e.key !== 'Enter' || !champ.value.trim()) return;
    e.preventDefault();
    const cmd = champ.value;
    champ.value = '';
    const { r } = await lancer(cmd, '');
    const bloc = el(`<div class="echange"><div class="cmd">$ ${esc(cmd)}</div>${r.sortie ? `<pre class="sortie">${esc(r.sortie)}</pre>` : ''}${r.erreurs ? `<pre class="sortie err">${esc(r.erreurs)}</pre>` : ''}</div>`);
    for (const x of expliquerTout(r.erreurs, cmd)) if (x.explication) bloc.appendChild(el(`<p class="note">${enLigne(x.explication)}</p>`));
    sortieT.prepend(bloc);
  });

  function majFichiers() {
    const o = lireLibre();
    const noms = Object.keys(o.fichiers).sort();
    zoneFichiers.innerHTML = `<h3>Tes fichiers (${noms.length})</h3>
      <p class="note">Ton script les lit et les écrit. Touche un fichier pour le voir ou le modifier.</p>
      <ul class="arbre-liste">${noms.map((n) => `<li><details data-f="${esc(n)}"><summary><code>${esc(n)}</code> <span class="taille">${o.fichiers[n].length} o${o.modes[n] ? ' · ' + o.modes[n] : ''}</span></summary>
        <textarea class="petit-code contenu" rows="5">${esc(o.fichiers[n])}</textarea>
        <div class="actions"><button type="button" class="btn secondaire mini" data-enr>Enregistrer</button><button type="button" class="btn danger mini" data-sup>Supprimer</button></div></details></li>`).join('')}</ul>
      <div class="actions"><button type="button" class="btn secondaire" data-nouveau>+ Fichier</button><button type="button" class="btn secondaire" data-vider>Tout remettre à zéro</button></div>`;
    zoneFichiers.querySelectorAll('textarea').forEach((t) => { t.setAttribute('autocapitalize', 'off'); t.setAttribute('autocorrect', 'off'); t.setAttribute('spellcheck', 'false'); });
  }
  zoneFichiers.addEventListener('click', async (e) => {
    const o = lireLibre();
    const d = e.target.closest('details[data-f]');
    if (e.target.closest('[data-enr]') && d) {
      o.fichiers[d.dataset.f] = d.querySelector('textarea').value;
      ecrireLibre(o);
      majFichiers();
    } else if (e.target.closest('[data-sup]') && d) {
      if (!(await dialogue(`Supprimer « ${d.dataset.f} » ?`, 'Supprimer', 'Annuler'))) return;
      delete o.fichiers[d.dataset.f];
      ecrireLibre(o);
      majFichiers();
    } else if (e.target.closest('[data-nouveau]')) {
      const nom = (prompt('Nom du nouveau fichier (par exemple notes.txt ou data/liste.txt) :') || '').trim();
      if (!nom) return;
      if (!/^[\w.\-/ ]+$/.test(nom) || nom.startsWith('/') || nom.includes('..')) { dialogue('Nom refusé : utilise des lettres, chiffres, . - _ et / pour un sous-dossier.', 'OK'); return; }
      if (!(nom in o.fichiers)) o.fichiers[nom] = '';
      ecrireLibre(o);
      majFichiers();
      const nd = zoneFichiers.querySelector(`details[data-f="${CSS.escape(nom)}"]`);
      if (nd) nd.open = true;
    } else if (e.target.closest('[data-vider]')) {
      if (!(await dialogue('Supprimer tous tes fichiers (pas le script) et repartir d\'un dossier vide ?', 'Tout remettre à zéro', 'Annuler'))) return;
      o.fichiers = {}; o.dossiers = []; o.modes = {};
      ecrireLibre(o);
      majFichiers();
    }
  });
  majFichiers();
}

/* ------------------------------------------------------------ mémo & aide */
function rendreAide() {
  const page = el(`<section class="page aide-page">
    <h1>Mémo &amp; aide</h1>
    <div class="bloc"><h3>Comment ça marche</h3><ul>
      <li><b>Scripts des kits</b> (Scripts 0, 1, 2) : complète le script sous les commentaires, puis <b>Vérifier</b> lance les tests de <code>verifier.sh</code>, les mêmes que sur ton PC. <b>Essayer</b> le lance avec tes arguments.</li>
      <li><b>Fiches</b> (mix, flux) : tape ta commande ; <b>Lancer</b> montre le résultat, <b>Vérifier</b> le compare avec celui de la solution, lancée au même endroit. 📂 montre les fichiers du dossier. Quand l'exercice fait écrire un script, il a son onglet : écris-le, puis lance-le dans l'onglet <b>Terminal</b>.</li>
      <li>Le dossier de chaque exercice est préparé pour toi : les fichiers du bloc 3 de la fiche, puis ce qu'ont fait les exercices d'avant, comme si tu les avais faits dans l'ordre. Rien à copier-coller.</li>
      <li><b>Prédictions</b> : écris ce que tu prévois, puis <b>Vérifier</b> montre le vrai résultat ; si ce n'est pas mot pour mot, c'est toi qui juges.</li>
      <li><b>Aide</b> : chaque appui donne un niveau de plus (rappel, indice, puis la solution).</li>
      <li><b>À faire sur ton PC</b> : vi, cron, ps, ip, tail -f… n'existent pas ici. Fais l'exercice dans ton terminal Ubuntu, puis coche « Je l'ai fait sur mon PC ».</li>
      <li><b>Script libre</b> : écris et lance n'importe quel script, avec arguments, clavier et fichiers. Un terminal permet de regarder le dossier.</li>
      <li>Ton code et ta progression restent dans ce navigateur (rien n'est envoyé).</li>
      <li>La barre de symboles (<code>$ " | &gt; [ ]</code>…) apparaît au-dessus du clavier. <code>#</code> commente ou décommente les lignes sélectionnées.</li>
    </ul></div>
    ${serie.memo ? `<div class="bloc"><h3>Mémo de la série</h3>${md(serie.memo)}</div>` : ''}
    ${serie.je_sais ? `<div class="bloc"><h3>Je sais faire</h3>${md(serie.je_sais)}</div>` : ''}
    <div class="bloc"><h3>Le bash de l'app</h3>
      <p>C'est un bash qui tourne dans ton navigateur (just-bash), réglé pour se comporter comme ton Ubuntu : tu es <code>maxime</code>, dans <code>/home/maxime</code>, avec les droits (<code>chmod</code>, <code>umask</code>), les liens, les messages d'erreur en anglais (<code>-bash: …</code>, <code>./script.sh: line 3: …</code>) et l'affichage de <code>ls</code> en colonnes. Il a les variables, <code>if</code>, <code>case</code>, les boucles, les fonctions, les tableaux, <code>read</code>, <code>trap</code>, les redirections, les tubes, et les commandes <code>ls cat cp mv rm mkdir touch find grep sed awk sort uniq cut tr wc head tail tee xargs date stat chmod ln tar gzip md5sum diff</code>…</p>
      <p>Il n'a pas : ${ABSENTES.slice(0, 26).map((c) => `<code>${c}</code>`).join(' ')}… Les exercices qui en ont besoin sont marqués « à faire sur ton PC ».</p>
      <p class="note">Rien n'est envoyé sur un serveur : tout reste sur ton téléphone.</p></div>
    <div class="bloc"><h3>Réglages</h3>
      <div class="reglage"><span>Taille du code</span><span><button type="button" class="btn secondaire" data-t="-1" aria-label="Plus petit">A−</button> <button type="button" class="btn secondaire" data-t="1" aria-label="Plus grand">A+</button></span></div>
      <div class="reglage"><span>Recommencer « ${esc(cours.court)} »</span><button type="button" class="btn danger" data-a="raz">Tout effacer</button></div>
    </div>
  </section>`);
  page.querySelectorAll('[data-t]').forEach((b) => b.addEventListener('click', () => changerTaille(+b.dataset.t)));
  page.querySelector('[data-a="raz"]').addEventListener('click', async () => {
    if (!(await dialogue(`Effacer ton code et ta progression dans « ${cours.court} · ${cours.titre} » ? Les autres cours et le script libre ne changent pas. C'est définitif.`, 'Tout effacer', 'Annuler'))) return;
    try {
      const p = PREFIXE + cours.id + '/';
      Object.keys(localStorage).filter((k) => k.startsWith(p)).forEach((k) => localStorage.removeItem(k));
    } catch (e) { /* rien */ }
    etat = {};
    aller('liste');
  });
  vue.appendChild(page);
}

function appliquerPrefs() {
  const p = S.lire('prefs', {});
  document.documentElement.style.setProperty('--taille-code', (p.taille || 16) + 'px');
  document.body.classList.toggle('retour-ligne', !!p.retour);
  document.querySelectorAll('[data-pref="retour"]').forEach((b) => {
    b.setAttribute('aria-pressed', p.retour ? 'true' : 'false');
    b.textContent = p.retour ? '↵ Lignes coupées' : '↔ Lignes entières';
  });
  if (Editeur) Editeur.reajuster();
}

function changerTaille(delta) {
  const p = S.lire('prefs', {});
  p.taille = Math.max(12, Math.min(22, (p.taille || 16) + delta));
  S.ecrire('prefs', p);
  appliquerPrefs();
}

/* ------------------------------------------------------------ premier lancement */
async function bienvenue() {
  if (S.lire('intro', false)) return;
  await dialogue('Bienvenue ! Ici tu écris de vrais scripts bash et tu les lances dans ton téléphone. **Scripts** : complète le script, puis **Vérifier** lance les tests. **Commandes** : tape ta commande, **Lancer** montre le résultat, **Vérifier** le compare avec la solution. **Script libre** (en bas) : écris ce que tu veux. Le bouton **Aide** donne un rappel, puis un indice, puis la solution.', 'C\'est parti');
  S.ecrire('intro', true);
}

/* ------------------------------------------------------------ démarrage */
async function demarrer() {
  appliquerPrefs();
  BarreSymboles.init();
  try {
    const r = await fetch('data/cours.json', { cache: 'no-cache' });
    COURS = await r.json();
    await chargerCours(S.lire('cours', COURS[0].id));
  } catch (e) {
    try { await chargerCours(COURS[0].id); } catch (e2) {
      vue.innerHTML = '<section class="page"><p class="ko">Impossible de charger les exercices. Vérifie ta connexion puis recharge la page.</p></section>';
      return;
    }
  }
  rendre();
  bienvenue();
}

demarrer();
