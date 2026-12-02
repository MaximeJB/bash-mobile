#!/bin/bash
# Reconstruit vendor/just-bash.mjs : just-bash (Apache-2.0) empaqueté pour le navigateur, avec les retouches listées plus bas.
# Usage : bash tools/moteur/construire.sh   (depuis la racine du dépôt ; demande node et npm)
set -euo pipefail
VERSION=3.6.1
ICI="$(cd "$(dirname "$0")" && pwd)"
RACINE="$(cd "$ICI/../.." && pwd)"
TRAVAIL="$(mktemp -d)"
cd "$TRAVAIL"
npm init -y >/dev/null
npm install --silent "just-bash@$VERSION" esbuild@0.25 pako buffer process >/dev/null
SRC=node_modules/just-bash/dist/bundle/browser.js
python3 "$ICI/retouches.py" "$SRC"
cp "$ICI/zlib-shim.js" "$ICI/injecter.js" .
printf "export { Bash, defineCommand, InMemoryFs } from 'just-bash';\n" > entree.js
npx esbuild entree.js --bundle --format=esm --platform=browser --minify --target=es2020 \
  --outfile="$RACINE/vendor/just-bash.mjs" --alias:node:zlib=./zlib-shim.js --inject:./injecter.js \
  --define:global=globalThis --log-level=warning
cp node_modules/just-bash/LICENSE "$RACINE/vendor/LICENSE-just-bash"
# tar : absent de l'empaquetage navigateur de just-bash ; on prend celui de l'empaquetage node (du JavaScript pur),
# chargé seulement quand un exercice s'en sert. xz et zstd (bibliothèques natives) restent indisponibles.
cp "$ICI/module-shim.js" "$ICI/async-shim.js" "$ICI/vide.js" "$ICI/injecter-tar.js" .
CHUNK=$(grep -l 'tarCommand' node_modules/just-bash/dist/bundle/chunks/tar-*.js | head -1)
TARIMPL=$(grep -o 'from"./chunk-[A-Z0-9]*.js"' "$CHUNK" | head -1 | sed 's/from"\.\///; s/"//')
printf "export { a as tarCommand } from './node_modules/just-bash/dist/bundle/chunks/%s';\n" "$TARIMPL" > entree-tar.js
grep -q 'tarCommand' "$CHUNK"
npx esbuild entree-tar.js --bundle --format=esm --platform=browser --minify --target=es2020 \
  --outfile="$RACINE/vendor/tar.mjs" --alias:node:module=./module-shim.js --alias:node:zlib=./zlib-shim.js \
  --alias:node:async_hooks=./async-shim.js --alias:node-liblzma=./vide.js --alias:@mongodb-js/zstd=./vide.js \
  --inject:./injecter-tar.js --define:global=globalThis --log-level=warning
python3 "$ICI/retouches_tar.py" "$RACINE/vendor/tar.mjs"
echo "vendor/tar.mjs : $(wc -c < "$RACINE/vendor/tar.mjs") octets"
echo "vendor/just-bash.mjs : $(wc -c < "$RACINE/vendor/just-bash.mjs") octets (just-bash $VERSION)"
rm -rf "$TRAVAIL"
