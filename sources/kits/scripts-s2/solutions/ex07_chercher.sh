#!/usr/bin/env bash
usage() {
  echo "usage : $0 [-e ext] [-m octets] [-p profondeur] [-c] dossier" >&2
  exit 80
}
ext=""
min=""
prof=""
compter=non
while getopts "ce:m:p:" opt; do
  case "$opt" in
    c) compter=oui ;;
    e) ext="${OPTARG#.}" ;;
    m) min="$OPTARG" ;;
    p) prof="$OPTARG" ;;
    *) usage ;;
  esac
done
shift $(( OPTIND - 1 ))
(( $# == 1 )) || usage
[[ -z "$min" || "$min" =~ ^[0-9]+$ ]] || usage
[[ -z "$prof" || "$prof" =~ ^[1-9][0-9]*$ ]] || usage
dossier="$1"
if [[ ! -d "$dossier" ]]; then
  echo "dossier introuvable : $dossier" >&2
  exit 81
fi
criteres=()
if [[ -n "$prof" ]]; then criteres+=(-maxdepth "$prof"); fi
criteres+=(-type f)
if [[ -n "$ext" ]]; then criteres+=(-name "*.$ext"); fi
if [[ -n "$min" ]]; then criteres+=(-size "+${min}c"); fi
resultats=$(find "$dossier" "${criteres[@]}" | sort)
if [[ -z "$resultats" ]]; then
  n=0
else
  n=$(wc -l <<< "$resultats")
  if [[ "$compter" == non ]]; then echo "$resultats"; fi
fi
echo "$n fichier(s)"
