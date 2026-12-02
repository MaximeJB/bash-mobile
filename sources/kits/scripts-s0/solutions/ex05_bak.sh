#!/usr/bin/env bash
restaurer=non
if [[ "${1:-}" == "-r" ]]; then
  restaurer=oui
  shift
fi
if (( $# == 0 )); then
  echo "usage : $0 [-r] fichier..." >&2
  exit 80
fi
code=0
for f in "$@"; do
  if [[ "$restaurer" == oui ]]; then
    if [[ -f "$f.bak" ]]; then
      mv -f -- "$f.bak" "$f"
      echo "restaure : $f"
    else
      echo "pas de sauvegarde : $f" >&2
      code=1
    fi
  else
    if [[ -f "$f" ]]; then
      cp -p -- "$f" "$f.bak"
      echo "sauvegarde : $f.bak"
    else
      echo "introuvable : $f" >&2
      code=1
    fi
  fi
done
exit "$code"
