# Scripts Bash · Série 0 — Solutions

Niveau : environ 80 % de corbeille.sh, à faire avant la série 1.

Une solution possible par exercice. La tienne peut être différente : elle est bonne si `./verifier.sh N` affiche tous les tests réussis.

## Ex 01 · quel_type.sh

**L'énoncé en une ligne :** Pour chaque chemin : dossier, fichier (avec sa taille), autre, ou introuvable.

<details><summary>Solution</summary>

```bash
#!/usr/bin/env bash
if (( $# == 0 )); then
  echo "usage : $0 chemin..." >&2
  exit 80
fi
code=0
for c in "$@"; do
  if [[ -d "$c" ]]; then
    echo "$c : dossier"
  elif [[ -f "$c" ]]; then
    echo "$c : fichier, $(wc -c < "$c") octet(s)"
  elif [[ -e "$c" ]]; then
    echo "$c : autre"
  else
    echo "introuvable : $c" >&2
    code=1
  fi
done
exit "$code"
```

**Points clés**

- L'ordre des tests compte : `-d`, puis `-f`, puis `-e`. Un tube existe (`-e`) sans être un fichier ordinaire. Si le script le lit avec `wc -c`, il attend sans fin.
- `wc -c < "$c"` donne le fichier à `wc` par l'entrée standard : `wc` n'affiche alors que le nombre, sans le nom.
- L'échec est noté dans `code`, et rendu une seule fois à la fin par `exit "$code"`.
- `introuvable` part sur la sortie d'erreur (`>&2`) : la sortie normale ne contient que les résultats.

</details>

## Ex 02 · creer_dossiers.sh

**L'énoncé en une ligne :** Créer des dossiers dans une base, sans toucher à ce qui existe.

<details><summary>Solution</summary>

```bash
#!/usr/bin/env bash
if (( $# < 2 )); then
  echo "usage : $0 base nom..." >&2
  exit 80
fi
base="${1%/}"
shift
if [[ -e "$base" && ! -d "$base" ]]; then
  echo "pas un dossier : $base" >&2
  exit 81
fi
mkdir -p -- "$base"
code=0
n=0
for nom in "$@"; do
  d="$base/$nom"
  if [[ -d "$d" ]]; then
    echo "existe deja : $d"
  elif [[ -e "$d" ]]; then
    echo "pas un dossier : $d" >&2
    code=1
  else
    mkdir -p -- "$d"
    echo "cree : $d"
    n=$(( n + 1 ))
  fi
done
echo "$n dossier(s) cree(s)"
exit "$code"
```

**Points clés**

- La base est vérifiée **avant** de créer quoi que ce soit : une erreur de saisie ne laisse pas de dossiers à moitié créés.
- `${1%/}` enlève un `/` final : `projet/` et `projet` donnent le même affichage, sans `//`.
- `-d` avant `-e` : un dossier existant n'est pas une erreur, un fichier du même nom en est une.
- `mkdir -p` crée les dossiers parents (`2026/janvier`) et ne se plaint pas si le dossier existe déjà.

</details>

## Ex 03 · chemin.sh

**L'énoncé en une ligne :** Découper un chemin en dossier, nom, base et extension, sans commande externe.

<details><summary>Solution</summary>

```bash
#!/usr/bin/env bash
if (( $# == 0 )); then
  echo "usage : $0 chemin..." >&2
  exit 80
fi
for p in "$@"; do
  nom="${p##*/}"
  if [[ "$p" != */* ]]; then
    dossier="."
  else
    dossier="${p%/*}"
    if [[ -z "$dossier" ]]; then dossier="/"; fi
  fi
  if [[ "${nom#.}" == *.* ]]; then
    ext="${nom##*.}"
    base="${nom%.*}"
  else
    ext="(aucune)"
    base="$nom"
  fi
  echo "dossier=$dossier | nom=$nom | base=$base | ext=$ext"
done
```

**Points clés**

- `##` et `%%` enlèvent le plus long morceau possible, `#` et `%` le plus court. Donc `${p##*/}` garde ce qui suit le **dernier** `/`, et `${p%/*}` ce qui le précède.
- `[[ "$p" != */* ]]` repère un chemin sans `/`. Dans ce cas, `${p%/*}` rendrait le chemin entier, d'où le cas particulier `.`.
- `${nom#.}` retire seulement un point en première position : `.bashrc` n'a donc pas d'extension, mais `.app.json` en a une.
- Ces expansions sont internes à bash : aucun programme n'est lancé, c'est bien plus rapide que `basename` dans une boucle.

</details>

## Ex 04 · lister.sh

**L'énoncé en une ligne :** Lister un dossier : les sous-dossiers d'abord, puis les fichiers, puis un résumé.

<details><summary>Solution</summary>

```bash
#!/usr/bin/env bash
if (( $# > 1 )); then
  echo "usage : $0 [dossier]" >&2
  exit 80
fi
dossier="${1:-.}"
if [[ ! -d "$dossier" ]]; then
  echo "dossier introuvable : $dossier" >&2
  exit 81
fi
nd=0
nf=0
for e in "$dossier"/*; do
  if [[ -d "$e" ]]; then
    echo "[D] ${e##*/}/"
    nd=$(( nd + 1 ))
  fi
done
for e in "$dossier"/*; do
  if [[ -f "$e" ]]; then
    echo "[F] ${e##*/}"
    nf=$(( nf + 1 ))
  fi
done
echo "$nd dossier(s), $nf fichier(s)"
```

**Points clés**

- `${1:-.}` : sans argument, le dossier est `.`, le dossier courant.
- Dans un dossier vide, `"$dossier"/*` reste le texte `*` tel quel. Les tests `-d` et `-f` l'écartent sans traitement spécial.
- Deux boucles sur le même motif : la première ne garde que les dossiers, la seconde que les fichiers. Le motif rend les noms déjà triés.
- `${e##*/}` donne le nom seul, même quand le dossier est donné avec un `/` final (`bac//x` donne `x`).

</details>

## Ex 05 · bak.sh

**L'énoncé en une ligne :** Sauvegarder des fichiers en `.bak`, et les restaurer avec `-r`.

<details><summary>Solution</summary>

```bash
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
```

**Points clés**

- L'option est lue **avant** le test du nombre d'arguments : `-r` seul laisse 0 fichier, donc le code 80.
- `cp -p` garde la date de modification et les droits de l'original.
- `mv -f -- "$f.bak" "$f"` restaure en une seule opération : la version actuelle est remplacée et la `.bak` disparaît. `-f` évite une question si le fichier est protégé en écriture.
- `--` marque la fin des options : un fichier nommé `-x` ne sera pas pris pour une option.

</details>

## Ex 06 · vides.sh

**L'énoncé en une ligne :** Supprimer les fichiers vides d'un dossier, avec une confirmation pour chacun (sauf avec `-f`).

<details><summary>Solution</summary>

```bash
#!/usr/bin/env bash
forcer=non
if [[ "${1:-}" == "-f" ]]; then
  forcer=oui
  shift
fi
if (( $# != 1 )); then
  echo "usage : $0 [-f] dossier" >&2
  exit 80
fi
if [[ ! -d "$1" ]]; then
  echo "dossier introuvable : $1" >&2
  exit 81
fi
ns=0
ng=0
for f in "$1"/*; do
  [[ -f "$f" && ! -s "$f" ]] || continue
  nom="${f##*/}"
  if [[ "$forcer" == oui ]]; then
    rep=o
  else
    rep=""
    read -r -p "supprimer $nom ? (o/n) " rep
  fi
  case "${rep,,}" in
    o|oui)
      rm -f -- "$f"
      echo "supprime : $nom"
      ns=$(( ns + 1 ))
      ;;
    *)
      echo "garde : $nom"
      ng=$(( ng + 1 ))
      ;;
  esac
done
echo "$ns supprime(s), $ng garde(s)"
```

**Points clés**

- `[[ -f "$f" && ! -s "$f" ]] || continue` ne garde que les fichiers ordinaires de 0 octet.
- Quand il n'y a plus rien à lire, `read` renvoie faux et laisse `rep` vide : la branche `*)` du `case` garde le fichier. Pas de boucle sans fin.
- `${rep,,}` met la réponse en minuscules : `Oui`, `OUI` et `oui` tombent dans le même cas.
- La question de `read -p` part sur la sortie d'erreur, et seulement si l'entrée est un clavier : elle ne se mélange pas aux résultats.

</details>

## Ex 07 · extension.sh

**L'énoncé en une ligne :** Changer l'extension d'une liste de fichiers, sans jamais écraser.

<details><summary>Solution</summary>

```bash
#!/usr/bin/env bash
if (( $# < 3 )); then
  echo "usage : $0 ancienne nouvelle fichier..." >&2
  exit 80
fi
ancienne="${1#.}"
nouvelle="${2#.}"
shift 2
code=0
n=0
for f in "$@"; do
  if [[ ! -f "$f" ]]; then
    echo "introuvable : $f" >&2
    code=1
    continue
  fi
  if [[ "$f" != *."$ancienne" ]]; then
    echo "ignore : $f"
    continue
  fi
  cible="${f%."$ancienne"}.$nouvelle"
  if [[ -e "$cible" ]]; then
    echo "existe deja : $cible" >&2
    code=1
    continue
  fi
  mv -- "$f" "$cible"
  echo "$f -> $cible"
  n=$(( n + 1 ))
done
echo "$n fichier(s) renomme(s)"
exit "$code"
```

**Points clés**

- `${1#.}` enlève un point de tête : `txt` et `.txt` donnent la même extension.
- `shift 2` retire les deux extensions : il ne reste dans `"$@"` que les fichiers.
- Dans `*."$ancienne"` et `${f%."$ancienne"}`, la partie entre guillemets est prise mot pour mot, jamais comme un motif.
- `continue` passe au fichier suivant dès qu'un cas est réglé : pas de `if` imbriqués.

</details>

## Ex 08 · taches.sh

**L'énoncé en une ligne :** Une liste de tâches : ajouter, voir, retirer la dernière, vider.

<details><summary>Solution</summary>

```bash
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
```

**Points clés**

- `"${TACHES:-$HOME/.taches}"` : la variable si elle existe, sinon le fichier par défaut. C'est aussi ce qui permet aux tests de ne pas toucher à ton vrai fichier.
- La fonction `usage` regroupe le message et `exit 80` : écrite une fois, appelée à plusieurs endroits.
- `"$*"` colle tous les mots avec des espaces : `ajouter acheter du pain` donne une seule tâche.
- `nb_taches` répond 0 quand le fichier n'existe pas : un seul test `== 0` couvre « absent » et « vide ».
- `tail -n 1` lit la dernière ligne **avant** que `sed -i '$d'` la supprime (pour sed, `$` veut dire dernière ligne).

</details>

## Ex 09 · verifier_liste.sh

**L'énoncé en une ligne :** Vérifier qu'une liste de fichiers attendus, lue dans un fichier, est présente.

<details><summary>Solution</summary>

```bash
#!/usr/bin/env bash
if (( $# < 1 || $# > 2 )); then
  echo "usage : $0 liste [dossier]" >&2
  exit 80
fi
liste="$1"
dossier="${2:-.}"
if [[ ! -f "$liste" ]]; then
  echo "liste introuvable : $liste" >&2
  exit 81
fi
if [[ ! -d "$dossier" ]]; then
  echo "dossier introuvable : $dossier" >&2
  exit 81
fi
p=0
m=0
while read -r ligne || [[ -n "$ligne" ]]; do
  if [[ -z "$ligne" || "$ligne" == \#* ]]; then
    continue
  fi
  if [[ -e "$dossier/$ligne" ]]; then
    echo "ok : $ligne"
    p=$(( p + 1 ))
  else
    echo "MANQUANT : $ligne"
    m=$(( m + 1 ))
  fi
done < "$liste"
echo "$p present(s), $m manquant(s)"
if (( m > 0 )); then
  exit 1
fi
```

**Points clés**

- `read -r ligne` **sans** `IFS=` : le découpage par défaut retire les espaces du début et de la fin, et garde ceux du milieu, car une seule variable reçoit toute la ligne.
- `|| [[ -n "$ligne" ]]` : si la dernière ligne n'a pas de retour à la ligne, `read` la lit quand même mais renvoie faux. Ce test la rattrape.
- Dans `[[ "$ligne" == \#* ]]`, il faut le `\` (ou des guillemets : `"#"*`) : un `#` en début de mot commencerait un commentaire.
- Le test porte sur `"$dossier/$ligne"`, mais l'affichage montre `$ligne`, tel qu'il est écrit dans la liste.

</details>

## Ex 10 · deposer.sh

**L'énoncé en une ligne :** Déposer des copies dans un dossier, en ajoutant `_1`, `_2`… quand le nom est pris.

<details><summary>Solution</summary>

```bash
#!/usr/bin/env bash
if (( $# < 2 )); then
  echo "usage : $0 destination fichier..." >&2
  exit 80
fi
dest="${1%/}"
shift
if [[ -e "$dest" && ! -d "$dest" ]]; then
  echo "pas un dossier : $dest" >&2
  exit 81
fi
mkdir -p -- "$dest"
code=0
for f in "$@"; do
  if [[ ! -f "$f" ]]; then
    echo "introuvable : $f" >&2
    code=1
    continue
  fi
  nom="${f##*/}"
  if [[ "${nom#.}" == *.* ]]; then
    base="${nom%.*}"
    ext=".${nom##*.}"
  else
    base="$nom"
    ext=""
  fi
  cible="$dest/$nom"
  i=1
  while [[ -e "$cible" ]]; do
    cible="$dest/${base}_$i$ext"
    i=$(( i + 1 ))
  done
  cp -- "$f" "$cible"
  echo "$f -> $cible"
done
exit "$code"
```

**Points clés**

- `${nom#.}` sert comme à l'exercice 3 : un point en première position ne marque pas une extension.
- `ext` garde son point (`.pdf`) ou reste vide : le même `"${base}_$i$ext"` marche avec ou sans extension.
- Dans `${base}_$i`, les accolades sont obligatoires : sans elles, bash chercherait une variable nommée `base_`.
- La boucle `while [[ -e "$cible" ]]` essaie `_1`, `_2`… jusqu'au premier nom libre. Rien n'est écrasé, même quand le même fichier est déposé trois fois.

</details>
