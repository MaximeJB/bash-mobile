#!/usr/bin/env bash
if (( $# < 3 )); then
  echo "usage : $0 ancienne nouvelle fichier..." >&2
  exit 80
fi
ancienne="${1#.}"
nouvelle="${2#.}"
shift 2
code=0
n=0
for f in "$@"; do
  if [[ ! -f "$f" ]]; then
    echo "introuvable : $f" >&2
    code=1
    continue
  fi
  if [[ "$f" != *."$ancienne" ]]; then
    echo "ignore : $f"
    continue
  fi
  cible="${f%."$ancienne"}.$nouvelle"
  if [[ -e "$cible" ]]; then
    echo "existe deja : $cible" >&2
    code=1
    continue
  fi
  mv -- "$f" "$cible"
  echo "$f -> $cible"
  n=$(( n + 1 ))
done
echo "$n fichier(s) renomme(s)"
exit "$code"
