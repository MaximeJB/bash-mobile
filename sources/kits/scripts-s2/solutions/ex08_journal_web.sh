#!/usr/bin/env bash
usage() {
  echo "usage : $0 [-n nombre] journal" >&2
  exit 80
}
top=3
if [[ "${1:-}" == "-n" ]]; then
  [[ "${2:-}" =~ ^[1-9][0-9]*$ ]] || usage
  top="$2"
  shift 2
fi
(( $# == 1 )) || usage
if [[ ! -f "$1" ]]; then
  echo "journal introuvable : $1" >&2
  exit 81
fi
motif='^[0-9.]+ - - \[[^]]+\] "[A-Z]+ ([^ ]+) HTTP/[0-9.]+" ([1-5][0-9]{2}) ([0-9]+|-)$'
valides=0
invalides=0
octets=0
codes=""
erreurs=""
while IFS= read -r ligne || [[ -n "$ligne" ]]; do
  if [[ "$ligne" =~ $motif ]]; then
    chemin="${BASH_REMATCH[1]}"
    code="${BASH_REMATCH[2]}"
    taille="${BASH_REMATCH[3]}"
    valides=$(( valides + 1 ))
    codes+="$code"$'\n'
    if (( code >= 400 )); then erreurs+="$chemin"$'\n'; fi
    if [[ "$taille" != "-" ]]; then octets=$(( octets + 10#$taille )); fi
  else
    invalides=$(( invalides + 1 ))
  fi
done < "$1"
echo "requetes : $valides valide(s), $invalides invalide(s)"
printf '%s' "$codes" | sort | uniq -c | while read -r nb code; do
  echo "code $code : $nb"
done
echo "pages en erreur ($top max) :"
printf '%s' "$erreurs" | sort | uniq -c | sort -k1,1nr -k2,2 | head -n "$top" | while read -r nb chemin; do
  echo "  $nb $chemin"
done
echo "octets : $octets"
