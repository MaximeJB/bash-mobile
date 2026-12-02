#!/usr/bin/env bash
# kit-scripts-s2.sh : installe la serie 2 d'exercices de scripts Bash
# (difficulte croissante : de 64 % a 140 % de corbeille.sh ; les exercices 7 a 10 vont au-dela du cours).
# Usage : bash kit-scripts-s2.sh            (installe dans ~/entrainement/scripts-s2)
#         bash kit-scripts-s2.sh <dossier>  (installe ailleurs)
# Un exercice deja present n'est jamais ecrase : tu peux relancer le kit sans perdre ton travail.
dest="${1:-$HOME/entrainement/scripts-s2}"
manque=0
for o in bash timeout mktemp stat sed tail wc touch md5sum cmp find sort uniq readlink chmod; do
  command -v "$o" >/dev/null || { echo "outil manquant : $o"; manque=1; }
done
if ! stat -c %Y / >/dev/null 2>&1; then echo "stat ne connait pas -c (stat GNU attendu)"; manque=1; fi
if ! find /dev/null -printf '' 2>/dev/null; then echo "find ne connait pas -printf (find GNU attendu)"; manque=1; fi
essai=$(mktemp 2>/dev/null) && { touch -d "2026-01-01 10:00" "$essai" 2>/dev/null || { echo "touch ne connait pas -d (touch GNU attendu)"; manque=1; }; rm -f "$essai"; }
if (( BASH_VERSINFO[0] < 4 )); then echo "bash $BASH_VERSION : il faut bash 4 ou plus (tableaux associatifs)"; manque=1; fi
(( manque )) && echo "Attention : certains tests ne pourront pas tourner."
mkdir -p "$dest" && cd "$dest" || exit 1
ecrire() {
  if [[ -e "$1" ]]; then
    cat > /dev/null
    echo "garde : $1 (deja present, non ecrase)"
  else
    cat > "$1"
    echo "cree  : $1"
  fi
}
ecrire ex01_plus_recent.sh << '__FIN_EX01__'
#!/usr/bin/env bash
# Ex 01 · plus_recent.sh — Affiche, parmi les fichiers donnes, celui qui a ete modifie le plus recemment.
#
# Usage : ./ex01_plus_recent.sh fichier...
#
# Regles (verifiees par ./verifier.sh 1) :
#  - Sans argument : un message d'usage sur la sortie d'erreur, code 80.
#  - Un argument qui n'est pas un fichier ordinaire (absent, dossier...) : "ignore : <argument>"
#    sur la sortie d'erreur ; il ne compte pas.
#  - Affiche "plus recent : <fichier>" : le fichier dont la date de modification est la plus recente.
#    En cas d'egalite, le premier dans l'ordre des arguments.
#  - Aucun fichier valable : affiche "aucun fichier", code 1. Sinon, code 0.
#
# Competences : boucle sur "$@", test -f, comparaison de dates avec -nt, garder "le meilleur jusqu'ici", continue.
# Verifier : ./verifier.sh 1

__FIN_EX01__
ecrire ex02_copie_datee.sh << '__FIN_EX02__'
#!/usr/bin/env bash
# Ex 02 · copie_datee.sh — Fait une copie datee de chaque fichier : rapport.pdf -> rapport_2026-11-23.pdf.
#
# Usage : ./ex02_copie_datee.sh fichier...
#
# Regles (verifiees par ./verifier.sh 2) :
#  - Sans argument : un message d'usage sur la sortie d'erreur, code 80.
#  - La date est celle du jour, au format AAAA-MM-JJ (date +%F).
#  - La copie est dans le meme dossier que le fichier : <base>_<date>.<ext>, ou <nom>_<date> sans extension.
#    L'extension est ce qui suit le dernier point du NOM, pas du dossier (v1.0/notes n'a pas d'extension).
#    Un point en premiere position ne compte pas (.bashrc -> .bashrc_<date>) ; archive.tar.gz -> archive.tar_<date>.gz.
#  - La copie garde la date de modification de l'original.
#  - Pour chaque fichier, dans l'ordre :
#      - pas un fichier ordinaire : "introuvable : <fichier>" sur la sortie d'erreur, on continue ;
#      - la copie existe deja : "existe deja : <copie>" sur la sortie d'erreur, on n'y touche pas ;
#      - sinon : copie, et affiche "<fichier> -> <copie>".
#  - Code de retour : 0 si tout s'est bien passe, 1 sinon.
#
# Competences : $(date +%F), ${f##*/}, ${f%/*}, ${nom%.*}, ${nom##*.}, ${nom#.}, cp -p, ne jamais ecraser.
# Verifier : ./verifier.sh 2

__FIN_EX02__
ecrire ex03_liens_casses.sh << '__FIN_EX03__'
#!/usr/bin/env bash
# Ex 03 · liens_casses.sh — Trouve les liens symboliques casses d'une arborescence ; -s pour les supprimer.
#
# Usage : ./ex03_liens_casses.sh [-s] dossier
#
# Rappel : ln -s cible lien cree un lien symbolique ; readlink lien affiche sa cible.
#          Un lien est casse quand sa cible n'existe pas : -L lien est vrai (c'est un lien),
#          -e lien est faux (-e suit le lien jusqu'a sa cible).
#
# Regles (verifiees par ./verifier.sh 3) :
#  - Cherche dans le dossier ET ses sous-dossiers ; traite les liens dans l'ordre alphabetique des chemins.
#  - Sans -s : pour chaque lien casse, affiche "casse : <chemin> -> <cible>".
#    Avec -s : le supprime, et affiche "supprime : <chemin>".
#  - Les liens valides, les fichiers et les dossiers ne sont ni touches ni affiches.
#  - Derniere ligne : "<N> lien(s) casse(s)".
#  - Code de retour : 1 s'il reste des liens casses (sans -s), 0 sinon.
#  - Mauvais arguments : code 80. Dossier inexistant : code 81. Messages sur la sortie d'erreur.
#  - Les chemins affiches commencent par le dossier tel qu'il a ete donne (bac/vieux).
#
# Competences : option -s, find -type l, tests -L et -e, readlink, while read sur une liste triee, code de retour.
# Verifier : ./verifier.sh 3

__FIN_EX03__
ecrire ex04_remplacer.sh << '__FIN_EX04__'
#!/usr/bin/env bash
# Ex 04 · remplacer.sh — Remplace un mot par un autre dans des fichiers, garde l'original, compte les lignes modifiees.
#
# Usage : ./ex04_remplacer.sh ancien nouveau fichier...
#
# Regles (verifiees par ./verifier.sh 4) :
#  - Moins de 3 arguments : message d'usage sur la sortie d'erreur, code 80.
#  - ancien ne doit pas etre vide. ancien et nouveau ne contiennent que des lettres sans accent, des chiffres,
#    des espaces, _ et - (nouveau peut etre vide : le mot est alors efface). Sinon : code 80, rien n'est modifie.
#  - Pour chaque fichier, dans l'ordre :
#      - pas un fichier ordinaire : "introuvable : <fichier>" sur la sortie d'erreur, on continue ;
#      - aucune ligne ne contient ancien : affiche "inchange : <fichier>", le fichier n'est pas touche ;
#      - sinon : AVANT toute modification, copie l'original en <fichier>.orig, en gardant sa date ;
#        si <fichier>.orig existe deja, on le laisse tel quel (il contient le tout premier original).
#        Puis remplace TOUTES les occurrences et affiche "<fichier> : <N> ligne(s) modifiee(s)"
#        (N = nombre de lignes qui contenaient ancien).
#  - Derniere ligne : "<total> ligne(s) modifiee(s) dans <n> fichier(s)".
#  - Code de retour : 0, ou 1 si au moins un fichier etait introuvable.
#
# Competences : validation avec case et [!...], shift 2, grep -c -F, sed -i "s/.../.../g", cp -p, compteurs.
# Verifier : ./verifier.sh 4

__FIN_EX04__
ecrire ex05_comparer.sh << '__FIN_EX05__'
#!/usr/bin/env bash
# Ex 05 · comparer.sh — Compare deux dossiers : fichiers presents d'un seul cote, ou differents.
#
# Usage : ./ex05_comparer.sh [-q] dossier1 dossier2
#
# Regles (verifiees par ./verifier.sh 5) :
#  - Seulement les fichiers ordinaires non caches, directement dans chaque dossier.
#  - On prend tous les noms des deux dossiers, sans doublon, dans l'ordre alphabetique. Pour chacun :
#      - seulement dans dossier1 : "< <nom>" ;
#      - seulement dans dossier2 : "> <nom>" ;
#      - dans les deux, contenus differents : "! <nom>" ;
#      - dans les deux, contenus identiques : rien n'est affiche.
#  - Derniere ligne : "<a> a gauche seulement, <b> a droite seulement, <c> different(s), <d> identique(s)".
#  - Code de retour : 0 si les deux dossiers ont les memes fichiers avec les memes contenus, 1 sinon
#    (comme diff : le script peut servir dans un if).
#  - Avec -q : rien n'est affiche, seul le code de retour repond.
#  - Mauvais arguments : code 80. Un des dossiers n'existe pas : code 81. Messages sur la sortie d'erreur.
#
# Competences : deux motifs dans une meme boucle, sort -u, cmp -s, quatre cas, compteurs, un code de retour qui repond.
# Verifier : ./verifier.sh 5

__FIN_EX05__
ecrire ex06_utilisateurs.sh << '__FIN_EX06__'
#!/usr/bin/env bash
# Ex 06 · utilisateurs.sh — Lit un fichier au format /etc/passwd et affiche le tableau des comptes "humains".
#
# Usage : ./ex06_utilisateurs.sh [-s shell] [fichier]       (fichier par defaut : /etc/passwd)
#
# Format d'une ligne : login:x:uid:gid:commentaire:home:shell
#   exemple : jdupont:x:1000:1000:Jean Dupont,,,:/home/jdupont:/bin/bash
#
# Regles (verifiees par ./verifier.sh 6) :
#  - Comptes gardes : uid >= 1000, sauf 65534 (nobody). Lignes vides et lignes commencant par # ignorees.
#  - Avec -s shell : seulement les comptes dont le shell (7e champ) est exactement celui-la.
#  - Le NOM est le commentaire (5e champ) jusqu'a la premiere virgule ; "-" s'il est vide.
#  - Affichage, trie par uid croissant : une ligne d'en-tete (LOGIN, UID, NOM), puis une ligne par compte.
#    Chaque ligne : le login sur 12 caracteres aligne a gauche, un espace, l'uid sur 5 caracteres
#    aligne a droite, deux espaces, le nom. Exemple :
#      LOGIN          UID  NOM
#      jdupont       1000  Jean Dupont
#  - Derniere ligne : "<N> compte(s)".
#  - -s sans valeur, option inconnue, trop d'arguments : code 80. Fichier introuvable : code 81.
#
# Competences : IFS=: read avec plusieurs variables, _ pour un champ inutile, ${var%%,*}, tests numeriques, sort -n, printf avec largeurs (%-12s, %5s).
# Verifier : ./verifier.sh 6

__FIN_EX06__
ecrire ex07_chercher.sh << '__FIN_EX07__'
#!/usr/bin/env bash
# Ex 07 · chercher.sh — Cherche des fichiers selon des options : extension, taille, profondeur ; ou les compte.
#
# Usage : ./ex07_chercher.sh [-e ext] [-m octets] [-p profondeur] [-c] dossier
#
# Regles (verifiees par ./verifier.sh 7) :
#  - Cherche les fichiers ordinaires du dossier et de ses sous-dossiers (fichiers caches compris).
#  - -e ext : seulement ceux dont le nom finit par .ext (ext donnee avec ou sans point).
#  - -m N   : seulement ceux de plus de N octets (strictement).
#  - -p N   : profondeur maximale ; -p 1 = seulement ce qui est directement dans le dossier. N entier >= 1.
#  - -c     : n'affiche pas les chemins, seulement la derniere ligne.
#  - Les options viennent avant le dossier, dans n'importe quel ordre, et peuvent se grouper : -ce txt = -c -e txt.
#  - Affiche les chemins trouves dans l'ordre alphabetique (ils commencent par le dossier tel qu'il a ete donne),
#    puis la derniere ligne : "<N> fichier(s)".
#  - Option inconnue, valeur manquante ou non entiere, pas de dossier : code 80. Dossier inexistant : code 81.
#
# AU-DELA DU COURS : getopts, et construire une commande dans un tableau (expliques ci-dessous).
#
# Notion : getopts lit les options une par une.
#   while getopts "ce:m:p:" opt; do      # c : option seule ; e: m: p: (suivies de :) attendent une valeur
#     case "$opt" in
#       c) compter=oui ;;
#       e) ext="$OPTARG" ;;            # la valeur de l'option est dans OPTARG
#       *) exit 80 ;;                   # option inconnue ou valeur manquante : getopts met "?" dans opt
#     esac
#   done
#   shift $(( OPTIND - 1 ))             # OPTIND = numero du premier argument qui n'est pas une option
#   En cas d'erreur, getopts affiche lui-meme un message sur la sortie d'erreur.
#
# Notion : une commande construite dans un tableau garde chaque morceau intact (espaces, *).
#   criteres=(-type f)
#   criteres+=(-name "*.txt")           # += ajoute des elements a la fin
#   find "$dossier" "${criteres[@]}"    # "${tab[@]}" : un argument par element
#   Dans une simple chaine, *.txt serait remplace par les fichiers du dossier courant, et les espaces couperaient tout.
#
# Competences : getopts, OPTARG, OPTIND, tableaux, find (-maxdepth en premier, -type, -name, -size +Nc), validation d'entier.
# Verifier : ./verifier.sh 7

__FIN_EX07__
ecrire ex08_journal_web.sh << '__FIN_EX08__'
#!/usr/bin/env bash
# Ex 08 · journal_web.sh — Analyse un journal d'acces web : requetes par code de reponse, pages en erreur, volume.
#
# Usage : ./ex08_journal_web.sh [-n nombre] journal       (-n : nombre de pages en erreur affichees, 3 par defaut)
#
# Format d'une ligne valide (journal Apache) :
#   192.168.1.10 - - [23/Nov/2026:08:15:02 +0100] "GET /index.html HTTP/1.1" 200 5120
#   adresse - - [date] "METHODE chemin HTTP/version" code taille
#   adresse : chiffres et points ; METHODE : majuscules ; code : 3 chiffres, de 100 a 599 ;
#   taille : des chiffres, ou - (rien envoye : compte 0). Toute autre ligne, meme vide, est invalide.
#
# Regles (verifiees par ./verifier.sh 8) :
#  - Affiche, dans cet ordre :
#      requetes : <v> valide(s), <i> invalide(s)
#      code <ccc> : <nombre>          une ligne par code rencontre, codes croissants
#      pages en erreur (<n> max) :
#        <nombre> <chemin>            les requetes de code >= 400, regroupees par chemin : les plus nombreuses
#                                     d'abord, puis par chemin (alphabetique) ; au plus n lignes, avec 2 espaces devant
#      octets : <somme des tailles des requetes valides>
#  - La derniere ligne du journal peut ne pas finir par un retour a la ligne.
#  - -n sans nombre entier >= 1, mauvais arguments : code 80. Journal introuvable : code 81.
#
# AU-DELA DU COURS : [[ texte =~ regex ]] et BASH_REMATCH (expliques ci-dessous).
#
# Notion : =~ teste une expression reguliere etendue, et range ce qu'ont capture les ( ) dans BASH_REMATCH.
#   motif='^([0-9]+)-([a-z]+)$'         # la regex dans une variable, ecrite SANS guillemets apres =~
#   if [[ "42-abc" =~ $motif ]]; then
#     echo "${BASH_REMATCH[0]}"         # 42-abc : tout ce qui correspond
#     echo "${BASH_REMATCH[1]}"         # 42     : la 1re paire de ( )
#     echo "${BASH_REMATCH[2]}"         # abc    : la 2e
#   fi
#   Avec des guillemets ("$motif"), bash chercherait le TEXTE du motif, pas la regex.
#   Rappels : ^ debut, $ fin, [0-9]+ un chiffre ou plus, [^ ]+ tout sauf des espaces, [^]]+ tout sauf ],
#   \[ un vrai crochet, x{3} exactement 3 fois, (a|b) a ou b.
#
# Competences : regex, BASH_REMATCH, while read, compteurs, sort | uniq -c, tri sur deux cles, head -n, arithmetique.
# Verifier : ./verifier.sh 8

__FIN_EX08__
ecrire ex09_config.sh << '__FIN_EX09__'
#!/usr/bin/env bash
# Ex 09 · config.sh — Lit et modifie un fichier de configuration cle=valeur, sans jamais le laisser a moitie ecrit.
#
# Usage : ./ex09_config.sh fichier get cle
#         ./ex09_config.sh fichier set cle valeur
#         ./ex09_config.sh fichier del cle
#         ./ex09_config.sh fichier list
#
# Format : un reglage par ligne, "cle=valeur". La valeur est tout ce qui suit le PREMIER = (elle peut contenir = et des espaces).
#          Les autres lignes (commentaires #, lignes vides...) ne sont pas des reglages, mais restent telles quelles.
#
# Regles (verifiees par ./verifier.sh 9) :
#  - Une cle valide commence par une lettre ou _, puis lettres, chiffres ou _ (regex ^[A-Za-z_][A-Za-z0-9_]*$).
#    Cle invalide, action inconnue ou mauvais nombre d'arguments : message sur la sortie d'erreur, code 80.
#  - get : affiche la valeur. Cle absente : message sur la sortie d'erreur, code 1.
#  - list : affiche les reglages "cle=valeur", dans l'ordre du fichier, sans les autres lignes.
#  - set : si la cle existe, remplace sa ligne SUR PLACE et affiche "modifie : <cle>" ;
#          sinon ajoute "cle=valeur" a la fin et affiche "ajoute : <cle>". Le fichier est cree s'il n'existe pas.
#  - del : retire la ligne et affiche "supprime : <cle>". Cle absente : code 1, fichier inchange.
#  - Fichier introuvable pour get, list ou del : code 81.
#  - set et del :
#      - ecrivent le nouveau contenu dans un fichier temporaire du meme dossier, puis le mettent a la place de
#        l'original d'un seul coup (mv). Aucun fichier temporaire ne doit rester apres, meme en cas d'erreur ;
#      - prennent un verrou : le fichier <fichier>.lock, cree au debut et supprime a la fin dans TOUS les cas
#        (succes, cle absente...). Si <fichier>.lock existe deja (quelqu'un d'autre modifie le fichier) :
#        message sur la sortie d'erreur, code 82, et on ne touche ni au fichier ni au verrou de l'autre.
#
# AU-DELA DU COURS : mktemp et trap (expliques ci-dessous).
#
# Notion : mktemp cree un fichier temporaire au nom unique ; trap programme une commande pour la sortie du script.
#   tmp=$(mktemp "$dossier/.config.XXXXXX")  # les X sont remplaces par des caracteres au hasard
#   trap 'rm -f -- "$tmp"' EXIT              # lancee a la sortie du script, quelle qu'elle soit :
#                                            # fin normale, exit 1, exit 80... Entre ' ', $tmp est lu au moment de la sortie.
#   ... ecrire le nouveau contenu dans "$tmp" ...
#   mv -- "$tmp" "$fichier"                  # remplacement d'un coup : personne ne voit un fichier a moitie ecrit
#   Le temporaire est dans le MEME dossier : un mv dans le meme systeme de fichiers est un simple renommage.
#   Poser le trap APRES avoir cree le verrou : le script ne supprime ainsi que ce qu'il a lui-meme cree.
#
# Competences : sous-commandes, regex de validation, ${l%%=*} et ${l#*=}, reecriture ligne par ligne, mktemp, trap, verrou, codes de retour.
# Verifier : ./verifier.sh 9

__FIN_EX09__
ecrire ex10_integrite.sh << '__FIN_EX10__'
#!/usr/bin/env bash
# Ex 10 · integrite.sh — Enregistre l'empreinte de chaque fichier d'une arborescence, puis detecte les changements.
#
# Usage : ./ex10_integrite.sh enregistrer dossier etat
#         ./ex10_integrite.sh verifier dossier etat
#
# Regles (verifiees par ./verifier.sh 10) :
#  - Concerne tous les fichiers ordinaires du dossier et de ses sous-dossiers (caches compris),
#    designes par leur chemin RELATIF au dossier (sous/b.txt). Le fichier etat est en dehors du dossier.
#  - enregistrer : ecrit dans etat une ligne par fichier, exactement comme md5sum l'affiche :
#    "<empreinte>  <chemin relatif>" (deux espaces), triee par chemin ; affiche "<N> fichier(s) enregistre(s)".
#  - verifier : recalcule les empreintes et compare avec etat :
#      - d'abord "modifie : <chemin>" pour chaque fichier dont le CONTENU a change (une simple date ne compte pas),
#      - puis "nouveau : <chemin>" pour chaque fichier absent de etat,
#      - puis "supprime : <chemin>" pour chaque fichier de etat qui n'existe plus ;
#      chaque groupe dans l'ordre alphabetique des chemins.
#    Derniere ligne : "<m> modifie(s), <n> nouveau(x), <s> supprime(s)", ou "aucun changement" s'il n'y a rien.
#  - Code de retour de verifier : 0 sans changement, 1 sinon.
#  - Mauvais arguments ou action inconnue : code 80. Dossier inexistant, ou etat introuvable pour verifier : code 81.
#  - Les noms peuvent contenir des espaces (mais ni \ ni retour a la ligne).
#
# AU-DELA DU COURS : les tableaux associatifs (expliques ci-dessous).
#
# Notion : un tableau associatif range des valeurs sous des cles texte (un dictionnaire).
#   declare -A age                       # obligatoire avant usage
#   age["jean dupont"]=42                # ecrire
#   echo "${age["jean dupont"]}"         # lire : 42
#   [[ -n "${age[paul]+x}" ]]            # la cle paul existe-t-elle ? (+x donne "x" si elle existe, rien sinon)
#   unset -v 'age[$nom]'                 # retirer une cle (entre ' ' : bash ne lit $nom qu'une fois)
#   "${!age[@]}" : toutes les cles ; "${age[@]}" : toutes les valeurs ; ${#age[@]} : le nombre de cles
#   Les cles ne sont pas rangees dans l'ordre : printf '%s\n' "${!age[@]}" | sort pour un ordre stable.
#
# Competences : sous-commandes, find -printf '%P\n', md5sum, ${ligne:0:32} et ${ligne:34}, declare -A, comparer deux ensembles, code de retour.
# Verifier : ./verifier.sh 10

__FIN_EX10__
cat > verifier.sh << '__FIN_VERIF__'
#!/usr/bin/env bash
# verifier.sh : lance les tests d'un exercice.
#   ./verifier.sh 3      teste ex03_*.sh
#   ./verifier.sh tout   teste les 10 exercices et affiche le bilan
# Les tests tournent dans des dossiers temporaires : tes fichiers ne sont jamais touches.
ICI="$(cd "$(dirname "$0")" && pwd)"
export LC_ALL=C
unset CDPATH
TIMEOUT_BIN=$(command -v timeout)
BASH_BIN=${BASH:-$(command -v bash)}

reussis=0
total=0

montrer() {
  if [[ -z "$1" ]]; then echo "  (rien)"; else sed 's/^/  | /' <<< "$1"; fi
}
probleme() { PROBLEMES+=("$@"); }
bilan() {
  (( ${#PROBLEMES[@]} == 0 )) && return 0
  printf '%s\n' "${PROBLEMES[@]}"
  return 1
}
nouveau_bac() {
  BAC=$(mktemp -d)
  ERRF=$(mktemp)
  INF=$(mktemp)
  trap 'rm -rf "$BAC" "$ERRF" "$INF"' EXIT
  mkdir -p "$BAC/home"
  cd "$BAC" || exit 1
}
entree() { # ce que le script lira sur son entree standard, une reponse par ligne
  printf '%s\n' "$@" > "$INF"
}
executer() { # executer <PATH> arguments...
  local chemin=$1
  shift
  OUT=$(HOME="$BAC/home" PATH="$chemin" "$TIMEOUT_BIN" 10 "$BASH_BIN" "$SCRIPT" "$@" 2>"$ERRF" <"$INF")
  CODE=$?
  ERR=$(cat "$ERRF")
  if (( CODE == 124 )); then
    probleme "le script n'a pas rendu la main en 10 s (boucle sans fin, ou attente d'une saisie ?)"
  fi
}
lancer() { executer "$PATH" "$@"; }
lancer_sans_path() { executer /inexistant "$@"; }
code_vaut() {
  [[ "$CODE" == "$1" ]] || probleme "code de retour attendu : $1, obtenu : $CODE"
}
sortie_vaut() {
  [[ "$OUT" == "$1" ]] || probleme "sortie attendue :" "$(montrer "$1")" "sortie obtenue :" "$(montrer "$OUT")"
}
erreur_affichee() {
  [[ -n "$ERR" ]] || probleme "un message d'erreur etait attendu sur la sortie d'erreur (>&2)"
}
erreur_contient() {
  [[ "$ERR" == *"$1"* ]] || probleme "la sortie d'erreur (>&2) devrait contenir : $1" "sortie d'erreur obtenue :" "$(montrer "$ERR")"
}
existe() {
  [[ -e "$1" ]] || probleme "« $1 » devrait exister"
}
absent() {
  [[ ! -e "$1" ]] || probleme "« $1 » ne devrait pas exister"
}
est_dossier() {
  [[ -d "$1" ]] || probleme "« $1 » devrait etre un dossier"
}
contenu_vaut() {
  local c
  c=$(cat -- "$1" 2>/dev/null)
  [[ "$c" == "$2" ]] || probleme "contenu de « $1 » attendu :" "$(montrer "$2")" "contenu obtenu :" "$(montrer "$c")"
}
meme_date() {
  [[ "$(stat -c %Y -- "$1" 2>/dev/null)" == "$(stat -c %Y -- "$2" 2>/dev/null)" ]] ||
    probleme "« $2 » devrait garder la date de modification de « $1 » (cp -p)"
}
fichier() { # fichier chemin contenu [date]
  mkdir -p "$(dirname "$1")"
  printf '%s\n' "$2" > "$1"
  [[ -n "${3:-}" ]] && touch -d "$3" "$1"
  return 0
}
vide() { # vide chemin : cree un fichier de 0 octet
  mkdir -p "$(dirname "$1")"
  : > "$1"
}
lien_absent() { # un lien casse est deja faux pour -e : on teste aussi -L
  [[ ! -L "$1" && ! -e "$1" ]] || probleme "« $1 » ne devrait plus exister"
}
date_vaut() { # date_vaut fichier "2026-01-10 10:00"
  [[ "$(stat -c %Y -- "$1" 2>/dev/null)" == "$(date -d "$2" +%s)" ]] ||
    probleme "« $1 » devrait avoir la date de modification $2"
}
dossier_contient() { # dossier_contient dossier "nom1 nom2..." : exactement ces elements, caches compris
  local vu
  vu=$(ls -A -- "$1" 2>/dev/null | tr '\n' ' ')
  [[ "${vu% }" == "$2" ]] || probleme "le dossier « $1 » devrait contenir exactement : $2" "il contient : ${vu% }"
}
cas() {
  local desc=$1 fn=$2 details
  total=$(( total + 1 ))
  details=$( ( PROBLEMES=(); "$fn"; bilan ) 2>&1 )
  if [[ $? -eq 0 ]]; then
    echo "  OK     $desc"
    reussis=$(( reussis + 1 ))
  else
    echo "  ECHEC  $desc"
    sed 's/^/           /' <<< "$details"
  fi
}

# ---------------------------------------------------------------- ex01
t01_a() { nouveau_bac; lancer; code_vaut 80; erreur_affichee; }
t01_b() { nouveau_bac; fichier vieux.txt "v" "2026-01-01 10:00"; fichier neuf.txt "n" "2026-03-01 10:00"; fichier moyen.txt "m" "2026-02-01 10:00"
  lancer vieux.txt neuf.txt moyen.txt; code_vaut 0; sortie_vaut "plus recent : neuf.txt"
  lancer neuf.txt vieux.txt; code_vaut 0; sortie_vaut "plus recent : neuf.txt"; }
t01_c() { nouveau_bac; fichier "mon rapport.odt" "r" "2026-05-01 10:00"; fichier notes.txt "n" "2026-04-01 10:00"; mkdir dossier
  lancer notes.txt dossier "mon rapport.odt" fantome; code_vaut 0; sortie_vaut "plus recent : mon rapport.odt"
  erreur_contient "ignore : dossier"; erreur_contient "ignore : fantome"; }
t01_d() { nouveau_bac; fichier b.txt "b" "2026-01-01 10:00"; fichier a.txt "a" "2026-01-01 10:00"
  lancer b.txt a.txt; code_vaut 0; sortie_vaut "plus recent : b.txt"; }
t01_e() { nouveau_bac; mkdir d; lancer d absent; code_vaut 1; sortie_vaut "aucun fichier"; erreur_contient "ignore : d"; }
ex01() {
  cas "sans argument : usage sur stderr, code 80" t01_a
  cas "le plus recent, quelle que soit sa place" t01_b
  cas "dossiers et absents ignores (stderr), espaces" t01_c
  cas "egalite : le premier dans l'ordre des arguments" t01_d
  cas "aucun fichier valable : code 1" t01_e
}

# ---------------------------------------------------------------- ex02
t02_a() { nouveau_bac; lancer; code_vaut 80; erreur_affichee; }
t02_b() { nouveau_bac; J=$(date +%F); fichier rapport.pdf "r" "2026-02-03 09:00"; lancer rapport.pdf; code_vaut 0
  sortie_vaut "rapport.pdf -> rapport_$J.pdf"; contenu_vaut "rapport_$J.pdf" "r"; meme_date rapport.pdf "rapport_$J.pdf"; existe rapport.pdf; }
t02_c() { nouveau_bac; J=$(date +%F); fichier "docs/mes notes" "n"; fichier v1.0/notes "v"; fichier .bashrc "b"; fichier archive.tar.gz "a"
  lancer "docs/mes notes" v1.0/notes .bashrc archive.tar.gz; code_vaut 0
  sortie_vaut "docs/mes notes -> docs/mes notes_$J"$'\n'"v1.0/notes -> v1.0/notes_$J"$'\n'".bashrc -> .bashrc_$J"$'\n'"archive.tar.gz -> archive.tar_$J.gz"
  existe "docs/mes notes_$J"; existe "v1.0/notes_$J"; }
t02_d() { nouveau_bac; J=$(date +%F); fichier a.txt "nouveau"; fichier "a_$J.txt" "deja la"; lancer a.txt; code_vaut 1
  erreur_contient "existe deja : a_$J.txt"; sortie_vaut ""; contenu_vaut "a_$J.txt" "deja la"; }
t02_e() { nouveau_bac; J=$(date +%F); fichier b.txt "b"; mkdir dossier; lancer fantome.txt dossier b.txt; code_vaut 1
  erreur_contient "introuvable : fantome.txt"; erreur_contient "introuvable : dossier"; sortie_vaut "b.txt -> b_$J.txt"; }
ex02() {
  cas "sans argument : code 80" t02_a
  cas "copie datee, meme contenu, meme date" t02_b
  cas "sans extension, point dans le dossier, cache, double extension" t02_c
  cas "copie deja la : stderr, code 1, rien n'est ecrase" t02_d
  cas "introuvables signales, les suivants traites" t02_e
}

# ---------------------------------------------------------------- ex03
prep03() { mkdir -p bac/sous "bac/mon dossier"; fichier bac/vrai.txt "v"; ln -s vrai.txt bac/bon; ln -s /nulle/part bac/vieux
  ln -s ../absent.txt "bac/mon dossier/lien mort"; ln -s ../vrai.txt bac/sous/bon2; ln -s disparu bac/sous/mort; }
t03_a() { nouveau_bac; lancer; code_vaut 80; erreur_affichee; lancer -s; code_vaut 80; lancer absent; code_vaut 81; erreur_affichee; }
t03_b() { nouveau_bac; prep03; lancer bac; code_vaut 1
  sortie_vaut "casse : bac/mon dossier/lien mort -> ../absent.txt"$'\n'"casse : bac/sous/mort -> disparu"$'\n'"casse : bac/vieux -> /nulle/part"$'\n'"3 lien(s) casse(s)"
  [[ -L bac/vieux ]] || probleme "« bac/vieux » ne devait pas etre supprime sans -s"; }
t03_c() { nouveau_bac; prep03; lancer -s bac; code_vaut 0
  sortie_vaut "supprime : bac/mon dossier/lien mort"$'\n'"supprime : bac/sous/mort"$'\n'"supprime : bac/vieux"$'\n'"3 lien(s) casse(s)"
  lien_absent bac/vieux; lien_absent bac/sous/mort; lien_absent "bac/mon dossier/lien mort"
  [[ -L bac/bon && -L bac/sous/bon2 ]] || probleme "les liens valides (bac/bon, bac/sous/bon2) doivent rester"; existe bac/vrai.txt; }
t03_d() { nouveau_bac; mkdir -p bac/d; fichier bac/a.txt "a"; ln -s a.txt bac/lien; lancer bac; code_vaut 0; sortie_vaut "0 lien(s) casse(s)"; }
ex03() {
  cas "arguments : 80 ; dossier absent : 81" t03_a
  cas "liens casses listes avec leur cible, code 1" t03_b
  cas "-s : supprime les seuls liens casses, code 0" t03_c
  cas "aucun lien casse : code 0" t03_d
}

# ---------------------------------------------------------------- ex04
t04_a() { nouveau_bac; fichier a.txt "chat"; lancer chat; code_vaut 80; erreur_affichee
  lancer "ch.t" chien a.txt; code_vaut 80; lancer "" chien a.txt; code_vaut 80; lancer chat "chien/loup" a.txt; code_vaut 80
  contenu_vaut a.txt "chat"; absent a.txt.orig; }
t04_b() { nouveau_bac; printf '%s\n' "le chat dort" "un chien" "chat et chat" > a.txt; touch -d "2026-01-10 10:00" a.txt
  lancer chat chien a.txt; code_vaut 0
  sortie_vaut "a.txt : 2 ligne(s) modifiee(s)"$'\n'"2 ligne(s) modifiee(s) dans 1 fichier(s)"
  contenu_vaut a.txt "le chien dort"$'\n'"un chien"$'\n'"chien et chien"
  contenu_vaut a.txt.orig "le chat dort"$'\n'"un chien"$'\n'"chat et chat"; date_vaut a.txt.orig "2026-01-10 10:00"; }
t04_c() { nouveau_bac; fichier "mes notes.txt" "rien a voir"; fichier b.txt "mot de passe"; touch -d "2026-01-10 10:00" "mes notes.txt"
  lancer "mot de passe" "phrase secrete" "mes notes.txt" b.txt; code_vaut 0
  sortie_vaut "inchange : mes notes.txt"$'\n'"b.txt : 1 ligne(s) modifiee(s)"$'\n'"1 ligne(s) modifiee(s) dans 1 fichier(s)"
  absent "mes notes.txt.orig"; date_vaut "mes notes.txt" "2026-01-10 10:00"; contenu_vaut b.txt "phrase secrete"; }
t04_d() { nouveau_bac; fichier c.txt "version 1"; fichier c.txt.orig "version 0"; lancer version release c.txt; code_vaut 0
  contenu_vaut c.txt "release 1"; contenu_vaut c.txt.orig "version 0"; }
t04_e() { nouveau_bac; fichier d.txt "x a-b_c y a-b_c"; lancer a-b_c "" d.txt; code_vaut 0; contenu_vaut d.txt "x  y "; }
t04_f() { nouveau_bac; fichier e.txt "chat"; lancer chat chien fantome.txt e.txt; code_vaut 1; erreur_contient "introuvable : fantome.txt"
  sortie_vaut "e.txt : 1 ligne(s) modifiee(s)"$'\n'"1 ligne(s) modifiee(s) dans 1 fichier(s)"; }
ex04() {
  cas "arguments manquants ou mots invalides : 80, rien ne change" t04_a
  cas "toutes les occurrences, .orig avec la date d'origine" t04_b
  cas "fichier sans le mot : inchange, pas de .orig" t04_c
  cas ".orig deja present : garde le premier original" t04_d
  cas "nouveau vide : le mot est efface" t04_e
  cas "un introuvable n'arrete pas les suivants" t04_f
}

# ---------------------------------------------------------------- ex05
prep05() { fichier g/a.txt "A"; fichier g/b.txt "B"; fichier "g/c d.txt" "C"; fichier g/e.txt "E1"; fichier g/.cache "x"
  fichier d/b.txt "B"; fichier "d/c d.txt" "C modifie"; fichier d/e.txt "E2"; fichier d/f.txt "F"; mkdir g/sous d/autre; }
t05_a() { nouveau_bac; mkdir g d; lancer g; code_vaut 80; erreur_affichee; lancer g d x; code_vaut 80
  lancer g absent; code_vaut 81; erreur_affichee; lancer absent d; code_vaut 81; }
t05_b() { nouveau_bac; prep05; lancer g d; code_vaut 1
  sortie_vaut "< a.txt"$'\n'"! c d.txt"$'\n'"! e.txt"$'\n'"> f.txt"$'\n'"1 a gauche seulement, 1 a droite seulement, 2 different(s), 1 identique(s)"; }
t05_c() { nouveau_bac; fichier g/x.txt "1"; fichier g/y.txt "2"; fichier d/x.txt "1"; fichier d/y.txt "2"; lancer g d; code_vaut 0
  sortie_vaut "0 a gauche seulement, 0 a droite seulement, 0 different(s), 2 identique(s)"; }
t05_d() { nouveau_bac; prep05; lancer -q g d; code_vaut 1; sortie_vaut ""
  fichier h/x.txt "1"; fichier i/x.txt "1"; lancer -q h i; code_vaut 0; sortie_vaut ""; }
t05_e() { nouveau_bac; mkdir g d; lancer g d; code_vaut 0
  sortie_vaut "0 a gauche seulement, 0 a droite seulement, 0 different(s), 0 identique(s)"; }
ex05() {
  cas "arguments : 80 ; dossier absent : 81" t05_a
  cas "les trois cas, dans l'ordre des noms" t05_b
  cas "dossiers identiques : code 0" t05_c
  cas "-q : aucune sortie, seul le code repond" t05_d
  cas "deux dossiers vides" t05_e
}

# ---------------------------------------------------------------- ex06
prep06() { cat > passwd.txt << 'FIN'
root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
# comptes du service
lmartin:x:1002:1002:Lea Martin,Bureau 12,,:/home/lmartin:/bin/zsh
jdupont:x:1000:1000:Jean Dupont,,,:/home/jdupont:/bin/bash

nobody:x:65534:65534:nobody:/nonexistent:/usr/sbin/nologin
sauvegarde:x:1001:1001::/srv/sauvegarde:/usr/sbin/nologin
pbernard:x:1010:1010:Paul Bernard:/home/pbernard:/bin/bash
FIN
}
l06() { printf '%-12s %5s  %s' "$1" "$2" "$3"; }
t06_a() { nouveau_bac; prep06; lancer -s; code_vaut 80; erreur_affichee; lancer -x passwd.txt; code_vaut 80
  lancer passwd.txt autre; code_vaut 80; lancer absent.txt; code_vaut 81; erreur_affichee; }
t06_b() { nouveau_bac; prep06; lancer passwd.txt; code_vaut 0
  sortie_vaut "$(l06 LOGIN UID NOM)"$'\n'"$(l06 jdupont 1000 "Jean Dupont")"$'\n'"$(l06 sauvegarde 1001 -)"$'\n'"$(l06 lmartin 1002 "Lea Martin")"$'\n'"$(l06 pbernard 1010 "Paul Bernard")"$'\n'"4 compte(s)"; }
t06_c() { nouveau_bac; prep06; lancer -s /bin/bash passwd.txt; code_vaut 0
  sortie_vaut "$(l06 LOGIN UID NOM)"$'\n'"$(l06 jdupont 1000 "Jean Dupont")"$'\n'"$(l06 pbernard 1010 "Paul Bernard")"$'\n'"2 compte(s)"; }
t06_d() { nouveau_bac; lancer; code_vaut 0
  [[ "${OUT%%$'\n'*}" == "$(l06 LOGIN UID NOM)" && "${OUT##*$'\n'}" =~ ^[0-9]+\ compte\(s\)$ ]] ||
    probleme "sans fichier, le script doit lire /etc/passwd : en-tete, comptes, puis '<N> compte(s)'" "sortie obtenue :" "$(montrer "$OUT")"; }
ex06() {
  cas "-s sans valeur, option inconnue, trop d'arguments : 80 ; absent : 81" t06_a
  cas "comptes >= 1000 sauf nobody, tries par uid, nom, colonnes" t06_b
  cas "-s : filtre sur le shell" t06_c
  cas "sans fichier : /etc/passwd" t06_d
}

# ---------------------------------------------------------------- ex07
prep07() { fichier bac/a.txt "court"; fichier bac/b.log "un texte nettement plus long"; fichier "bac/sous/c d.txt" "un autre texte assez long"
  fichier bac/sous/e.txt "x"; fichier bac/.cache.txt "cache"; }
t07_a() { nouveau_bac; prep07; lancer; code_vaut 80; erreur_affichee; lancer -x bac; code_vaut 80; lancer -e; code_vaut 80
  lancer bac -e txt; code_vaut 80; lancer -m abc bac; code_vaut 80; lancer -p 0 bac; code_vaut 80
  lancer absent; code_vaut 81; erreur_affichee; }
t07_b() { nouveau_bac; prep07; lancer bac; code_vaut 0
  sortie_vaut "bac/.cache.txt"$'\n'"bac/a.txt"$'\n'"bac/b.log"$'\n'"bac/sous/c d.txt"$'\n'"bac/sous/e.txt"$'\n'"5 fichier(s)"; }
t07_c() { nouveau_bac; prep07; lancer -e txt bac; code_vaut 0
  sortie_vaut "bac/.cache.txt"$'\n'"bac/a.txt"$'\n'"bac/sous/c d.txt"$'\n'"bac/sous/e.txt"$'\n'"4 fichier(s)"
  lancer -e .log bac; sortie_vaut "bac/b.log"$'\n'"1 fichier(s)"; }
t07_d() { nouveau_bac; prep07; lancer -m 10 bac; code_vaut 0; sortie_vaut "bac/b.log"$'\n'"bac/sous/c d.txt"$'\n'"2 fichier(s)"; }
t07_e() { nouveau_bac; prep07; lancer -p 1 bac; code_vaut 0; sortie_vaut "bac/.cache.txt"$'\n'"bac/a.txt"$'\n'"bac/b.log"$'\n'"3 fichier(s)"; }
t07_f() { nouveau_bac; prep07; lancer -ce txt -p 1 bac; code_vaut 0; sortie_vaut "2 fichier(s)"
  lancer -m 5 -e txt bac; code_vaut 0; sortie_vaut "bac/.cache.txt"$'\n'"bac/a.txt"$'\n'"bac/sous/c d.txt"$'\n'"3 fichier(s)"; }
t07_g() { nouveau_bac; prep07; lancer -e pdf bac; code_vaut 0; sortie_vaut "0 fichier(s)"; }
ex07() {
  cas "options invalides, valeurs manquantes : 80 ; absent : 81" t07_a
  cas "sans option : tout, trie" t07_b
  cas "-e : extension, avec ou sans point" t07_c
  cas "-m : plus de N octets" t07_d
  cas "-p 1 : sans les sous-dossiers" t07_e
  cas "options groupees et combinees, -c" t07_f
  cas "aucun resultat : seulement '0 fichier(s)'" t07_g
}

# ---------------------------------------------------------------- ex08
prep08() { cat > acces.log << 'FIN'
10.0.0.1 - - [23/Nov/2026:08:00:01 +0100] "GET /index.html HTTP/1.1" 200 5120
10.0.0.2 - - [23/Nov/2026:08:00:02 +0100] "GET /absent.html HTTP/1.1" 404 512
10.0.0.1 - - [23/Nov/2026:08:00:03 +0100] "POST /api/plantes HTTP/1.1" 500 -
ceci n'est pas une ligne de journal
10.0.0.3 - - [23/Nov/2026:08:00:04 +0100] "GET /style.css HTTP/1.1" 200 2048
10.0.0.2 - - [23/Nov/2026:08:00:05 +0100] "GET /absent.html HTTP/1.1" 404 512
10.0.0.4 - - [23/Nov/2026:08:00:06 +0100] "GET /vieux.php HTTP/1.0" 404 300
10.0.0.1 - - [23/Nov/2026:08:00:07 +0100] "GET /index.html HTTP/1.1" 304 -
10.0.0.5 - - [23/Nov/2026:08:00:08 +0100] "GET /index.html HTTP/1.1" 200 5120
FIN
}
t08_a() { nouveau_bac; prep08; lancer; code_vaut 80; erreur_affichee; lancer -n acces.log; code_vaut 80; lancer -n 0 acces.log; code_vaut 80
  lancer -n x acces.log; code_vaut 80; lancer acces.log autre; code_vaut 80; lancer absent.log; code_vaut 81; erreur_affichee; }
t08_b() { nouveau_bac; prep08; lancer acces.log; code_vaut 0
  sortie_vaut "requetes : 8 valide(s), 1 invalide(s)"$'\n'"code 200 : 3"$'\n'"code 304 : 1"$'\n'"code 404 : 3"$'\n'"code 500 : 1"$'\n'"pages en erreur (3 max) :"$'\n'"  2 /absent.html"$'\n'"  1 /api/plantes"$'\n'"  1 /vieux.php"$'\n'"octets : 13612"; }
t08_c() { nouveau_bac; prep08; lancer -n 1 acces.log; code_vaut 0
  sortie_vaut "requetes : 8 valide(s), 1 invalide(s)"$'\n'"code 200 : 3"$'\n'"code 304 : 1"$'\n'"code 404 : 3"$'\n'"code 500 : 1"$'\n'"pages en erreur (1 max) :"$'\n'"  2 /absent.html"$'\n'"octets : 13612"; }
t08_d() { nouveau_bac
  printf '%s\n' "" '10.0.0.1 - - [x] "GET /a HTTP/1.1" 20 100' '10.0.0.1 - - [x] "get /a HTTP/1.1" 200 100' \
    '10.0.0.1 - - [x] GET /a HTTP/1.1 200 100' '10.0.0.1 - - [x] "GET /a HTTP/1.1" 200 100 en trop' > j.log
  printf '%s' '10.0.0.9 - - [23/Nov/2026:09:00:00 +0100] "GET /b HTTP/2.0" 201 7' >> j.log
  lancer j.log; code_vaut 0
  sortie_vaut "requetes : 1 valide(s), 5 invalide(s)"$'\n'"code 201 : 1"$'\n'"pages en erreur (3 max) :"$'\n'"octets : 7"; }
t08_e() { nouveau_bac; L='10.0.0.1 - - [23/Nov/2026:09:00:00 +0100] "GET'
  printf '%s\n' "$L /b HTTP/1.1\" 404 1" "$L /a HTTP/1.1\" 403 1" "$L /c HTTP/1.1\" 500 1" "$L /b HTTP/1.1\" 404 1" "$L /a HTTP/1.1\" 404 1" > j.log
  lancer -n 5 j.log; code_vaut 0
  sortie_vaut "requetes : 5 valide(s), 0 invalide(s)"$'\n'"code 403 : 1"$'\n'"code 404 : 3"$'\n'"code 500 : 1"$'\n'"pages en erreur (5 max) :"$'\n'"  2 /a"$'\n'"  2 /b"$'\n'"  1 /c"$'\n'"octets : 5"; }
ex08() {
  cas "arguments ou -n invalides : 80 ; journal absent : 81" t08_a
  cas "analyse complete" t08_b
  cas "-n 1 : une seule page en erreur" t08_c
  cas "lignes invalides, derniere ligne sans retour a la ligne" t08_d
  cas "egalites : ordre alphabetique des chemins" t08_e
}

# ---------------------------------------------------------------- ex09
prep09() { mkdir -p etc; printf '%s\n' "# configuration du service" "NOM=serveur-01" "" "URL=http://intra/app?mode=test" "PORT=8080" > etc/app.conf; }
ORIG09="# configuration du service"$'\n'"NOM=serveur-01"$'\n\n'"URL=http://intra/app?mode=test"$'\n'"PORT=8080"
t09_a() { nouveau_bac; prep09; lancer etc/app.conf; code_vaut 80; erreur_affichee; lancer etc/app.conf manger; code_vaut 80
  lancer etc/app.conf get 1PORT; code_vaut 80; lancer etc/app.conf set "MA CLE" x; code_vaut 80; lancer etc/app.conf set PORT; code_vaut 80
  lancer etc/absent.conf get NOM; code_vaut 81; lancer etc/absent.conf del NOM; code_vaut 81
  contenu_vaut etc/app.conf "$ORIG09"; dossier_contient etc "app.conf"; }
t09_b() { nouveau_bac; prep09; lancer etc/app.conf get URL; code_vaut 0; sortie_vaut "http://intra/app?mode=test"
  lancer etc/app.conf get ABSENTE; code_vaut 1; sortie_vaut ""; erreur_affichee
  lancer etc/app.conf list; code_vaut 0; sortie_vaut "NOM=serveur-01"$'\n'"URL=http://intra/app?mode=test"$'\n'"PORT=8080"; }
t09_c() { nouveau_bac; prep09; lancer etc/app.conf set NOM "serveur 02"; code_vaut 0; sortie_vaut "modifie : NOM"
  contenu_vaut etc/app.conf "# configuration du service"$'\n'"NOM=serveur 02"$'\n\n'"URL=http://intra/app?mode=test"$'\n'"PORT=8080"
  lancer etc/app.conf set DEBUG "a=b"; code_vaut 0; sortie_vaut "ajoute : DEBUG"
  lancer etc/app.conf get DEBUG; sortie_vaut "a=b"; dossier_contient etc "app.conf"; }
t09_d() { nouveau_bac; prep09; lancer etc/app.conf del URL; code_vaut 0; sortie_vaut "supprime : URL"
  contenu_vaut etc/app.conf "# configuration du service"$'\n'"NOM=serveur-01"$'\n\n'"PORT=8080"
  lancer etc/app.conf del URL; code_vaut 1; erreur_affichee
  contenu_vaut etc/app.conf "# configuration du service"$'\n'"NOM=serveur-01"$'\n\n'"PORT=8080"; dossier_contient etc "app.conf"; }
t09_e() { nouveau_bac; mkdir etc; lancer etc/neuf.conf set PORT 9090; code_vaut 0; sortie_vaut "ajoute : PORT"
  contenu_vaut etc/neuf.conf "PORT=9090"; dossier_contient etc "neuf.conf"; }
t09_f() { nouveau_bac; prep09; : > etc/app.conf.lock; lancer etc/app.conf set PORT 1; code_vaut 82; erreur_affichee
  existe etc/app.conf.lock; contenu_vaut etc/app.conf "$ORIG09"; lancer etc/app.conf del PORT; code_vaut 82
  rm -f etc/app.conf.lock; lancer etc/app.conf set PORT 1; code_vaut 0; dossier_contient etc "app.conf"; }
ex09() {
  cas "action, cle ou arguments invalides : 80 ; fichier absent : 81" t09_a
  cas "get et list" t09_b
  cas "set : modifie sur place, ou ajoute ; valeur avec = et espaces" t09_c
  cas "del, puis del d'une cle absente : code 1, verrou libere" t09_d
  cas "set cree le fichier s'il n'existe pas" t09_e
  cas "verrou deja pris : code 82, rien ne bouge" t09_f
}

# ---------------------------------------------------------------- ex10
prep10() { fichier src/a.txt "A"; fichier "src/sous/b c.txt" "B"; fichier src/z.txt "Z"; fichier src/.cache "C"; }
t10_a() { nouveau_bac; prep10; lancer; code_vaut 80; erreur_affichee; lancer copier src etat.txt; code_vaut 80; lancer enregistrer src; code_vaut 80
  lancer enregistrer absent etat.txt; code_vaut 81; lancer verifier src etat.txt; code_vaut 81; erreur_affichee; }
t10_b() { nouveau_bac; prep10; lancer enregistrer src etat.txt; code_vaut 0; sortie_vaut "4 fichier(s) enregistre(s)"
  contenu_vaut etat.txt "$(cd src && md5sum -- .cache a.txt "sous/b c.txt" z.txt)"; }
t10_c() { nouveau_bac; prep10; lancer enregistrer src etat.txt; lancer verifier src etat.txt; code_vaut 0; sortie_vaut "aucun changement"
  touch -d "2026-01-01 10:00" src/a.txt; lancer verifier src etat.txt; code_vaut 0; sortie_vaut "aucun changement"; }
t10_d() { nouveau_bac; prep10; lancer enregistrer src etat.txt; fichier src/a.txt "A modifie"; fichier src/nouveau.txt "N"; rm src/z.txt
  lancer verifier src etat.txt; code_vaut 1
  sortie_vaut "modifie : a.txt"$'\n'"nouveau : nouveau.txt"$'\n'"supprime : z.txt"$'\n'"1 modifie(s), 1 nouveau(x), 1 supprime(s)"; }
t10_e() { nouveau_bac; prep10; lancer enregistrer src etat.txt; fichier "src/sous/b c.txt" "B2"; fichier src/.cache "C2"
  fichier "src/sous/d e.txt" "D"; fichier src/b.txt "b"; rm src/a.txt src/z.txt
  lancer verifier src etat.txt; code_vaut 1
  sortie_vaut "modifie : .cache"$'\n'"modifie : sous/b c.txt"$'\n'"nouveau : b.txt"$'\n'"nouveau : sous/d e.txt"$'\n'"supprime : a.txt"$'\n'"supprime : z.txt"$'\n'"2 modifie(s), 2 nouveau(x), 2 supprime(s)"; }
ex10() {
  cas "arguments ou action invalides : 80 ; dossier ou etat absent : 81" t10_a
  cas "enregistrer : format md5sum, chemins relatifs tries" t10_b
  cas "rien de change (une simple date ne compte pas) : code 0" t10_c
  cas "modifie, nouveau, supprime : code 1" t10_d
  cas "plusieurs par groupe, tries, espaces, caches" t10_e
}

# ---------------------------------------------------------------- lancement
tester() {
  local n=$1 num
  num=$(printf '%02d' "$((10#$n))")
  SCRIPT=$(ls "$ICI"/ex"$num"_*.sh 2>/dev/null | head -n 1)
  if [[ -z "$SCRIPT" ]]; then
    echo "Exercice $n : fichier ex${num}_*.sh introuvable dans $ICI"
    return 1
  fi
  echo "Exercice $num · ${SCRIPT##*/}"
  reussis=0; total=0
  "ex$num"
  echo "Resultat : $reussis/$total tests reussis"
  (( reussis == total ))
}

case "${1:-}" in
  [1-9]|10|0[1-9])
    tester "$1"
    ;;
  tout)
    bilan_general=""
    for n in 1 2 3 4 5 6 7 8 9 10; do
      tester "$n" > /dev/null
      bilan_general+="  ex$(printf '%02d' "$n") : $reussis/$total"$'\n'
    done
    printf 'Bilan :\n%s' "$bilan_general"
    ;;
  *)
    echo "usage : ./verifier.sh <numero de 1 a 10> | tout"
    exit 80
    ;;
esac
__FIN_VERIF__
chmod u+x ex*.sh verifier.sh
echo
echo "Pret dans : $dest"
echo "Ouvre le dossier dans VS Code : code \"$dest\""
echo "Puis, dans le terminal : cd \"$dest\" && ./verifier.sh 1"
