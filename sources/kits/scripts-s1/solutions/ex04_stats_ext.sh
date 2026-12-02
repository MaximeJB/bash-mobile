#!/usr/bin/env bash
if [[ $# -ne 1 ]]; then
  echo "usage : stats_ext.sh dossier" >&2
  exit 80
fi
if [[ ! -d "$1" ]]; then
  echo "erreur : $1 n'est pas un dossier" >&2
  exit 81
fi
total=0
liste=""
for f in "$1"/*; do
  [[ -f "$f" ]] || continue
  nom="${f##*/}"
  if [[ "$nom" == *.* ]]; then ext="${nom##*.}"; ext="${ext,,}"; else ext="(aucune)"; fi
  liste+="$ext"$'\n'
  (( total++ ))
done
if (( total > 0 )); then
  printf '%s' "$liste" | sort | uniq -c | sort -k1,1nr -k2,2 | while read -r nb ext; do
    echo "$ext $nb"
  done
fi
echo "total $total"
