#!/usr/bin/env bash
liste=non
if [[ "${1:-}" == "-l" ]]; then liste=oui; shift; fi
if [[ $# -ne 1 ]]; then
  echo "usage : version.sh [-l] fichier" >&2
  exit 80
fi
f="$1"
max=0
numeros=""
for v in "$f".v*; do
  n="${v##*.v}"
  [[ -f "$v" && "$n" =~ ^[0-9]+$ ]] || continue
  numeros+="$n"$'\n'
  (( n > max )) && max=$n
done
if [[ "$liste" == oui ]]; then
  if (( max == 0 )); then
    echo "aucune version"
    exit 1
  fi
  printf '%s' "$numeros" | sort -n | while read -r n; do echo "$f.v$n"; done
  exit 0
fi
if [[ ! -f "$f" ]]; then
  echo "erreur : $f n'est pas un fichier" >&2
  exit 81
fi
cp -p -- "$f" "$f.v$(( max + 1 ))"
echo "copie : $f.v$(( max + 1 ))"
