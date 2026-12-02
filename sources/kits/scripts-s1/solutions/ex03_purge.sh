#!/usr/bin/env bash
essai=non
if [[ "${1:-}" == "-n" ]]; then essai=oui; shift; fi
if [[ $# -lt 2 || $# -gt 3 ]]; then
  echo "usage : purge.sh [-n] dossier jours [motif]" >&2
  exit 80
fi
dossier="$1"; jours="$2"; motif="${3:-*}"
if [[ ! "$jours" =~ ^[0-9]+$ ]]; then
  echo "erreur : '$jours' n'est pas un nombre de jours" >&2
  exit 80
fi
if [[ ! -d "$dossier" ]]; then
  echo "erreur : $dossier n'est pas un dossier" >&2
  exit 81
fi
n=0
while IFS= read -r f; do
  if [[ "$essai" == oui ]]; then
    echo "a supprimer : $f"
  else
    rm -f -- "$f"
    echo "supprime : $f"
  fi
  (( n++ ))
done < <(find "$dossier" -maxdepth 1 -type f -name "$motif" -mtime +"$jours" | sort)
echo "$n fichier(s)"
