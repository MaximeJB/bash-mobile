/* Le moteur bash de l'app : just-bash (un bash écrit en JavaScript, avec des fichiers en mémoire).
   Chaque exécution part d'un bac à sable neuf : les fichiers donnés, et rien d'autre.
   Ce module sert dans la page (import) et dans les outils de vérification (node). */

const URL_MOTEUR = new URL('../vendor/just-bash.mjs?v=3', import.meta.url).href;
let module_ = null;
let ZEROS = null;
let TAR = null;

import { commandeLs, commandeUmask, proprietaire } from './commandes.mjs?v=3';

export const MAISON = '/home/maxime';
/* le PATH d'un Ubuntu 24.04 */
export const PATH_UBUNTU = '/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin';

export async function charger() {
  if (!module_) module_ = await import(URL_MOTEUR);
  return module_;
}

/* Les limites : une boucle infinie s'arrête en moins d'une seconde, avec un message. */
export const LIMITES = {
  maxCommandCount: 200000,
  maxLoopIterations: 100000,
  maxCallDepth: 200,
  maxAwkIterations: 200000,
  maxSedIterations: 200000,
};

function chemin(p) {
  if (p === '~') return MAISON;
  if (p.startsWith('~/')) return MAISON + p.slice(1);
  if (p.startsWith('/')) return p;
  return MAISON + '/' + p.replace(/^\.\//, '');
}

/* Les chemins à ne pas montrer : ce que le moteur crée de lui-même. */
function systeme(p) {
  return p === '/' || /^\/(bin|usr|dev|proc|etc|tmp|sys|var|root)(\/|$)/.test(p);
}

/* Un système de fichiers qui refuse, comme Ubuntu, d'écrire hors de ton dossier (et de /tmp) et d'ouvrir /root :
   ces dossiers appartiennent à root. */
let FsUbuntu = null;
function classeFs(InMemoryFs) {
  if (FsUbuntu) return FsUbuntu;
  const interdit = (p) => proprietaire(p) === 'root' && !/^\/dev\/(null|zero|stdout|stderr|stdin|tty)$/.test(p);
  const refus = () => { const e = new Error('Permission denied'); e.code = 'EACCES'; return e; };
  FsUbuntu = class extends InMemoryFs {
    async writeFile(p, c, o) { await this.__bmVerifier(p); return super.writeFile(p, c, o); }
    async appendFile(p, c, o) { await this.__bmVerifier(p); return super.appendFile(p, c, o); }
    /* écrire un fichier : interdit hors de ton dossier ; impossible si son dossier n'existe pas (> dossier_absent/f) ;
       il faut le droit w sur le fichier, ou sur son dossier pour en créer un nouveau */
    async __bmVerifier(p) {
      if (!this.__bmPret) return;
      const a = this.resolvePath('/', p);
      if (interdit(a)) throw refus('open', p);
      const parent = a.slice(0, a.lastIndexOf('/')) || '/';
      if (!(await super.exists(parent))) { const e = new Error('No such file or directory'); e.code = 'ENOENT'; throw e; }
      await this.__bmTraverser(a);
      let st = null;
      try { st = await super.stat(a); } catch (e) { st = null; }
      if (st && !st.isDirectory) { if (proprietaire(a) === 'maxime' && (Number(st.mode) & 0o200) === 0) throw refus(); }
      else if (!st) await this.__bmEcrireDans(parent);
    }
    /* traverser les dossiers de ton dossier personnel : il faut le droit x sur chacun */
    async __bmTraverser(a) {
      if (!this.__bmPret || !(a.startsWith(MAISON + '/'))) return;
      let d = a.slice(0, a.lastIndexOf('/'));
      const liste = [];
      while (d.length >= MAISON.length) { liste.unshift(d); d = d.slice(0, d.lastIndexOf('/')); }
      for (const x of liste) {
        let st;
        try { st = await super.stat(x); } catch (e) { return; }
        if ((Number(st.mode) & 0o100) === 0) throw refus();
      }
    }
    /* créer ou supprimer dans un dossier : il faut le droit w sur ce dossier */
    async __bmEcrireDans(dossier) {
      if (!this.__bmPret || proprietaire(dossier) !== 'maxime') return;
      let st;
      try { st = await super.stat(dossier); } catch (e) { return; }
      if ((Number(st.mode) & 0o200) === 0) throw refus();
    }
    async mkdir(p, o) {
      const a = this.resolvePath('/', p);
      if (this.__bmPret && !(await super.exists(a))) {
        if (interdit(a)) throw refus('mkdir', p);
        const parent = a.slice(0, a.lastIndexOf('/')) || '/';
        if (await super.exists(parent)) { await this.__bmTraverser(a); await this.__bmEcrireDans(parent); }
      }
      return super.mkdir(p, o);
    }
    async rm(p, o) {
      const a = this.resolvePath('/', p);
      if (this.__bmPret) {
        if (interdit(a)) throw refus('rm', p);
        if (await super.exists(a)) { await this.__bmTraverser(a); await this.__bmEcrireDans(a.slice(0, a.lastIndexOf('/')) || '/'); }
      }
      return super.rm(p, o);
    }
    async readdir(p) { await this.__bmLire(p, true); return super.readdir(p); }
    async readdirWithFileTypes(p) { await this.__bmLire(p, true); return super.readdirWithFileTypes(p); }
    async readFileBuffer(p) { await this.__bmLire(p, false); return super.readFileBuffer(p); }
    async cp(a, b, o) { await this.__bmLire(a, false); return super.cp(a, b, o); }
    /* lire un fichier ou un dossier : il faut le droit r (pour maxime chez lui ; /root est fermé) */
    async __bmLire(p, dossier) {
      if (!this.__bmPret) return;
      const a = this.resolvePath('/', p);
      if (a === '/root' || a.startsWith('/root/')) throw refus();
      let st;
      try { st = await super.stat(p); } catch (e) { return; }
      await this.__bmTraverser(a);
      if (dossier && !st.isDirectory) return;
      if (proprietaire(a) === 'maxime' && (Number(st.mode) & 0o400) === 0) throw refus();
    }
  };
  return FsUbuntu;
}

/* Ce que just-bash n'a pas et dont les scripts du cours se servent. */
function commandesEnPlus(defineCommand) {
  const ok = (stdout, stderr, exitCode) => ({ stdout: stdout || '', stderr: stderr || '', exitCode: exitCode || 0 });
  const fichiersDe = (args) => args.filter((a) => a === '-' || !a.startsWith('-'));
  return [
    // ls et umask : réécrits comme GNU (colonnes à l'écran, guillemets, ls -l), voir js/commandes.mjs
    defineCommand('ls', commandeLs()),
    defineCommand('umask', commandeUmask()),
    // zgrep : grep dans un fichier compressé par gzip
    defineCommand('zgrep', async (args, ctx) => {
      const q = (x) => "'" + String(x).replace(/'/g, "'\\''") + "'";
      const opts = [];
      let motif = null;
      const fichiers = [];
      for (const a of args) {
        if (motif === null && a.startsWith('-') && a !== '-') opts.push(a);
        else if (motif === null) motif = a;
        else fichiers.push(a);
      }
      if (motif === null) return ok('', 'Usage: zgrep [OPTION]... PATTERN [FILE]...\n', 2);
      if (!fichiers.length) return ctx.exec(`gzip -dc | grep ${opts.map(q).join(' ')} -- ${q(motif)}`, { cwd: ctx.cwd, stdin: ctx.stdin });
      let sortie = '', erreurs = '', code = 1;
      for (const f of fichiers) {
        const r = await ctx.exec(`gzip -dc -- ${q(f)} | grep ${opts.map(q).join(' ')} ${fichiers.length > 1 ? '--label=' + q(f) + ' -H' : ''} -- ${q(motif)}`, { cwd: ctx.cwd });
        sortie += r.stdout; erreurs += r.stderr;
        if (r.exitCode === 0) code = code === 2 ? 2 : 0; else if (r.exitCode > 1) code = 2;
      }
      return ok(sortie, erreurs, code);
    }),
    // tar : chargé seulement quand on s'en sert (vendor/tar.mjs, 300 Ko)
    defineCommand('tar', async (args, ctx) => {
      if (!TAR) TAR = (await import(new URL('../vendor/tar.mjs?v=3', import.meta.url).href)).tarCommand;
      return TAR.execute(args, ctx);
    }),
    // trap 'commandes' EXIT : lancées à la fin du script (fin normale ou exit), comme dans bash.
    // Les autres signaux (INT, TERM…) n'existent pas dans le bac à sable : acceptés sans effet.
    defineCommand('trap', async (args, ctx) => {
      const a = args[0] === '--' ? args.slice(1) : args;
      if (a.length === 0 || a[0] === '-p' || a[0] === '-l') {
        const t = ctx.env.__bmTrapExit;
        return ok(t ? `trap -- '${String(t).replace(/'/g, "'\\''")}' EXIT\n` : '');
      }
      if (a.length === 1) return ok('', 'bash: trap: usage: trap [-lp] [[arg] signal_spec ...]\n', 2);
      const signaux = a.slice(1).map((x) => x.toUpperCase().replace(/^SIG/, ''));
      if (signaux.includes('EXIT') || signaux.includes('0')) ctx.env.__bmTrapExit = a[0] === '-' || a[0] === '' ? undefined : a[0];
      return ok();
    }),
    // cmp : compare deux fichiers octet par octet
    defineCommand('cmp', async (args, ctx) => {
      const silencieux = args.some((a) => /^-[a-z]*s/.test(a) || a === '--silent' || a === '--quiet');
      const f = fichiersDe(args);
      if (f.length < 2) return ok('', `cmp: missing operand after '${f[0] || 'cmp'}'\n`, 2);
      const lire = async (x) => (x === '-' ? String(ctx.stdin || '') : ctx.fs.readFile(ctx.fs.resolvePath(ctx.cwd, x)));
      const t = [];
      for (const x of f.slice(0, 2)) {
        try { t.push(await lire(x)); } catch (e) { return ok('', `cmp: ${x}: No such file or directory\n`, 2); }
      }
      if (t[0] === t[1]) return ok();
      if (silencieux) return ok('', '', 1);
      let i = 0;
      while (i < t[0].length && i < t[1].length && t[0][i] === t[1][i]) i++;
      const ligne = t[0].slice(0, i).split('\n').length;
      if (i >= t[0].length || i >= t[1].length) {
        const court_ = i >= t[0].length ? f[0] : f[1];
        return ok('', `cmp: EOF on ${court_} after byte ${i}, line ${ligne - (t[0][i - 1] === '\n' ? 1 : 0)}\n`, 1);
      }
      return ok(`${f[0]} ${f[1]} differ: byte ${i + 1}, line ${ligne}\n`, '', 1);
    }),
    // mkfifo : un tube nommé n'existe pas ici ; on crée un lien vers /dev/null (ni fichier ordinaire, ni dossier)
    defineCommand('mkfifo', async (args, ctx) => {
      for (const x of fichiersDe(args)) {
        const p = ctx.fs.resolvePath(ctx.cwd, x);
        if (await ctx.fs.exists(p)) return ok('', `mkfifo: cannot create fifo '${x}': File exists\n`, 1);
        await ctx.fs.symlink('/dev/null', p);
      }
      return ok();
    }),
    // rmdir, avec --ignore-fail-on-non-empty et -p (absents de just-bash)
    defineCommand('rmdir', async (args, ctx) => {
      const ignorer = args.includes('--ignore-fail-on-non-empty');
      const parents = args.some((a) => a === '-p' || a === '--parents' || /^-[a-z]*p/.test(a));
      const bavard = args.some((a) => a === '-v' || a === '--verbose' || /^-[a-z]*v/.test(a));
      const noms = args.filter((a) => !a.startsWith('-'));
      if (!noms.length) return ok('', 'rmdir: missing operand\n', 1);
      let sortie = '', erreurs = '', code = 0;
      for (const nom of noms) {
        const suite = [nom];
        if (parents) { let d = nom.replace(/\/+$/, ''); while (d.includes('/')) { d = d.slice(0, d.lastIndexOf('/')); if (d) suite.push(d); } }
        for (const x of suite) {
          const p = ctx.fs.resolvePath(ctx.cwd, x);
          if (!(await ctx.fs.exists(p))) { erreurs += `rmdir: failed to remove '${x}': No such file or directory\n`; code = 1; break; }
          const st = await ctx.fs.stat(p);
          if (!st.isDirectory) { erreurs += `rmdir: failed to remove '${x}': Not a directory\n`; code = 1; break; }
          if ((await ctx.fs.readdir(p)).length) { if (!ignorer) { erreurs += `rmdir: failed to remove '${x}': Directory not empty\n`; code = 1; } break; }
          await ctx.fs.rm(p, { recursive: false });
          if (bavard) sortie += `rmdir: removing directory, '${x}'\n`;
        }
      }
      return ok(sortie, erreurs, code);
    }),
  ];
}

/* Quelques fichiers de /etc, comme sur une Ubuntu (des exercices les lisent). */
const ETC = {
  '/etc/passwd': 'root:x:0:0:root:/root:/bin/bash\ndaemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin\nbin:x:2:2:bin:/bin:/usr/sbin/nologin\nsys:x:3:3:sys:/dev:/usr/sbin/nologin\nsync:x:4:65534:sync:/bin:/bin/sync\ngames:x:5:60:games:/usr/games:/usr/sbin/nologin\nman:x:6:12:man:/var/cache/man:/usr/sbin/nologin\nlp:x:7:7:lp:/var/spool/lpd:/usr/sbin/nologin\nmail:x:8:8:mail:/var/mail:/usr/sbin/nologin\nnews:x:9:9:news:/var/spool/news:/usr/sbin/nologin\nuucp:x:10:10:uucp:/var/spool/uucp:/usr/sbin/nologin\nproxy:x:13:13:proxy:/bin:/usr/sbin/nologin\nwww-data:x:33:33:www-data:/var/www:/usr/sbin/nologin\nbackup:x:34:34:backup:/var/backups:/usr/sbin/nologin\nlist:x:38:38:Mailing List Manager:/var/list:/usr/sbin/nologin\nirc:x:39:39:ircd:/run/ircd:/usr/sbin/nologin\n_apt:x:42:65534::/nonexistent:/usr/sbin/nologin\nnobody:x:65534:65534:nobody:/nonexistent:/usr/sbin/nologin\nsystemd-network:x:998:998:systemd Network Management:/:/usr/sbin/nologin\nsystemd-timesync:x:996:996:systemd Time Synchronization:/:/usr/sbin/nologin\ndhcpcd:x:100:65534:DHCP Client Daemon,,,:/usr/lib/dhcpcd:/bin/false\nmessagebus:x:101:101::/nonexistent:/usr/sbin/nologin\nsyslog:x:102:102::/nonexistent:/usr/sbin/nologin\nsystemd-resolve:x:991:991:systemd Resolver:/:/usr/sbin/nologin\nuuidd:x:103:103::/run/uuidd:/usr/sbin/nologin\ntss:x:104:106:TPM software stack,,,:/var/lib/tpm:/bin/false\nlandscape:x:105:107::/var/lib/landscape:/usr/sbin/nologin\npolkitd:x:990:990:User for polkitd:/:/usr/sbin/nologin\nusbmux:x:106:46:usbmux daemon,,,:/var/lib/usbmux:/usr/sbin/nologin\ntcpdump:x:107:108::/nonexistent:/usr/sbin/nologin\nmaxime:x:1000:1000:,,,:/home/maxime:/bin/bash\n',
  '/etc/group': 'root:x:0:\ndaemon:x:1:\nbin:x:2:\nsys:x:3:\nadm:x:4:syslog,maxime\nsudo:x:27:maxime\nwww-data:x:33:\nusers:x:100:\nnogroup:x:65534:\nmaxime:x:1000:\n',
  '/etc/hostname': 'ubuntu\n',
  '/etc/environment': 'PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games:/usr/local/games:/snap/bin"\n',
  '/etc/hosts': '127.0.0.1\tlocalhost\n127.0.1.1\tubuntu\n\n::1\tip6-localhost ip6-loopback\n',
  '/etc/host.conf': 'multi on\n',
  '/etc/shells': '# /etc/shells: valid login shells\n/bin/sh\n/bin/bash\n/usr/bin/bash\n/bin/dash\n',
};

/* Lance une commande (ou un script) dans un bac à sable neuf.
   opts : { commande, entree, cwd, env, executables: [chemins], sansAttente,
            fichiers: {chemin: texte}, dossiers: [chemins], modes: {chemin: '644'},
            dates: {chemin: ms}, liens: {chemin: cible}, binaires: {chemin: base64} }
   (un « état » renvoyé par executer ou instantane peut être donné tel quel : executer({ ...etat, commande }))
   Renvoie { sortie, erreurs, code, ms, arrete } et le nouvel état : fichiers, dossiers, modes, dates, liens, binaires */
export async function executer(opts) {
  const { Bash, defineCommand } = await charger();
  const fichiers = Object.assign({}, ETC);
  for (const [p, t] of Object.entries(opts.fichiers || {})) fichiers[chemin(p)] = t;
  // /dev/zero (head -c 1024 /dev/zero > f) : 1 Mio de zéros, seulement si quelqu'un s'en sert
  const zeros = (opts.commande || '').includes('/dev/zero') || Object.values(opts.fichiers || {}).some((t) => typeof t === 'string' && t.includes('/dev/zero'));
  const { InMemoryFs } = await charger();
  globalThis.__bmUmask = 0o022;
  globalThis.__bmGraine = 20261202;   // $RANDOM : la même suite à chaque lancement (voir injecter.js)
  globalThis.__bmDernier = 0;
  globalThis.__bmGraineTmp = 1;      // mktemp : les mêmes noms à chaque lancement
  const Fs = classeFs(InMemoryFs);
  const fsU = new Fs(fichiers);
  const bash = new Bash({
    fs: fsU,
    cwd: opts.cwd ? chemin(opts.cwd) : MAISON,
    env: Object.assign({ HOME: MAISON, USER: 'maxime', LOGNAME: 'maxime', LANG: 'C.UTF-8', SHELL: '/bin/bash', PATH: PATH_UBUNTU, 0: '-bash' }, opts.env || {}),
    executionLimits: LIMITES,
    sleep: opts.sansAttente ? () => Promise.resolve() : (ms) => new Promise((ok) => setTimeout(ok, Math.min(ms, 1500))),
    customCommands: commandesEnPlus(defineCommand),
  });
  try { bash.state.exportedVars.delete('0'); } catch (e) { /* rien */ }
  // un terminal interactif : les alias marchent (un script lancé par bash, non)
  if (opts.alias !== false) { try { bash.state.shoptOptions.expand_aliases = true; } catch (e) { /* rien */ } }
  const fs = bash.fs;
  await fs.mkdir('/tmp', { recursive: true });   // pour mktemp
  try { await fs.chmod('/tmp', 0o1777); } catch (e) { /* rien */ }
  await fs.mkdir('/root', { recursive: true });
  try { await fs.chmod('/root', 0o700); } catch (e) { /* rien */ }
  for (const d of ['/dev/null', '/dev/zero']) { try { await fs.chmod(d, 0o666); } catch (e) { /* rien */ } }
  if (zeros) await fs.writeFile('/dev/zero', ZEROS || (ZEROS = '\0'.repeat(1 << 20)));
  for (const d of opts.dossiers || []) await fs.mkdir(chemin(d), { recursive: true });
  for (const [p, b] of Object.entries(opts.binaires || {})) {
    try { await fs.mkdir(parent(chemin(p)), { recursive: true }); await fs.writeFile(chemin(p), deBase64(b)); } catch (e) { /* rien */ }
  }
  for (const [p, cible] of Object.entries(opts.liens || {})) {
    try { await fs.mkdir(parent(chemin(p)), { recursive: true }); await fs.symlink(cible, chemin(p)); } catch (e) { /* rien */ }
  }
  for (const [p, m] of Object.entries(opts.modes || {})) {
    if (opts.liens && p in opts.liens) continue;
    try { await fs.chmod(chemin(p), parseInt(m, 8)); } catch (e) { /* rien */ }
  }
  for (const p of opts.executables || []) {
    try { await fs.chmod(chemin(p), 0o755); } catch (e) { /* fichier absent : rien */ }
  }
  for (const [p, t] of Object.entries(opts.dates || {})) {
    if (opts.liens && p in opts.liens) continue;
    try { const d = new Date(t); await fs.utimes(chemin(p), d, new Date(t)); } catch (e) { /* rien */ }
  }
  fsU.__bmPret = true;
  globalThis.__bmUmask = 0o022;
  const t0 = Date.now();
  let r;
  try {
    r = await bash.exec(opts.commande, { stdin: opts.entree || '', rawScript: true });
  } catch (e) {
    r = { stdout: '', stderr: 'bash: ' + (e && e.message ? e.message : String(e)) + '\n', exitCode: 1 };
  }
  const ms = Date.now() - t0;
  fsU.__bmPret = false;   // l'instantané lit tout, même ce que maxime n'a pas le droit de lire
  const etat = await instantane(bash);
  const arrete = /too many (commands|iterations)|maximum call depth|executionLimits/i.test(r.stderr || '');
  return Object.assign({ sortie: r.stdout || '', erreurs: r.stderr || '', code: r.exitCode, ms, arrete }, etat);
}

function parent(p) { const i = p.lastIndexOf('/'); return i > 0 ? p.slice(0, i) : '/'; }
const DECODEUR = new TextDecoder('utf-8', { fatal: true });
function enBase64(octets) {
  let s = '';
  for (let i = 0; i < octets.length; i += 0x8000) s += String.fromCharCode.apply(null, octets.subarray(i, i + 0x8000));
  return btoa(s);
}
function deBase64(b) {
  const s = atob(b);
  const o = new Uint8Array(s.length);
  for (let i = 0; i < s.length; i++) o[i] = s.charCodeAt(i);
  return o;
}

/* Tout le bac à sable après l'exécution (hors dossiers du système) : le contenu des fichiers (texte, ou base64
   pour les archives), les dossiers, les droits, les dates et les liens symboliques. */
export async function instantane(bash) {
  const fichiers = {};
  const binaires = {};
  const dossiers = [];
  const modes = {};
  const dates = {};
  const liens = {};
  const tous = bash.fs.getAllPaths ? bash.fs.getAllPaths() : [];
  for (const p of tous) {
    if (systeme(p)) continue;
    try {
      const st = await bash.fs.lstat(p);
      if (st.isSymbolicLink) { liens[p] = await bash.fs.readlink(p); continue; }
      if (st.isDirectory) dossiers.push(p);
      else if (st.isFile) {
        const octets = await bash.fs.readFileBuffer(p);
        try { fichiers[p] = DECODEUR.decode(octets); } catch (e) { binaires[p] = enBase64(octets); }
      }
      if (st.mode != null) modes[p] = (st.mode & 0o777).toString(8);
      if (st.mtime) dates[p] = new Date(st.mtime).getTime();
    } catch (e) { /* rien */ }
  }
  dossiers.sort();
  return { fichiers, dossiers, modes, dates, liens, binaires };
}

/* Pour l'affichage : un chemin relatif à la maison. */
export function court(p) {
  if (p === MAISON) return '~';
  return p.startsWith(MAISON + '/') ? p.slice(MAISON.length + 1) : p;
}

const MOT_LEXEME = { FI: 'fi', DONE: 'done', ESAC: 'esac', THEN: 'then', DO: 'do', ELSE: 'else', ELIF: 'elif', RPAREN: ')', SEMI_SEMI: ';;' };

/* Vérifie la syntaxe d'un script sans le lancer : il est placé dans une fonction jamais appelée,
   que bash lit en entier. Renvoie { ok, erreurs } avec les numéros de ligne du script. */
export async function syntaxe(code) {
  const { Bash } = await charger();
  const bash = new Bash({ cwd: MAISON, executionLimits: LIMITES });
  const r = await bash.exec('__bm_syntaxe() {\n' + code + '\n}', { rawScript: true });
  const err = r.stderr || '';
  if (r.exitCode === 0 || !/syntax|unexpected EOF/i.test(err)) return { ok: true, erreurs: '' };
  const corrige = err
    .replace(/Parse error at (\d+):(\d+)/g, (_, l, c) => `Parse error at ${Math.max(1, +l - 1)}:${c}`)
    .replace(/line (\d+):/g, (_, l) => `line ${Math.max(1, +l - 1)}:`)
    // ce que la fonction ajoutée change aux messages : son « } » final, c'est la fin du script
    .replace(/Expected (\w+), got RBRACE/g, (m, x) => (x === 'RBRACE' ? m : `Expected ${x}, got EOF`))
    .replace(/Expected RBRACE, got (\w+)/g, (_, x) => `syntax error near unexpected token \`${MOT_LEXEME[x] || x.toLowerCase()}'`);
  return { ok: false, erreurs: corrige };
}
