#!/usr/bin/env bash
supprimer=non
if [[ "${1:-}" == "-s" ]]; then
  supprimer=oui
  shift
fi
if (( $# != 1 )); then
  echo "usage : $0 [-s] dossier" >&2
  exit 80
fi
if [[ ! -d "$1" ]]; then
  echo "dossier introuvable : $1" >&2
  exit 81
fi
n=0
while IFS= read -r lien; do
  if [[ ! -e "$lien" ]]; then
    n=$(( n + 1 ))
    if [[ "$supprimer" == oui ]]; then
      rm -f -- "$lien"
      echo "supprime : $lien"
    else
      echo "casse : $lien -> $(readlink -- "$lien")"
    fi
  fi
done < <(find "$1" -type l | sort)
echo "$n lien(s) casse(s)"
if (( n > 0 )) && [[ "$supprimer" == non ]]; then
  exit 1
fi
