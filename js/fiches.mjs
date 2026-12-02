/* Les exercices des fiches (flux, mix) : le dossier au début de chaque exercice, et la comparaison avec la solution.
   Partagé par l'app (js/app.mjs) et par les contrôles (tools/calculer.mjs), pour que les deux fassent exactement pareil. */
import { executer, MAISON } from './moteur.mjs?v=3';

export function absolu(d) {
  if (!d || d === '~') return MAISON;
  if (d.startsWith('~/')) return MAISON + d.slice(1);
  return d.startsWith('/') ? d : MAISON + '/' + d;
}

const ETAT_VIDE = { fichiers: {}, dossiers: [], modes: {}, dates: {}, liens: {}, binaires: {} };
function garder(r) {
  return { fichiers: r.fichiers, dossiers: r.dossiers, modes: r.modes, dates: r.dates, liens: r.liens, binaires: r.binaires };
}

/* Ce qu'un exercice laisse derrière lui, rejoué en silence pour préparer les suivants. */
export function rejeu(it) {
  const prepa = it.prepa ? `( ${it.prepa}\n) </dev/null\n` : '';
  const entree = it.clavier ? ` <<'__BM_CLAVIER__'\n${it.clavier.replace(/\n?$/, '\n')}__BM_CLAVIER__` : ' </dev/null';
  return `( cd ${it.dossier || '~'} 2>/dev/null || exit\n${prepa}${it.rejeu || ':'}\n) >/dev/null 2>&1${entree}`;
}

/* Le bac à sable au début de l'exercice n° idx : la préparation de la fiche (blocs 1 et 3), puis ce que les
   exercices précédents ont changé, comme si tu les avais faits dans l'ordre. Calculé de proche en proche. */
const caches = new Map();
export async function etatAvant(serie, idx) {
  let c = caches.get(serie.id);
  if (!c || c.serie !== serie) { c = { serie, etats: [] }; caches.set(serie.id, c); }
  if (c.etats[0] === undefined) {
    const r = await executer({ ...ETAT_VIDE, fichiers: Object.assign({}, serie.maison || {}, serie.systeme || {}), commande: serie.preparation, sansAttente: true });
    c.etats[0] = garder(r);
  }
  let k = idx;
  while (k > 0 && c.etats[k] === undefined) k--;
  for (; k < idx; k++) {
    const it = serie.items[k];
    if (!it.rejeu && !it.prepa) { c.etats[k + 1] = c.etats[k]; continue; }
    const r = await executer({ ...c.etats[k], fichiers: Object.assign({}, c.etats[k].fichiers, serie.systeme || {}), commande: rejeu(it), sansAttente: !/\bsleep\b/.test(rejeu(it)) });
    c.etats[k + 1] = garder(r);
  }
  return c.etats[idx];
}

export function oublier(serie) { caches.delete(serie.id); departs.delete(serie.id); }

/* Le point de départ de l'exercice : l'état avant lui, puis les commandes « Prépare … » de sa consigne.
   Renvoie aussi ce qu'a affiché la préparation (on peut le montrer). */
const departs = new Map();
export async function etatDepart(serie, idx) {
  let d = departs.get(serie.id);
  if (!d || d.serie !== serie) { d = { serie, etats: [] }; departs.set(serie.id, d); }
  if (d.etats[idx]) return d.etats[idx];
  const avant = await etatAvant(serie, idx);
  const it = serie.items[idx];
  if (!it.prepa) { d.etats[idx] = { ...avant, prepa: null }; return d.etats[idx]; }
  const r = await executer({ ...avant, fichiers: Object.assign({}, avant.fichiers, serie.systeme || {}), commande: it.prepa, cwd: absolu(it.dossier), sansAttente: !/\bsleep\b/.test(it.prepa) });
  d.etats[idx] = { ...garder(r), prepa: { sortie: r.sortie, erreurs: r.erreurs, code: r.code } };
  return d.etats[idx];
}

/* Lance une commande dans le dossier de l'exercice, au point de départ de l'exercice. */
export async function lancer(serie, it, commande, opts) {
  const o = opts || {};
  const idx = serie.items.indexOf(it);
  const avant = await etatDepart(serie, idx);
  let base = avant;
  let cmd = commande;
  // les scripts écrits dans les onglets : écrits comme avec « cat > script.sh », après la préparation
  // (un script qui existe déjà garde ses droits ; un nouveau est créé en 644, comme sur Ubuntu)
  let ecrire = '';
  for (const [p, t] of Object.entries(o.fichiers || {})) ecrire += `cat > '${p}' <<'__BM_FICHIER__'\n${String(t).replace(/\n?$/, '\n')}__BM_FICHIER__\n`;
  if (ecrire) cmd = `{\n${ecrire}} 2>/dev/null\n` + cmd;
  if (it.prepa) {
    // la préparation de la consigne est relancée en silence dans le même shell : ses variables (PATH…) restent
    base = await etatAvant(serie, idx);
    cmd = `{ ${it.prepa}\n} >/dev/null 2>&1 </dev/null\n` + cmd;
  }
  const fichiers = Object.assign({}, base.fichiers, serie.systeme || {});
  const r = await executer({ ...base, fichiers, commande: cmd, cwd: absolu(it.dossier), entree: o.entree || '', executables: o.executables, sansAttente: o.sansAttente });
  return { r, avant };
}

/* Pour comparer deux sorties : sans les blancs de fin de ligne ni les lignes vides de la fin. */
export function normaliser(t) {
  return (t || '').split('\n').map((l) => l.replace(/\s+$/, '')).join('\n').replace(/\n+$/, '');
}

/* Ce qui a changé dans le bac à sable : fichiers créés, modifiés, supprimés ; droits ; dossiers ; liens. */
export function changements(avant, apres) {
  const res = [];
  const af = avant.fichiers || {}, pf = apres.fichiers || {};
  for (const [p, t] of Object.entries(pf)) {
    if (!(p in af)) res.push({ chemin: p, quoi: 'créé', texte: t });
    else if (af[p] !== t) res.push({ chemin: p, quoi: 'modifié', texte: t });
    else if ((avant.modes || {})[p] && (apres.modes || {})[p] && avant.modes[p] !== apres.modes[p]) res.push({ chemin: p, quoi: `droits ${avant.modes[p]} → ${apres.modes[p]}` });
  }
  for (const p of Object.keys(af)) if (!(p in pf)) res.push({ chemin: p, quoi: 'supprimé' });
  const ab = avant.binaires || {}, pb = apres.binaires || {};
  for (const [p, b] of Object.entries(pb)) {
    if (!(p in ab)) res.push({ chemin: p, quoi: `créé (fichier binaire, ${Math.floor(b.length * 3 / 4)} octets)` });
    else if (ab[p] !== b) res.push({ chemin: p, quoi: 'modifié (fichier binaire)' });
  }
  for (const p of Object.keys(ab)) if (!(p in pb)) res.push({ chemin: p, quoi: 'supprimé' });
  const al = avant.liens || {}, pl = apres.liens || {};
  for (const [p, c] of Object.entries(pl)) if (al[p] !== c) res.push({ chemin: p, quoi: `lien créé → ${c}` });
  for (const p of Object.keys(al)) if (!(p in pl)) res.push({ chemin: p, quoi: 'lien supprimé' });
  const ad = avant.dossiers || [], pd = apres.dossiers || [];
  for (const d of pd) if (!ad.includes(d)) res.push({ chemin: d + '/', quoi: 'dossier créé' });
  for (const d of ad) if (!pd.includes(d)) res.push({ chemin: d + '/', quoi: 'dossier supprimé' });
  for (const d of pd) if (ad.includes(d) && (avant.modes || {})[d] && (apres.modes || {})[d] && avant.modes[d] !== apres.modes[d]) res.push({ chemin: d + '/', quoi: `droits ${avant.modes[d]} → ${apres.modes[d]}` });
  return res;
}

/* Les changements, sous une forme qu'on peut comparer entre la solution et l'élève.
   sauf : chemins à ne pas comparer (les scripts que l'élève écrit lui-même). */
export function signature(avant, apres, sauf) {
  const ign = new Set(sauf || []);
  return changements(avant, apres).filter((c) => !ign.has(c.chemin)).map((c) => c.chemin + '|' + c.quoi + '|' + (c.texte || '')).sort();
}
