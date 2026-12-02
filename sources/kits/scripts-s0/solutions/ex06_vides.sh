#!/usr/bin/env bash
forcer=non
if [[ "${1:-}" == "-f" ]]; then
  forcer=oui
  shift
fi
if (( $# != 1 )); then
  echo "usage : $0 [-f] dossier" >&2
  exit 80
fi
if [[ ! -d "$1" ]]; then
  echo "dossier introuvable : $1" >&2
  exit 81
fi
ns=0
ng=0
for f in "$1"/*; do
  [[ -f "$f" && ! -s "$f" ]] || continue
  nom="${f##*/}"
  if [[ "$forcer" == oui ]]; then
    rep=o
  else
    rep=""
    read -r -p "supprimer $nom ? (o/n) " rep
  fi
  case "${rep,,}" in
    o|oui)
      rm -f -- "$f"
      echo "supprime : $nom"
      ns=$(( ns + 1 ))
      ;;
    *)
      echo "garde : $nom"
      ng=$(( ng + 1 ))
      ;;
  esac
done
echo "$ns supprime(s), $ng garde(s)"
