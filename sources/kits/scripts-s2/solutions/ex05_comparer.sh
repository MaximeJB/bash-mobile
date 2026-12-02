#!/usr/bin/env bash
silence=non
if [[ "${1:-}" == "-q" ]]; then
  silence=oui
  shift
fi
if (( $# != 2 )); then
  echo "usage : $0 [-q] dossier1 dossier2" >&2
  exit 80
fi
g="$1"
d="$2"
for x in "$g" "$d"; do
  if [[ ! -d "$x" ]]; then
    echo "dossier introuvable : $x" >&2
    exit 81
  fi
done
afficher() {
  if [[ "$silence" == non ]]; then echo "$1"; fi
}
ng=0
nd=0
ndiff=0
nid=0
while IFS= read -r nom; do
  if [[ ! -f "$d/$nom" ]]; then
    afficher "< $nom"
    ng=$(( ng + 1 ))
  elif [[ ! -f "$g/$nom" ]]; then
    afficher "> $nom"
    nd=$(( nd + 1 ))
  elif ! cmp -s -- "$g/$nom" "$d/$nom"; then
    afficher "! $nom"
    ndiff=$(( ndiff + 1 ))
  else
    nid=$(( nid + 1 ))
  fi
done < <(for f in "$g"/* "$d"/*; do [[ -f "$f" ]] && echo "${f##*/}"; done | sort -u)
afficher "$ng a gauche seulement, $nd a droite seulement, $ndiff different(s), $nid identique(s)"
if (( ng + nd + ndiff > 0 )); then
  exit 1
fi
