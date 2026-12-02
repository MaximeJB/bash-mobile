#!/usr/bin/env bash
supprimer=non
if [[ "${1:-}" == "-s" ]]; then supprimer=oui; shift; fi
if [[ $# -ne 1 ]]; then
  echo "usage : doublons.sh [-s] dossier" >&2
  exit 80
fi
if [[ ! -d "$1" ]]; then
  echo "erreur : $1 n'est pas un dossier" >&2
  exit 81
fi
cd "$1" || exit 81
# Chaque groupe est une ligne ; les noms y sont separes par "/",
# le seul caractere qu'un nom de fichier ne peut pas contenir.
groupes=""
precedent=""
groupe=""
taille=0
while read -r empreinte nom; do
  if [[ "$empreinte" == "$precedent" ]]; then
    groupe+="/$nom"
    (( taille++ ))
  else
    (( taille > 1 )) && groupes+="$groupe"$'\n'
    groupe="$nom"
    taille=1
    precedent="$empreinte"
  fi
done < <(for f in *; do [[ -f "$f" ]] && md5sum -- "$f"; done | sort -k1,1 -k2)
(( taille > 1 )) && groupes+="$groupe"$'\n'
nb=0
while IFS=/ read -r -a noms; do
  (( ${#noms[@]} == 0 )) && continue
  liste=$(printf '%s, ' "${noms[@]}")
  echo "doublons : ${liste%, }"
  if [[ "$supprimer" == oui ]]; then
    for nom in "${noms[@]:1}"; do
      rm -f -- "$nom"
      echo "supprime : $nom"
    done
  fi
  (( nb++ ))
done < <(printf '%s' "$groupes" | sort)
echo "$nb groupe(s) de doublons"
