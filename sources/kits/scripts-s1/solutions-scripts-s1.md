# Scripts Bash · Série 1 — Solutions

Une solution possible par exercice. La tienne peut être différente : elle est bonne si `./verifier.sh N` affiche tous les tests réussis.

## Ex 01 · renommer.sh

**L'énoncé en une ligne :** Renommer des fichiers en minuscules, espaces remplacés par `_`, sans jamais écraser, et un code de retour qui dit si tout s'est bien passé.

<details><summary>Solution</summary>

```bash
#!/usr/bin/env bash
if [[ $# -eq 0 ]]; then
  echo "usage : renommer.sh fichier..." >&2
  exit 80
fi
code=0
for f in "$@"; do
  if [[ ! -e "$f" ]]; then
    echo "introuvable : $f" >&2
    code=1
    continue
  fi
  nom="${f##*/}"
  if [[ "$f" == */* ]]; then dossier="${f%/*}/"; else dossier=""; fi
  nouveau="${nom,,}"
  nouveau="${nouveau// /_}"
  [[ "$nom" == "$nouveau" ]] && continue
  cible="${dossier}${nouveau}"
  if [[ -e "$cible" ]]; then
    echo "existe deja : $cible" >&2
    code=1
    continue
  fi
  mv -- "$f" "$cible"
  echo "$f -> $cible"
done
exit "$code"
```

**Points clés**

- `code=1` puis `continue` : on note l'échec et on passe au fichier suivant, au lieu de s'arrêter au premier problème.
- `${f##*/}` donne le nom, et `${f%/*}/` le dossier. On ne garde le dossier que si le chemin contient un `/`.
- Le test `[[ -e "$cible" ]]` avant `mv` protège d'un écrasement silencieux.
- `exit "$code"` à la fin : le résultat global est connu de celui qui lance le script.

</details>

## Ex 02 · version.sh

**L'énoncé en une ligne :** Créer `f.vN` avec N = plus grand numéro existant + 1, et lister les versions dans l'ordre numérique.

<details><summary>Solution</summary>

```bash
#!/usr/bin/env bash
liste=non
if [[ "${1:-}" == "-l" ]]; then liste=oui; shift; fi
if [[ $# -ne 1 ]]; then
  echo "usage : version.sh [-l] fichier" >&2
  exit 80
fi
f="$1"
max=0
numeros=""
for v in "$f".v*; do
  n="${v##*.v}"
  [[ -f "$v" && "$n" =~ ^[0-9]+$ ]] || continue
  numeros+="$n"$'\n'
  (( n > max )) && max=$n
done
if [[ "$liste" == oui ]]; then
  if (( max == 0 )); then
    echo "aucune version"
    exit 1
  fi
  printf '%s' "$numeros" | sort -n | while read -r n; do echo "$f.v$n"; done
  exit 0
fi
if [[ ! -f "$f" ]]; then
  echo "erreur : $f n'est pas un fichier" >&2
  exit 81
fi
cp -p -- "$f" "$f.v$(( max + 1 ))"
echo "copie : $f.v$(( max + 1 ))"
```

**Points clés**

- `for v in "$f".v*` : le motif est hors guillemets, le nom du fichier dedans.
- `[[ "$n" =~ ^[0-9]+$ ]]` écarte un `f.vieux` ou le motif resté tel quel quand aucune version n'existe.
- Le motif trie `v10` avant `v2` (ordre alphabétique) : d'où `sort -n` sur les numéros seuls.
- On cherche le maximum au lieu du premier numéro libre : une version supprimée ne voit jamais son numéro réutilisé.

</details>

## Ex 03 · purge.sh

**L'énoncé en une ligne :** Supprimer les vieux fichiers d'un dossier selon un motif, avec un mode simulation `-n`.

<details><summary>Solution</summary>

```bash
#!/usr/bin/env bash
essai=non
if [[ "${1:-}" == "-n" ]]; then essai=oui; shift; fi
if [[ $# -lt 2 || $# -gt 3 ]]; then
  echo "usage : purge.sh [-n] dossier jours [motif]" >&2
  exit 80
fi
dossier="$1"; jours="$2"; motif="${3:-*}"
if [[ ! "$jours" =~ ^[0-9]+$ ]]; then
  echo "erreur : '$jours' n'est pas un nombre de jours" >&2
  exit 80
fi
if [[ ! -d "$dossier" ]]; then
  echo "erreur : $dossier n'est pas un dossier" >&2
  exit 81
fi
n=0
while IFS= read -r f; do
  if [[ "$essai" == oui ]]; then
    echo "a supprimer : $f"
  else
    rm -f -- "$f"
    echo "supprime : $f"
  fi
  (( n++ ))
done < <(find "$dossier" -maxdepth 1 -type f -name "$motif" -mtime +"$jours" | sort)
echo "$n fichier(s)"
```

**Points clés**

- Valider d'abord (`jours` entier, dossier existant), agir ensuite : rien n'est supprimé sur une erreur de saisie.
- `"$motif"` entre guillemets dans `find` : sinon le shell remplacerait `*.tmp` par les fichiers du dossier courant.
- `< <(find … | sort)` plutôt qu'un tube : le compteur `n` existe encore après la boucle.
- `-maxdepth 1` se place avant les autres critères, sinon `find` affiche un avertissement.

</details>

## Ex 04 · stats_ext.sh

**L'énoncé en une ligne :** Compter les fichiers d'un dossier par extension, triés par nombre puis par nom.

<details><summary>Solution</summary>

```bash
#!/usr/bin/env bash
if [[ $# -ne 1 ]]; then
  echo "usage : stats_ext.sh dossier" >&2
  exit 80
fi
if [[ ! -d "$1" ]]; then
  echo "erreur : $1 n'est pas un dossier" >&2
  exit 81
fi
total=0
liste=""
for f in "$1"/*; do
  [[ -f "$f" ]] || continue
  nom="${f##*/}"
  if [[ "$nom" == *.* ]]; then ext="${nom##*.}"; ext="${ext,,}"; else ext="(aucune)"; fi
  liste+="$ext"$'\n'
  (( total++ ))
done
if (( total > 0 )); then
  printf '%s' "$liste" | sort | uniq -c | sort -k1,1nr -k2,2 | while read -r nb ext; do
    echo "$ext $nb"
  done
fi
echo "total $total"
```

**Points clés**

- `for f in "$1"/*` ignore les fichiers cachés ; `[[ -f "$f" ]] || continue` écarte les sous-dossiers.
- `${nom##*.}` : ce qui suit le **dernier** point (`tar.gz` donne `gz`). Tester d'abord `[[ "$nom" == *.* ]]` pour les noms sans point.
- `sort | uniq -c` compte, `sort -k1,1nr -k2,2` trie par nombre décroissant puis par extension.
- Dans un dossier vide, `"$1"/*` reste tel quel : le test `-f` l'écarte, et le total vaut 0.

</details>

## Ex 05 · carnet.sh

**L'énoncé en une ligne :** Un carnet de notes avec quatre sous-commandes : ajouter, liste, cherche, supprime.

<details><summary>Solution</summary>

```bash
#!/usr/bin/env bash
carnet="${CARNET:-$HOME/.carnet}"
usage() {
  echo "usage : carnet.sh ajouter texte... | liste [n] | cherche motif | supprime numero" >&2
  exit 80
}
numerote() { while IFS= read -r l; do echo "${l%%:*}. ${l#*:}"; done; }
case "${1:-}" in
  ajouter)
    shift
    [[ $# -ge 1 ]] || usage
    echo "$(date '+%Y-%m-%d %H:%M') | $*" >> "$carnet"
    echo "ajoute ($(wc -l < "$carnet") notes)"
    ;;
  liste)
    n="${2:-5}"
    [[ "$n" =~ ^[0-9]+$ ]] || usage
    if [[ ! -s "$carnet" ]]; then echo "carnet vide"; exit 1; fi
    grep -n '' "$carnet" | tail -n "$n" | numerote
    ;;
  cherche)
    [[ $# -eq 2 ]] || usage
    resultat=$(grep -n -i -- "$2" "$carnet" 2>/dev/null)
    if [[ -z "$resultat" ]]; then echo "aucune note"; exit 1; fi
    numerote <<< "$resultat"
    ;;
  supprime)
    [[ $# -eq 2 && "$2" =~ ^[0-9]+$ ]] || usage
    total=$( [[ -f "$carnet" ]] && wc -l < "$carnet" || echo 0 )
    if (( $2 < 1 || $2 > total )); then
      echo "erreur : pas de note numero $2" >&2
      exit 81
    fi
    ligne=$(sed -n "${2}p" "$carnet")
    sed -i "${2}d" "$carnet"
    echo "supprime : $ligne"
    ;;
  *) usage ;;
esac
```

**Points clés**

- `carnet="${CARNET:-$HOME/.carnet}"` : un réglage par variable, avec une valeur par défaut. C'est aussi ce qui permet de tester sans toucher au vrai carnet.
- `"$*"` réunit tous les mots du texte en une seule chaîne.
- `grep -n ''` numérote toutes les lignes ; `${l%%:*}` et `${l#*:}` séparent le numéro du texte.
- `sed -i "${2}d"` supprime une ligne par son numéro. On vérifie avant que le numéro existe.

</details>

## Ex 06 · doublons.sh

**L'énoncé en une ligne :** Regrouper les fichiers au contenu identique (même empreinte `md5sum`), et supprimer les copies avec `-s`.

<details><summary>Solution</summary>

```bash
#!/usr/bin/env bash
supprimer=non
if [[ "${1:-}" == "-s" ]]; then supprimer=oui; shift; fi
if [[ $# -ne 1 ]]; then
  echo "usage : doublons.sh [-s] dossier" >&2
  exit 80
fi
if [[ ! -d "$1" ]]; then
  echo "erreur : $1 n'est pas un dossier" >&2
  exit 81
fi
cd "$1" || exit 81
# Chaque groupe est une ligne ; les noms y sont separes par "/",
# le seul caractere qu'un nom de fichier ne peut pas contenir.
groupes=""
precedent=""
groupe=""
taille=0
while read -r empreinte nom; do
  if [[ "$empreinte" == "$precedent" ]]; then
    groupe+="/$nom"
    (( taille++ ))
  else
    (( taille > 1 )) && groupes+="$groupe"$'\n'
    groupe="$nom"
    taille=1
    precedent="$empreinte"
  fi
done < <(for f in *; do [[ -f "$f" ]] && md5sum -- "$f"; done | sort -k1,1 -k2)
(( taille > 1 )) && groupes+="$groupe"$'\n'
nb=0
while IFS=/ read -r -a noms; do
  (( ${#noms[@]} == 0 )) && continue
  liste=$(printf '%s, ' "${noms[@]}")
  echo "doublons : ${liste%, }"
  if [[ "$supprimer" == oui ]]; then
    for nom in "${noms[@]:1}"; do
      rm -f -- "$nom"
      echo "supprime : $nom"
    done
  fi
  (( nb++ ))
done < <(printf '%s' "$groupes" | sort)
echo "$nb groupe(s) de doublons"
```

**Points clés**

- Trier les empreintes rend les doublons **voisins** : une seule boucle, avec la valeur précédente en mémoire, suffit à les regrouper.
- Les noms d'un groupe sont collés avec `/`, le seul caractère interdit dans un nom de fichier : les noms avec espaces restent intacts.
- `IFS=/ read -r -a noms` redécoupe le groupe en tableau ; `"${noms[@]:1}"` donne tous les noms sauf le premier.
- `cd "$1"` au début : `md5sum` affiche alors des noms courts, sans le dossier.

</details>

## Ex 07 · ranger.sh

**L'énoncé en une ligne :** Ranger des fichiers par type dans des sous-dossiers, avec un journal qui permet d'annuler.

<details><summary>Solution</summary>

```bash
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
```

**Points clés**

- Le journal garde **destination** et **origine** sur une ligne, séparées par une tabulation, qu'un nom ne contient presque jamais.
- `tac` relit le journal de la fin au début : on défait les opérations dans l'ordre inverse de leur exécution.
- `while IFS=$'\t' read -r destination origine` découpe chaque ligne sur la tabulation.
- `rmdir --ignore-fail-on-non-empty` ne supprime un sous-dossier que s'il est vide, sans message sinon.

</details>

## Ex 08 · gros_dossiers.sh

**L'énoncé en une ligne :** Classer les sous-dossiers par taille réelle des fichiers, et signaler ceux qui dépassent un seuil.

<details><summary>Solution</summary>

```bash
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
```

**Points clés**

- `"$1"/*/` : le `/` final ne garde que les dossiers.
- `find "$d" -type f -printf '%s\n'` donne la taille de chaque fichier en octets, sous-dossiers compris ; la boucle les additionne.
- On range d'abord toutes les lignes `taille nom`, puis on trie avec `sort -k1,1nr` : un tri se fait sur l'ensemble, pas pendant la boucle.
- `read -r ko nom` : le reste de la ligne va dans `nom`, espaces compris.

</details>

## Ex 09 · rotation.sh

**L'énoncé en une ligne :** Faire tourner un journal (`f` → `f.1` → `f.2`…) en gardant un nombre fixe de copies.

<details><summary>Solution</summary>

```bash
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
```

**Points clés**

- La boucle va du **plus grand** numéro au plus petit : dans l'autre sens, `f.1` écraserait `f.2` avant qu'il soit déplacé.
- `rm -f -- "$f.$garder"` d'abord : la plus vieille copie laisse sa place.
- `: > "$f"` crée un fichier vide : le programme qui écrit dans le journal le retrouve.
- `[[ -e "$f.$i" ]]` avant chaque `mv` : un trou dans la numérotation ne provoque pas d'erreur.

</details>

## Ex 10 · synchro.sh

**L'énoncé en une ligne :** Synchroniser un dossier vers un autre : copier les nouveaux fichiers, mettre à jour les plus anciens, supprimer les orphelins avec `-d`, simuler avec `-n`.

<details><summary>Solution</summary>

```bash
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
```

**Points clés**

- `while [[ "${1:-}" == -* ]]; do case … ; shift; done` lit les options dans n'importe quel ordre.
- `[[ "$f" -nt "$dst/$nom" ]]` : vrai si la source est plus récente que la copie.
- `cp -p` conserve la date : au passage suivant, le fichier est vu comme inchangé.
- Le mode simulation passe par les mêmes branches : seules les commandes qui modifient sont sautées, donc l'affichage est exactement celui du vrai passage.

</details>
