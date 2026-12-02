#!/usr/bin/env bash
if (( $# < 3 )); then
  echo "usage : $0 ancien nouveau fichier..." >&2
  exit 80
fi
ancien="$1"
nouveau="$2"
shift 2
mot_invalide() {
  echo "mot invalide : '$1' (lettres sans accent, chiffres, espaces, _ et - seulement)" >&2
  exit 80
}
[[ -n "$ancien" ]] || mot_invalide "$ancien"
case "$ancien" in *[!A-Za-z0-9_\ -]*) mot_invalide "$ancien" ;; esac
case "$nouveau" in *[!A-Za-z0-9_\ -]*) mot_invalide "$nouveau" ;; esac
code=0
total=0
nf=0
for f in "$@"; do
  if [[ ! -f "$f" ]]; then
    echo "introuvable : $f" >&2
    code=1
    continue
  fi
  n=$(grep -c -F -- "$ancien" "$f")
  if (( n == 0 )); then
    echo "inchange : $f"
    continue
  fi
  if [[ ! -e "$f.orig" ]]; then
    cp -p -- "$f" "$f.orig"
  fi
  sed -i "s/$ancien/$nouveau/g" "$f"
  echo "$f : $n ligne(s) modifiee(s)"
  total=$(( total + n ))
  nf=$(( nf + 1 ))
done
echo "$total ligne(s) modifiee(s) dans $nf fichier(s)"
exit "$code"
