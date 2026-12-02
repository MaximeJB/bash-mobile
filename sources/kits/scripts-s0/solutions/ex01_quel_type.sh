#!/usr/bin/env bash
if (( $# == 0 )); then
  echo "usage : $0 chemin..." >&2
  exit 80
fi
code=0
for c in "$@"; do
  if [[ -d "$c" ]]; then
    echo "$c : dossier"
  elif [[ -f "$c" ]]; then
    echo "$c : fichier, $(wc -c < "$c") octet(s)"
  elif [[ -e "$c" ]]; then
    echo "$c : autre"
  else
    echo "introuvable : $c" >&2
    code=1
  fi
done
exit "$code"
