# Scripts Bash · Série 2 — Solutions

Difficulté croissante : de 64 % à 140 % de corbeille.sh. Les exercices 7 à 10 vont **au-delà du cours**. Leur notion est expliquée en tête de chaque fichier, avec un exemple.

Une solution possible par exercice. La tienne peut être différente : elle est bonne si `./verifier.sh N` affiche tous les tests réussis.

## Ex 01 · plus_recent.sh (~64 %)

**L'énoncé en une ligne :** Trouver, parmi des fichiers, celui qui a été modifié le plus récemment.

<details><summary>Solution</summary>

```bash
#!/usr/bin/env bash
if (( $# == 0 )); then
  echo "usage : $0 fichier..." >&2
  exit 80
fi
meilleur=""
for f in "$@"; do
  if [[ ! -f "$f" ]]; then
    echo "ignore : $f" >&2
    continue
  fi
  if [[ -z "$meilleur" || "$f" -nt "$meilleur" ]]; then
    meilleur="$f"
  fi
done
if [[ -z "$meilleur" ]]; then
  echo "aucun fichier"
  exit 1
fi
echo "plus recent : $meilleur"
```

**Points clés**

- `[[ -z "$meilleur" || "$f" -nt "$meilleur" ]]` : le premier fichier valable devient le meilleur d'office, les suivants doivent être strictement plus récents.
- `-nt` (*newer than*) compare les dates de modification. Il est faux en cas d'égalité, d'où la règle « le premier l'emporte ».
- `continue` passe à l'argument suivant sans imbriquer les `if`.
- « aucun fichier » se décide **après** la boucle, en regardant si `meilleur` est resté vide.

</details>

## Ex 02 · copie_datee.sh (~72 %)

**L'énoncé en une ligne :** Faire une copie datée de chaque fichier : rapport.pdf → rapport_2026-11-23.pdf.

<details><summary>Solution</summary>

```bash
#!/usr/bin/env bash
if (( $# == 0 )); then
  echo "usage : $0 fichier..." >&2
  exit 80
fi
jour=$(date +%F)
code=0
for f in "$@"; do
  if [[ ! -f "$f" ]]; then
    echo "introuvable : $f" >&2
    code=1
    continue
  fi
  nom="${f##*/}"
  if [[ "$f" == */* ]]; then
    dossier="${f%/*}/"
  else
    dossier=""
  fi
  if [[ "${nom#.}" == *.* ]]; then
    copie="$dossier${nom%.*}_$jour.${nom##*.}"
  else
    copie="$dossier${nom}_$jour"
  fi
  if [[ -e "$copie" ]]; then
    echo "existe deja : $copie" >&2
    code=1
    continue
  fi
  cp -p -- "$f" "$copie"
  echo "$f -> $copie"
done
exit "$code"
```

**Points clés**

- Le dossier est mis de côté (`${f%/*}/`) avant de chercher l'extension dans le **nom** seul. Sinon `v1.0/notes` serait coupé au milieu du dossier.
- `[[ "$f" == */* ]]` : sans `/`, le préfixe reste vide. `${f%/*}` rendrait sinon le nom entier.
- `${nom#.}` écarte le point d'un fichier caché avant de chercher une extension.
- `date +%F` est lancé une seule fois, avant la boucle : toutes les copies portent la même date, même si le script tourne à minuit.

</details>

## Ex 03 · liens_casses.sh (~80 %)

**L'énoncé en une ligne :** Trouver les liens symboliques cassés d'une arborescence, et les supprimer avec `-s`.

<details><summary>Solution</summary>

```bash
#!/usr/bin/env bash
supprimer=non
if [[ "${1:-}" == "-s" ]]; then
  supprimer=oui
  shift
fi
if (( $# != 1 )); then
  echo "usage : $0 [-s] dossier" >&2
  exit 80
fi
if [[ ! -d "$1" ]]; then
  echo "dossier introuvable : $1" >&2
  exit 81
fi
n=0
while IFS= read -r lien; do
  if [[ ! -e "$lien" ]]; then
    n=$(( n + 1 ))
    if [[ "$supprimer" == oui ]]; then
      rm -f -- "$lien"
      echo "supprime : $lien"
    else
      echo "casse : $lien -> $(readlink -- "$lien")"
    fi
  fi
done < <(find "$1" -type l | sort)
echo "$n lien(s) casse(s)"
if (( n > 0 )) && [[ "$supprimer" == non ]]; then
  exit 1
fi
```

**Points clés**

- `find "$1" -type l` liste les liens sans les suivre. `[[ ! -e "$lien" ]]` suit le lien, et reste vrai quand la cible manque.
- `readlink` affiche la cible telle qu'elle est écrite dans le lien (`../absent.txt`), même si elle n'existe pas.
- `done < <(find … | sort)` : la boucle tourne dans le script lui-même, donc le compteur `n` existe encore après.
- Le code de retour fait du script un contrôle : `./ex03_liens_casses.sh /srv || echo "liens a reparer"`.

</details>

## Ex 04 · remplacer.sh (~88 %)

**L'énoncé en une ligne :** Remplacer un mot dans des fichiers, garder l'original, compter les lignes modifiées.

<details><summary>Solution</summary>

```bash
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
```

**Points clés**

- `case "$mot" in *[!A-Za-z0-9_\ -]*)` est vrai si le mot contient au moins un caractère hors de la liste. Le `-` placé en dernier est pris tel quel.
- La validation protège `sed` : un `/`, un `.` ou un `&` dans les mots changerait le sens de `s/.../.../`.
- `grep -c -F` compte les lignes qui contiennent le texte exact (`-F` : pas d'expression régulière).
- Le `.orig` est fait **avant** `sed -i`, et seulement s'il n'existe pas : relancer le script ne remplace jamais le premier original.

</details>

## Ex 05 · comparer.sh (~96 %)

**L'énoncé en une ligne :** Comparer deux dossiers : fichiers d'un seul côté, ou différents.

<details><summary>Solution</summary>

```bash
#!/usr/bin/env bash
silence=non
if [[ "${1:-}" == "-q" ]]; then
  silence=oui
  shift
fi
if (( $# != 2 )); then
  echo "usage : $0 [-q] dossier1 dossier2" >&2
  exit 80
fi
g="$1"
d="$2"
for x in "$g" "$d"; do
  if [[ ! -d "$x" ]]; then
    echo "dossier introuvable : $x" >&2
    exit 81
  fi
done
afficher() {
  if [[ "$silence" == non ]]; then echo "$1"; fi
}
ng=0
nd=0
ndiff=0
nid=0
while IFS= read -r nom; do
  if [[ ! -f "$d/$nom" ]]; then
    afficher "< $nom"
    ng=$(( ng + 1 ))
  elif [[ ! -f "$g/$nom" ]]; then
    afficher "> $nom"
    nd=$(( nd + 1 ))
  elif ! cmp -s -- "$g/$nom" "$d/$nom"; then
    afficher "! $nom"
    ndiff=$(( ndiff + 1 ))
  else
    nid=$(( nid + 1 ))
  fi
done < <(for f in "$g"/* "$d"/*; do [[ -f "$f" ]] && echo "${f##*/}"; done | sort -u)
afficher "$ng a gauche seulement, $nd a droite seulement, $ndiff different(s), $nid identique(s)"
if (( ng + nd + ndiff > 0 )); then
  exit 1
fi
```

**Points clés**

- `for f in "$g"/* "$d"/*` : une seule boucle sur les deux motifs. `sort -u` trie et retire les doublons.
- `cmp -s` n'affiche rien : il répond par son code de retour, 0 si les contenus sont identiques.
- La fonction `afficher` regroupe l'option `-q` en un seul endroit.
- Le code de retour permet d'écrire `if ./ex05_comparer.sh -q a b; then echo identiques; fi`.

</details>

## Ex 06 · utilisateurs.sh (~104 %)

**L'énoncé en une ligne :** Afficher le tableau des comptes « humains » d'un fichier au format /etc/passwd.

<details><summary>Solution</summary>

```bash
#!/usr/bin/env bash
usage() {
  echo "usage : $0 [-s shell] [fichier]" >&2
  exit 80
}
filtre=""
if [[ "${1:-}" == "-s" ]]; then
  (( $# >= 2 )) || usage
  filtre="$2"
  shift 2
fi
(( $# <= 1 )) || usage
[[ "${1:-}" != -* ]] || usage
fichier="${1:-/etc/passwd}"
if [[ ! -f "$fichier" ]]; then
  echo "fichier introuvable : $fichier" >&2
  exit 81
fi
comptes=""
n=0
while IFS=: read -r login _ uid _ commentaire _ shell; do
  [[ -z "$login" || "$login" == \#* ]] && continue
  [[ "$uid" =~ ^[0-9]+$ ]] || continue
  (( uid >= 1000 && uid != 65534 )) || continue
  [[ -z "$filtre" || "$shell" == "$filtre" ]] || continue
  nom="${commentaire%%,*}"
  comptes+="$uid:$login:${nom:--}"$'\n'
  n=$(( n + 1 ))
done < "$fichier"
printf '%-12s %5s  %s\n' LOGIN UID NOM
printf '%s' "$comptes" | sort -t: -k1,1n -k2,2 | while IFS=: read -r uid login nom; do
  printf '%-12s %5s  %s\n' "$login" "$uid" "$nom"
done
echo "$n compte(s)"
```

**Points clés**

- `IFS=: read -r login _ uid _ commentaire _ shell` : une variable par champ. `_` reçoit les champs inutiles.
- `[[ "$uid" =~ ^[0-9]+$ ]]` avant le test numérique : une ligne abîmée ne fait pas planter `(( ))`.
- `${nom:--}` donne la valeur de `nom`, ou `-` si elle est vide.
- Les comptes sont rangés en `uid:login:nom`, triés avec `sort -t: -k1,1n`, puis seulement mis en forme : le tri porte sur la clé numérique, pas sur l'affichage.
- `printf '%-12s %5s  %s\n'` : le nombre est la largeur minimale, le `-` aligne à gauche.

</details>

## Ex 07 · chercher.sh (~112 % · au-delà du cours)

**L'énoncé en une ligne :** Chercher des fichiers selon des options (extension, taille, profondeur), ou les compter.

<details><summary>Solution</summary>

```bash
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
```

**Points clés**

- `getopts "ce:m:p:"` : un `:` après une lettre veut dire « cette option attend une valeur », rangée dans `OPTARG`. `-ce txt` est découpé tout seul.
- `shift $(( OPTIND - 1 ))` retire les options : il ne doit rester que le dossier.
- Le tableau `criteres` grandit selon les options. `"${criteres[@]}"` le donne à `find` élément par élément : `*.txt` arrive intact, sans être remplacé par le shell.
- `-maxdepth` est ajouté en premier : `find` veut ses options générales avant les tests, sinon il affiche un avertissement.
- `-size +10c` : plus de 10 octets. Sans le `c`, `find` compte en blocs de 512 octets, arrondis vers le haut.

</details>

## Ex 08 · journal_web.sh (~120 % · au-delà du cours)

**L'énoncé en une ligne :** Analyser un journal d'accès web : codes de réponse, pages en erreur, volume.

<details><summary>Solution</summary>

```bash
#!/usr/bin/env bash
usage() {
  echo "usage : $0 [-n nombre] journal" >&2
  exit 80
}
top=3
if [[ "${1:-}" == "-n" ]]; then
  [[ "${2:-}" =~ ^[1-9][0-9]*$ ]] || usage
  top="$2"
  shift 2
fi
(( $# == 1 )) || usage
if [[ ! -f "$1" ]]; then
  echo "journal introuvable : $1" >&2
  exit 81
fi
motif='^[0-9.]+ - - \[[^]]+\] "[A-Z]+ ([^ ]+) HTTP/[0-9.]+" ([1-5][0-9]{2}) ([0-9]+|-)$'
valides=0
invalides=0
octets=0
codes=""
erreurs=""
while IFS= read -r ligne || [[ -n "$ligne" ]]; do
  if [[ "$ligne" =~ $motif ]]; then
    chemin="${BASH_REMATCH[1]}"
    code="${BASH_REMATCH[2]}"
    taille="${BASH_REMATCH[3]}"
    valides=$(( valides + 1 ))
    codes+="$code"$'\n'
    if (( code >= 400 )); then erreurs+="$chemin"$'\n'; fi
    if [[ "$taille" != "-" ]]; then octets=$(( octets + 10#$taille )); fi
  else
    invalides=$(( invalides + 1 ))
  fi
done < "$1"
echo "requetes : $valides valide(s), $invalides invalide(s)"
printf '%s' "$codes" | sort | uniq -c | while read -r nb code; do
  echo "code $code : $nb"
done
echo "pages en erreur ($top max) :"
printf '%s' "$erreurs" | sort | uniq -c | sort -k1,1nr -k2,2 | head -n "$top" | while read -r nb chemin; do
  echo "  $nb $chemin"
done
echo "octets : $octets"
```

**Points clés**

- La regex est rangée dans une variable et écrite **sans guillemets** après `=~`. Entre guillemets, elle serait cherchée comme du texte brut.
- `BASH_REMATCH[1]`, `[2]` et `[3]` contiennent le chemin, le code et la taille, dans l'ordre des parenthèses de la regex.
- `10#$taille` force la base 10 : sans lui, une taille écrite `0123` serait lue en octal.
- `sort | uniq -c` compte, `sort -k1,1nr -k2,2` trie par nombre décroissant puis par chemin, `head -n "$top"` coupe la liste.
- `|| [[ -n "$ligne" ]]` rattrape une dernière ligne sans retour à la ligne.

</details>

## Ex 09 · config.sh (~130 % · au-delà du cours)

**L'énoncé en une ligne :** Lire et modifier un fichier `cle=valeur` sans jamais le laisser à moitié écrit.

<details><summary>Solution</summary>

```bash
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
```

**Points clés**

- Le verrou est vérifié, puis créé, et **ensuite seulement** le `trap` est posé. Si le verrou appartient à quelqu'un d'autre, le script sort (code 82) sans le supprimer.
- `trap 'rm -f -- "$verrou" "$tmp"' EXIT` : un seul nettoyage pour toutes les sorties (fin normale, `exit 1`, `exit 82`).
- `mktemp` dans le dossier du fichier, puis `mv` : le remplacement est un simple renommage, instantané.
- `chmod --reference` redonne au temporaire les droits de l'original : `mktemp` crée ses fichiers en lecture-écriture pour toi seul (600).
- `${ligne%%=*}` est la clé (avant le premier `=`), `${ligne#*=}` la valeur (après le premier `=`).
- Pour aller plus loin : `( set -o noclobber; : > "$verrou" )` vérifie que le verrou n'existe pas **et** le crée en une seule opération.

</details>

## Ex 10 · integrite.sh (~140 % · au-delà du cours)

**L'énoncé en une ligne :** Enregistrer l'empreinte des fichiers d'une arborescence, puis détecter les changements.

<details><summary>Solution</summary>

```bash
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
```

**Points clés**

- `find . -type f -printf '%P\n'` donne les chemins sans le `./` du début.
- `md5sum` affiche toujours 32 caractères puis deux espaces : `${ligne:0:32}` est l'empreinte, `${ligne:34}` le chemin, espaces compris.
- `declare -A avant` range l'état enregistré par chemin. Chaque fichier encore présent est retiré du tableau (`unset -v 'avant[$f]'`) : ce qui reste à la fin, ce sont les supprimés.
- `${avant[$f]+x}` distingue « clé absente » et « clé présente » sans erreur.
- Les modifiés et les nouveaux sortent dans l'ordre du `find | sort`. Les supprimés viennent des clés du tableau, qu'il faut trier.
- La comparaison porte sur le contenu, pas sur la date : un `touch` ne déclenche rien.

</details>
