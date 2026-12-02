#!/usr/bin/env bash
if (( $# > 1 )); then
  echo "usage : $0 [dossier]" >&2
  exit 80
fi
dossier="${1:-.}"
if [[ ! -d "$dossier" ]]; then
  echo "dossier introuvable : $dossier" >&2
  exit 81
fi
nd=0
nf=0
for e in "$dossier"/*; do
  if [[ -d "$e" ]]; then
    echo "[D] ${e##*/}/"
    nd=$(( nd + 1 ))
  fi
done
for e in "$dossier"/*; do
  if [[ -f "$e" ]]; then
    echo "[F] ${e##*/}"
    nf=$(( nf + 1 ))
  fi
done
echo "$nd dossier(s), $nf fichier(s)"
