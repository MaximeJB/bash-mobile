/* Des commandes réécrites pour se comporter comme sur Ubuntu (GNU coreutils), là où just-bash diffère
   et où les fiches comparent l'affichage exact : ls (colonnes à l'écran, guillemets, ls -l), umask. */

const MAISON = '/home/maxime';
const MOIS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/* le propriétaire : maxime dans son dossier et dans /tmp, root ailleurs */
export function proprietaire(p) {
  return p === MAISON || p.startsWith(MAISON + '/') || p === '/tmp' || p.startsWith('/tmp/') ? 'maxime' : 'root';
}
/* droit d'accès (4 = lire, 2 = écrire, 1 = traverser/exécuter) pour l'utilisateur maxime */
export function peut(p, mode, bit) {
  const m = mode & 0o777;
  return proprietaire(p) === 'maxime' ? !!(m & (bit << 6)) : !!(m & bit);
}

/* GNU ls, style « shell-escape » à l'écran : les noms avec espace ou caractère spécial entre apostrophes */
function citer(nom) {
  if (!/[\s!"#$&'()*;<>?[\\\]^`{|}~]/.test(nom) && nom !== '') return null;
  if (!nom.includes("'")) return "'" + nom + "'";
  if (!/["$`\\]/.test(nom)) return '"' + nom + '"';
  return "'" + nom.replace(/'/g, "'\\''") + "'";
}

function droits(st) {
  const m = st.mode & 0o7777;
  const t = st.isSymbolicLink ? 'l' : st.isDirectory ? 'd' : '-';
  const b = (x, c) => (m & x ? c : '-');
  let s = t + b(0o400, 'r') + b(0o200, 'w') + b(0o100, 'x') + b(0o40, 'r') + b(0o20, 'w') + b(0o10, 'x') + b(0o4, 'r') + b(0o2, 'w') + b(0o1, 'x');
  if (m & 0o1000) s = s.slice(0, 9) + (m & 0o1 ? 't' : 'T');
  if (st.isSymbolicLink) s = 'lrwxrwxrwx';
  return s;
}

function dateLs(d) {
  const t = d.getTime();
  const maintenant = globalThis.__bmMaintenant ? globalThis.__bmMaintenant().getTime() : Date.now();
  const recent = t <= maintenant + 60000 && maintenant - t < 15778476000; // six mois
  const j = String(d.getDate()).padStart(2, ' ');
  if (recent) return `${MOIS[d.getMonth()]} ${j} ${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}`;
  return `${MOIS[d.getMonth()]} ${j}  ${d.getFullYear()}`;
}

function humain(n) {
  if (n < 1024) return String(n);
  const u = ['K', 'M', 'G', 'T'];
  let v = n, i = -1;
  do { v /= 1024; i++; } while (v >= 1024 && i < u.length - 1);
  const r = v < 10 ? Math.ceil(v * 10) / 10 : Math.ceil(v);
  return (v < 10 && r < 10 ? r.toFixed(1) : String(Math.ceil(v))) + u[i];
}

/* La mise en colonnes de GNU ls (ls.c : calculate_columns, print_many_per_line), largeur 80 */
function colonnes(noms, largeurs, ligne) {
  const n = noms.length;
  if (!n) return '';
  const maxCols = Math.min(n, Math.max(1, Math.floor(ligne / 3)));
  let choix = 1, tailles = null;
  for (let cols = maxCols; cols >= 1; cols--) {
    const rows = Math.ceil(n / cols);
    const t = new Array(cols).fill(0);
    let total = 0;
    for (let k = 0; k < n; k++) {
      const c = Math.floor(k / rows);
      const w = largeurs[k] + (c === cols - 1 ? 0 : 2);
      if (w > t[c]) t[c] = w;
    }
    total = t.reduce((a, b) => a + b, 0);
    if (total < ligne || cols === 1) { choix = cols; tailles = t; break; }
  }
  const rows = Math.ceil(n / choix);
  let out = '';
  for (let r = 0; r < rows; r++) {
    let pos = 0, l = '';
    for (let c = 0; c < choix; c++) {
      const k = c * rows + r;
      if (k >= n) break;
      l += noms[k];
      const suivant = (c + 1) * rows + r;
      if (suivant >= n) break;
      l += ' '.repeat(Math.max(0, pos + tailles[c] - (pos + largeurs[k])));
      pos += tailles[c];
    }
    out += l + '\n';
  }
  return out;
}

export function commandeLs() {
  return async (args, ctx) => {
    const term = globalThis.__bmTermNow ? globalThis.__bmTermNow() : false;
    const o = { a: false, A: false, l: false, d: false, R: false, r: false, t: false, S: false, h: false, un: false, F: false, i: false };
    const noms = [];
    let finOptions = false;
    for (const a of args) {
      if (finOptions || a === '-' || !a.startsWith('-')) { noms.push(a); continue; }
      if (a === '--') { finOptions = true; continue; }
      if (a.startsWith('--')) {
        const long = { '--all': 'a', '--almost-all': 'A', '--directory': 'd', '--recursive': 'R', '--reverse': 'r', '--human-readable': 'h', '--classify': 'F' }[a];
        if (long) o[long] = true;
        else if (/^--(color|colour)(=.*)?$/.test(a) || a === '--group-directories-first' && false) { /* sans effet */ } else {
          return { stdout: '', stderr: `ls: unrecognized option '${a}'\nTry 'ls --help' for more information.\n`, exitCode: 2 };
        }
        continue;
      }
      for (const c of a.slice(1)) {
        if (c === '1') o.un = true;
        else if ('aAldRrtShFi'.includes(c)) o[c] = true;
        else return { stdout: '', stderr: `ls: invalid option -- '${c}'\nTry 'ls --help' for more information.\n`, exitCode: 2 };
      }
    }
    if (!noms.length) noms.push('.');
    const fs = ctx.fs;
    const abs = (p) => fs.resolvePath(ctx.cwd, p);
    let sortie = '', erreurs = '', code = 0;

    const info = async (chemin, nom, suivre) => {
      let st = await fs.lstat(chemin);
      let cible = null;
      if (st.isSymbolicLink) {
        cible = await fs.readlink(chemin).catch(() => '');
        if (suivre) { try { st = await fs.stat(chemin); cible = null; } catch (e) { /* lien cassé : on le montre */ } }
      }
      let liens = 1;
      if (st.isDirectory && !st.isSymbolicLink && o.l) {
        try {
          const ents = fs.readdirWithFileTypes ? await fs.readdirWithFileTypes(chemin) : [];
          liens = 2 + ents.filter((e) => e.isDirectory).length;
        } catch (e) { liens = 2; }
      }
      const taille = st.isSymbolicLink ? (cible || '').length : st.isDirectory ? 4096 : (st.size || 0);
      return { nom, chemin, st, cible, liens, taille, mtime: st.mtime ? new Date(st.mtime) : new Date(0) };
    };
    const trier = (liste) => {
      liste.sort((x, y) => {
        if (o.t) { const d = y.mtime - x.mtime; if (d) return d; }
        if (o.S) { const d = y.taille - x.taille; if (d) return d; }
        return x.nom < y.nom ? -1 : x.nom > y.nom ? 1 : 0;
      });
      if (o.r) liste.reverse();
      return liste;
    };
    const suffixe = (e) => {
      if (!o.F) return '';
      if (e.st.isSymbolicLink) return '@';
      if (e.st.isDirectory) return '/';
      if (e.st.mode & 0o111) return '*';
      return '';
    };
    const nomAffiche = (e, unSeulQuote) => {
      const q = term ? citer(e.nom) : null;
      const base = q || ((term && unSeulQuote) ? ' ' + e.nom : e.nom);
      return base + suffixe(e);
    };
    const bloc = (entrees, avecTotal) => {
      let t = '';
      if (!entrees.length) return avecTotal && o.l ? 'total 0\n' : '';
      const quote = term && entrees.some((e) => citer(e.nom));
      if (o.l) {
        if (avecTotal) {
          const blocs = entrees.reduce((s, e) => s + (e.st.isSymbolicLink ? 0 : e.st.isDirectory ? 4 : Math.ceil((e.st.size || 0) / 4096) * 4), 0);
          t += 'total ' + (o.h ? humain(blocs * 1024).replace(/^(\d+)$/, '$1') : blocs) + '\n';
        }
        const lignes = entrees.map((e) => ({
          d: droits(e.st), n: String(e.liens), u: proprietaire(e.chemin), g: proprietaire(e.chemin),
          s: o.h ? humain(e.taille) : String(e.taille), date: dateLs(e.mtime),
          nom: nomAffiche(e, quote) + (e.cible != null && e.st.isSymbolicLink ? ' -> ' + (term && citer(e.cible) ? citer(e.cible) : e.cible) : ''),
        }));
        const w = (k) => Math.max(...lignes.map((x) => x[k].length));
        const wn = w('n'), wu = w('u'), wg = w('g'), ws = w('s');
        for (const x of lignes) t += `${x.d} ${x.n.padStart(wn)} ${x.u.padEnd(wu)} ${x.g.padEnd(wg)} ${x.s.padStart(ws)} ${x.date} ${x.nom}\n`;
        return t;
      }
      // ls -1 : un nom par ligne, sans l'espace d'alignement (GNU ne l'ajoute qu'en colonnes et avec -l)
      const affiches = entrees.map((e) => nomAffiche(e, quote && !o.un));
      if (term && !o.un) {
        const largeur = parseInt((ctx.env && ctx.env.get && ctx.env.get('COLUMNS')) || '80', 10) || 80;
        return t + colonnes(affiches, affiches.map((x) => [...x].length), largeur);
      }
      return t + affiches.map((x) => x + '\n').join('');
    };

    // les arguments : introuvables d'abord (messages), puis fichiers, puis dossiers
    const fichiers = [], dossiers = [];
    for (const n of noms) {
      const p = abs(n);
      try {
        const suivre = !(o.l || o.d || o.F) || n.endsWith('/');
        const e = await info(p, n, suivre);
        if (e.st.isDirectory && !o.d && !(e.st.isSymbolicLink)) dossiers.push(e);
        else fichiers.push(e);
      } catch (err) {
        erreurs += `ls: cannot access '${n}': No such file or directory\n`;
        code = 2;
      }
    }
    trier(fichiers);
    trier(dossiers);
    if (fichiers.length) sortie += bloc(fichiers, false);
    const entete = noms.length > 1 || o.R;
    let premier = !fichiers.length;
    const lister = async (e, montrerNom) => {
      let liste;
      if (!peut(e.chemin, e.st.mode, 4)) {
        erreurs += `ls: cannot open directory '${e.nom}': Permission denied\n`;
        code = 2;
        return;
      }
      try {
        liste = await fs.readdir(e.chemin);
      } catch (err) {
        erreurs += `ls: cannot open directory '${e.nom}': ${/EACCES|permission/i.test(String(err && err.message)) ? 'Permission denied' : 'No such file or directory'}\n`;
        code = 2;
        return;
      }
      if (!premier) sortie += '\n';
      premier = false;
      if (montrerNom) sortie += `${term && citer(e.nom) ? citer(e.nom) : e.nom}:\n`;
      let noms2 = liste.filter((x) => o.a || o.A || !x.startsWith('.'));
      const entrees = [];
      for (const x of noms2) {
        const p = e.chemin === '/' ? '/' + x : e.chemin + '/' + x;
        try { entrees.push(await info(p, x, false)); } catch (err) { /* disparu */ }
      }
      trier(entrees);
      if (o.a) {
        const point = await info(e.chemin, '.', true).catch(() => null);
        const parent = e.chemin === '/' ? '/' : e.chemin.replace(/\/[^/]*$/, '') || '/';
        const pp = await info(parent, '..', true).catch(() => null);
        const avant = [point, pp].filter(Boolean);
        if (o.r && !o.t && !o.S) entrees.push(...avant.reverse()); else entrees.unshift(...avant);
      }
      sortie += bloc(entrees, true);
      if (o.R) {
        for (const sous of entrees) {
          if (sous.nom === '.' || sous.nom === '..') continue;
          if (sous.st.isDirectory && !sous.st.isSymbolicLink) {
            const nomSous = (e.nom === '/' ? '/' : e.nom.replace(/\/$/, '') + '/') + sous.nom;
            await lister({ ...sous, nom: nomSous }, true);
          }
        }
      }
    };
    for (const d of dossiers) await lister(d, entete);
    // comme GNU ls, les messages des noms introuvables sortent avant la liste (utile avec > f 2>&1)
    return { stdout: sortie, stderr: erreurs, exitCode: code, __bmErrFirst: true };
  };
}

/* umask : le masque des droits des nouveaux fichiers (le moteur le lit dans globalThis.__bmUmask) */
export function commandeUmask() {
  return async (args) => {
    const m = globalThis.__bmUmask ?? 0o022;
    const sym = (v) => {
      const p = (s) => ((~v >> s) & 4 ? 'r' : '') + ((~v >> s) & 2 ? 'w' : '') + ((~v >> s) & 1 ? 'x' : '');
      return `u=${p(6)},g=${p(3)},o=${p(0)}`;
    };
    const a = args.filter((x) => x !== '-S' && x !== '-p');
    if (!a.length) {
      if (args.includes('-S')) return { stdout: sym(m) + '\n', stderr: '', exitCode: 0 };
      return { stdout: (args.includes('-p') ? 'umask ' : '') + m.toString(8).padStart(4, '0') + '\n', stderr: '', exitCode: 0 };
    }
    const v = a[0];
    if (/^[0-7]{1,4}$/.test(v)) { globalThis.__bmUmask = parseInt(v, 8) & 0o777; return { stdout: '', stderr: '', exitCode: 0 }; }
    // forme symbolique : u=rwx,g=rx,o=
    let nouveau = m;
    for (const clause of v.split(',')) {
      const x = clause.match(/^([ugoa]*)([=+-])([rwx]*)$/);
      if (!x) return { stdout: '', stderr: `bash: umask: \`${v}': invalid symbolic mode operator\n`, exitCode: 1 };
      const qui = (x[1] || 'a').replace('a', 'ugo');
      const bits = (x[3].includes('r') ? 4 : 0) | (x[3].includes('w') ? 2 : 0) | (x[3].includes('x') ? 1 : 0);
      for (const q of qui) {
        const s = { u: 6, g: 3, o: 0 }[q];
        const permis = (~nouveau >> s) & 7;
        const n = x[2] === '=' ? bits : x[2] === '+' ? permis | bits : permis & ~bits;
        nouveau = (nouveau & ~(7 << s)) | ((~n & 7) << s);
      }
    }
    globalThis.__bmUmask = nouveau & 0o777;
    return { stdout: '', stderr: '', exitCode: 0 };
  };
}

/* crontab : la table des tâches planifiées de maxime, rangée comme sur Ubuntu dans /var/spool/cron/crontabs/maxime.
   Il n'y a pas de démon cron dans l'app (rien ne se lance tout seul), mais installer, lister, supprimer et les
   messages d'erreur sont ceux de crontab (Debian/Ubuntu) : « "f":7: bad hour », « no crontab for maxime »… */
export const CRONTAB = '/var/spool/cron/crontabs/maxime';
const MOIS_CRON = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];
const JOURS_CRON = ['sun', 'mon', 'tue', 'wed', 'thu', 'fri', 'sat'];
const CHAMPS_CRON = [
  ['minute', 0, 59, null], ['hour', 0, 23, null], ['day-of-month', 1, 31, null],
  ['month', 1, 12, MOIS_CRON], ['day-of-week', 0, 7, JOURS_CRON],
];
function nombreCron(t, [, bas, haut, noms]) {
  if (/^\d+$/.test(t)) { const n = Number(t); return n >= bas && n <= haut ? n : null; }
  if (noms) { const i = noms.indexOf(t.toLowerCase()); if (i >= 0) return i + (noms === MOIS_CRON ? 1 : 0); }
  return null;
}
function champCron(champ, spec) {
  if (champ === '') return false;
  for (const morceau of champ.split(',')) {
    const m = morceau.match(/^([^/]+)(?:\/(\d+))?$/);
    if (!m) return false;
    if (m[2] !== undefined && Number(m[2]) < 1) return false;
    if (m[1] === '*') continue;
    const r = m[1].split('-');
    if (r.length > 2) return false;
    const a = nombreCron(r[0], spec);
    if (a === null) return false;
    if (r.length === 2) { const b = nombreCron(r[1], spec); if (b === null || b < a) return false; }
    else if (m[2] !== undefined) return false;
  }
  return true;
}
/* l'erreur d'une ligne de crontab (null si elle est valide) */
export function erreurLigneCron(ligne) {
  const t = ligne.replace(/^[ \t]+/, '');
  if (t === '' || t.startsWith('#')) return null;
  if (/^(["']?)[A-Za-z_][A-Za-z0-9_]*\1[ \t]*=/.test(t)) return null;   // NOM=valeur
  if (t.startsWith('@')) {
    const m = t.match(/^@(\S*)[ \t]*(.*)$/);
    if (!['reboot', 'yearly', 'annually', 'monthly', 'weekly', 'daily', 'midnight', 'hourly'].includes(m[1])) return 'bad time specifier';
    return m[2].trim() ? null : 'bad command';
  }
  const champs = t.split(/[ \t]+/);
  for (let i = 0; i < 5; i++) if (champs[i] === undefined || !champCron(champs[i], CHAMPS_CRON[i])) return 'bad ' + CHAMPS_CRON[i][0];
  return champs.slice(5).join(' ').trim() ? null : 'bad command';
}
export function commandeCrontab() {
  const USAGE = "usage:\tcrontab [-u user] file\n\tcrontab [ -u user ] [ -i ] { -e | -l | -r }\n\t\t(default operation is replace, per 1003.2)\n\t-e\t(edit user's crontab)\n\t-l\t(list user's crontab)\n\t-r\t(delete user's crontab)\n\t-i\t(prompt before deleting user's crontab)\n";
  const res = (stdout, stderr, exitCode) => ({ stdout: stdout || '', stderr: stderr || '', exitCode: exitCode || 0 });
  // écrire hors de ton dossier : c'est crontab (installé setuid sur Ubuntu) qui le fait, pas toi
  const enRoot = async (fs, f) => { const p = fs.__bmPret; fs.__bmPret = false; try { return await f(); } finally { fs.__bmPret = p; } };
  return async (args, ctx) => {
    let op = null, demander = false, utilisateur = null;
    const reste = [];
    for (let i = 0; i < args.length; i++) {
      const a = args[i];
      if (a === '-' || !a.startsWith('-')) { reste.push(a); continue; }
      for (let j = 1; j < a.length; j++) {
        const c = a[j];
        if ('elr'.includes(c)) {
          if (op && op !== c) return res('', 'crontab: usage error: only one operation permitted\n' + USAGE, 1);
          op = c;
        } else if (c === 'i') demander = true;
        else if (c === 'u') {
          utilisateur = a.slice(j + 1) || args[++i];
          if (!utilisateur) return res('', "crontab: option requires an argument -- 'u'\ncrontab: usage error: unrecognized option\n" + USAGE, 1);
          break;
        } else return res('', `crontab: invalid option -- '${c}'\ncrontab: usage error: unrecognized option\n` + USAGE, 1);
      }
    }
    if (utilisateur && utilisateur !== 'maxime') return res('', 'must be privileged to use -u\n', 1);
    const fs = ctx.fs;
    let actuelle = null;
    try { actuelle = await enRoot(fs, () => fs.readFile(CRONTAB)); } catch (e) { actuelle = null; }
    if (op === 'l') {
      if (reste.length) return res('', 'crontab: usage error: no arguments permitted after this option\n' + USAGE, 1);
      return actuelle === null ? res('', 'no crontab for maxime\n', 1) : res(actuelle, '', 0);
    }
    if (op === 'r') {
      if (reste.length) return res('', 'crontab: usage error: no arguments permitted after this option\n' + USAGE, 1);
      if (actuelle === null) return res('', 'no crontab for maxime\n', 1);
      if (demander) {
        const oui = globalThis.__bmOui ? globalThis.__bmOui(ctx) : false;
        if (!oui) return res('', "crontab: really delete maxime's crontab? (y/n) ", 0);
        await enRoot(fs, () => fs.rm(CRONTAB));
        return res('', "crontab: really delete maxime's crontab? (y/n) ", 0);
      }
      await enRoot(fs, () => fs.rm(CRONTAB));
      return res('', '', 0);
    }
    if (op === 'e') {
      return res('', "crontab -e ouvre ta crontab dans un éditeur plein écran (nano, vi) : l'app n'en a pas.\n"
        + "Dans l'app : écris tes lignes dans un fichier, puis installe-le avec : crontab fichier\n", 1);
    }
    // remplacer : depuis un fichier, ou l'entrée standard avec « - »
    if (reste.length === 0) return res('', 'crontab: usage error: file name must be specified for replace\n' + USAGE, 1);
    if (reste.length > 1) return res('', 'crontab: usage error: no arguments permitted after this option\n' + USAGE, 1);
    const nom = reste[0];
    let texte;
    if (nom === '-') texte = String(ctx.stdin || '');
    else {
      try { texte = await fs.readFile(fs.resolvePath(ctx.cwd, nom)); }
      catch (e) {
        const m = String((e && (e.code || '')) + ' ' + ((e && e.message) || ''));
        return res('', `${nom}: ${/EACCES|denied/i.test(m) ? 'Permission denied' : /EISDIR|directory/i.test(m) && !/ENOENT/.test(m) ? 'Is a directory' : 'No such file or directory'}\n`, 1);
      }
    }
    const lignes = texte.split('\n');
    if (texte !== '' && !texte.endsWith('\n')) return res('', "new crontab file is missing newline before EOF, can't install.\n", 1);
    for (let i = 0; i < lignes.length - 1; i++) {
      const err = erreurLigneCron(lignes[i]);
      if (err) return res('', `"${nom}":${i}: ${err}\nerrors in crontab file, can't install.\n`, 1);
    }
    await enRoot(fs, async () => {
      await fs.mkdir('/var/spool/cron/crontabs', { recursive: true });
      await fs.writeFile(CRONTAB, texte);
      try { await fs.chmod(CRONTAB, 0o600); } catch (e) { /* rien */ }
    });
    return res('', '', 0);
  };
}
