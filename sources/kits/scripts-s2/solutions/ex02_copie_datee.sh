#!/usr/bin/env bash
if (( $# == 0 )); then
  echo "usage : $0 fichier..." >&2
  exit 80
fi
jour=$(date +%F)
code=0
for f in "$@"; do
  if [[ ! -f "$f" ]]; then
    echo "introuvable : $f" >&2
    code=1
    continue
  fi
  nom="${f##*/}"
  if [[ "$f" == */* ]]; then
    dossier="${f%/*}/"
  else
    dossier=""
  fi
  if [[ "${nom#.}" == *.* ]]; then
    copie="$dossier${nom%.*}_$jour.${nom##*.}"
  else
    copie="$dossier${nom}_$jour"
  fi
  if [[ -e "$copie" ]]; then
    echo "existe deja : $copie" >&2
    code=1
    continue
  fi
  cp -p -- "$f" "$copie"
  echo "$f -> $copie"
done
exit "$code"
