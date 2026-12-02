#!/usr/bin/env bash
if (( $# < 1 || $# > 2 )); then
  echo "usage : $0 liste [dossier]" >&2
  exit 80
fi
liste="$1"
dossier="${2:-.}"
if [[ ! -f "$liste" ]]; then
  echo "liste introuvable : $liste" >&2
  exit 81
fi
if [[ ! -d "$dossier" ]]; then
  echo "dossier introuvable : $dossier" >&2
  exit 81
fi
p=0
m=0
while read -r ligne || [[ -n "$ligne" ]]; do
  if [[ -z "$ligne" || "$ligne" == \#* ]]; then
    continue
  fi
  if [[ -e "$dossier/$ligne" ]]; then
    echo "ok : $ligne"
    p=$(( p + 1 ))
  else
    echo "MANQUANT : $ligne"
    m=$(( m + 1 ))
  fi
done < "$liste"
echo "$p present(s), $m manquant(s)"
if (( m > 0 )); then
  exit 1
fi
