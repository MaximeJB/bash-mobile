// ---- bash-mobile : tar qui se comporte comme GNU tar 1.35 (Ubuntu) ----
// Ajouté en tête de vendor/tar.mjs par retouches_tar.py. __bmX donne accès aux fonctions du code minifié de
// just-bash 3.6.1 (lecture, écriture, décompression…) : retouches_tar.py les retrouve par leur forme et le remplit.
const __bmFin = 'tar: Exiting with failure status due to previous errors\n';
const __bmIrrec = 'tar: Error is not recoverable: exiting now\n';
const __bmEssai = "Try 'tar --help' or 'tar --usage' for more information.\n";
const __bmSlash = "tar: Removing leading `/' from member names\n";
function __bmBourrer(a) {
  const t = Math.ceil(a.length / 10240) * 10240;
  if (t === a.length) return a;
  const b = new Uint8Array(t);
  b.set(a);
  return b;
}
function __bmTarMasque() { return globalThis.__bmUmask ?? 18; }
function __bmOt(opt) {
  const m = opt.startsWith('--') ? `tar: unrecognized option '${opt}'\n` : `tar: invalid option -- '${opt.replace(/^-/, '')}'\n`;
  return { stdout: '', stderr: m + __bmEssai, exitCode: 64 };
}
// gzip coupé : combien d'octets on a pu décompresser avant la coupure
async function __bmGunzipPartiel(data) {
  let n = 0;
  try {
    const rd = new ReadableStream({ start(c) { c.enqueue(data); c.close(); } }).pipeThrough(new DecompressionStream('gzip')).getReader();
    for (;;) { const { done, value } = await rd.read(); if (done) break; n += value.length; }
  } catch (e) { /* coupé */ }
  return n;
}
// un message d'erreur système à la façon de GNU tar
function __bmTarMsg(nom, err, verbe) {
  const m = String((err && (err.code || '')) + ' ' + ((err && err.message) || err || ''));
  if (/ENOENT|no such file/i.test(m)) return `tar: ${nom}: ${verbe || 'Cannot stat'}: No such file or directory`;
  if (/EACCES|EPERM|permission denied/i.test(m)) return `tar: ${nom}: ${verbe && verbe !== 'Cannot stat' ? verbe : 'Cannot open'}: Permission denied`;
  if (/EEXIST/i.test(m)) return `tar: ${nom}: Cannot open: File exists`;
  if (/ENOTDIR|not a directory/i.test(m)) return `tar: ${nom}: ${verbe || 'Cannot open'}: Not a directory`;
  if (/EISDIR/i.test(m)) return `tar: ${nom}: ${verbe || 'Cannot open'}: Is a directory`;
  return `tar: ${nom}: ${(err && err.message) || m.trim()}`;
}
function __bmTarRefusLecture(r, e) {
  return (!e.file || e.file === '-') && !r.stdinProvided
    ? { stdout: '', stderr: 'tar: Refusing to read archive contents from terminal (missing -f option?)\n' + __bmIrrec, exitCode: 2 }
    : null;
}
function __bmTarDate(d) {
  const x = new Date(d);
  const p = (n) => String(n).padStart(2, '0');
  return `${x.getFullYear()}-${p(x.getMonth() + 1)}-${p(x.getDate())} ${p(x.getHours())}:${p(x.getMinutes())}`;
}
function __bmTarEgal(a, b) {
  if (!a || !b || a.length !== b.length) return false;
  for (let i = 0; i < a.length; i++) if (a[i] !== b[i]) return false;
  return true;
}
function __bmTarMotif(nom, motifs, e) {
  const n = nom.replace(/\/+$/, '');
  for (const m of motifs) {
    const mm = m.replace(/\/+$/, '') || m;
    if (e.wildcards ? (__bmX.De(nom, m) || __bmX.De(n, m) || nom.startsWith(mm + '/')) : (n === mm || nom.startsWith(mm + '/'))) return m;
  }
  return null;
}
function __bmTarNonTrouves(motifs, trouves) {
  return motifs.filter((m) => !trouves.has(m)).map((m) => `tar: ${m}: Not found in archive`);
}
function __bmTarCopie(g) {
  return { name: g.name, content: g.content, mode: g.mode, mtime: g.mtime, isDirectory: g.type === 'directory',
    isSymlink: g.type === 'symlink', linkTarget: g.linkTarget, uid: g.uid, gid: g.gid, uname: g.uname, gname: g.gname };
}
// lit l'archive (fichier ou entrée standard), la décompresse si besoin ; les erreurs ont le texte de GNU tar
async function __bmTarLire(r, e) {
  let data;
  if (e.file && e.file !== '-') {
    try { data = await r.fs.readFileBuffer(r.fs.resolvePath(r.cwd, e.file)); }
    catch (x) { return { err: { stdout: '', stderr: __bmTarMsg(e.file, x, 'Cannot open') + '\n' + __bmIrrec, exitCode: 2 } }; }
  } else data = Uint8Array.from(r.stdin || '', (c) => c.charCodeAt(0));
  if (data.length === 0) return { entries: [] };
  const gz = __bmX.r2(data), bz = __bmX.i2(data), xz = __bmX.n2(data), zs = __bmX.o2(data);
  if (e.gzip && !gz) return { err: { stdout: '', stderr: 'gzip: stdin: not in gzip format\ntar: Child returned status 1\n' + __bmIrrec, exitCode: 2 } };
  if (e.bzip2 && !bz) return { err: { stdout: '', stderr: 'bzip2: (stdin) is not a bzip2 file.\ntar: Child returned status 2\n' + __bmIrrec, exitCode: 2 } };
  let n;
  try {
    n = gz ? await __bmX.t2(data, __bmX.t1(r)) : bz ? await __bmX.s2(data, __bmX.t1(r)) : xz ? await __bmX.a2(data, __bmX.t1(r)) : zs ? await __bmX.l2(data, __bmX.t1(r)) : await __bmX.M1(data, __bmX.t1(r));
  } catch (x) { n = { error: 'Decompression failed: ' + ((x && x.message) || x) }; }
  if (n.error) {
    let m;
    if ((gz || bz) && /Decompression failed|unexpected end|incorrect|invalid/i.test(n.error)) {
      m = gz ? '\ngzip: stdin: unexpected end of file\n' + ((await __bmGunzipPartiel(data)) >= 512 ? 'tar: Unexpected EOF in archive\n' : 'tar: Child returned status 1\n') + __bmIrrec
        : '\nbzip2: Compressed file ends unexpectedly;\n\tperhaps it is corrupted?  *Possible* reason follows.\nbzip2: Inappropriate ioctl for device\n\tInput file = (stdin), output file = (stdout)\n\nIt is possible that the compressed file(s) have become corrupted.\nYou can use the -tvv option to test integrity of such files.\n\nYou can use the `bzip2recover\' program to attempt to recover\ndata from undamaged sections of corrupted files.\n\ntar: Unexpected EOF in archive\ntar: Child returned status 2\n' + __bmIrrec;
    } else if (/Invalid tar archive format/.test(n.error)) {
      m = !gz && !bz && data.length > 512 && data.length % 512 !== 0
        ? 'tar: Unexpected EOF in archive\n' + __bmIrrec
        : 'tar: This does not look like a tar archive\n' + __bmFin;
    } else m = `tar: ${n.error}\n`;
    return { err: { stdout: '', stderr: m, exitCode: 2 } };
  }
  return { entries: n.entries };
}
// les entrées à archiver (création, ajout), avec le propriétaire, sans le « / » de tête
async function __bmTarEntrees(r, base, noms, e, archive) {
  const entrees = [], erreurs = [], avert = [];
  let slash = false;
  for (const brut of noms) {
    if (__bmX.s1(r)) return null;
    const nom = brut.length > 1 ? brut.replace(/\/+$/, '') : brut;
    const { entries, errors } = await __bmX.Pe(r, base, nom, e.exclude);
    erreurs.push(...errors);
    for (const x of entries) {
      const chemin = r.fs.resolvePath(base, x.name);
      if (archive && chemin === archive) { avert.push(`tar: ${x.name.replace(/^\/+/, '')}: file is the archive; not dumped`); continue; }
      x.__chemin = chemin;
      const proprio = globalThis.__bmProprio ? globalThis.__bmProprio(chemin) : 'maxime';
      x.uid = x.gid = proprio === 'root' ? 0 : 1000;
      x.uname = x.gname = proprio;
      if (x.mode != null) x.mode &= 4095;
      if (!e.absoluteNames && x.name.startsWith('/')) {
        slash = true;
        x.name = x.name.replace(/^\/+/, '');
        if (!x.name) continue;
      }
      entrees.push(x);
    }
  }
  return { entrees, erreurs, avert, slash };
}
function __bmTarMessages(res, extra) {
  let err = (res.slash ? __bmSlash : '') + res.avert.map((l) => l + '\n').join('') + res.erreurs.map((l) => l + '\n').join('') + (extra || '');
  if (res.erreurs.length) err += __bmFin;
  return err;
}
async function __bmTarRetirer(r, entrees) {
  for (const x of [...entrees].reverse()) {
    try {
      if (x.isDirectory) { if ((await r.fs.readdir(x.__chemin)).length === 0) await r.fs.rm(x.__chemin, { recursive: true }); }
      else await r.fs.rm(x.__chemin);
    } catch (err) { /* GNU tar laisse ce qu'il ne peut pas retirer */ }
  }
}
async function __bmTarCreer(r, e, t) {
  const vers = e.file && e.file !== '-' ? r.fs.resolvePath(r.cwd, e.file) : null;
  if (!vers && globalThis.__bmTermNow && globalThis.__bmTermNow())
    return { stdout: '', stderr: 'tar: Refusing to write archive contents to terminal (missing -f option?)\n' + __bmIrrec, exitCode: 2 };
  if (t.length === 0) return { stdout: '', stderr: 'tar: Cowardly refusing to create an empty archive\n' + __bmEssai, exitCode: 2 };
  if (vers) {
    try { await r.fs.writeFile(vers, new Uint8Array(0)); }
    catch (x) { return { stdout: '', stderr: __bmTarMsg(e.file, x, 'Cannot open') + '\n' + __bmIrrec, exitCode: 2 }; }
  }
  const base = e.directory ? r.fs.resolvePath(r.cwd, e.directory) : r.cwd;
  const res = await __bmTarEntrees(r, base, t, e, vers);
  if (!res) return __bmX._1();
  let donnees;
  try {
    donnees = e.gzip ? await __bmX.Mn(res.entrees, __bmX.t1(r)) : e.bzip2 ? await __bmX.Gn(res.entrees, __bmX.t1(r)) : e.xz ? await __bmX.jn(res.entrees, __bmX.t1(r))
      : e.zstd ? await __bmX.qn(res.entrees, __bmX.t1(r)) : await __bmX.W1(res.entrees, __bmX.t1(r));
  } catch (x) {
    return { stdout: '', stderr: `tar: error creating archive: ${(x && x.message) || 'unknown error'}\n`, exitCode: 2 };
  }
  const liste = e.verbose ? res.entrees.map((x) => x.name + (x.isDirectory ? '/' : '') + '\n').join('') : '';
  const code = res.erreurs.length ? 2 : 0;
  if (vers) {
    try { await r.fs.writeFile(vers, donnees); }
    catch (x) { return { stdout: liste, stderr: __bmTarMsg(e.file, x, 'Cannot write') + '\n' + __bmIrrec, exitCode: 2 }; }
    if (e.removeFiles) await __bmTarRetirer(r, res.entrees);
    return { stdout: liste, stderr: __bmTarMessages(res), exitCode: code };
  }
  const brut = __bmX.B.Buffer.from(donnees).toString('latin1');
  return { stdout: brut, stderr: liste + __bmTarMessages(res), exitCode: code, stdoutKind: brut.length > 0 ? 'bytes' : 'text' };
}
async function __bmTarAjouter(r, e, t) {
  if (!e.file || e.file === '-') return { stdout: '', stderr: "tar: Options '-Aru' are incompatible with '-f -'\n" + __bmEssai, exitCode: 2 };
  const vers = r.fs.resolvePath(r.cwd, e.file);
  let anciennes = [];
  let data = null;
  try { data = await r.fs.readFileBuffer(vers); } catch (x) { data = null; }
  if (data && data.length) {
    if (__bmX.r2(data) || __bmX.i2(data) || __bmX.n2(data) || __bmX.o2(data)) return { stdout: '', stderr: 'tar: This does not look like a tar archive\n' + __bmFin, exitCode: 2 };
    const n = await __bmX.M1(data, __bmX.t1(r));
    if (n.error) return { stdout: '', stderr: (data.length % 512 ? 'tar: Unexpected EOF in archive\n' + __bmIrrec : 'tar: This does not look like a tar archive\n' + __bmFin), exitCode: 2 };
    anciennes = n.entries.map(__bmTarCopie);
  }
  const base = e.directory ? r.fs.resolvePath(r.cwd, e.directory) : r.cwd;
  const res = await __bmTarEntrees(r, base, t, e, vers);
  if (!res) return __bmX._1();
  let donnees;
  try { donnees = await __bmX.W1([...anciennes, ...res.entrees], __bmX.t1(r)); }
  catch (x) { return { stdout: '', stderr: `tar: error creating archive: ${(x && x.message) || 'unknown error'}\n`, exitCode: 2 }; }
  try { await r.fs.writeFile(vers, donnees); }
  catch (x) { return { stdout: '', stderr: __bmTarMsg(e.file, x, 'Cannot open') + '\n' + __bmIrrec, exitCode: 2 }; }
  if (e.removeFiles) await __bmTarRetirer(r, res.entrees);
  const liste = e.verbose ? res.entrees.map((x) => x.name + (x.isDirectory ? '/' : '') + '\n').join('') : '';
  return { stdout: liste, stderr: __bmTarMessages(res), exitCode: res.erreurs.length ? 2 : 0 };
}
async function __bmTarExtraire(r, e, t) {
  const refus = __bmTarRefusLecture(r, e);
  if (refus) return refus;
  const lu = await __bmTarLire(r, e);
  if (lu.err) return lu.err;
  const base = e.directory ? r.fs.resolvePath(r.cwd, e.directory) : r.cwd;
  if (e.directory && !e.toStdout) {
    let st = null;
    try { st = await r.fs.stat(base); } catch (x) { st = null; }
    if (!st || !st.isDirectory)
      return { stdout: '', stderr: `tar: ${e.directory}: Cannot open: ${st ? 'Not a directory' : 'No such file or directory'}\n` + __bmIrrec, exitCode: 2 };
  }
  const motifs = (e.absoluteNames ? t : t.map((b) => b.replace(/^\/+/, ''))).filter((b) => b.length > 0);
  const trouves = new Set(), erreurs = [], dossiers = [];
  const masque = e.preserve ? 0 : __bmTarMasque();
  let liste = '', contenu = '', slash = false;
  for (const b of lu.entries) {
    if (__bmX.s1(r)) return __bmX._1();
    let R = __bmX.c2(b.name, e.strip);
    if (!R) continue;
    if (!e.absoluteNames && R.startsWith('/')) { slash = true; R = R.replace(/^\/+/, ''); if (!R) continue; }
    if (!e.absoluteNames && __bmX.u2(R)) { erreurs.push(`tar: ${R}: Member name contains '..'`); continue; }
    if (motifs.length) { const m = __bmTarMotif(R, motifs, e); if (!m) continue; trouves.add(m); }
    if (__bmX.gt(R, e.exclude)) continue;
    const J = R.replace(/\/+$/, '');
    const P = r.fs.resolvePath(base, J);
    const mode = (b.mode ?? (b.type === 'directory' ? 493 : 420)) & 4095;
    try {
      if (b.type === 'directory') {
        if (e.verbose) liste += J + '/\n';
        if (e.toStdout) continue;
        await r.fs.mkdir(P, { recursive: true });
        dossiers.push([P, mode, b.mtime]);
        continue;
      }
      if (b.type !== 'file' && b.type !== 'symlink') continue;
      if (e.toStdout) {
        if (b.type === 'file') contenu += new TextDecoder().decode(b.content);
        if (e.verbose) liste += R + '\n';
        continue;
      }
      let existe = null;
      try { existe = await r.fs.lstat(P); } catch (x) { existe = null; }
      if (existe && e.keepOldFiles && !existe.isDirectory) { erreurs.push(`tar: ${R}: Cannot open: File exists`); continue; }
      if (existe && e.skipOld) continue;
      if (existe && existe.isDirectory) { erreurs.push(`tar: ${R}: Cannot open: Is a directory`); continue; }
      const H = P.substring(0, P.lastIndexOf('/'));
      if (H) { try { await r.fs.mkdir(H, { recursive: true }); } catch (x) { /* l'erreur viendra à l'écriture */ } }
      if (b.type === 'symlink') {
        if (existe) await r.fs.rm(P);
        await r.fs.symlink(b.linkTarget || '', P);
      } else {
        if (existe && existe.isSymbolicLink) await r.fs.rm(P);
        await r.fs.writeFile(P, b.content);
        await r.fs.chmod(P, mode & ~masque);
        if (!e.touch && b.mtime) await r.fs.utimes(P, new Date(b.mtime), new Date(b.mtime));
      }
      if (e.verbose) liste += R + '\n';
    } catch (x) {
      erreurs.push(__bmTarMsg(R, x, 'Cannot open'));
    }
  }
  for (const [P, mode, mt] of dossiers.reverse()) {
    try { await r.fs.chmod(P, mode & ~masque); if (!e.touch && mt) await r.fs.utimes(P, new Date(mt), new Date(mt)); } catch (x) { /* rien */ }
  }
  erreurs.push(...__bmTarNonTrouves(motifs, trouves));
  let err = (slash ? __bmSlash : '') + erreurs.map((l) => l + '\n').join('');
  if (erreurs.length) err += __bmFin;
  return e.toStdout
    ? { stdout: contenu, stderr: liste + err, exitCode: erreurs.length ? 2 : 0 }
    : { stdout: liste, stderr: err, exitCode: erreurs.length ? 2 : 0 };
}
async function __bmTarLister(r, e, t) {
  const refus = __bmTarRefusLecture(r, e);
  if (refus) return refus;
  const lu = await __bmTarLire(r, e);
  if (lu.err) return lu.err;
  const motifs = t.filter((b) => b.length > 0);
  const trouves = new Set();
  let sortie = '', larg = 19;
  for (const p of lu.entries) {
    if (__bmX.s1(r)) return __bmX._1();
    const f = __bmX.c2(p.name, e.strip);
    if (!f) continue;
    if (motifs.length) { const m = __bmTarMotif(f, motifs, e); if (!m) continue; trouves.add(m); }
    if (__bmX.gt(f, e.exclude)) continue;
    if (!e.verbose) { sortie += f + '\n'; continue; }
    const dos = p.type === 'directory';
    let modes = __bmX.jt((p.mode ?? 0) & 4095, dos);
    if (p.type === 'symlink') modes = 'l' + modes.slice(1);
    const u = p.uname || (p.uid === 0 ? 'root' : String(p.uid ?? 0));
    const g = p.gname || (p.gid === 0 ? 'root' : String(p.gid ?? 0));
    const taille = String(dos || p.type === 'symlink' ? 0 : (p.size ?? 0));
    const pad = u.length + 1 + g.length + taille.length;
    if (pad > larg) larg = pad;
    let l = `${modes} ${u}/${g} ${taille.padStart(larg - pad + taille.length)} ${__bmTarDate(p.mtime)} ${f}`;
    if (p.type === 'symlink' && p.linkTarget) l += ` -> ${p.linkTarget}`;
    if (p.type === 'hardlink' && p.linkTarget) l += ` link to ${p.linkTarget}`;
    sortie += l + '\n';
  }
  const erreurs = __bmTarNonTrouves(motifs, trouves);
  return { stdout: sortie, stderr: erreurs.length ? erreurs.map((l) => l + '\n').join('') + __bmFin : '', exitCode: erreurs.length ? 2 : 0 };
}
async function __bmTarSupprimer(r, e, t) {
  if (!e.file || e.file === '-') return { stdout: '', stderr: "tar: --delete : donne l'archive avec -f (l'app ne lit pas l'archive sur l'entrée standard)\n", exitCode: 2 };
  const vers = r.fs.resolvePath(r.cwd, e.file);
  let data;
  try { data = await r.fs.readFileBuffer(vers); }
  catch (x) { return { stdout: '', stderr: __bmTarMsg(e.file, x, 'Cannot open') + '\n' + __bmIrrec, exitCode: 2 }; }
  if (__bmX.r2(data) || __bmX.i2(data) || __bmX.n2(data) || __bmX.o2(data)) return { stdout: '', stderr: 'tar: This does not look like a tar archive\n' + __bmFin, exitCode: 2 };
  const n = data.length ? await __bmX.M1(data, __bmX.t1(r)) : { entries: [] };
  if (n.error) return { stdout: '', stderr: (data.length % 512 ? 'tar: Unexpected EOF in archive\n' + __bmIrrec : 'tar: This does not look like a tar archive\n' + __bmFin), exitCode: 2 };
  const motifs = t.filter((b) => b.length > 0);
  if (!motifs.length) return { stdout: '', stderr: '', exitCode: 0 };
  const trouves = new Set(), garde = [];
  for (const g of n.entries) {
    const m = __bmTarMotif(g.name, motifs, e);
    if (m) { trouves.add(m); continue; }
    garde.push(__bmTarCopie(g));
  }
  try { await r.fs.writeFile(vers, await __bmX.W1(garde, __bmX.t1(r))); }
  catch (x) { return { stdout: '', stderr: __bmTarMsg(e.file, x, 'Cannot open') + '\n' + __bmIrrec, exitCode: 2 }; }
  const erreurs = __bmTarNonTrouves(motifs, trouves);
  return { stdout: '', stderr: erreurs.length ? erreurs.map((l) => l + '\n').join('') + __bmFin : '', exitCode: erreurs.length ? 2 : 0 };
}
async function __bmTarComparer(r, e, t) {
  const refus = __bmTarRefusLecture(r, e);
  if (refus) return refus;
  const lu = await __bmTarLire(r, e);
  if (lu.err) return lu.err;
  const base = e.directory ? r.fs.resolvePath(r.cwd, e.directory) : r.cwd;
  const motifs = t.filter((b) => b.length > 0);
  const trouves = new Set(), erreurs = [], avert = [];
  let sortie = '', difference = false;
  const dire = (R, m) => { sortie += `${R}: ${m}\n`; difference = true; };
  for (const b of lu.entries) {
    let R = __bmX.c2(b.name, e.strip);
    if (!R) continue;
    R = R.replace(/^\/+/, '');
    if (motifs.length) { const m = __bmTarMotif(R, motifs, e); if (!m) continue; trouves.add(m); }
    const J = R.replace(/\/+$/, '');
    const P = r.fs.resolvePath(base, J);
    if (e.verbose) sortie += R + '\n';
    let st;
    try { st = await r.fs.lstat(P); }
    catch (x) { avert.push(`tar: ${J}: Warning: Cannot stat: No such file or directory`); difference = true; continue; }
    const modeA = (b.mode ?? 0) & 4095, modeF = (st.mode ?? 0) & 4095;
    if (b.type === 'directory') {
      if (!st.isDirectory) dire(J, 'File type differs');
      else if (modeA !== modeF) dire(J, 'Mode differs');
      continue;
    }
    if (b.type === 'symlink') {
      if (!st.isSymbolicLink) dire(J, 'File type differs');
      else { let c = ''; try { c = await r.fs.readlink(P); } catch (x) { c = ''; } if (c !== b.linkTarget) dire(J, 'Symlink differs'); }
      continue;
    }
    if (b.type !== 'file') continue;
    if (!st.isFile) { dire(J, 'File type differs'); continue; }
    if (modeA !== modeF) dire(J, 'Mode differs');
    if (Math.floor(new Date(b.mtime).getTime() / 1000) !== Math.floor(new Date(st.mtime).getTime() / 1000)) dire(J, 'Mod time differs');
    if ((st.size ?? -1) !== b.size) { dire(J, 'Size differs'); continue; }
    let c;
    try { c = await r.fs.readFileBuffer(P); } catch (x) { erreurs.push(__bmTarMsg(J, x, 'Cannot open')); continue; }
    if (!__bmTarEgal(c, b.content)) dire(J, 'Contents differ');
  }
  erreurs.push(...__bmTarNonTrouves(motifs, trouves));
  let err = avert.map((l) => l + '\n').join('') + erreurs.map((l) => l + '\n').join('');
  if (erreurs.length) err += __bmFin;
  return { stdout: sortie, stderr: err, exitCode: erreurs.length ? 2 : difference ? 1 : 0 };
}
// ---- fin des ajouts bash-mobile ----
