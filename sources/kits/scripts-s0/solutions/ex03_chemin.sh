#!/usr/bin/env bash
if (( $# == 0 )); then
  echo "usage : $0 chemin..." >&2
  exit 80
fi
for p in "$@"; do
  nom="${p##*/}"
  if [[ "$p" != */* ]]; then
    dossier="."
  else
    dossier="${p%/*}"
    if [[ -z "$dossier" ]]; then dossier="/"; fi
  fi
  if [[ "${nom#.}" == *.* ]]; then
    ext="${nom##*.}"
    base="${nom%.*}"
  else
    ext="(aucune)"
    base="$nom"
  fi
  echo "dossier=$dossier | nom=$nom | base=$base | ext=$ext"
done
