#!/usr/bin/env python3
"""Retouches de vendor/tar.mjs (le tar de just-bash 3.6.1) pour qu'il se comporte comme GNU tar 1.35 d'Ubuntu :
options -d/--diff, --delete, --remove-files, --skip-old-files, -T -, messages d'erreur de GNU,
« / » de tête retiré, droits et dates restaurés à l'extraction (umask), liste -tv au format GNU.
Chaque retouche vérifie son nombre d'occurrences : si just-bash change, la construction s'arrête."""
import os
import re
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
chemin = sys.argv[1]
s = open(chemin, encoding='utf-8').read()
if '__bmTarCreer' in s:
    sys.exit('vendor/tar.mjs est déjà retouché : reconstruire depuis construire.sh')


def une(a, b, nom, n=1):
    global s
    k = s.count(a)
    if k != n:
        sys.exit(f'retouche tar « {nom} » : {k} occurrence(s) au lieu de {n}')
    s = s.replace(a, b)


def motif(rx, rempl, nom, n=1, fonction=None):
    global s
    s, k = re.subn(rx, fonction or (lambda m: rempl), s)
    if k != n:
        sys.exit(f'retouche tar « {nom} » : {k} occurrence(s) au lieu de {n}')


# les fonctions du code minifié dont les ajouts se servent : retrouvées par leur forme (les noms courts changent
# d'une construction à l'autre), puis rangées dans __bmX à la fin du module
X = {}


def trouve(rx, noms, nom):
    m = re.search(rx, s)
    if not m:
        sys.exit(f'retouche tar : « {nom} » introuvable')
    for cle, val in zip(noms, m.groups()):
        if cle in X and X[cle] != val:
            sys.exit(f'retouche tar : {cle} = {X[cle]} ou {val} ?')
        X[cle] = val


I = r'([\w$]+)'
trouve(r'async function ' + I + r'\(r,e,t,i\)\{let n=\[\],s=\[\],a=r\.fs\.resolvePath\(e,t\);if\(' + I + r'\(r\)\)return\{entries:n,errors:\["tar: operation aborted"\]\}',
       ['Pe', 's1'], 'parcours')
trouve(r'e\.gzip\?o=await ' + I + r'\(n,' + I + r'\(r\)\):e\.bzip2\?o=await ' + I + r'\(n,[\w$]+\(r\)\):e\.xz\?o=await ' + I +
       r'\(n,[\w$]+\(r\)\):e\.zstd\?o=await ' + I + r'\(n,[\w$]+\(r\)\):o=await ' + I + r'\(n,[\w$]+\(r\)\)',
       ['Mn', 't1', 'Gn', 'jn', 'qn', 'W1'], 'compression')
trouve(r'let n,s=e\.gzip\|\|' + I + r'\(i\),a=e\.bzip2\|\|' + I + r'\(i\),o=e\.xz\|\|' + I + r'\(i\),c=e\.zstd\|\|' + I +
       r'\(i\);if\(s\?n=await ' + I + r'\(i,[\w$]+\(r\)\):a\?n=await ' + I + r'\(i,[\w$]+\(r\)\):o\?n=await ' + I +
       r'\(i,[\w$]+\(r\)\):c\?n=await ' + I + r'\(i,[\w$]+\(r\)\):n=await ' + I + r'\(i,[\w$]+\(r\)\)',
       ['r2', 'i2', 'n2', 'o2', 't2', 's2', 'a2', 'l2', 'M1'], 'décompression')
trouve(r'function ' + I + r'\(\)\{return\{stdout:"",stderr:`tar: operation aborted', ['_1'], 'arrêt')
trouve(r'function ' + I + r'\(r,e\)\{if\(e<=0\)return r;let t=r\.split\("/"\)', ['c2'], '--strip')
trouve(r'function ' + I + r'\(r\)\{return r\.split\("/"\)\.some\(e=>e==="\.\."\)\}', ['u2'], '..')
trouve(r'function ' + I + r'\(r,e\)\{let t=r\.includes\("/"\)\?r\.substring\(r\.lastIndexOf\("/"\)\+1\):r;for\(let i of e\)', ['gt'], '--exclude')
trouve(r'e\.wildcards\?w=t\.some\(g=>' + I + r'\(f,g\)\|\|', ['De'], '--wildcards')
trouve(r'function ' + I + r'\(r,e\)\{let t=e\?"d":"-",i=\[r&256', ['jt'], 'droits')
trouve(I + r'\.Buffer\.from\(o\)\.toString\("latin1"\)', ['B'], 'Buffer')
m = re.search(r'function ' + I + r'\(r,e\)\{return\{stdout:"",stderr:e\.startsWith\("--"\)\?`\$\{r\}: unrecognized option', s)
if not m:
    sys.exit('retouche tar : message d\'option inconnue introuvable')
OT = m.group(1)

# 1. options
une('wildcards:!1},i=[],n=0;', 'wildcards:!1,delete:!1,diff:!1,removeFiles:!1,skipOld:!1},i=[],n=0;', 'options par défaut')
une('case"k":t.keepOldFiles=!0;break;', 'case"k":t.keepOldFiles=!0;break;case"d":t.diff=!0;break;', 'option -d')
une('else if(s==="-m"||s==="--touch")t.touch=!0;',
    'else if(s==="--delete")t.delete=!0;else if(s==="-d"||s==="--diff"||s==="--compare")t.diff=!0;'
    'else if(s==="--remove-files")t.removeFiles=!0;else if(s==="--skip-old-files")t.skipOld=!0;'
    'else if(s==="-m"||s==="--touch")t.touch=!0;', 'options longues')
une(OT + '("tar",', '__bmOt(', 'option inconnue', n=2)
s, k = re.subn(r"stderr:`tar: option requires an argument -- '(\w)'\n`,exitCode:2",
               lambda m: 'stderr:"tar: option requires an argument -- \'' + m.group(1) + '\'\\n"+__bmEssai,exitCode:64', s)
if k != 8:
    sys.exit(f'retouche tar « argument manquant » : {k} occurrence(s) au lieu de 8')

# 2. une seule opération, messages de GNU tar
une('s=[i.create,i.append,i.update,i.extract,i.list].filter(Boolean).length;',
    's=[i.create,i.append,i.update,i.extract,i.list,i.delete,i.diff].filter(Boolean).length;', 'opérations')
motif(r'if\(s===0\)return\{stdout:"",stderr:`tar: You must specify one of -c, -r, -u, -x, or -t\n`,exitCode:2\};',
      'if(s===0)return{stdout:"",stderr:"tar: You must specify one of the \'-Acdtrux\', \'--delete\' or \'--test-label\' options\\n"+__bmEssai,exitCode:2};',
      'aucune opération')
motif(r'if\(s>1\)return\{stdout:"",stderr:`tar: You may not specify more than one of -c, -r, -u, -x, or -t\n`,exitCode:2\};',
      'if(s>1)return{stdout:"",stderr:"tar: You may not specify more than one \'-Acdtrux\', \'--delete\' or  \'--test-label\' option\\n"+__bmEssai,exitCode:2};',
      'plusieurs opérations')
motif(r'if\(\(i\.append\|\|i\.update\)&&a>0\)return\{stdout:"",stderr:`tar: Cannot append/update compressed archives - decompress first\n`,exitCode:2\};',
      'if((i.append||i.update||i.delete)&&a>0)return{stdout:"",stderr:"tar: Cannot update compressed archives\\n"+__bmEssai,exitCode:2};',
      'archive compressée')

# 3. -T - : la liste des noms sur l'entrée standard
une('if(i.filesFrom){let c=e.fs.resolvePath(e.cwd,i.filesFrom);try{let u=(await e.fs.readFile(c))',
    'if(i.filesFrom){let c=e.fs.resolvePath(e.cwd,i.filesFrom);try{let u=(i.filesFrom==="-"?String(e.stdin||""):await e.fs.readFile(c))',
    '-T -')

# 4. les opérations réécrites
motif(r'return i\.create\?[\w$]+\(e,i,o\):i\.append\?[\w$]+\(e,i,o\):i\.update\?([\w$]+)\(e,i,o\):i\.extract\?[\w$]+\(e,i,o\):[\w$]+\(e,i,o\)',
      None, 'aiguillage', fonction=lambda m: 'return i.delete?__bmTarSupprimer(e,i,o):i.diff?__bmTarComparer(e,i,o):i.create?__bmTarCreer(e,i,o):'
      'i.append?__bmTarAjouter(e,i,o):i.update?' + m.group(1) + '(e,i,o):i.extract?__bmTarExtraire(e,i,o):__bmTarLister(e,i,o)')

# 4 bis. GNU tar écrit l'archive par blocs de 10 240 octets (20 × 512) : une petite archive fait 10 240 octets
motif(r'(let s=r\.map\([\w$]+\),a=await [\w$]+\(s\);)(if\(t\.signal\?\.throwIfAborted\(\),a\.length>t\.maxArchiveSize\))',
      None, 'blocs de 10240', fonction=lambda m: m.group(1) + 'a=__bmBourrer(a);' + m.group(2))

# 5. propriétaire écrit dans l'archive, et relu
une('uid:r.uid??0,gid:r.gid??0,size:n,mtime:r.mtime??new Date,type:e,linkname:r.linkTarget??"",uname:"user",gname:"user"}',
    'uid:r.uid??1000,gid:r.gid??1000,size:n,mtime:r.mtime??new Date,type:e,linkname:r.linkTarget??"",uname:r.uname??"maxime",gname:r.gname??"maxime"}',
    'propriétaire écrit')
une('uid:a.header.uid??0,gid:a.header.gid??0,size:a.header.size,',
    'uid:a.header.uid??0,gid:a.header.gid??0,uname:a.header.uname||void 0,gname:a.header.gname||void 0,size:a.header.size,',
    'propriétaire lu')

# 6. fichier absent ou illisible à l'archivage : « Cannot stat » / « Cannot open » comme GNU tar
motif(r'catch\(o\)\{let c=o instanceof Error\?o\.message:"unknown error";s\.push\(`tar: \$\{t\}: \$\{c\}`\)\}',
      'catch(o){s.push(__bmTarMsg(t,o))}', 'erreur à l\'archivage')

ajouts = open(os.path.join(ICI, 'tar-ajouts.js'), encoding='utf-8').read()
alias = 'var __bmX={' + ','.join(f'{k}:{v}' if k != 'B' else f'B:{v}' for k, v in X.items()) + '};\n'
open(chemin, 'w', encoding='utf-8').write(ajouts + s + '\n' + alias)
print('vendor/tar.mjs retouché')
