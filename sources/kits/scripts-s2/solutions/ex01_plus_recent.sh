#!/usr/bin/env bash
if (( $# == 0 )); then
  echo "usage : $0 fichier..." >&2
  exit 80
fi
meilleur=""
for f in "$@"; do
  if [[ ! -f "$f" ]]; then
    echo "ignore : $f" >&2
    continue
  fi
  if [[ -z "$meilleur" || "$f" -nt "$meilleur" ]]; then
    meilleur="$f"
  fi
done
if [[ -z "$meilleur" ]]; then
  echo "aucun fichier"
  exit 1
fi
echo "plus recent : $meilleur"
