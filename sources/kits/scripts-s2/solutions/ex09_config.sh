#!/usr/bin/env bash
usage() {
  echo "usage : $0 fichier get cle | set cle valeur | del cle | list" >&2
  exit 80
}
cle_valide() { [[ "$1" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; }
est_reglage() { [[ "$1" == *=* ]] && cle_valide "${1%%=*}"; }

(( $# >= 2 )) || usage
fichier="$1"
action="$2"
shift 2
case "$action" in
  get|del) (( $# == 1 )) || usage ;;
  set)     (( $# == 2 )) || usage ;;
  list)    (( $# == 0 )) || usage ;;
  *)       usage ;;
esac
if [[ "$action" != list ]] && ! cle_valide "$1"; then
  echo "cle invalide : $1" >&2
  exit 80
fi
if [[ "$action" != set && ! -f "$fichier" ]]; then
  echo "fichier introuvable : $fichier" >&2
  exit 81
fi

case "$action" in
  get)
    while IFS= read -r ligne || [[ -n "$ligne" ]]; do
      if est_reglage "$ligne" && [[ "${ligne%%=*}" == "$1" ]]; then
        echo "${ligne#*=}"
        exit 0
      fi
    done < "$fichier"
    echo "cle absente : $1" >&2
    exit 1
    ;;
  list)
    while IFS= read -r ligne || [[ -n "$ligne" ]]; do
      if est_reglage "$ligne"; then echo "$ligne"; fi
    done < "$fichier"
    ;;
  set|del)
    verrou="$fichier.lock"
    if [[ -e "$verrou" ]]; then
      echo "fichier verrouille : $verrou existe deja" >&2
      exit 82
    fi
    : > "$verrou" || exit 82
    tmp=""
    trap 'rm -f -- "$verrou" "$tmp"' EXIT
    tmp=$(mktemp "$(dirname -- "$fichier")/.config.XXXXXX") || exit 82
    if [[ -f "$fichier" ]]; then chmod --reference="$fichier" -- "$tmp"; fi
    trouve=non
    if [[ -f "$fichier" ]]; then
      while IFS= read -r ligne || [[ -n "$ligne" ]]; do
        if est_reglage "$ligne" && [[ "${ligne%%=*}" == "$1" ]]; then
          trouve=oui
          if [[ "$action" == set ]]; then echo "$1=$2"; fi
        else
          echo "$ligne"
        fi
      done < "$fichier" > "$tmp"
    fi
    if [[ "$trouve" == non ]]; then
      if [[ "$action" == del ]]; then
        echo "cle absente : $1" >&2
        exit 1
      fi
      echo "$1=$2" >> "$tmp"
    fi
    mv -- "$tmp" "$fichier"
    case "$action/$trouve" in
      set/oui) echo "modifie : $1" ;;
      set/non) echo "ajoute : $1" ;;
      del/oui) echo "supprime : $1" ;;
    esac
    ;;
esac
