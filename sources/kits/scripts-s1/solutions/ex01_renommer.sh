#!/usr/bin/env bash
if [[ $# -eq 0 ]]; then
  echo "usage : renommer.sh fichier..." >&2
  exit 80
fi
code=0
for f in "$@"; do
  if [[ ! -e "$f" ]]; then
    echo "introuvable : $f" >&2
    code=1
    continue
  fi
  nom="${f##*/}"
  if [[ "$f" == */* ]]; then dossier="${f%/*}/"; else dossier=""; fi
  nouveau="${nom,,}"
  nouveau="${nouveau// /_}"
  [[ "$nom" == "$nouveau" ]] && continue
  cible="${dossier}${nouveau}"
  if [[ -e "$cible" ]]; then
    echo "existe deja : $cible" >&2
    code=1
    continue
  fi
  mv -- "$f" "$cible"
  echo "$f -> $cible"
done
exit "$code"
