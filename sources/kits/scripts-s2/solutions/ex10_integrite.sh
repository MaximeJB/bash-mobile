#!/usr/bin/env bash
usage() {
  echo "usage : $0 enregistrer|verifier dossier etat" >&2
  exit 80
}
(( $# == 3 )) || usage
action="$1"
dossier="$2"
etat="$3"
case "$action" in
  enregistrer|verifier) ;;
  *) usage ;;
esac
if [[ ! -d "$dossier" ]]; then
  echo "dossier introuvable : $dossier" >&2
  exit 81
fi

empreintes() { # "<empreinte>  <chemin relatif>" pour chaque fichier, tries par chemin
  (
    cd "$dossier" || exit 81
    find . -type f -printf '%P\n' | sort | while IFS= read -r f; do
      md5sum -- "$f"
    done
  )
}

if [[ "$action" == enregistrer ]]; then
  empreintes > "$etat"
  echo "$(wc -l < "$etat") fichier(s) enregistre(s)"
  exit 0
fi

if [[ ! -f "$etat" ]]; then
  echo "etat introuvable : $etat" >&2
  exit 81
fi
declare -A avant
while IFS= read -r ligne; do
  avant["${ligne:34}"]="${ligne:0:32}"
done < "$etat"

modifies=()
nouveaux=()
while IFS= read -r ligne; do
  h="${ligne:0:32}"
  f="${ligne:34}"
  if [[ -z "${avant[$f]+x}" ]]; then
    nouveaux+=("$f")
  else
    if [[ "${avant[$f]}" != "$h" ]]; then modifies+=("$f"); fi
    unset -v 'avant[$f]'
  fi
done < <(empreintes)

for f in "${modifies[@]}"; do echo "modifie : $f"; done
for f in "${nouveaux[@]}"; do echo "nouveau : $f"; done
ns=0
if (( ${#avant[@]} > 0 )); then
  while IFS= read -r f; do
    echo "supprime : $f"
    ns=$(( ns + 1 ))
  done < <(printf '%s\n' "${!avant[@]}" | sort)
fi
if (( ${#modifies[@]} + ${#nouveaux[@]} + ns == 0 )); then
  echo "aucun changement"
  exit 0
fi
echo "${#modifies[@]} modifie(s), ${#nouveaux[@]} nouveau(x), $ns supprime(s)"
exit 1
