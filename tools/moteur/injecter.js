// Ce que le navigateur n'a pas et que just-bash attend : Buffer, process, et l'affichage des droits pour ls -l.
import { Buffer } from 'buffer';
import process from 'process';

function rwx(m) {
  const t = (b, c) => (m & b ? c : '-');
  return t(0o400, 'r') + t(0o200, 'w') + t(0o100, 'x') + t(0o40, 'r') + t(0o20, 'w') + t(0o10, 'x') + t(0o4, 'r') + t(0o2, 'w') + t(0o1, 'x');
}
// ls -l : le type et les droits réels du fichier (just-bash affiche toujours rw-r--r--)
globalThis.__bmMode = function (st) {
  if (st.isSymbolicLink) return 'lrwxrwxrwx';
  const type = st.isDirectory ? 'd' : (st.isSymbolicLink ? 'l' : '-');
  const mode = st.mode != null ? st.mode : (st.isDirectory ? 0o755 : 0o644);
  return type + rwx(mode);
};
// touch -d : les dates relatives de GNU date (« 20 days ago », « 2 hours ago », « yesterday », « @secondes »)
globalThis.__bmDate = function (texte) {
  const t = String(texte).trim().toLowerCase();
  const maintenant = Date.now();
  if (t === 'now' || t === 'today') return new Date(maintenant);
  if (t === 'yesterday') return new Date(maintenant - 86400000);
  if (t === 'tomorrow') return new Date(maintenant + 86400000);
  let m = t.match(/^@(\d+)$/);
  if (m) return new Date(+m[1] * 1000);
  const unites = { sec: 1e3, second: 1e3, min: 6e4, minute: 6e4, hour: 36e5, day: 864e5, week: 6048e5, month: 2592e6, year: 31536e6 };
  m = t.match(/^([+-]?\d+)\s*(sec|second|min|minute|hour|day|week|month|year)s?(\s+ago)?$/);
  if (m) {
    const n = +m[1] * unites[m[2]] * (m[3] ? -1 : 1);
    return new Date(maintenant + n);
  }
  return null;
};
// stat -c %y : « 2026-01-10 10:00:00.000000000 +0100 » (heure locale)
globalThis.__bmDateTexte = function (d) {
  const z = (n, l = 2) => String(n).padStart(l, '0');
  const off = -d.getTimezoneOffset();
  const signe = off >= 0 ? '+' : '-';
  return `${d.getFullYear()}-${z(d.getMonth() + 1)}-${z(d.getDate())} ${z(d.getHours())}:${z(d.getMinutes())}:${z(d.getSeconds())}.${z(d.getMilliseconds(), 3)}000000 ${signe}${z(Math.floor(Math.abs(off) / 60))}${z(Math.abs(off) % 60)}`;
};
globalThis.__bmRef = null;
export { Buffer, process };

// trap '…' EXIT : lance le texte rangé par la commande trap quand le shell se termine (voir construire.sh)
globalThis.__bmTrapFin = async (etat, res, interp, analyser, ErreurExit) => {
  const t = etat.env && etat.env.__bmTrapExit;
  if (!t) return res;
  etat.env.__bmTrapExit = undefined;
  try {
    const r = await interp.executeScript(analyser(t));
    return { ...res, stdout: res.stdout + r.stdout, stderr: res.stderr + r.stderr, internalOutputAccounting: undefined };
  } catch (e) {
    if (!(e instanceof ErreurExit)) throw e;
    return { ...res, stdout: res.stdout + e.stdout, stderr: res.stderr + e.stderr, exitCode: e.exitCode, internalOutputAccounting: undefined };
  }
};
globalThis.__bmCopieEnv = (m) => {
  const c = new Map(m);
  if (m.__bmTrapExit) c.__bmTrapExit = m.__bmTrapExit;
  return c;
};
// ls : un lien cassé existe quand même ; avec -l, un lien vers un dossier se montre lui-même
globalThis.__bmStatLs = async (t, nom, long) => {
  const p = t.fs.resolvePath(t.cwd, nom);
  const l = await t.fs.lstat(p).catch(() => null);
  if (l && l.isSymbolicLink && long && !String(nom).endsWith('/')) return l;
  try { return await t.fs.stat(p); } catch (e) { if (l && l.isSymbolicLink) return l; throw e; }
};

// préfixe des messages d'erreur, comme bash : « -bash: » au terminal, « ./script.sh: line 3: » dans un script,
// « bash: line 1: » pour bash -c
globalThis.__bmPrefixe = (etat, texte, ligne) => {
  if (!texte || texte.indexOf('bash: ') === -1) return texte;
  const zero = (etat.env && etat.env.get && etat.env.get('0')) || 'bash';
  const n = ligne || etat.currentLine || 1;
  const pre = zero === '-bash' ? '-bash: ' : zero === 'bash' || zero === 'sh' ? `${zero}: line ${n}: ` : `${zero}: line ${n}: `;
  return texte.replace(/^bash: (?!line \d+: )/gm, pre);
};
// cut : la liste des champs ou caractères, triée et sans doublon (cut -f3,1 = cut -f1,3)
globalThis.__bmPlages = (l) => {
  const t = [...l].sort((a, b) => a.start - b.start);
  const r = [];
  for (const x of t) {
    const d = r[r.length - 1];
    if (d && (d.end === null || x.start <= d.end + 1)) {
      if (d.end !== null && (x.end === null || x.end > d.end)) d.end = x.end;
    } else r.push({ ...x });
  }
  return r;
};
// bash -x script.sh, bash -eu -c '…', bash -n script.sh : les options deviennent un « set » en tête,
// sur la même ligne (les numéros de ligne ne bougent pas ; un #! qui suit devient un commentaire)
globalThis.__bmOptionsBash = (args) => {
  const a = [...args];
  let pre = '', c = false;
  while (a.length && /^[-+][a-zA-Z]+$/.test(a[0]) && a[0] !== '-' ) {
    const x = a.shift();
    const signe = x[0];
    for (const l of x.slice(1)) {
      if (l === 'c') c = true;
      else if ('xeuvnf'.includes(l)) pre += `set ${signe}${l};`;
      else if (l === 'o') { const v = a.shift(); if (v) pre += `set ${signe}o ${v};`; }
      else if ('lisr'.includes(l)) { /* shell de connexion, interactif : pas de fichiers de démarrage ici */ }
      else return { erreur: `bash: ${signe}${l}: invalid option\n` };
    }
  }
  while (a.length && /^--(login|norc|noprofile|posix)$/.test(a[0])) a.shift();
  if (a[0] === '--') a.shift();
  return { args: a, pre, c };
};
// find -perm -o=w, /u+x… : le mode symbolique, appliqué à 0
globalThis.__bmPermSymb = (t) => {
  let m = 0;
  for (const clause of t.split(',')) {
    const x = clause.match(/^([ugoa]*)([=+])([rwxst]*)$/);
    if (!x) return null;
    const qui = (x[1] || 'a').replace('a', 'ugo');
    const b = (x[3].includes('r') ? 4 : 0) | (x[3].includes('w') ? 2 : 0) | (x[3].includes('x') ? 1 : 0);
    for (const q of qui) m |= b << ({ u: 6, g: 3, o: 0 }[q]);
    if (x[3].includes('s')) m |= (qui.includes('u') ? 0o4000 : 0) | (qui.includes('g') ? 0o2000 : 0);
    if (x[3].includes('t')) m |= 0o1000;
  }
  return m;
};
// find -readable / -writable / -executable : les droits du propriétaire (maxime), à travers les liens
globalThis.__bmAccesFind = (t, bit) => {
  let st = t.st;
  if (st && st.isSymbolicLink) st = st.__bmCible;
  if (!st) return false;
  return !!(Number(st.mode) & (bit << 6));
};
// la sortie standard d'une commande est-elle redirigée (> f, >> f, &> f, >&3…) ?
globalThis.__bmRedirSortie = (reds) => (reds || []).some((r) => {
  const fd = r.fd == null ? 1 : r.fd;
  const op = r.operator;
  if (op === '&>' || op === '&>>') return true;
  if (fd !== 1) return false;
  if (op === '>' || op === '>>' || op === '>|') return true;
  if (op === '>&') {
    const parts = r.target && r.target.parts ? r.target.parts : [];
    const cible = parts.map((p) => (p && p.value != null ? p.value : '')).join('');
    return cible !== '2';
  }
  return false;
});
// la commande en cours écrit-elle à l'écran ? (ni tube, ni fichier, ni $( ))
globalThis.__bmTermNow = () => {
  const c = globalThis.__bmCtx;
  return !!c && !(c.state && c.state.__bmCap > 0) && !(c.substitutionDepth > 0);
};
// une réponse oui/non lue sur l'entrée standard (cp -i, rm d'un fichier protégé) ; ligne après ligne
globalThis.__bmOui = (ctx) => {
  let texte = '';
  try { texte = String(ctx.stdin || ''); } catch (e) { texte = ''; }
  const k = '__bmLu';
  const lignes = texte.split('\n');
  const i = ctx[k] || 0;
  try { ctx[k] = i + 1; } catch (e) { /* rien */ }
  return /^\s*[yYoO]/.test(lignes[i] || '');
};
// une redirection (> f, >> f) est-elle refusée ? hors de ton dossier et de /tmp, ou fichier existant sans droit d'écriture
globalThis.__bmRedirRefus = async (fs, p) => {
  if (!fs || !fs.__bmPret) return false;
  if (/^\/dev\/(null|zero|stdout|stderr|stdin|tty)$/.test(p) || /^\/proc\//.test(p)) return false;
  const maison = p === '/home/maxime' || p.startsWith('/home/maxime/') || p === '/tmp' || p.startsWith('/tmp/');
  if (!maison) return true;
  try {
    const st = await fs.stat(p);
    if (!st.isDirectory && (Number(st.mode) & 0o200) === 0) return true;
  } catch (e) { /* nouveau fichier */ }
  return false;
};
// le clavier : \x04 marque un Ctrl+D ; une commande lit jusque-là, la suivante reprend après
globalThis.__bmSegment = (t) => { const i = t.indexOf('\x04'); return i === -1 ? t : t.slice(0, i); };
globalThis.__bmReste = (t) => { const i = t.indexOf('\x04'); if (i === -1) return ''; let r = t.slice(i + 1); if (r.startsWith('\n')) r = r.slice(1); return r; };
// le message d'une erreur de lecture, comme coreutils
globalThis.__bmMsgErr = (e) => {
  const c = (e && (e.code || (/^(E[A-Z]+)/.exec(String(e.message || '')) || [])[1])) || '';
  const m = String((e && e.message) || '');
  if (c === 'EACCES' || /Permission denied/i.test(m)) return 'Permission denied';
  if (c === 'EISDIR' || /EISDIR|illegal operation on a directory/i.test(m)) return 'Is a directory';
  if (c === 'ENOTDIR') return 'Not a directory';
  return 'No such file or directory';
};
// $RANDOM comme bash 5 (variables.c : intrand32, brand) ; RANDOM=n relance la suite depuis n
globalThis.__bmGraine = 20261202;
globalThis.__bmDernier = 0;
globalThis.__bmRandom = (etat) => {
  const v = etat && etat.env && etat.env.get('RANDOM');
  if (v !== undefined) {
    globalThis.__bmGraine = (parseInt(v, 10) || 0) >>> 0;
    globalThis.__bmDernier = 0;
    etat.env.delete('RANDOM');
  }
  const suivant = (d) => {
    d >>>= 0;
    if (d === 0) d = 123459876;
    const h = Math.floor(d / 127773);
    const l = d - 127773 * h;
    let t = 16807 * l - 2836 * h;
    if (t < 0) t += 0x7fffffff;
    return t >>> 0;
  };
  let r;
  do {
    globalThis.__bmGraine = suivant(globalThis.__bmGraine);
    r = ((globalThis.__bmGraine >>> 16) ^ (globalThis.__bmGraine & 65535)) & 0x7fff;
  } while (r === globalThis.__bmDernier);
  globalThis.__bmDernier = r;
  return r;
};
// mktemp : octets « au hasard », mais la même suite à chaque lancement (remise à zéro par executer)
globalThis.__bmGraineTmp = 1;
globalThis.__bmOctets = (t) => {
  for (let i = 0; i < t.length; i++) {
    globalThis.__bmGraineTmp = (Math.imul(globalThis.__bmGraineTmp, 1103515245) + 12345) >>> 0;
    t[i] = (globalThis.__bmGraineTmp >>> 16) & 255;
  }
  return t;
};
