#!/usr/bin/env bash
carnet="${CARNET:-$HOME/.carnet}"
usage() {
  echo "usage : carnet.sh ajouter texte... | liste [n] | cherche motif | supprime numero" >&2
  exit 80
}
numerote() { while IFS= read -r l; do echo "${l%%:*}. ${l#*:}"; done; }
case "${1:-}" in
  ajouter)
    shift
    [[ $# -ge 1 ]] || usage
    echo "$(date '+%Y-%m-%d %H:%M') | $*" >> "$carnet"
    echo "ajoute ($(wc -l < "$carnet") notes)"
    ;;
  liste)
    n="${2:-5}"
    [[ "$n" =~ ^[0-9]+$ ]] || usage
    if [[ ! -s "$carnet" ]]; then echo "carnet vide"; exit 1; fi
    grep -n '' "$carnet" | tail -n "$n" | numerote
    ;;
  cherche)
    [[ $# -eq 2 ]] || usage
    resultat=$(grep -n -i -- "$2" "$carnet" 2>/dev/null)
    if [[ -z "$resultat" ]]; then echo "aucune note"; exit 1; fi
    numerote <<< "$resultat"
    ;;
  supprime)
    [[ $# -eq 2 && "$2" =~ ^[0-9]+$ ]] || usage
    total=$( [[ -f "$carnet" ]] && wc -l < "$carnet" || echo 0 )
    if (( $2 < 1 || $2 > total )); then
      echo "erreur : pas de note numero $2" >&2
      exit 81
    fi
    ligne=$(sed -n "${2}p" "$carnet")
    sed -i "${2}d" "$carnet"
    echo "supprime : $ligne"
    ;;
  *) usage ;;
esac
