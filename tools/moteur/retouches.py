#!/usr/bin/env python3
"""Les retouches apportées à just-bash (dist/bundle/browser.js) avant l'empaquetage, pour qu'il se comporte
comme le bash d'Ubuntu 24.04 sur ce dont les exercices ont besoin. Chaque retouche vérifie qu'elle s'applique
exactement là où prévu (assert) : une autre version de just-bash ferait échouer la construction au lieu de
produire un moteur faux. Lancé par construire.sh."""
import re, sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
# 0. liens symboliques : ls -l montre le lien lui-même (lrwxrwxrwx … nom -> cible), même cassé ; rm enlève le lien
m0 = re.search(r'let (\w+)=await t\.fs\.stat\((\w+)\),(\w+)=\1\.isDirectory\?"drwxr-xr-x":"-rw-r--r--"', s)
assert m0, 'ls dossier lstat'
st0, ch0 = m0.group(1), m0.group(2)
s = s[:m0.start()] + m0.group(0).replace('await t.fs.stat(', 'await t.fs.lstat(', 1) + s[m0.end():]
fen = s[m0.start():m0.start() + 600]
m0b = re.search(r'\$\{(\w+)\}\$\{(\w+)\}\n`\}', fen)
assert m0b, 'ls dossier fleche'
fen2 = fen[:m0b.start()] + m0b.group(0)[:-3] + '${%s.isSymbolicLink?" -> "+await t.fs.readlink(%s):""}\n`}' % (st0, ch0) + fen[m0b.end():]
s = s[:m0.start()] + fen2 + s[m0.start() + 600:]
m0c = re.search(r'let (\w+)=await t\.fs\.stat\((\w+)\);if\(!\1\.isDirectory\)\{let (\w+)=(\w+)\?io\(await t\.fs\.lstat\(\2\)\):"";if\((\w+)\)\{', s)
if not m0c:
    m0c = re.search(r'let (\w+)=await t\.fs\.stat\((\w+)\);if\(!\1\.isDirectory\)\{let (\w+)=(\w+)\?\w+\(await t\.fs\.lstat\(\2\)\):"";if\((\w+)\)\{', s)
assert m0c, 'ls fichier'
w0, y0, P0, L0 = m0c.group(1), m0c.group(2), m0c.group(3), m0c.group(5)
avant = 'let %s=await t.fs.stat(%s);' % (w0, y0)
apres = ('let %(w)s=await t.fs.stat(%(y)s).catch(async x0=>{let k0=await t.fs.lstat(%(y)s).catch(()=>null);if(k0&&k0.isSymbolicLink)return k0;throw x0});'
         'if(%(L)s&&!%(w)s.isSymbolicLink&&!String(e).endsWith("/")){let k1=await t.fs.lstat(%(y)s).catch(()=>null);k1&&k1.isSymbolicLink&&(%(w)s=k1)}') % {'w': w0, 'y': y0, 'L': L0}
s = s[:m0c.start()] + s[m0c.start():m0c.end()].replace(avant, apres, 1) + s[m0c.end():]
d0 = s.find('${e}${%s}\n`,stderr:"",exitCode:0}' % P0, m0c.start())
assert d0 != -1 and d0 - m0c.start() < 1200, 'ls fichier fleche'
s = s[:d0] + '${e}${%s}${%s.isSymbolicLink?" -> "+await t.fs.readlink(%s):""}' % (P0, w0, y0) + s[d0 + len('${e}${%s}' % P0):]
m0d = re.search(r'try\{\(await t\.fs\.stat\(t\.fs\.resolvePath\(t\.cwd,S\)\)\)\.isDirectory\?', s)
assert m0d, 'ls plusieurs'
mlong = re.search(r'(\w+)=n\.result\.flags\.longFormat', s[m0d.start() - 3000:m0d.start()])
assert mlong, 'ls long'
s = s[:m0d.start()] + 'try{(await globalThis.__bmStatLs(t,S,%s)).isDirectory?' % mlong.group(1) + s[m0d.end():]
# message de GNU ls
for v in ('S', 'e'):
    a = '`ls: ${%s}: No such file or directory' % v
    assert s.count(a) == 1, a
    s = s.replace(a, "`ls: cannot access '${%s}': No such file or directory" % v)
# ls : les messages des noms introuvables sortent avant la liste (GNU ls vérifie ses arguments d'abord) ;
#      utile quand sortie et erreurs vont dans le même fichier (> f 2>&1, &> f)
a = 'return{stdout:p,stderr:h,exitCode:m}}};'
assert s.count(a) == 1, 'ls ordre'
s = s.replace(a, 'return{stdout:p,stderr:h,exitCode:m,__bmErrFirst:!0}}};')
m18 = re.search(r'if\((\w+)===(\w+)&&\(\1\.kind==="file"\|\|\1\.kind==="descriptor"\)\)\{let (\w+)=(\w+)\+(\w+);', s)
assert m18, 'fusion 2>&1'
s = s[:m18.start()] + 'if(%s===%s&&(%s.kind==="file"||%s.kind==="descriptor")){let %s=t.__bmErrFirst?%s+%s:%s+%s;' % (m18.group(1), m18.group(2), m18.group(1), m18.group(1), m18.group(3), m18.group(5), m18.group(4), m18.group(4), m18.group(5)) + s[m18.end():]
m19 = re.search(r'else for\(let\[(\w+),(\w+),(\w+)\]of\[\[(\w+),(\w+),!0\],\[(\w+),(\w+),!1\]\]\)', s)
assert m19, 'fusion 2>&1 tube'
g_, d_, y_, p_ = m19.group(4), m19.group(5), m19.group(6), m19.group(7)
s = s[:m19.start()] + 'else for(let[%s,%s,%s]of(t.__bmErrFirst&&%s===%s?[[%s,%s,!1],[%s,%s,!0]]:[[%s,%s,!0],[%s,%s,!1]]))' % (m19.group(1), m19.group(2), m19.group(3), d_, p_, y_, p_, g_, d_, g_, d_, y_, p_) + s[m19.end():]
a = '(await t.fs.stat(f)).isDirectory&&!r)'
assert s.count(a) == 1, 'rm lien'
s = s.replace(a, '(await t.fs.lstat(f)).isDirectory&&!r)')
s, n = re.subn(r'([A-Za-z_$][\w$]*)\.isDirectory\?"drwxr-xr-x":"-rw-r--r--"', r'globalThis.__bmMode(\1)', s)
assert n == 2, n
# ls -l sur un seul fichier : même chose
s, k = re.subn(r'let (\w+)=([A-Za-z_$][\w$]*)\.size\?\?0,([^`]{0,160}?)return\{stdout:`-rw-r--r--', r'let \1=\2.size??0,\3return{stdout:`${globalThis.__bmMode(\2)}', s)
assert k == 1, k
n += k
# 2. le propriétaire s'appelle maxime (l'utilisateur des fiches et du PC Ubuntu)
s, m = re.subn(r' 1 user user ', ' 1 maxime maxime ', s)
assert m >= 2, m
# 3. $(( $(f) )) et (( $(f) )) : la substitution de commande voit les fonctions du script, comme dans bash
#    (just-bash la lançait dans un shell neuf, sans les fonctions)
parse_fn = re.search(r'function ([\w$]+)\(e,t\)\{return new [\w$]+\(\)\.parse\(e,t\)\}', s).group(1)
mot_fn = re.search(r'async function ([\w$]+)\(e,t,n=!1\)\{if\(t\.type==="ParameterExpansion"\)', s).group(1)
ancien = re.search(r'case"ArithCommandSubst":\{if\(e\.execFn\)\{.*?return Number\.parseInt\(o,10\)\|\|0\}return 0\}', s).group(0)
s = s.replace(ancien, 'case"ArithCommandSubst":{let o=String(await %s(e,{type:"CommandSubstitution",body:%s(t.command)},!0)).trim();return Number.parseInt(o,10)||0}' % (mot_fn, parse_fn), 1)
# 4. echo, printf, test, [, true, false, pwd sont des commandes internes de bash : elles marchent même avec PATH vide
s, k4 = re.subn(r'([\w$]+)=await ([\w$]+)\(([\w$]+),([\w$]+),([\w$]+)\?"/usr/bin:/bin":void 0\)',
                r'\1=await \2(\3,\4,\5||["echo","printf","test","[","true","false","pwd"].includes(\4)?"/usr/bin:/bin":void 0)', s)
assert k4 == 1, k4
# 5. touch -d accepte aussi les dates relatives (« 20 days ago », « yesterday », « @1700000000 »…)
s, k5 = re.subn(r'function ([\w$]+)\(e\)\{let t=e\.replace\(/\\//g,"-"\),n=new Date\(t\);', r'function \1(e){let __r=globalThis.__bmDate(e);if(__r)return __r;let t=e.replace(/\\//g,"-"),n=new Date(t);', s)
assert k5 == 1, k5
# date -d aussi
s, k6 = re.subn(r'c=r!==null\?([\w$]+)\(r,a\):new Date;', r'c=r!==null?(globalThis.__bmDate(r)||\1(r,a)):new Date;', s)
assert k6 == 1, k6
# 6. sort sans -t : les champs gardent leurs blancs de tête, comme GNU sort (« sort -k1,1nr » après « uniq -c »)
s, k7 = re.subn(r'let r=n!==null\?n:/\\s\+/,s=e\.split\(r\),', r'let r=n!==null?n:/\\s+/,s=n!==null?e.split(r):(e.match(/\\s*\\S+/g)||[""]),', s)
assert k7 == 1, k7
s, k8 = re.subn(r'l>i&&\(a\+=n\|\|" "\)', r'l>i&&(a+=n??"")', s)
assert k8 == 1, k8
# 7. uniq -c : le nombre sur 7 caractères, comme GNU uniq
s, k9 = re.subn(r'\$\{String\(w\)\.padStart\(4\)\} \$\{y\}', r'${String(w).padStart(7)} ${y}', s)
assert k9 == 1, k9
# 8. sed -i.orig : garde une copie de l'original avec ce suffixe
debut_sed = s.index('"sed",m,g);')
fin_sed = s.index('in-place output write', debut_sed)
bloc = s[debut_sed:fin_sed + 200]
b2, a1 = re.subn(r'let r=\[\],s=\[\],i=!1,o=!1,a=!1,l=\[\];', 'let r=[],s=[],i=!1,o=!1,a=!1,l=[],__bmSfx="";', bloc, count=1)
b2, a2 = re.subn(r'else if\(g\.startsWith\("-i"\)\)o=!0;', 'else if(g.startsWith("-i"))o=!0,__bmSfx=g.slice(2);else if(g.startsWith("--in-place="))o=!0,__bmSfx=g.slice(11);', b2, count=1)
b2, a3 = re.subn(r'await ([\w$]+)\("in-place output write",', r'__bmSfx&&await t.fs.writeFile(g+__bmSfx,y),await \1("in-place output write",', b2, count=1)
assert (a1, a2, a3) == (1, 1, 1), (a1, a2, a3)
s = s[:debut_sed] + b2 + s[fin_sed + 200:]
# 9. motifs [!…] (case, [[ == ]], find -name) : le ! veut dire « sauf », comme [^…]
a = 'i!==-1?(n+=e.slice(r,i+1),r=i):n+="\\\\["'
assert s.count(a) == 1, 'motif 1'
s = s.replace(a, 'i!==-1?(n+=e.slice(r,i+1).replace(/^\\[!/,"[^"),r=i):n+="\\\\["')
b = 'else if(s==="["){let i=r+1;for(;i<e.length&&e[i]!=="]";)i++;n+=e.slice(r,i+1),r=i}'
assert s.count(b) == 1, 'motif 2'
s = s.replace(b, 'else if(s==="["){let i=r+1;for(;i<e.length&&e[i]!=="]";)i++;n+=e.slice(r,i+1).replace(/^\\[!/,"[^"),r=i}')
# 10. md5sum -- fichier (fin des options)
c = 'let o=!1,a=[];for(let f of s)if(f==="-c"||f==="--check")o=!0;'
assert s.count(c) == 1, 'md5sum'
s = s.replace(c, 'let o=!1,a=[],__fin=!1;for(let f of s)if(__fin)a.push(f);else if(f==="--")__fin=!0;else if(f==="-c"||f==="--check")o=!0;')
# 11. stat -c : %Y %y (date de modification), %X %Z ; propriétaire maxime
a = '["%u","1000"],["%U","user"],["%g","1000"],["%G","group"]]),y=r.replace(/%[nNsFaAuUgG]/g,'
assert s.count(a) == 1, 'stat'
s = s.replace(a, '["%u","1000"],["%U","maxime"],["%g","1000"],["%G","maxime"],["%Y",String(Math.floor(p.mtime.getTime()/1e3))],["%X",String(Math.floor(p.mtime.getTime()/1e3))],["%Z",String(Math.floor(p.mtime.getTime()/1e3))],["%y",globalThis.__bmDateTexte(p.mtime)],["%x",globalThis.__bmDateTexte(p.mtime)],["%z",globalThis.__bmDateTexte(p.mtime)]]),y=r.replace(/%[nNsFaAuUgGYyXxZz]/g,')
# 12. touch -r fichier : prend la date de ce fichier
a = 'else if(c==="-a"||c==="-m"||c==="-r"||c==="-t")(c==="-r"||c==="-t")&&l++;'
assert s.count(a) == 1, 'touch -r'
s = s.replace(a, 'else if(c==="-r"||c==="--reference")__bmRef=e[++l];else if(c==="-a"||c==="-m"||c==="-t")c==="-t"&&l++;')
a = 'if(n.length===0)return{stdout:"",stderr:`touch: missing file operand \n`,exitCode:1};let i=null;'
if s.count(a) != 1:
    a = a.replace('\\n', '\n')
i0 = s.index('stderr:`touch: missing file operand')
fin = s.index('let i=null;', i0) + len('let i=null;')
s = s[:fin] + 'if(__bmRef!==null){try{i=new Date((await t.fs.stat(t.fs.resolvePath(t.cwd,__bmRef))).mtime.getTime())}catch{return{stdout:"",stderr:`touch: failed to get attributes of \'${__bmRef}\': No such file or directory\n`,exitCode:1}}}' + s[fin:]
# déclarer __bmRef au début de la fonction touch (avant la boucle des options)
j = s.rfind('let ', 0, s.index('__bmRef=e[++l]'))
k = s.index('if(c==="--"){n.push(...e.slice(l+1));break}', s.index('touch') if False else j - 2000)
# plus simple : une variable globale remise à zéro au début de chaque touch
s = s.replace('__bmRef', 'globalThis.__bmRef')
debut_touch = s.rfind('for(let l=0;l<e.length;l++){let c=e[l];if(c==="--"){n.push(...e.slice(l+1));break}else if(c==="-d"||c==="--date")', 0, s.index('globalThis.__bmRef=e[++l]'))
assert debut_touch != -1, 'debut touch'
s = s[:debut_touch] + 'globalThis.__bmRef=null;' + s[debut_touch:]
# 13. cp : suit les liens sans -r (copie le contenu de la cible, comme GNU cp) ; garde les droits d'un fichier
#     existant ; un nouveau fichier prend les droits de la source moins l'umask ; -p garde date et droits ; -i demande
a = 'await t.fs.cp(y,b,{recursive:r}),o&&(f+=`'
assert s.count(a) == 1, 'cp'
s = s.replace(a, '(globalThis.__bmEx=w.isDirectory?null:await t.fs.stat(b).catch(()=>null)),await t.fs.cp(r?y:await t.fs.realpath(y).catch(()=>y),b,{recursive:r}),!w.isDirectory&&(i?(await t.fs.utimes(b,new Date(w.mtime.getTime()),new Date(w.mtime.getTime())),await t.fs.chmod(b,Number(w.mode)&4095)):(await t.fs.utimes(b,new Date,new Date),await t.fs.chmod(b,globalThis.__bmEx&&!globalThis.__bmEx.isDirectory?Number(globalThis.__bmEx.mode)&4095:Number(w.mode)&511&~(globalThis.__bmUmask??18)))),o&&(f+=`')
a = 'preserve:{short:"p",long:"preserve",type:"boolean"},verbose:{short:"v",long:"verbose",type:"boolean"}},yx='
assert s.count(a) == 1, 'cp -i options'
s = s.replace(a, 'preserve:{short:"p",long:"preserve",type:"boolean"},verbose:{short:"v",long:"verbose",type:"boolean"},interactive:{short:"i",long:"interactive",type:"boolean"},noDeref:{short:"P",long:"no-dereference",type:"boolean"},archive:{short:"a",long:"archive",type:"boolean"}},yx=')
a = 'if(s)try{await t.fs.stat(b);continue}catch{}let E=await Ea(t.fs,y,b);'
assert s.count(a) == 1, 'cp -i'
s = s.replace(a, 'if(s)try{await t.fs.stat(b);continue}catch{}if(n.result.flags.interactive&&!w.isDirectory&&await t.fs.exists(b)){let q=m?`${l.replace(/\\/+$/,"")}/${g.split("/").pop()||g}`:l;d+=`cp: overwrite \'${q}\'? `;if(!globalThis.__bmOui(t))continue}let E=await Ea(t.fs,y,b);')
a = 'let r=n.result.flags.recursive||n.result.flags.recursiveUpper,s=n.result.flags.noClobber,i=n.result.flags.preserve,o=n.result.flags.verbose,a=n.result.positional;if(a.length<2)return{stdout:"",stderr:`cp: missing destination file operand'
assert s.count(a) == 1, 'cp -a'
s = s.replace(a, 'let r=n.result.flags.recursive||n.result.flags.recursiveUpper||n.result.flags.archive,s=n.result.flags.noClobber,i=n.result.flags.preserve||n.result.flags.archive,o=n.result.flags.verbose,a=n.result.positional;if(a.length<2)return{stdout:"",stderr:`cp: missing destination file operand')
# 14. [ -f /dev/null ] est faux (c'est un périphérique, pas un fichier ordinaire), même à travers un lien
a = 'case"-f":return await e.fs.exists(r)?(await e.fs.stat(r)).isFile:!1;'
assert s.count(a) == 1, '-f'
s = s.replace(a, 'case"-f":return await e.fs.exists(r)?((await e.fs.stat(r)).isFile&&!["/dev/null","/dev/zero","/dev/random","/dev/urandom","/dev/tty"].includes(await e.fs.realpath(r).catch(()=>r))):!1;')
# 15. find -type l : les liens symboliques (ni fichier ni dossier dans le parcours, qui ne suit pas les liens)
a = 'if(l==="f"||l==="d")n.push({type:"expr",expr:{type:"type",fileType:l}})'
assert s.count(a) == 1, 'find -type parse'
s = s.replace(a, 'if(l==="f"||l==="d"||l==="l")n.push({type:"expr",expr:{type:"type",fileType:l}})')
a = 'e.fileType==="d"?{matches:t.isDirectory,pruned:!1,printed:!1}:{matches:!1'
assert s.count(a) == 1, 'find -type eval'
s = s.replace(a, 'e.fileType==="d"?{matches:t.isDirectory,pruned:!1,printed:!1}:e.fileType==="l"?{matches:!t.isFile&&!t.isDirectory,pruned:!1,printed:!1}:{matches:!1')
a = 'e.fileType==="d"?{matches:s,pruned:!1,printed:!1}:{matches:!1'
assert s.count(a) == 1, 'find -type rapide'
s = s.replace(a, 'e.fileType==="d"?{matches:s,pruned:!1,printed:!1}:e.fileType==="l"?{matches:!r&&!s,pruned:!1,printed:!1}:{matches:!1')
# 16. trap '…' EXIT : la commande trap (définie dans js/moteur.mjs) range le texte sur l'objet env ;
#     il est lancé quand le script se termine (fin normale ou exit), comme dans bash
m16 = re.search(r'try\{let c=new (\w+)\(\)\.parse\(i\),u=await s\(c\);return a\(\),u\}catch\(l\)\{if\(a\(\),l instanceof (\w+)\)return (\w+)\(l\.stdout,l\.stderr,l\.exitCode\);', s)
assert m16, 'trap EXIT'
P, EXI, X = m16.group(1), m16.group(2), m16.group(3)
nouveau = ('try{let c=new %(P)s().parse(i),u;try{u=await s(c)}catch(l0){if(!(l0 instanceof %(E)s))throw l0;u=%(X)s(l0.stdout,l0.stderr,l0.exitCode)}'
           'let tr=e.state.env.__bmTrapExit;if(tr){e.state.env.__bmTrapExit=void 0;try{let r2=await s(new %(P)s().parse(tr));u=%(X)s(u.stdout+r2.stdout,u.stderr+r2.stderr,u.exitCode)}'
           'catch(l1){if(!(l1 instanceof %(E)s))throw l1;u=%(X)s(u.stdout+l1.stdout,u.stderr+l1.stderr,l1.exitCode)}}let bmReste=e.state.groupStdin;return a(),r||(e.state.groupStdin=bmReste),u}catch(l){if(a(),l instanceof %(E)s)return %(X)s(l.stdout,l.stderr,l.exitCode);') % {'P': P, 'E': EXI, 'X': X}
s = s[:m16.start()] + nouveau + s[m16.end():]
# même chose pour « bash script.sh » et pour le script principal (nouveau shell)
m17 = re.search(r'L=await new (\w+)\(R,E\)\.executeScript\(P\);return O&&\(L\.metadata=O\),c\(L\)', s)
assert m17, 'trap EXIT (nouveau shell)'
m17b = re.search(r'catch\(N\)\{if\(N instanceof (\w+)\)return c\(\{stdout:N\.stdout,stderr:N\.stderr,exitCode:N\.exitCode,internalOutputAccounting:N\.internalOutputAccounting,env:(\w+)\(this\.state\.env,f\.env\)\}\)', s[m17.end():m17.end()+400])
assert m17b, 'trap EXIT (exit)'
LA, EXI2, NN = m17.group(1), m17b.group(1), m17b.group(2)
m17c = re.search(r'let P=(\w+)\(S,\{maxHeredocSize', s[m17.start()-3000:m17.start()])
assert m17c, 'trap EXIT (analyseur)'
s = s[:m17.start()] + ('bmI=new %(LA)s(R,E),L;try{L=await bmI.executeScript(P)}catch(e0){if(!(e0 instanceof %(E)s)||!E.env.__bmTrapExit)throw e0;'
     'L={stdout:e0.stdout,stderr:e0.stderr,exitCode:e0.exitCode,env:%(N)s(this.state.env,f.env)}}L=await globalThis.__bmTrapFin(E,L,bmI,%(SR)s,%(E)s);'
     'return O&&(L.metadata=O),c(L)') % {'LA': LA, 'E': EXI2, 'N': NN, 'SR': m17c.group(1)} + s[m17.end():]
#     les copies de l'environnement (sous-shell, $( )) gardent le trap rangé
a = '=new Map(e.state.env)'
assert s.count(a) == 3, 'copies env'
s = s.replace(a, '=globalThis.__bmCopieEnv(e.state.env)')

def une(a, b, nom, n=1):
    global s
    assert s.count(a) == n, (nom, s.count(a))
    s = s.replace(a, b)

def motif(rx, rempl, nom, n=1):
    global s
    s, k = re.subn(rx, rempl, s)
    assert k == n, (nom, k)

# 20. droits des nouveaux fichiers et dossiers : 666/777 moins l'umask (commande umask, js/commandes.mjs) ;
#     réécrire un fichier existant (> f, cat > f) garde ses droits, comme dans bash
une('this.setEntry(i,{type:"file",content:a,mode:s?.mode??420,mtime:s?.mtime??new Date})',
    'this.setEntry(i,{type:"file",content:a,mode:s?.mode??(this.data.get(i)?.type==="file"?this.data.get(i).mode:438&~(globalThis.__bmUmask??18)),mtime:s?.mtime??new Date})', 'écriture garde les droits')
une('this.data.set(r,{type:"directory",mode:493,mtime:new Date})}async readdir', 'this.data.set(r,{type:"directory",mode:511&~(globalThis.__bmUmask??18),mtime:new Date})}async readdir', 'mkdir umask')
une('(this.ensureParentDirs(n),this.data.set(n,{type:"directory",mode:493,mtime:new Date}))', '(this.ensureParentDirs(n),this.data.set(n,{type:"directory",mode:511&~(globalThis.__bmUmask??18),mtime:new Date}))', 'parents umask')

# 21. $0 dans un script lancé par ./script.sh vaut ./script.sh (le nom tapé), pas le chemin complet
une('if("script"in f)return t.includes("/")||(a.state.hashTable||(a.state.hashTable=new Map),a.state.hashTable.set(t,f.path)),await c(f.path,n,r);',
    'if("script"in f)return t.includes("/")||(a.state.hashTable||(a.state.hashTable=new Map),a.state.hashTable.set(t,f.path)),globalThis.__bmNom0=t,await c(f.path,n,r);', '$0 appel')
une('e.state.currentSource=t,e.state.env.set("0",t),', 'e.state.currentSource=t,e.state.env.set("0",globalThis.__bmNom0??t),globalThis.__bmNom0=void 0,', '$0 script')

# 22. la ligne #! compte : les numéros de ligne des messages sont ceux du fichier
motif(r'if\((\w)\.startsWith\("#!"\)\)\{let (\w)=\1\.indexOf\(`\n`\);\2!==-1&&\(\1=\1\.slice\(\2\+1\)\)\}', r'if(\1.startsWith("#!")){let \2=\1.indexOf(`\n`);\2!==-1&&(\1=\1.slice(\2))}', 'ligne #!', 2)

# 23. préfixe des messages d'erreur : « -bash: » au terminal, « ./script.sh: line 3: » dans un script (comme bash)
une('async executeCommand(t,n,r=!1){let s=V4(this.ctx),i;try{i=await this.executeCommandInner(t,n,r)}catch(a){throw await Xd(this.ctx,s).catch(()=>{}),a}',
    'async executeCommand(t,n,r=!1){let s=V4(this.ctx),i;try{i=await this.executeCommandInner(t,n,r)}catch(a){if(t.type==="SimpleCommand"&&a&&typeof a.stderr==="string")a.stderr=globalThis.__bmPrefixe(this.ctx.state,a.stderr,t.line);throw await Xd(this.ctx,s).catch(()=>{}),a}t.type==="SimpleCommand"&&i&&i.stderr&&(i={...i,stderr:globalThis.__bmPrefixe(this.ctx.state,i.stderr,t.line)});', 'préfixe')

# 24. cut -f 3,1 : les champs sortent dans l'ordre du fichier, une seule fois (comme GNU cut)
motif(r'let u=(\w+)\(r\|\|s\|\|"1",t\.limits\.maxArrayElements\)', r'let u=globalThis.__bmPlages(\1(r||s||"1",t.limits.maxArrayElements))', 'cut ordre')

# 25. sort -u avec une clé : garde la première ligne de chaque clé, dans l'ordre d'arrivée (pas de comparaison de dernier recours)
une('if(u==="-u"||u==="--unique")n.unique=!0;', 'if(u==="-u"||u==="--unique")n.unique=!0,n.stable=!0;', 'sort -u')
une('else if(d==="u")n.unique=!0;', 'else if(d==="u")n.unique=!0,n.stable=!0;', 'sort -u groupé')

# 26. head -n -3 : tout sauf les 3 dernières lignes ; messages « cannot open 'f' for reading »
motif(r'Number\.isNaN\(n\)\|\|n<0\?\{ok:!1,error:\{stdout:"",stderr:`\$\{t\}: invalid number of lines', r'Number.isNaN(n)||n<0&&t!=="head"?{ok:!1,error:{stdout:"",stderr:`${t}: invalid number of lines', 'head -n -N')
motif(r'function (\w+)\(e,t,n\)\{if\(n!==null\)return e\.slice\(0,n\);if\(t===0\)return"";', r'function \1(e,t,n){if(n!==null)return e.slice(0,n);if(t<0){let q=e.split("\\n");q[q.length-1]===""&&q.pop();q=q.slice(0,Math.max(0,q.length+t));return q.length?q.join("\\n")+"\\n":""}if(t===0)return"";', 'head négatif')
une('c.append(`${n}: ${m}: No such file or directory\n`),u=1', 'c.append(`${n}: cannot open \'${m}\' for reading: No such file or directory\n`),u=1', 'head message')

# 27. wc sur l'entrée standard : nombres sur 7 colonnes quand il y en a plusieurs (comme GNU wc sur un tube ou le clavier)
motif(r'return\{stdout:`\$\{(\w+)\((\w),r,s,l,"",0\)\}\n`', r'return{stdout:`${\1(\2,r,s,l,"",[r,s,l].filter(Boolean).length>1?7:0)}\n`', 'wc entrée')

# 28. env et printenv : seulement les variables exportées (une variable simple n'est pas dans l'environnement)
une('o=new Map(t.env);for(let l of r)o.delete(l);', 'o=new Map(t.exportedEnv?Object.entries(t.exportedEnv):t.env);for(let l of r)o.delete(l);', 'env')
une('if(n.length===0){let i=[];for(let[o,a]of t.env)i.push(`${o}=${a}`);', 'if(n.length===0){let i=[];for(let[o,a]of(t.exportedEnv?Object.entries(t.exportedEnv):t.env))i.push(`${o}=${a}`);', 'printenv')

# 29. bash -x, -e, -u, -n, -v, -o option, -l, -i : options de bash avant le script ou -c
m29 = re.search(r'(\w+)=\{name:"bash",async execute\(e,t\)\{if\((\w+)\(e\)\)return (\w+)\((\w+)\);if\(e\[0\]==="-c"&&e\.length>=2\)\{let s=e\[1\],i=e\[2\]\|\|"bash",o=e\.slice\(3\);return (\w+)\(s,i,o,t\)\}if\(e\.length===0\)\{let s=(\w+)\(t\.stdin\);return s\.trim\(\)\?\5\(s,"bash",\[\],t\):\{stdout:"",stderr:"",exitCode:0\}\}let n=e\[0\],r=e\.slice\(1\);try\{let s=t\.fs\.resolvePath\(t\.cwd,n\),i=await t\.fs\.readFile\(s\);return \5\(i,n,r,t\)\}catch\{return\{stdout:"",stderr:`bash: \$\{n\}: No such file or directory\n`,exitCode:127\}\}\}\}', s)
assert m29, 'bash options'
QA, Z_, Q_, I2, NI, UE = m29.group(1), m29.group(2), m29.group(3), m29.group(4), m29.group(5), m29.group(6)
s = s[:m29.start()] + ('%(QA)s={name:"bash",async execute(e,t){if(%(Z)s(e))return %(Q)s(%(I)s);let O=globalThis.__bmOptionsBash(e);if(O.erreur)return{stdout:"",stderr:O.erreur,exitCode:2};e=O.args;let P=O.pre;'
    'if(O.c){if(!e.length)return{stdout:"",stderr:"bash: -c: option requires an argument\\n",exitCode:2};let s=e[0],i=e[1]||"bash",o=e.slice(2);return %(N)s(P+s,i,o,t)}'
    'if(e.length===0){let s=%(U)s(t.stdin);return s.trim()?%(N)s(P+s,"bash",[],t):{stdout:"",stderr:"",exitCode:0}}'
    'let n=e[0],r=e.slice(1);let i;try{let s=t.fs.resolvePath(t.cwd,n);i=await t.fs.readFile(s)}catch{return{stdout:"",stderr:`bash: ${n}: No such file or directory\\n`,exitCode:127}}'
    'return %(N)s(P+i,n,r,t)}}') % {'QA': QA, 'Z': Z_, 'Q': Q_, 'I': I2, 'N': NI, 'U': UE} + s[m29.end():]

# 30. find : -mmin, -mtime arrondi aux jours entiers, -size arrondi à l'unité, -perm symbolique (-o=w, /u+x),
#     -readable -writable -executable
une('else if(a==="-mtime"){', 'else if(a==="-mtime"||a==="-mmin"){', 'find -mmin')
une('n.push({type:"expr",expr:{type:"mtime",days:f,comparison:c}})', 'n.push({type:"expr",expr:{type:"mtime",days:f,comparison:c,min:a==="-mmin"}})', 'find -mmin expr')
une('case"mtime":{let r=(Date.now()-t.mtime)/(1e3*60*60*24),s;return e.comparison==="more"?s=r>e.days:e.comparison==="less"?s=r<e.days:s=Math.floor(r)===e.days',
    'case"mtime":{let r=Math.floor((globalThis.__bmMaintenant().getTime()-t.mtime)/(e.min?6e4:864e5)),s;return e.comparison==="more"?s=r>e.days:e.comparison==="less"?s=r<e.days:s=r===e.days', 'find mtime arrondi')
motif(r'(c="any",u=l\.slice\(1\)\),)!/\^\[0-7\]\{1,4\}\$/\.test\(u\)\)return i\(a,l\);let f=Number\.parseInt\(u,8\);', r'\1!/^[0-7]{1,4}$/.test(u)&&globalThis.__bmPermSymb(u)===null)return i(a,l);let f=/^[0-7]{1,4}$/.test(u)?Number.parseInt(u,8):globalThis.__bmPermSymb(u);', 'find -perm symbolique')
une('let r;return e.comparison==="more"?r=t.size>n:e.comparison==="less"?r=t.size<n:e.unit==="b"?r=Math.ceil(t.size/512)===e.value:r=t.size===n,{matches:r,pruned:!1,printed:!1}',
    'let r,q=e.unit==="c"?t.size:Math.ceil(t.size/(n/e.value||1));return e.comparison==="more"?r=q>e.value:e.comparison==="less"?r=q<e.value:r=q===e.value,{matches:r,pruned:!1,printed:!1}', 'find -size')
une('else if(a==="-empty")n.push({type:"expr",expr:{type:"empty"}});', 'else if(a==="-empty")n.push({type:"expr",expr:{type:"empty"}});else if(a==="-readable"||a==="-writable"||a==="-executable")n.push({type:"expr",expr:{type:"acces",bit:a==="-readable"?4:a==="-writable"?2:1}});', 'find -readable')
une('case"perm":{let n=t.mode&511,', 'case"acces":return{matches:globalThis.__bmAccesFind(t,e.bit),pruned:!1,printed:!1};case"perm":{let n=t.mode&511,', 'find acces eval')
une('case"empty":case"mtime":case"newer":case"size":case"perm":return!0', 'case"empty":case"mtime":case"newer":case"size":case"perm":case"acces":return!0', 'find acces stat')
une('case"empty":case"mtime":case"newer":case"size":case"perm":return!1', 'case"empty":case"mtime":case"newer":case"size":case"perm":case"acces":return!1', 'find acces tôt', 2)
une('mode:V.stat?.mode??420,newerRefTimes:S}', 'mode:V.stat?.mode??420,newerRefTimes:S,st:V.stat}', 'find st 1')
une('mode:fe?.mode??420,newerRefTimes:S}', 'mode:fe?.mode??420,newerRefTimes:S,st:fe}', 'find st 2')
une('fe=await t.fs.lstat(te),F.statCalls++', 'fe=await t.fs.lstat(te),fe&&fe.isSymbolicLink&&(fe.__bmCible=await t.fs.stat(te).catch(()=>null)),F.statCalls++', 'find cible')

# 31. ls sait si sa sortie va à l'écran (colonnes, noms entre apostrophes) ou dans un tube, un fichier, $( ) :
#     on compte les captures en cours (tube non final, redirection de la sortie, substitution)
une('try{e.state.commandCount=e.executionScope.chargeCommand(),P=await n(b,s,!S)}catch(R){', 'try{E||(e.state.__bmCap=(e.state.__bmCap||0)+1),e.state.commandCount=e.executionScope.chargeCommand(),P=await n(b,s,!S)}catch(R){', 'tty tube')
une('finally{u&&(S&&(d=e.state.groupStdin,p=e.state.groupStdinSourceFd),e.state.groupStdin=d,e.state.groupStdinSourceFd=p)}', 'finally{E||e.state.__bmCap--,u&&(S&&(d=e.state.groupStdin,p=e.state.groupStdinSourceFd),e.state.groupStdin=d,e.state.groupStdinSourceFd=p)}', 'tty tube fin')
une('try{let l=await r(i);return await gs(e,l,t.length>0,i.outputRoutes)}finally{', 'try{let K=globalThis.__bmRedirSortie(t);K&&(e.state.__bmCap=(e.state.__bmCap||0)+1);let l;try{l=await r(i)}finally{K&&e.state.__bmCap--}return await gs(e,l,t.length>0,i.outputRoutes)}finally{', 'tty redirection')
une('try{let p=await e.executeScript(t.body),h=p.exitCode;e.state.env=c,', 'try{e.state.__bmCap=(e.state.__bmCap||0)+1;let p;try{p=await e.executeScript(t.body)}finally{e.state.__bmCap--}let h=p.exitCode;e.state.env=c,', 'tty substitution')
une('async executeSimpleCommandInner(t,n,r,s){if(t.line!==void 0&&(this.ctx.state.currentLine=t.line),', 'async executeSimpleCommandInner(t,n,r,s){if(globalThis.__bmCtx=this.ctx,t.line!==void 0&&(this.ctx.state.currentLine=t.line),', 'tty contexte')
une('E={...this.state,env:g,exportedVars:w,', 'E={...this.state,__bmCap:l?.__bmCap||0,env:g,exportedVars:w,', 'tty nouveau shell')

# 32. rm d'un fichier protégé en écriture (sans -f) : demande confirmation, comme rm
une('if((await t.fs.lstat(f)).isDirectory&&!r){', 'let LS=await t.fs.lstat(f);if(!s&&!LS.isDirectory&&!LS.isSymbolicLink&&(Number(LS.mode)&128)===0){l+=`rm: remove write-protected regular ${LS.size?"file":"empty file"} \'${u}\'? `;if(!globalThis.__bmOui(t))continue}if(LS.isDirectory&&!r){', 'rm protégé')


# 33. redirection vers un fichier interdit (hors de ton dossier, ou fichier sans droit d'écriture) : « Permission denied »
motif(r'async function (\w+)\(e,t,n,r\)\{try\{if\(!await e\.fs\.exists\(t\)\)return null;', r'async function \1(e,t,n,r){if(await globalThis.__bmRedirRefus(e.fs,t))return`bash: ${n}: Permission denied\n`;try{if(!await e.fs.exists(t))return null;', 'redirection refusée')
# find -size : un dossier fait 4096 octets, comme sur ext4
une('q=e.unit==="c"?t.size:Math.ceil(t.size/(n/e.value||1))', 'q=e.unit==="c"?(t.isDirectory?4096:t.size):Math.ceil((t.isDirectory?4096:t.size)/(n/e.value||1))', 'find -size dossier')


# 34. ls > f, ls | cmd dans une commande simple ou un appel de fonction : la sortie n'est pas l'écran ;
#     wc < f : la largeur des nombres suit la taille du fichier (comme GNU wc), pas 7
une('try{A=await this.runCommand(f,d,p,n,!1,!1,b,E,S,w.stdinUnavailable)}catch($){if($ instanceof Kt||$ instanceof Xt)N=$,A=Le;else throw $}',
    'let bmK=globalThis.__bmRedirSortie(t.redirections);bmK&&(this.ctx.state.__bmCap=(this.ctx.state.__bmCap||0)+1);globalThis.__bmStdinFichier=(t.redirections||[]).some(R=>R.operator==="<");try{A=await this.runCommand(f,d,p,n,!1,!1,b,E,S,w.stdinUnavailable)}catch($){if($ instanceof Kt||$ instanceof Xt)N=$,A=Le;else throw $}finally{bmK&&this.ctx.state.__bmCap--,globalThis.__bmStdinFichier=!1}', 'tty commande simple')
une(',m=await e.executeCommand(t.body,p,h);return gs(e,m,t.redirections.length>0,f.outputRoutes)',
    ';let bmF=globalThis.__bmRedirSortie(t.redirections);bmF&&(e.state.__bmCap=(e.state.__bmCap||0)+1);let m;try{m=await e.executeCommand(t.body,p,h)}finally{bmF&&e.state.__bmCap--}return gs(e,m,t.redirections.length>0,f.outputRoutes)', 'tty fonction')
une('[r,s,l].filter(Boolean).length>1?7:0', '[r,s,l].filter(Boolean).length>1?(globalThis.__bmStdinFichier?Math.max(String(b.lines).length,String(b.words).length,String(b.third).length):7):0', 'wc < fichier')


# 35. saisie au clavier : une commande qui lit le clavier (cat, wc…) prend tout jusqu'à Ctrl+D (caractère \x04 ici),
#     et la commande suivante continue après, comme dans un terminal
une('let h=i||o||r.length>0,m=h?r:a.state.groupStdin||"",g=!1', 'let h=i||o||r.length>0,m=h?r:globalThis.__bmSegment(a.state.groupStdin||""),g=!1', 'clavier segment')
une('return{...O,internalStdinConsumed:O.internalStdinConsumed??(g?r.length:0)}', 'return!h&&g&&typeof a.state.groupStdin==="string"&&(a.state.groupStdin=globalThis.__bmReste(a.state.groupStdin)),{...O,internalStdinConsumed:O.internalStdinConsumed??(g?r.length:0)}', 'clavier consommé')


# 36. wc sur des fichiers : la largeur des nombres = le nombre de chiffres de la taille totale des fichiers
#     (comme GNU wc : « wc -c a b » donne «  5 a » quand le total fait 11 octets) ; un seul nombre d'un seul fichier : sans marge
une('y=a.length>1?3:0;r&&(y=Math.max(y,String(h).length)),s&&(y=Math.max(y,String(m).length)),l&&(y=Math.max(y,String(g).length));',
    'y=[r,s,l].filter(Boolean).length===1&&a.length===1?0:Math.max(1,String(c.files.reduce((T,F)=>T+(F.content?F.content.length:0),0)).length);', 'wc largeur')


# 37. ${1:?message} : « ./vide.sh: line 2: 1: message », avec le nom du paramètre, comme bash
une('let o=n.word?await s(e,n.word.parts,r.inDoubleQuotes):`${t}: parameter null or not set`;', 'let o=n.word?t+": "+await s(e,n.word.parts,r.inDoubleQuotes):`${t}: parameter null or not set`;', '${:?}')
# 38. < /dev/stdin lit l'entrée standard de la commande (wc -l < "${1:-/dev/stdin}")
une('let s=r===ei?"":await e.fs.readFile(r);', 'let s=r===ei?"":r==="/dev/stdin"?globalThis.__bmStdinCourant??"":await e.fs.readFile(r);', '/dev/stdin')
une('let w=await y.prepare(n);if(w.error)return l(),w.errorCause?Qi(w):(y.finish(),w.error);', 'globalThis.__bmStdinCourant=n||this.ctx.state.groupStdin||"";let w=await y.prepare(n);if(w.error)return l(),w.errorCause?Qi(w):(y.finish(),w.error);', '/dev/stdin courant')


# 39. < /dev/stdin (bis : le chemin principal des redirections d'entrée) ; messages « Permission denied », « Is a directory »
une('let R=O===ei?"":await zt(e.fs,O),$=Ic.has(O);w(A,{kind:"input",content:R,device:$}),A===0&&(u=R,f=-1,d=!0,p=$)}catch{return g(X("",`bash: ${N}: No such file or directory\n`,1),S)}',
    'let R=O===ei?"":O==="/dev/stdin"?globalThis.__bmStdinCourant??"":await zt(e.fs,O),$=Ic.has(O);w(A,{kind:"input",content:R,device:$}),A===0&&(u=R,f=-1,d=!0,p=$)}catch(bmE){return g(X("",`bash: ${N}: ${globalThis.__bmMsgErr(bmE)}\n`,1),S)}', '< /dev/stdin')
une('catch(x){ye(x),m+=`cat: ${S}: No such file or directory\n`,g=1}', 'catch(x){ye(x),m+=`cat: ${S}: ${globalThis.__bmMsgErr(x)}\n`,g=1}', 'cat message')
une('catch{return{filename:p,content:Es,error:`${r}: ${p}: No such file or directory\n`}}', 'catch(bmE){return{filename:p,content:Es,error:`${r}: ${p}: ${globalThis.__bmMsgErr(bmE)}\n`}}', 'lecture message')


# 40. (( 10#$x > 1 )) : la base 10 forcée devant une variable (courant pour lire « 08 » ou « 09 »)
une('else break}if(s<t.length&&/[a-zA-Z_]/.test(t[s])){let p=c;for(',
    'else break}if(c.endsWith("#")&&t[s]==="$"){let k=s+1,nom;if(t[k]==="{"){let f=k+1,u2=1;for(;f<t.length&&u2>0;)t[f]==="{"?u2++:t[f]==="}"&&u2--,u2>0&&f++;nom=t.slice(k+1,f);s=f+1}else{let f=k;for(;f<t.length&&/[a-zA-Z0-9_]/.test(t[f]);)f++;nom=t.slice(k,f);s=f}return{expr:{type:"ArithBaseVar",base:c.slice(0,-1),content:nom},pos:s}}if(s<t.length&&/[a-zA-Z_]/.test(t[s])){let p=c;for(', 'base#$var analyse')
motif(r'case"ArithDynamicNumber":\{let o=await (\w+)\(e,t\.prefix\)\+t\.suffix;return (\w+)\(o\)\}', r'case"ArithDynamicNumber":{let o=await \1(e,t.prefix)+t.suffix;return \2(o)}case"ArithBaseVar":{let o=String(await \1(e,t.content)).trim();return \2(t.base+"#"+(o||"0"))}', 'base#$var calcul')
une('case"ArithDynamicNumber":return`\\${${e.prefix}}${e.suffix}`;', 'case"ArithDynamicNumber":return`\\${${e.prefix}}${e.suffix}`;case"ArithBaseVar":return`${e.base}#\\${${e.content}}`;', 'base#$var texte')


# 41. $(( 08 )) : « 08: value too great for base (error token is "08") », comme bash
motif(r'return\{expr:\{type:"ArithNumber",value:(\w+)\(c\)\},pos:s\}\}if\(t\[s\]==="\$"&&t\[s\+1\]==="\{"\)', r'return{expr:{type:"ArithNumber",value:\1(c),texte:c},pos:s}}if(t[s]==="$"&&t[s+1]==="{")', 'octal texte')
une('case"ArithNumber":if(Number.isNaN(t.value))throw new Ve("value too great for base");', 'case"ArithNumber":if(Number.isNaN(t.value))throw new Ve(t.texte?`${t.texte}: value too great for base (error token is "${t.texte}")`:"value too great for base");', 'octal message')


# 42. chmod u=rwX : X ne donne l'exécution qu'aux dossiers (et à ce qui est déjà exécutable), comme GNU chmod
une('function iu(e,t=420){', 'function iu(e,t=420,bmDir=!1){', 'chmod X signature')
une('(l.includes("x")||l.includes("X"))&&(c|=1)', '(l.includes("x")||l.includes("X")&&(bmDir||(t&73)!==0))&&(c|=1)', 'chmod X')
une('iu(r,a.stat.mode):420', 'iu(r,a.stat.mode,a.stat.isDirectory):420', 'chmod -R X')
une('let m=await t.fs.stat(p);h=iu(i,m.mode)}', 'let m=await t.fs.stat(p);h=iu(i,m.mode,m.isDirectory)}', 'chmod X simple')


# 43. grep -o '[a-z]*' : un motif qui peut être vide ne doit pas faire planter la recherche en fin de ligne
motif(r'find\(t=null\)\{if\(t!==null\)\{if\(t<0\|\|t>this\.matcherInputLength\)throw new (\w+)\(`start index out of bounds: \$\{t\}`\);',
      r'find(t=null){if(t!==null){if(t>this.matcherInputLength)return!1;if(t<0)throw new \1(`start index out of bounds: ${t}`);', 'grep -o vide')


#     … et les correspondances vides ne s'affichent pas (comme GNU grep -o)
une('R(M,ne+se),fe[0].length===0&&t.lastIndex++}', 'fe[0].length>0&&R(M,ne+se),fe[0].length===0&&t.lastIndex===fe.index&&t.lastIndex++}', 'grep -o vide affichage')
une('R(F,$e+fe),he[0].length===0&&t.lastIndex++}', 'he[0].length>0&&R(F,$e+fe),he[0].length===0&&t.lastIndex===he.index&&t.lastIndex++}', 'grep -o vide contexte')
une('O(),M++,be[0].length===0&&t.lastIndex++;', 'O(),be[0].length>0&&M++,be[0].length===0&&t.lastIndex===be.index&&t.lastIndex++;', 'grep -oc vide')


# 44. mv d'un lien symbolique : déplace le lien lui-même (lstat), même si sa cible a déjà bougé
une('let g=t.fs.resolvePath(t.cwd,m),y=await t.fs.stat(g),w=c;', 'let g=t.fs.resolvePath(t.cwd,m),y=await t.fs.lstat(g),w=c;', 'mv lien')


# 45. changer PATH vide la mémoire des chemins de commandes (hash), comme bash
une('let{ctx:a,buildExportedEnv:l,executeUserScript:c}=e,f=await Y3(', 'let{ctx:a,buildExportedEnv:l,executeUserScript:c}=e;a.state.__bmPath!==a.state.env.get("PATH")&&(a.state.hashTable&&a.state.hashTable.clear(),a.state.__bmPath=a.state.env.get("PATH"));let f=await Y3(', 'hash PATH')


# 46. $- contient « i » au terminal (shell interactif, $0 = -bash) : ~/.bashrc d'Ubuntu ne s'arrête pas dès le début
une('case"-":{let i="";return i+="h",', 'case"-":{let i="";return i+="h",e.state.env.get("0")==="-bash"&&(i+="im"),', '$- interactif')
# 47. mv d'un lien : pas de vérification « même fichier » à travers le lien
une('let b=await Ea(t.fs,g,w);if(b==="same")continue;', 'let b=y.isSymbolicLink?"different":await Ea(t.fs,g,w);if(b==="same")continue;', 'mv lien même fichier')


# 48. "$@", $cmd, "${tab[@]}" en position de commande : découpés en mots (la commande, puis ses arguments), comme bash
une('else for(let $ of t.args){let T=await ur(this.ctx,$);for(let L of T.values)h(L,T.quoted)}let g=t.name.parts.every(',
    'else for(let $ of t.args){let T=await ur(this.ctx,$);for(let L of T.values)h(L,T.quoted)}{let bmA=x=>x&&(x.type==="ParameterExpansion"||x.type==="DoubleQuoted"&&(x.parts||[]).some(bmA)),bmC=x=>x&&(x.type==="CommandSubstitution"||x.type==="ArithmeticExpansion"||(x.parts||[]).some(bmC));if(t.name.parts.some(bmA)&&!t.name.parts.some(bmC)){let bmN=await ur(this.ctx,t.name);if(bmN.values.length!==1){f=bmN.values.length?bmN.values[0]:"";let bmR=bmN.values.slice(1);d.unshift(...bmR),p.unshift(...bmR.map(()=>bmN.quoted))}}}let g=t.name.parts.every(', 'commande "$@"')


# 49. $RANDOM : le générateur de bash (Park-Miller, comme bash 5), avec RANDOM=n pour fixer le départ ;
#     sans RANDOM=n, chaque lancement part du même nombre : ta commande et la solution tirent les mêmes nombres
une('case"RANDOM":return String(Math.floor(Math.random()*32768));', 'case"RANDOM":return String(globalThis.__bmRandom(e.state));', 'RANDOM')


# 50. mktemp : des noms tirés d'une suite fixe à chaque lancement (ta commande et la solution créent les mêmes noms)
motif(r'for\(;n\.length<e;\)\{crypto\.getRandomValues\(t\);for\(let r of t\)if\(!\(r>=Hb\)', r'for(;n.length<e;){globalThis.__bmOctets(t);for(let r of t)if(!(r>=Hb)', 'mktemp noms')

# 51. sh (dash sur Ubuntu) : $0 vaut /bin/sh si on l'a tapé ainsi, et les messages ont la forme de dash
#     (« sh: 1: x: not found »), voir __bmPrefixe dans injecter.js
une('let{cmd:d,path:p}=f;t.includes("/")', 'let{cmd:d,path:p}=f;globalThis.__bmNomCmd=t;t.includes("/")', 'nom tapé')
une('let s=e[1],i=e[2]||"sh",o=e.slice(3);return Ni(s,i,o,t)',
    'let s=e[1],i=e[2]||(/^\\/(usr\\/)?bin\\/sh$/.test(globalThis.__bmNomCmd||"")?globalThis.__bmNomCmd:"sh"),o=e.slice(3);return Ni(s,i,o,t)', 'sh -c $0')

# 52. délai dépassé (une boucle avec sleep) : comme la limite de commandes, on garde ce qui s'est déjà affiché
motif(r'this\.fail\(new Me\("",`bash: \$\{t\} exceeded execution deadline \(\$\{this\.limits\.maxExecutionTimeMs\}ms\)\n`\)\)',
      'this.fail(new C(`${t} exceeded execution deadline (${this.limits.maxExecutionTimeMs}ms)`,"commands"))', 'délai')

# 53. erreurs de [ ] / test comme bash : « ./s.sh: line 3: [: abc: integer expression expected »,
#     « unary operator expected », « binary operator expected » (le préfixe vient de __bmPrefixe)
motif(r'if\(t==="\["\|\|t==="test"\)\{let p=n;if\(t==="\["\)\{if\(n\[n\.length-1\]!=="\]"\)return K\("\[: missing `\]\'(\\n|\n)",2\);p=n\.slice\(0,-1\)\}return Yo\(f,p\)\}',
      lambda m: 'if(t==="["||t==="test"){let p=n;if(t==="["){if(n[n.length-1]!=="]")return K("bash: [: missing `]\'\\n",2);p=n.slice(0,-1)}'
                'let bmT=await Yo(f,p);return bmT&&bmT.stderr?{...bmT,stderr:bmT.stderr.replace(/^test: /gm,"bash: "+t+": ")}:bmT}', '[ préfixe')
motif(r'if\(pc\(s\)\)\{let o=bc\(r\),a=bc\(i\);return!o\.valid\|\|!a\.valid\?X\("","",2\):',
      lambda m: 'if(pc(s)){let o=bc(r),a=bc(i);return!o.valid||!a.valid?K(`test: ${o.valid?i:r}: integer expression expected\\n`,2):', '[ entier')
motif(r'if\(r==="\("&&i==="\)"\)return Nt\(s!==""\)\}if\(t\.length===4\)',
      lambda m: 'if(r==="("&&i===")")return Nt(s!=="");return K(`test: ${s}: binary operator expected\\n`,2)}if(t.length===4)', '[ binaire')
motif(r'r==="-nt"\|\|r==="-ot"\|\|r==="-ef"\?K\(`test: \$\{r\}: unary operator expected(\\n|\n)`,2\):X\("","",1\)\}',
      lambda m: 'r==="-nt"||r==="-ot"||r==="-ef"?K(`test: ${r}: unary operator expected\\n`,2):K(`test: ${r}: unary operator expected\\n`,2)}', '[ unaire')

# 54. sed 's/a/b' (dernier délimiteur oublié) : erreur, comme GNU sed (« -e expression #1, char 5: unterminated `s' command »)
une('if(this.peek()!==r)return{type:ce.ERROR,value:"unterminated substitution pattern",line:t,column:n};',
    'if(this.peek()!==r)return{type:ce.ERROR,value:"-e expression #1, char "+this.pos+": unterminated `s\' command",line:t,column:n};', 'sed s motif')
une('this.peek()===r&&this.advance();let a="";for(;this.pos<this.input.length;){let l=this.peek();if(l==="g"',
    'if(this.peek()!==r)return{type:ce.ERROR,value:"-e expression #1, char "+this.pos+": unterminated `s\' command",line:t,column:n};this.advance();let a="";for(;this.pos<this.input.length;){let l=this.peek();if(l==="g"', 'sed s fin')
une('case ce.ERROR:return{command:null,error:`invalid command: ${r.value}`};',
    'case ce.ERROR:return{command:null,error:String(r.value).startsWith("-e expression")?r.value:`invalid command: ${r.value}`};', 'sed message')

# 55. $(( m + 1 )) avec m=08 : la valeur d'une variable est lue comme un nombre de bash (08 → erreur octale)
une('let s=Number.parseInt(r,10);if(!Number.isNaN(s)&&/^-?\\d+$/.test(r.trim()))return s;',
    'let s=Number.parseInt(r,10);if(!Number.isNaN(s)&&/^-?\\d+$/.test(r.trim())&&!/^-?0\\d/.test(r.trim()))return s;', 'octal variable')

# 56. {1..20000} : pas tronqué en silence à 10 000 (limite par défaut des accolades portée à 100 000)
une('var Ko=1e4,Ud={maxResults:Ko,', 'var Ko=1e5,Ud={maxResults:Ko,', 'accolades')

# 57. erreur de syntaxe comme bash : les commandes d'avant tournent, puis
#     « ./s.sh: line 4: syntax error near unexpected token `fi' » + « ./s.sh: line 4: `fi' », code 2
#     (voir __bmErreurSyntaxe et __bmAvant dans injecter.js). Seules les erreurs de l'analyse du script lui-même
#     sont traitées (__bmDeS), pas celles d'un source ou d'un eval lancés par lui.
une('try{let c=new Se().parse(i),u;try{u=await s(c)}',
    'try{let c,u;try{c=new Se().parse(i)}catch(bmPE){bmPE&&typeof bmPE=="object"&&(bmPE.__bmDeS=!0);throw bmPE}try{u=await s(c)}', 'syntaxe marque script')
une('let bmReste=e.state.groupStdin;return a(),r||(e.state.groupStdin=bmReste),u}catch(l){if(a(),l instanceof we)',
    'let bmReste=e.state.groupStdin;return a(),r||(e.state.groupStdin=bmReste),u}catch(l){'
    'if(l&&l.__bmDeS&&(l.name==="ParseException"||/unexpected EOF while looking for matching/.test(l.message||""))){'
    'let bmE=globalThis.__bmErreurSyntaxe(i,l,e.state.env.get("0")),bmP=globalThis.__bmAvant(i,bmE.ligne,x=>new Se().parse(x)),bmU={stdout:"",stderr:"",exitCode:0};'
    'try{bmP&&(bmU=await s(new Se().parse(bmP)))}catch(bmX){if(a(),bmX instanceof we)return X(bmX.stdout,bmX.stderr,bmX.exitCode);throw bmX}'
    'return a(),X(bmU.stdout||"",(bmU.stderr||"")+bmE.texte,2)}'
    'if(a(),l instanceof we)', 'syntaxe script')
une('try{let N=async()=>{let P=sr(S,{maxHeredocSize:this.limits.maxHeredocSize}),O;',
    'try{let N=async()=>{globalThis.__bmAnalyser=x=>sr(x);let P;try{P=sr(S,{maxHeredocSize:this.limits.maxHeredocSize})}catch(bmPE){bmPE&&typeof bmPE=="object"&&(bmPE.__bmDeS=!0);throw bmPE}let O;', 'syntaxe marque')
motif(r'if\(N\.name==="ParseException"\)return c\(\{stdout:"",stderr:`bash: syntax error: \$\{qe\(N\.message\)\}(\\n|\n)`,exitCode:2,env:Nn\(this\.state\.env,f\.env\)\}\);',
      lambda m: 'if(N&&N.__bmDeS&&(N.name==="ParseException"||/unexpected EOF while looking for matching/.test(N.message||""))){'
                'let bmE=globalThis.__bmErreurSyntaxe(S,N,E.env.get("0")),bmP=globalThis.__bmAvant(S,bmE.ligne,x=>sr(x)),bmU={stdout:"",stderr:"",exitCode:0};'
                'bmP&&(bmU=await this.execInScope(bmP,n,r,s,i,o,!1,l));'
                'return c({stdout:bmU.stdout||"",stderr:(bmU.stderr||"")+bmE.texte,exitCode:2,env:bmU.env||Nn(this.state.env,f.env)})}'
                'if(N.name==="ParseException")return c({stdout:"",stderr:`bash: syntax error: ${qe(N.message)}\\n`,exitCode:2,env:Nn(this.state.env,f.env)});', 'syntaxe terminal')

# 58. source f.sh avec une erreur de syntaxe : même traitement (les commandes d'avant tournent, message de bash)
une('try{let c=sr(i),u=await e.executeScript(c);return l(),u}catch(c){',
    'try{let c;try{c=sr(i)}catch(bmPE){bmPE&&typeof bmPE=="object"&&(bmPE.__bmDeS=!0);throw bmPE}let u=await e.executeScript(c);return l(),u}catch(c){'
    'if(c&&c.__bmDeS&&(c.name==="ParseException"||/unexpected EOF while looking for matching/.test(c.message||""))){'
    'let bmE=globalThis.__bmErreurSyntaxe(i,c,r),bmP=globalThis.__bmAvant(i,bmE.ligne,x=>sr(x)),bmU={stdout:"",stderr:"",exitCode:0};'
    'try{bmP&&(bmU=await e.executeScript(sr(bmP)))}catch(bmX){throw l(),bmX}return l(),X(bmU.stdout||"",(bmU.stderr||"")+bmE.texte,2)}', 'syntaxe source')

# 59. $((3.5+1)) : erreur à l'exécution de cette commande (le script continue), avec le message de bash
une('if(t[s]==="."&&/[0-9]/.test(t[s+1]))throw new Ve(`${c}.${t[s+1]}...: syntax error: invalid arithmetic operator`)',
    'if(t[s]==="."&&/[0-9]/.test(t[s+1])){let bmR=t.slice(s).trim();return{expr:{type:"ArithSyntaxError",errorToken:bmR,message:`${t.trim()}: syntax error: invalid arithmetic operator (error token is "${bmR}")`},pos:t.length}}', 'décimales')

# 60. xargs -n1, -L1, -I{} : options collées à leur valeur (le xargs de just-bash ne les comprend que séparées)
motif(r'(\{name:"xargs",async execute\(e,t\)\{if\([\w$]+\(e\)\)return [\w$]+\([\w$]+\);)', lambda m: m.group(1) + 'e=globalThis.__bmXargs(e);', 'xargs collées')

# 61. horloge virtuelle : « maintenant » = l'heure réelle + le temps des sleep sautés (rejeux sans attente) ;
#     les dates des fichiers, date, touch… restent dans l'ordre sans attendre pour de vrai
s, k = re.subn(r'new Date(?!\()', 'globalThis.__bmMaintenant()', s)
assert k >= 20, ('maintenant', k)

# 62. shift 5 sans assez d'arguments : bash ne dit rien (code 1) sauf avec shopt -s shift_verbose
motif(r'(if\(n>r\)\{let o=`bash: shift: shift count out of range(?:\\n|\n)`;if\(e\.state\.options\.posix\)throw new hn\(1,"",o\);)return K\(o\)',
      lambda m: m.group(1) + 'return e.state.shoptOptions&&e.state.shoptOptions.shift_verbose?K(o):X("","",1)', 'shift muet')
# 63. printf %d abc : « ./script.sh: line 4: printf: abc: invalid number » (préfixe et ligne, comme les autres)
une('`printf: ${n}: invalid number', '`bash: printf: ${n}: invalid number', 'printf préfixe', n=4)

open(p, 'w', encoding='utf-8').write(s)
print('retouches : sort', k7, k8, '; uniq -c', k9, '; sed -i.suffixe', a1 + a2 + a3)
print('retouches : droits', n, '; propriétaire', m, '; $(( $(fonction) ))', parse_fn, mot_fn, '; internes sans PATH', k4)
