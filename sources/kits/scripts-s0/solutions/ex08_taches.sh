#!/usr/bin/env bash
fichier="${TACHES:-$HOME/.taches}"

usage() {
  echo "usage : $0 ajouter texte... | voir | retirer | vider" >&2
  exit 80
}

nb_taches() {
  if [[ -f "$fichier" ]]; then
    wc -l < "$fichier"
  else
    echo 0
  fi
}

case "${1:-}" in
  ajouter)
    shift
    if (( $# == 0 )); then usage; fi
    echo "$*" >> "$fichier"
    echo "ajoute : $* ($(nb_taches) tache(s))"
    ;;
  voir)
    if (( $(nb_taches) == 0 )); then
      echo "aucune tache"
      exit 1
    fi
    n=0
    while IFS= read -r ligne; do
      n=$(( n + 1 ))
      echo "$n. $ligne"
    done < "$fichier"
    ;;
  retirer)
    if (( $(nb_taches) == 0 )); then
      echo "aucune tache"
      exit 1
    fi
    echo "retire : $(tail -n 1 "$fichier")"
    sed -i '$d' "$fichier"
    ;;
  vider)
    echo "liste videe : $(nb_taches) tache(s) supprimee(s)"
    rm -f -- "$fichier"
    ;;
  *)
    usage
    ;;
esac
