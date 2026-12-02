#!/usr/bin/env bash
annuler=non
if [[ "${1:-}" == "-u" ]]; then annuler=oui; shift; fi
if [[ $# -ne 1 ]]; then
  echo "usage : ranger.sh [-u] dossier" >&2
  exit 80
fi
if [[ ! -d "$1" ]]; then
  echo "erreur : $1 n'est pas un dossier" >&2
  exit 81
fi
cd "$1" || exit 81
journal=".ranger.log"
if [[ "$annuler" == oui ]]; then
  if [[ ! -f "$journal" ]]; then
    echo "rien a annuler"
    exit 1
  fi
  while IFS=$'\t' read -r destination origine; do
    mv -n -- "$destination" "$origine"
    echo "$destination -> $origine"
  done < <(tac "$journal")
  rm -f -- "$journal"
  for d in images documents autres; do
    [[ -d "$d" ]] && rmdir --ignore-fail-on-non-empty "$d"
  done
  exit 0
fi
code=0
n=0
for f in *; do
  [[ -f "$f" ]] || continue
  if [[ "$f" == *.* ]]; then ext="${f##*.}"; ext="${ext,,}"; else ext=""; fi
  case "$ext" in
    jpg|jpeg|png) sous=images ;;
    pdf|txt|md|odt) sous=documents ;;
    *) sous=autres ;;
  esac
  if [[ -e "$sous/$f" ]]; then
    echo "existe deja : $sous/$f" >&2
    code=1
    continue
  fi
  mkdir -p "$sous"
  mv -- "$f" "$sous/$f"
  printf '%s\t%s\n' "$sous/$f" "$f" >> "$journal"
  echo "$f -> $sous/"
  (( n++ ))
done
echo "$n fichier(s) range(s)"
exit "$code"
