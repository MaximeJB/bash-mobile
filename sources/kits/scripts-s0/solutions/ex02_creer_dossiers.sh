#!/usr/bin/env bash
if (( $# < 2 )); then
  echo "usage : $0 base nom..." >&2
  exit 80
fi
base="${1%/}"
shift
if [[ -e "$base" && ! -d "$base" ]]; then
  echo "pas un dossier : $base" >&2
  exit 81
fi
mkdir -p -- "$base"
code=0
n=0
for nom in "$@"; do
  d="$base/$nom"
  if [[ -d "$d" ]]; then
    echo "existe deja : $d"
  elif [[ -e "$d" ]]; then
    echo "pas un dossier : $d" >&2
    code=1
  else
    mkdir -p -- "$d"
    echo "cree : $d"
    n=$(( n + 1 ))
  fi
done
echo "$n dossier(s) cree(s)"
exit "$code"
