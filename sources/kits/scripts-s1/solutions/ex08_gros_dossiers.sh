#!/usr/bin/env bash
seuil=100
if [[ "${1:-}" == "-s" ]]; then
  seuil="${2:-}"
  shift 2 2>/dev/null || shift
fi
if [[ ! "$seuil" =~ ^[0-9]+$ ]]; then
  echo "erreur : seuil invalide" >&2
  exit 80
fi
if [[ $# -ne 1 ]]; then
  echo "usage : gros_dossiers.sh [-s seuil_ko] dossier" >&2
  exit 80
fi
if [[ ! -d "$1" ]]; then
  echo "erreur : $1 n'est pas un dossier" >&2
  exit 81
fi
code=0
lignes=""
for d in "$1"/*/; do
  [[ -d "$d" ]] || continue
  nom="${d%/}"
  nom="${nom##*/}"
  octets=0
  while IFS= read -r t; do
    (( octets += t ))
  done < <(find "$d" -type f -printf '%s\n')
  ko=$(( octets / 1024 ))
  lignes+="$ko $nom"$'\n'
done
while read -r ko nom; do
  [[ -z "$ko" ]] && continue
  if (( ko >= seuil )); then
    echo "$ko $nom !"
    code=2
  else
    echo "$ko $nom"
  fi
done < <(printf '%s' "$lignes" | sort -k1,1nr)
exit "$code"
