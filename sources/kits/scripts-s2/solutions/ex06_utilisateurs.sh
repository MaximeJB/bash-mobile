#!/usr/bin/env bash
usage() {
  echo "usage : $0 [-s shell] [fichier]" >&2
  exit 80
}
filtre=""
if [[ "${1:-}" == "-s" ]]; then
  (( $# >= 2 )) || usage
  filtre="$2"
  shift 2
fi
(( $# <= 1 )) || usage
[[ "${1:-}" != -* ]] || usage
fichier="${1:-/etc/passwd}"
if [[ ! -f "$fichier" ]]; then
  echo "fichier introuvable : $fichier" >&2
  exit 81
fi
comptes=""
n=0
while IFS=: read -r login _ uid _ commentaire _ shell; do
  [[ -z "$login" || "$login" == \#* ]] && continue
  [[ "$uid" =~ ^[0-9]+$ ]] || continue
  (( uid >= 1000 && uid != 65534 )) || continue
  [[ -z "$filtre" || "$shell" == "$filtre" ]] || continue
  nom="${commentaire%%,*}"
  comptes+="$uid:$login:${nom:--}"$'\n'
  n=$(( n + 1 ))
done < "$fichier"
printf '%-12s %5s  %s\n' LOGIN UID NOM
printf '%s' "$comptes" | sort -t: -k1,1n -k2,2 | while IFS=: read -r uid login nom; do
  printf '%-12s %5s  %s\n' "$login" "$uid" "$nom"
done
echo "$n compte(s)"
