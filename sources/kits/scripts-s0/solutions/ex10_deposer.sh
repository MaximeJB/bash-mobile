#!/usr/bin/env bash
if (( $# < 2 )); then
  echo "usage : $0 destination fichier..." >&2
  exit 80
fi
dest="${1%/}"
shift
if [[ -e "$dest" && ! -d "$dest" ]]; then
  echo "pas un dossier : $dest" >&2
  exit 81
fi
mkdir -p -- "$dest"
code=0
for f in "$@"; do
  if [[ ! -f "$f" ]]; then
    echo "introuvable : $f" >&2
    code=1
    continue
  fi
  nom="${f##*/}"
  if [[ "${nom#.}" == *.* ]]; then
    base="${nom%.*}"
    ext=".${nom##*.}"
  else
    base="$nom"
    ext=""
  fi
  cible="$dest/$nom"
  i=1
  while [[ -e "$cible" ]]; do
    cible="$dest/${base}_$i$ext"
    i=$(( i + 1 ))
  done
  cp -- "$f" "$cible"
  echo "$f -> $cible"
done
exit "$code"
