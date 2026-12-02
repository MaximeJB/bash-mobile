#!/usr/bin/env bash
essai=non
effacer=non
while [[ "${1:-}" == -* ]]; do
  case "$1" in
    -n) essai=oui ;;
    -d) effacer=oui ;;
    *) echo "option inconnue : $1" >&2; exit 80 ;;
  esac
  shift
done
if [[ $# -ne 2 ]]; then
  echo "usage : synchro.sh [-n] [-d] source destination" >&2
  exit 80
fi
src="${1%/}"; dst="${2%/}"
if [[ ! -d "$src" ]]; then
  echo "erreur : $src n'est pas un dossier" >&2
  exit 81
fi
prefixe=""
[[ "$essai" == oui ]] && prefixe="[simulation] "
[[ "$essai" == non ]] && mkdir -p "$dst"
copies=0; maj=0; inchanges=0; supprimes=0
for f in "$src"/*; do
  [[ -f "$f" ]] || continue
  nom="${f##*/}"
  if [[ ! -e "$dst/$nom" ]]; then
    echo "${prefixe}copie : $nom"
    [[ "$essai" == non ]] && cp -p -- "$f" "$dst/$nom"
    (( copies++ ))
  elif [[ "$f" -nt "$dst/$nom" ]]; then
    echo "${prefixe}maj : $nom"
    [[ "$essai" == non ]] && cp -p -- "$f" "$dst/$nom"
    (( maj++ ))
  else
    (( inchanges++ ))
  fi
done
if [[ "$effacer" == oui && -d "$dst" ]]; then
  for f in "$dst"/*; do
    [[ -f "$f" ]] || continue
    nom="${f##*/}"
    if [[ ! -e "$src/$nom" ]]; then
      echo "${prefixe}supprime : $nom"
      [[ "$essai" == non ]] && rm -f -- "$f"
      (( supprimes++ ))
    fi
  done
fi
echo "copies $copies, maj $maj, inchanges $inchanges, supprimes $supprimes"
