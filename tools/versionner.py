#!/usr/bin/env python3
"""Met la même version (empreinte du code) dans tous les « ?v=… » : index.html, js/*.mjs, sw.js.
Un téléphone qui a gardé l'ancienne version en cache recharge alors tout d'un coup, sans mélanger
d'anciens et de nouveaux modules. L'empreinte ne dépend pas des ?v= eux-mêmes."""
import glob
import hashlib
import os
import re

RACINE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(RACINE)
code = sorted(['index.html', 'sw.js', 'css/app.css', 'vendor/just-bash.mjs', 'vendor/tar.mjs', 'manifest.webmanifest']
              + glob.glob('js/*.mjs') + glob.glob('js/*.js'))
h = hashlib.sha1()
for f in code:
    t = open(f, encoding='utf-8').read()
    h.update(f.encode() + b'\0' + re.sub(r'\?v=\w+', '?v=', re.sub(r"VERSION = 'v=\w+'", "VERSION = ''", t)).encode())
v = h.hexdigest()[:10]
for f in ['index.html', 'sw.js'] + glob.glob('js/*.mjs'):
    t = open(f, encoding='utf-8').read()
    n = re.sub(r'\?v=\w+', '?v=' + v, t)
    n = re.sub(r"VERSION = 'v=\w+'", "VERSION = 'v=" + v + "'", n)
    if n != t:
        open(f, 'w', encoding='utf-8').write(n)
print('version du code :', v)
