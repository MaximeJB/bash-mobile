#!/usr/bin/env bash
garder=3
if [[ "${1:-}" == "-k" ]]; then
  garder="${2:-}"
  shift 2 2>/dev/null || shift
fi
if [[ ! "$garder" =~ ^[0-9]+$ ]] || (( garder < 1 )); then
  echo "erreur : nombre de copies a garder invalide" >&2
  exit 80
fi
if [[ $# -ne 1 ]]; then
  echo "usage : rotation.sh [-k garder] fichier" >&2
  exit 80
fi
f="$1"
if [[ ! -f "$f" ]]; then
  echo "erreur : $f n'est pas un fichier" >&2
  exit 81
fi
rm -f -- "$f.$garder"
for (( i = garder - 1; i >= 1; i-- )); do
  if [[ -e "$f.$i" ]]; then
    mv -- "$f.$i" "$f.$(( i + 1 ))"
  fi
done
mv -- "$f" "$f.1"
: > "$f"
echo "rotation de $f : $garder copie(s) gardee(s)"
for (( i = 1; i <= garder; i++ )); do
  [[ -e "$f.$i" ]] && echo "$f.$i"
done
exit 0
