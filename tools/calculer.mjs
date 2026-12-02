/* Après tools/construire_donnees.py : pour chaque exercice des fiches,
   1. calcule ce qu'il laisse dans le dossier (champ « rejeu », rejoué pour préparer les exercices suivants) ;
   2. lance la solution dans le bash de l'app et compare avec le « Résultat attendu » de la fiche (sortie réelle
      d'Ubuntu). Le bilan va dans docs/controle-fiches.json (et un résumé à l'écran).
   Usage : node tools/calculer.mjs [cours…]   (depuis la racine du dépôt) */
import fs from 'node:fs';
import crypto from 'node:crypto';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { executer } from '../js/moteur.mjs?v=3';
import { etatDepart, absolu, normaliser, signature, oublier, lancer } from '../js/fiches.mjs?v=3';

const RACINE = path.dirname(path.dirname(fileURLToPath(import.meta.url)));
const lireJSON = (p) => JSON.parse(fs.readFileSync(path.join(RACINE, p), 'utf8'));
const cours = lireJSON('data/cours.json');
fs.mkdirSync('/tmp/bm', { recursive: true });
const demandes = process.argv.slice(2);
const bilanFichier = path.join(RACINE, 'docs/controle-fiches.json');
const bilan = fs.existsSync(bilanFichier) ? JSON.parse(fs.readFileSync(bilanFichier, 'utf8')) : {};

const blocsBash = (md) => [...(md || '').matchAll(/```bash\n([\s\S]*?)```/g)].map((m) => m[1].replace(/\n$/, ''));

/* les commandes que l'élève lance pour cet exercice sur son PC */
function commandesDe(it) {
  if (it.solution_verif) return it.solution_verif;
  // prédiction : la fiche montre ce qu'affichent les commandes de la consigne
  if (it.prediction && blocsBash(it.consigne).length) {
    const c = blocsBash(it.consigne).join('\n');
    // « lance-la, puis corrige-la » : la fiche montre les deux résultats
    return /corrige/i.test(it.consigne) && it.solution ? c + '\n' + it.solution : c;
  }
  return it.solution || '';
}

/* ce que l'élève a lancé sur son PC pour cet exercice (pour préparer les suivants) */
function rejeuDe(it) {
  const morceaux = [];
  if (it.prediction) {
    const sol = (it.solution || '').split('\n').map((l) => l.trim());
    for (const b of blocsBash(it.consigne)) {
      if (!b.split('\n').every((l) => !l.trim() || sol.includes(l.trim()))) morceaux.push(b);
    }
  }
  if (it.solution_verif || it.solution) morceaux.push(it.solution_verif || it.solution);
  return morceaux.join('\n');
}

const masque = (t) => normaliser(t)
  .replace(/\b(Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec) [ 0-3]\d ( \d{4}|[0-2]\d:\d\d)/g, 'DATE')
  .replace(/\b\d{4}-\d\d-\d\d([ T]\d\d:\d\d(:\d\d(\.\d+)?)?( [+-]\d{4})?)?/g, 'DATE')
  .replace(/\b\d\d:\d\d(:\d\d)?\b/g, 'HEURE')
  .replace(/^total \d+$/gm, 'total N')
  .replace(/^([-dlcbps][-rwxsStT]{9}\.?) +\d+ +(\S+) +(\S+) +\d+/gm, '$1 N $2 $3 TAILLE');

function comparer(att, r) {
  const a = normaliser(att);
  const o = normaliser(r.sortie), e = normaliser(r.erreurs);
  const tout = normaliser(r.sortie + (r.erreurs ? '\n' + r.erreurs : ''));
  if (a === o || a === tout || a === normaliser(r.erreurs + '\n' + r.sortie)) return 'exact';
  if (masque(a) === masque(o) || masque(a) === masque(tout)) return 'dates';
  const tri = (t) => t.split('\n').filter((l) => l.trim()).sort().join('\n');
  if (tri(a) === tri(tout)) return 'ordre';
  if (tri(masque(a)) === tri(masque(tout))) return 'ordre-dates';
  return 'different';
}

for (const c of cours) {
  if (demandes.length && !demandes.includes(c.id)) continue;
  const fichier = path.join(RACINE, c.fichier);
  const serie = JSON.parse(fs.readFileSync(fichier, 'utf8'));
  if (!serie.preparation) continue;
  oublier(serie);
  const compte = {};
  const lignes = [];
  bilan[c.id] = {};
  const t0 = Date.now();
  for (let i = 0; i < serie.items.length; i++) {
    const it = serie.items[i];
    const avant = await etatDepart(serie, i);
    const cmd = commandesDe(it);
    delete it.rejeu;
    if (!cmd) { bilan[c.id][it.num] = { verdict: 'sans-commande' }; continue; }
    const fichiers = Object.assign({}, avant.fichiers, serie.systeme || {});
    const { r } = await lancer(serie, it, cmd, { entree: it.clavier || '', sansAttente: true });
    let sig = signature(avant, r);
    const rj = rejeuDe(it);
    if (rj && rj !== cmd) {
      const r2 = await executer({ ...avant, fichiers, commande: rj, cwd: absolu(it.dossier), entree: it.clavier || '', sansAttente: true });
      sig = signature(avant, r2);
    }
    if (sig.length) it.rejeu = rj;
    // la fiche ne donnait pas le résultat (outil absent quand elle a été générée) : celui du moteur le remplace
    delete it.attendu_calcule;
    if (it.attendu_absent && !it.pc && (it.attendu_trous || []).length) {
      const TROU = "(résultat non disponible : il dépend d'un outil que l'app n'a pas)";
      const textes = it.attendu_trous.map((t) => {
        if (t.startsWith('CAT:')) {
          const f = t.slice(4).trim();
          const p = f.startsWith('/') ? f : absolu(it.dossier) + '/' + f;
          return (r.fichiers[p] != null ? r.fichiers[p] : '').replace(/\n$/, '');
        }
        return (r.sortie + r.erreurs).replace(/\n$/, '');
      });
      let md = it.attendu_md;
      for (const t of textes) md = md.replace(TROU, () => t === '' ? '(rien ne s\'affiche)' : t);
      it.attendu_md = md;
      it.attendu = textes.join('\n');
      it.attendu_calcule = true;
    }
    let verdict = it.attendu_absent ? 'sans-attendu' : comparer(it.attendu_verif != null ? it.attendu_verif : (it.attendu || ''), r);
    if (verdict === 'different') {
      // le résultat attendu montre peut-être le contenu d'un fichier créé ou modifié
      const att = normaliser(it.attendu_verif != null ? it.attendu_verif : (it.attendu || ''));
      const crees = Object.entries(r.fichiers).filter(([p, t]) => avant.fichiers[p] !== t).map(([, t]) => normaliser(t));
      const so = normaliser(r.sortie);
      if (att && crees.some((t) => t === att || normaliser(so + '\n' + t) === att || normaliser(t + '\n' + so) === att)) verdict = 'fichier';
      else if (!att && sig.length) verdict = 'fichier';
    }
    if (it.attendu_calcule) verdict = 'calcule';
    if (it.pc) verdict = 'pc';
    if (it.revu && verdict === 'different') verdict = 'revu';
    compte[verdict] = (compte[verdict] || 0) + 1;
    bilan[c.id][it.num] = { verdict, pc: it.pc || null, modifie: sig.length > 0 };
    if (verdict !== 'exact') {
      lignes.push(`--- ${c.id} ex ${it.num} [${verdict}] ${it.titre}${it.pc ? ' (PC)' : ''}\n$ ${cmd.split('\n').join('\n$ ')}\n` +
        `ATTENDU:\n${normaliser(it.attendu)}\nOBTENU (sortie):\n${normaliser(r.sortie)}\nOBTENU (erreurs):\n${normaliser(r.erreurs)}\n`);
    }
  }
  fs.writeFileSync(fichier, JSON.stringify(serie));
  fs.writeFileSync(`/tmp/bm/controle-${c.id}.txt`, lignes.join('\n'));
  console.log(c.id.padEnd(10), JSON.stringify(compte), (Date.now() - t0) + ' ms');
}
fs.writeFileSync(bilanFichier, JSON.stringify(bilan, null, 1));

// la version de chaque cours = l'empreinte de son fichier : le téléphone recharge un cours seulement s'il a changé
for (const c of cours) {
  const t = fs.readFileSync(path.join(RACINE, c.fichier));
  c.version = crypto.createHash('sha1').update(t).digest('hex').slice(0, 10);
}
fs.writeFileSync(path.join(RACINE, 'data/cours.json'), JSON.stringify(cours));
