#!/usr/bin/env bash
# kit-scripts-s0.sh : installe la serie 0 d'exercices de scripts Bash (niveau : 80 % de corbeille.sh, a faire avant la serie 1).
# Usage : bash kit-scripts-s0.sh            (installe dans ~/entrainement/scripts-s0)
#         bash kit-scripts-s0.sh <dossier>  (installe ailleurs)
# Un exercice deja present n'est jamais ecrase : tu peux relancer le kit sans perdre ton travail.
dest="${1:-$HOME/entrainement/scripts-s0}"
manque=0
for o in bash timeout mktemp stat mkfifo sed tail wc touch; do
  command -v "$o" >/dev/null || { echo "outil manquant : $o"; manque=1; }
done
if ! stat -c %Y / >/dev/null 2>&1; then echo "stat ne connait pas -c (stat GNU attendu)"; manque=1; fi
essai=$(mktemp 2>/dev/null) && { touch -d "2026-01-01 10:00" "$essai" 2>/dev/null || { echo "touch ne connait pas -d (touch GNU attendu)"; manque=1; }; rm -f "$essai"; }
if (( BASH_VERSINFO[0] < 4 )); then echo "bash $BASH_VERSION : il faut bash 4 ou plus"; manque=1; fi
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
ecrire ex01_quel_type.sh << '__FIN_EX01__'
#!/usr/bin/env bash
# Ex 01 · quel_type.sh — Dit, pour chaque chemin donne, si c'est un dossier ou un fichier (avec sa taille).
#
# Usage : ./ex01_quel_type.sh chemin...
#
# Regles (verifiees par ./verifier.sh 1) :
#  - Sans argument : un message d'usage sur la sortie d'erreur, code 80.
#  - Pour chaque chemin, dans l'ordre des arguments :
#      - dossier : affiche "<chemin> : dossier" ;
#      - fichier ordinaire : affiche "<chemin> : fichier, <N> octet(s)" (N = taille en octets) ;
#      - existe, mais n'est ni l'un ni l'autre (un tube, par exemple) : affiche "<chemin> : autre" ;
#      - n'existe pas : "introuvable : <chemin>" sur la sortie d'erreur, et on passe au suivant.
#  - Code de retour : 0 si tous les chemins existent, 1 sinon.
#
# Competences : $#, boucle sur "$@", tests -d -f -e (et leur ordre), wc -c < fichier, sortie d'erreur, code de retour.
# Verifier : ./verifier.sh 1

__FIN_EX01__
ecrire ex02_creer_dossiers.sh << '__FIN_EX02__'
#!/usr/bin/env bash
# Ex 02 · creer_dossiers.sh — Cree des dossiers dans un dossier de base, sans rien casser de ce qui existe.
#
# Usage : ./ex02_creer_dossiers.sh base nom...
#
# Regles (verifiees par ./verifier.sh 2) :
#  - Moins de 2 arguments : message d'usage sur la sortie d'erreur, code 80, rien n'est cree.
#  - Un / a la fin de la base est ignore (projet/ = projet).
#  - Si la base existe et n'est pas un dossier : "pas un dossier : <base>" sur la sortie d'erreur, code 81.
#    Sinon, la base est creee si besoin (avec ses parents).
#  - Pour chaque nom, dans l'ordre (un nom peut contenir des sous-dossiers : 2026/janvier) :
#      - <base>/<nom> n'existe pas : le creer, afficher "cree : <base>/<nom>" ;
#      - c'est deja un dossier : afficher "existe deja : <base>/<nom>" (ce n'est pas une erreur) ;
#      - ca existe mais ce n'est pas un dossier : "pas un dossier : <base>/<nom>" sur la sortie d'erreur, on continue.
#  - Derniere ligne : "<N> dossier(s) cree(s)" (la base ne compte pas).
#  - Code de retour : 0, ou 1 si au moins un nom n'etait pas un dossier.
#
# Competences : $#, shift, ${var%/}, tests -d et -e (et leur ordre), mkdir -p, compteur, sortie d'erreur.
# Verifier : ./verifier.sh 2

__FIN_EX02__
ecrire ex03_chemin.sh << '__FIN_EX03__'
#!/usr/bin/env bash
# Ex 03 · chemin.sh — Decoupe des chemins en dossier, nom, base et extension, avec les seules expansions de bash.
#
# Usage : ./ex03_chemin.sh chemin...
#
# Regles (verifiees par ./verifier.sh 3) :
#  - Sans argument : message d'usage sur la sortie d'erreur, code 80.
#  - Une ligne par chemin : "dossier=<d> | nom=<n> | base=<b> | ext=<e>"
#    Exemple : rapports/bilan.pdf -> dossier=rapports | nom=bilan.pdf | base=bilan | ext=pdf
#  - dossier : ce qui precede le dernier / ; "." s'il n'y a pas de / ; "/" pour un chemin de la forme /nom.
#  - nom : ce qui suit le dernier / (tout le chemin s'il n'y a pas de /).
#  - ext : ce qui suit le dernier point du nom ; "(aucune)" si le nom n'a pas de point,
#    ou si son seul point est le premier caractere (fichier cache comme .bashrc).
#  - base : le nom sans ".<ext>" (archive.tar.gz -> archive.tar) ; le nom entier s'il n'a pas d'extension.
#  - Le chemin n'a pas besoin d'exister. Les chemins donnes ne finissent pas par /.
#  - Contrainte : aucune commande externe (ni basename, ni dirname, ni sed, ni cut). Un test lance le script
#    sans PATH : seules les commandes internes de bash marchent (echo, printf, [[ ]], if...).
#
# Competences : ${var##*/}, ${var%/*}, ${var##*.}, ${var%.*}, ${var#.}, cas particuliers.
# Verifier : ./verifier.sh 3

__FIN_EX03__
ecrire ex04_lister.sh << '__FIN_EX04__'
#!/usr/bin/env bash
# Ex 04 · lister.sh — Liste un dossier : d'abord les sous-dossiers, puis les fichiers, puis un resume.
#
# Usage : ./ex04_lister.sh [dossier]      (sans argument : le dossier courant)
#
# Regles (verifiees par ./verifier.sh 4) :
#  - Seulement ce qui est directement dans le dossier ; les elements caches (.xxx) sont ignores.
#  - D'abord chaque sous-dossier, dans l'ordre alphabetique : "[D] <nom>/"
#    puis chaque fichier ordinaire, dans l'ordre alphabetique : "[F] <nom>"
#    (noms seuls, sans le chemin du dossier).
#  - Derniere ligne : "<d> dossier(s), <f> fichier(s)".
#    Un dossier vide n'affiche que "0 dossier(s), 0 fichier(s)".
#  - Plus d'un argument : code 80. Dossier inexistant, ou qui n'est pas un dossier : code 81.
#    Messages sur la sortie d'erreur.
#
# Competences : valeur par defaut ${1:-.}, boucle sur "$dossier"/*, tests -d et -f, ${var##*/}, deux passages, compteurs.
# Verifier : ./verifier.sh 4

__FIN_EX04__
ecrire ex05_bak.sh << '__FIN_EX05__'
#!/usr/bin/env bash
# Ex 05 · bak.sh — Fait une copie de sauvegarde <fichier>.bak, et sait la restaurer avec -r.
#
# Usage : ./ex05_bak.sh fichier...       sauvegarde
#         ./ex05_bak.sh -r fichier...    restaure
#
# Regles (verifiees par ./verifier.sh 5) :
#  - Aucun fichier donne (meme avec -r) : message d'usage sur la sortie d'erreur, code 80.
#  - Sans -r, pour chaque fichier :
#      - pas un fichier ordinaire : "introuvable : <fichier>" sur la sortie d'erreur, on continue ;
#      - sinon : copie <fichier> en <fichier>.bak en gardant sa date de modification ;
#        une ancienne .bak est remplacee. Affiche "sauvegarde : <fichier>.bak".
#  - Avec -r, pour chaque fichier :
#      - <fichier>.bak n'existe pas : "pas de sauvegarde : <fichier>" sur la sortie d'erreur, on continue ;
#      - sinon : <fichier>.bak redevient <fichier> (la version actuelle est remplacee, la .bak disparait ;
#        ca marche aussi si <fichier> a ete supprime). Affiche "restaure : <fichier>".
#  - Code de retour : 0 si tout s'est bien passe, 1 sinon.
#
# Competences : option en 1er argument + shift, boucle sur "$@", test -f, cp -p, mv, code de retour.
# Verifier : ./verifier.sh 5

__FIN_EX05__
ecrire ex06_vides.sh << '__FIN_EX06__'
#!/usr/bin/env bash
# Ex 06 · vides.sh — Supprime les fichiers vides d'un dossier, en demandant confirmation pour chacun (sauf avec -f).
#
# Usage : ./ex06_vides.sh [-f] dossier
#
# Regles (verifiees par ./verifier.sh 6) :
#  - Fichiers ordinaires non caches, directement dans le dossier, dans l'ordre alphabetique.
#  - Un fichier est vide s'il fait 0 octet (le test -s est vrai pour un fichier NON vide).
#    Les fichiers non vides ne sont ni affiches ni demandes.
#  - Sans -f, pour chaque fichier vide : lit une reponse sur l'entree standard (read).
#      - "o" ou "oui", en majuscules ou minuscules : supprime le fichier, affiche "supprime : <nom>" ;
#      - toute autre reponse, ou plus rien a lire : le garde, affiche "garde : <nom>".
#    Astuce : read -p "question " n'affiche la question que si tu tapes au clavier : elle ne gene pas les tests.
#  - Avec -f : supprime chaque fichier vide sans rien demander.
#  - Derniere ligne : "<s> supprime(s), <g> garde(s)".
#  - Mauvais arguments : code 80. Dossier inexistant : code 81. Messages sur la sortie d'erreur.
#
# Competences : option -f, boucle sur "$dossier"/*, tests -f et -s, read, case sur une reponse, ${var,,}, compteurs.
# Verifier : ./verifier.sh 6

__FIN_EX06__
ecrire ex07_extension.sh << '__FIN_EX07__'
#!/usr/bin/env bash
# Ex 07 · extension.sh — Change l'extension d'une liste de fichiers, sans jamais ecraser.
#
# Usage : ./ex07_extension.sh ancienne nouvelle fichier...
#
# Regles (verifiees par ./verifier.sh 7) :
#  - Moins de 3 arguments : message d'usage sur la sortie d'erreur, code 80.
#  - Les extensions se donnent avec ou sans point : txt ou .txt.
#  - Pour chaque fichier, dans l'ordre :
#      - pas un fichier ordinaire : "introuvable : <fichier>" sur la sortie d'erreur, on continue ;
#      - ne finit pas par .<ancienne> (majuscules comprises : .TXT n'est pas .txt) :
#        affiche "ignore : <fichier>" (ce n'est pas une erreur) ;
#      - le nouveau nom existe deja : "existe deja : <nouveau>" sur la sortie d'erreur, on n'y touche pas ;
#      - sinon : renomme et affiche "<fichier> -> <nouveau>". Le fichier reste dans son dossier (docs/a.txt -> docs/a.md).
#  - Derniere ligne : "<N> fichier(s) renomme(s)".
#  - Code de retour : 0, ou 1 si au moins un fichier etait introuvable ou n'a pas pu etre renomme.
#
# Competences : shift 2, ${var#.}, [[ "$f" == *."$ext" ]], ${f%."$ext"}, test -e avant mv, compteur, code de retour.
# Verifier : ./verifier.sh 7

__FIN_EX07__
ecrire ex08_taches.sh << '__FIN_EX08__'
#!/usr/bin/env bash
# Ex 08 · taches.sh — Une liste de taches en ligne de commande : ajouter, voir, retirer, vider.
#
# Usage : ./ex08_taches.sh ajouter texte...
#         ./ex08_taches.sh voir
#         ./ex08_taches.sh retirer
#         ./ex08_taches.sh vider
#
# Regles (verifiees par ./verifier.sh 8) :
#  - Les taches sont dans le fichier donne par la variable TACHES, ou ~/.taches si elle n'existe pas.
#    Une tache par ligne.
#  - ajouter : ajoute une ligne avec le texte (tous les mots), puis affiche "ajoute : <texte> (<N> tache(s))",
#    N = nombre de taches apres l'ajout. Sans texte : code 80.
#  - voir : affiche les taches numerotees : "1. <tache>", "2. <tache>"...
#  - retirer : enleve la DERNIERE tache et affiche "retire : <tache>".
#  - voir et retirer, quand il n'y a aucune tache (fichier absent ou vide) : affichent "aucune tache", code 1.
#  - vider : supprime le fichier et affiche "liste videe : <N> tache(s) supprimee(s)" (0 s'il n'y en avait pas).
#  - Sous-commande absente ou inconnue : message d'usage sur la sortie d'erreur, code 80.
#
# Competences : case sur une sous-commande, ${VAR:-defaut}, fonction usage, "$*", ajout >>, lecture ligne par ligne, wc -l, tail, sed -i.
# Verifier : ./verifier.sh 8

__FIN_EX08__
ecrire ex09_verifier_liste.sh << '__FIN_EX09__'
#!/usr/bin/env bash
# Ex 09 · verifier_liste.sh — Verifie qu'une liste de fichiers attendus, lue dans un fichier, est bien presente.
#
# Usage : ./ex09_verifier_liste.sh liste [dossier]      (dossier par defaut : le dossier courant)
#
# Regles (verifiees par ./verifier.sh 9) :
#  - La liste contient un chemin par ligne, relatif au dossier (src/main.sh -> <dossier>/src/main.sh).
#  - Les espaces au debut et a la fin d'une ligne sont ignores ; ceux du milieu font partie du nom.
#  - Les lignes vides, et celles qui commencent par # (apres les espaces), sont ignorees.
#  - La derniere ligne peut ne pas finir par un retour a la ligne : elle compte quand meme.
#  - Pour chaque chemin : "ok : <chemin>" s'il existe (fichier ou dossier), sinon "MANQUANT : <chemin>".
#  - Derniere ligne : "<p> present(s), <m> manquant(s)".
#  - Code de retour : 0 si rien ne manque, 1 sinon.
#  - Aucun argument, ou plus de 2 : code 80. Liste introuvable, ou dossier inexistant : code 81.
#    Messages sur la sortie d'erreur.
#
# Competences : while read, IFS et les espaces, read -r, derniere ligne sans retour a la ligne, continue, compteurs.
# Verifier : ./verifier.sh 9

__FIN_EX09__
ecrire ex10_deposer.sh << '__FIN_EX10__'
#!/usr/bin/env bash
# Ex 10 · deposer.sh — Depose des copies de fichiers dans un dossier ; si le nom est pris, ajoute _1, _2... avant l'extension.
#
# Usage : ./ex10_deposer.sh destination fichier...
#
# Regles (verifiees par ./verifier.sh 10) :
#  - Moins de 2 arguments : message d'usage sur la sortie d'erreur, code 80.
#  - Un / a la fin de la destination est ignore. Si elle existe et n'est pas un dossier : code 81.
#    Sinon, elle est creee si besoin.
#  - Pour chaque fichier, dans l'ordre :
#      - pas un fichier ordinaire : "introuvable : <fichier>" sur la sortie d'erreur, on continue ;
#      - nom = le nom du fichier, sans son dossier. Si <destination>/<nom> est libre, la copie prend ce nom ;
#      - sinon : <base>_1.<ext>, puis <base>_2.<ext>... le premier nom libre (rapport.pdf -> rapport_1.pdf) ;
#        un nom sans extension donne <nom>_1, <nom>_2...
#        Base et extension : memes regles qu'a l'exercice 3 (.bashrc n'a pas d'extension -> .bashrc_1) ;
#      - affiche "<fichier> -> <destination>/<nom choisi>".
#  - Rien n'est jamais ecrase. Code de retour : 0, ou 1 si au moins un fichier etait introuvable.
#
# Competences : ${1%/}, mkdir -p, ${var##*/}, ${var%.*}, ${var##*.}, boucle while jusqu'au premier nom libre, cp.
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
unset TACHES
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
t01_b() { nouveau_bac; fichier notes.txt "bonjour"; lancer notes.txt
  code_vaut 0; sortie_vaut "notes.txt : fichier, 8 octet(s)"; }
t01_c() { nouveau_bac; mkdir photos; lancer photos; code_vaut 0; sortie_vaut "photos : dossier"; }
t01_d() { nouveau_bac; mkdir "mon dossier"; vide "ma note.txt"; lancer "mon dossier" "ma note.txt"
  code_vaut 0; sortie_vaut "mon dossier : dossier"$'\n'"ma note.txt : fichier, 0 octet(s)"; }
t01_e() { nouveau_bac; fichier a.txt "x"; mkdir docs; lancer a.txt fantome docs
  code_vaut 1; erreur_contient "introuvable : fantome"
  sortie_vaut "a.txt : fichier, 2 octet(s)"$'\n'"docs : dossier"; }
t01_f() { nouveau_bac; mkfifo tube; lancer tube; code_vaut 0; sortie_vaut "tube : autre"
  if (( CODE == 124 )); then
    probleme "astuce : un tube n'est pas un fichier ordinaire ; lire dedans (wc -c < tube) attend sans fin"
  fi; }
ex01() {
  cas "sans argument : usage sur stderr, code 80" t01_a
  cas "un fichier et sa taille" t01_b
  cas "un dossier" t01_c
  cas "noms avec espaces, fichier vide" t01_d
  cas "un introuvable : stderr, on continue, code 1" t01_e
  cas "ni fichier ni dossier : autre" t01_f
}

# ---------------------------------------------------------------- ex02
t02_a() { nouveau_bac; lancer; code_vaut 80; erreur_affichee; lancer projet; code_vaut 80; absent projet; }
t02_b() { nouveau_bac; lancer projet src docs; code_vaut 0
  sortie_vaut "cree : projet/src"$'\n'"cree : projet/docs"$'\n'"2 dossier(s) cree(s)"
  est_dossier projet/src; est_dossier projet/docs; }
t02_c() { nouveau_bac; fichier projet/src/main.sh "echo"; lancer projet src tests; code_vaut 0
  sortie_vaut "existe deja : projet/src"$'\n'"cree : projet/tests"$'\n'"1 dossier(s) cree(s)"
  contenu_vaut projet/src/main.sh "echo"; est_dossier projet/tests; }
t02_d() { nouveau_bac; fichier projet/notes "x"; lancer projet notes doc; code_vaut 1
  erreur_contient "pas un dossier : projet/notes"
  sortie_vaut "cree : projet/doc"$'\n'"1 dossier(s) cree(s)"; contenu_vaut projet/notes "x"; }
t02_e() { nouveau_bac; lancer "mon projet/" "2026/janvier" "a b"; code_vaut 0
  sortie_vaut "cree : mon projet/2026/janvier"$'\n'"cree : mon projet/a b"$'\n'"2 dossier(s) cree(s)"
  est_dossier "mon projet/2026/janvier"; est_dossier "mon projet/a b"; }
t02_f() { nouveau_bac; fichier base.txt "x"; lancer base.txt a; code_vaut 81; erreur_affichee; contenu_vaut base.txt "x"; }
ex02() {
  cas "moins de 2 arguments : code 80, rien n'est cree" t02_a
  cas "base et dossiers crees" t02_b
  cas "un dossier existant n'est pas touche" t02_c
  cas "un fichier a la place d'un dossier : stderr, code 1" t02_d
  cas "/ final ignore, sous-dossiers, espaces" t02_e
  cas "base qui est un fichier : code 81" t02_f
}

# ---------------------------------------------------------------- ex03
t03_a() { nouveau_bac; lancer; code_vaut 80; erreur_affichee; }
t03_b() { nouveau_bac; lancer rapports/bilan.pdf; code_vaut 0
  sortie_vaut "dossier=rapports | nom=bilan.pdf | base=bilan | ext=pdf"; }
t03_c() { nouveau_bac; lancer notes.txt /etc/hosts; code_vaut 0
  sortie_vaut "dossier=. | nom=notes.txt | base=notes | ext=txt"$'\n'"dossier=/etc | nom=hosts | base=hosts | ext=(aucune)"; }
t03_d() { nouveau_bac; lancer /vmlinuz; code_vaut 0
  sortie_vaut "dossier=/ | nom=vmlinuz | base=vmlinuz | ext=(aucune)"; }
t03_e() { nouveau_bac; lancer archive.tar.gz .bashrc conf/.app.json; code_vaut 0
  sortie_vaut "dossier=. | nom=archive.tar.gz | base=archive.tar | ext=gz"$'\n'"dossier=. | nom=.bashrc | base=.bashrc | ext=(aucune)"$'\n'"dossier=conf | nom=.app.json | base=.app | ext=json"; }
t03_f() { nouveau_bac; lancer_sans_path "mes docs/CV final.odt"; code_vaut 0
  sortie_vaut "dossier=mes docs | nom=CV final.odt | base=CV final | ext=odt"
  if [[ -n "$ERR" ]]; then
    probleme "message d'erreur obtenu :" "$(montrer "$ERR")" 'astuce : une commande externe (basename, dirname, sed, cut...) a ete appelee ; remplace-la par une expansion ${...}'
  fi; }
ex03() {
  cas "sans argument : code 80" t03_a
  cas "chemin simple" t03_b
  cas "sans /, et sans extension" t03_c
  cas "chemin /nom : dossier /" t03_d
  cas "plusieurs points, fichiers caches" t03_e
  cas "espaces, et sans aucune commande externe" t03_f
}

# ---------------------------------------------------------------- ex04
prep04() { mkdir -p bac/photos bac/zz bac/.cache; fichier bac/b.txt "b"; fichier bac/a.txt "a"; fichier bac/.secret "s"; }
t04_a() { nouveau_bac; mkdir a b; lancer a b; code_vaut 80; erreur_affichee
  lancer absent; code_vaut 81; erreur_affichee; fichier f.txt "x"; lancer f.txt; code_vaut 81; }
t04_b() { nouveau_bac; prep04; lancer bac; code_vaut 0
  sortie_vaut "[D] photos/"$'\n'"[D] zz/"$'\n'"[F] a.txt"$'\n'"[F] b.txt"$'\n'"2 dossier(s), 2 fichier(s)"; }
t04_c() { nouveau_bac; mkdir -p "bac/vieux dossier"; fichier "bac/mes notes.txt" "x"; lancer bac/; code_vaut 0
  sortie_vaut "[D] vieux dossier/"$'\n'"[F] mes notes.txt"$'\n'"1 dossier(s), 1 fichier(s)"; }
t04_d() { nouveau_bac; mkdir -p ici/sous; fichier ici/x.txt "x"; cd ici || return; lancer; code_vaut 0
  sortie_vaut "[D] sous/"$'\n'"[F] x.txt"$'\n'"1 dossier(s), 1 fichier(s)"; }
t04_e() { nouveau_bac; mkdir vide; lancer vide; code_vaut 0; sortie_vaut "0 dossier(s), 0 fichier(s)"; }
ex04() {
  cas "trop d'arguments : 80 ; dossier absent ou fichier : 81" t04_a
  cas "dossiers d'abord, puis fichiers, caches ignores" t04_b
  cas "noms avec espaces, / final" t04_c
  cas "sans argument : le dossier courant" t04_d
  cas "dossier vide" t04_e
}

# ---------------------------------------------------------------- ex05
t05_a() { nouveau_bac; lancer; code_vaut 80; erreur_affichee; lancer -r; code_vaut 80; erreur_affichee; }
t05_b() { nouveau_bac; fichier rapport.txt "v1"; lancer rapport.txt; code_vaut 0
  sortie_vaut "sauvegarde : rapport.txt.bak"; contenu_vaut rapport.txt.bak "v1"; contenu_vaut rapport.txt "v1"; }
t05_c() { nouveau_bac; fichier rapport.txt "v2" "2026-01-15 10:00"; fichier rapport.txt.bak "v1"; lancer rapport.txt; code_vaut 0
  contenu_vaut rapport.txt.bak "v2"; meme_date rapport.txt rapport.txt.bak; }
t05_d() { nouveau_bac; fichier "mon cv.odt" "nouveau"; fichier "mon cv.odt.bak" "ancien"; fichier x.txt.bak "x ancien"
  lancer -r "mon cv.odt" x.txt; code_vaut 0
  sortie_vaut "restaure : mon cv.odt"$'\n'"restaure : x.txt"
  contenu_vaut "mon cv.odt" "ancien"; absent "mon cv.odt.bak"; contenu_vaut x.txt "x ancien"; absent x.txt.bak; }
t05_e() { nouveau_bac; fichier a.txt "a"; lancer fantome.txt a.txt; code_vaut 1
  erreur_contient "introuvable : fantome.txt"; sortie_vaut "sauvegarde : a.txt.bak"; absent fantome.txt.bak; existe a.txt.bak; }
t05_f() { nouveau_bac; fichier b.txt "b"; lancer -r b.txt; code_vaut 1
  erreur_contient "pas de sauvegarde : b.txt"; sortie_vaut ""; contenu_vaut b.txt "b"; }
ex05() {
  cas "sans fichier (meme avec -r) : code 80" t05_a
  cas "sauvegarde simple" t05_b
  cas "ancienne .bak remplacee, date gardee" t05_c
  cas "-r : restauration, meme si l'original a disparu" t05_d
  cas "un introuvable n'arrete pas les suivants" t05_e
  cas "-r sans .bak : stderr, code 1" t05_f
}

# ---------------------------------------------------------------- ex06
prep06() { mkdir -p bac/sous; vide "bac/vide 2.txt"; vide bac/vide1; fichier bac/plein.txt "x"; vide bac/.cache; }
t06_a() { nouveau_bac; lancer; code_vaut 80; erreur_affichee; lancer -f; code_vaut 80
  lancer absent; code_vaut 81; erreur_affichee; }
t06_b() { nouveau_bac; prep06; lancer -f bac; code_vaut 0
  sortie_vaut "supprime : vide 2.txt"$'\n'"supprime : vide1"$'\n'"2 supprime(s), 0 garde(s)"
  absent "bac/vide 2.txt"; absent bac/vide1; existe bac/plein.txt; existe bac/.cache; est_dossier bac/sous; }
t06_c() { nouveau_bac; prep06; entree o n; lancer bac; code_vaut 0
  sortie_vaut "supprime : vide 2.txt"$'\n'"garde : vide1"$'\n'"1 supprime(s), 1 garde(s)"
  absent "bac/vide 2.txt"; existe bac/vide1; }
t06_d() { nouveau_bac; prep06; entree Oui O; lancer bac; code_vaut 0
  sortie_vaut "supprime : vide 2.txt"$'\n'"supprime : vide1"$'\n'"2 supprime(s), 0 garde(s)"; }
t06_e() { nouveau_bac; prep06; lancer bac; code_vaut 0
  sortie_vaut "garde : vide 2.txt"$'\n'"garde : vide1"$'\n'"0 supprime(s), 2 garde(s)"
  existe "bac/vide 2.txt"; existe bac/vide1; }
t06_f() { nouveau_bac; mkdir -p bac/sous; fichier bac/plein.txt "x"; vide bac/.cache; entree o o o; lancer bac; code_vaut 0
  sortie_vaut "0 supprime(s), 0 garde(s)"; existe bac/plein.txt; existe bac/.cache; }
ex06() {
  cas "arguments : 80 ; dossier absent : 81" t06_a
  cas "-f : supprime les vides sans demander" t06_b
  cas "reponses o puis n" t06_c
  cas "Oui et O comptent comme oui" t06_d
  cas "plus rien a lire : tout est garde" t06_e
  cas "aucun fichier vide (caches et sous-dossiers ignores)" t06_f
}

# ---------------------------------------------------------------- ex07
t07_a() { nouveau_bac; fichier a.txt "a"; lancer txt md; code_vaut 80; erreur_affichee; existe a.txt; }
t07_b() { nouveau_bac; fichier a.txt "a"; fichier "b c.txt" "bc"; lancer txt md a.txt "b c.txt"; code_vaut 0
  sortie_vaut "a.txt -> a.md"$'\n'"b c.txt -> b c.md"$'\n'"2 fichier(s) renomme(s)"
  contenu_vaut a.md "a"; contenu_vaut "b c.md" "bc"; absent a.txt; }
t07_c() { nouveau_bac; fichier docs/x.txt "x"; fichier photo.jpeg "p"; lancer .txt .md docs/x.txt; code_vaut 0
  sortie_vaut "docs/x.txt -> docs/x.md"$'\n'"1 fichier(s) renomme(s)"; existe docs/x.md
  lancer jpeg .jpg photo.jpeg; code_vaut 0; sortie_vaut "photo.jpeg -> photo.jpg"$'\n'"1 fichier(s) renomme(s)"; }
t07_d() { nouveau_bac; fichier notes.TXT "n"; fichier montxt "m"; lancer txt md notes.TXT montxt; code_vaut 0
  sortie_vaut "ignore : notes.TXT"$'\n'"ignore : montxt"$'\n'"0 fichier(s) renomme(s)"; existe notes.TXT; existe montxt; }
t07_e() { nouveau_bac; fichier a.txt "texte"; fichier a.md "markdown"; lancer txt md a.txt; code_vaut 1
  erreur_contient "existe deja : a.md"; sortie_vaut "0 fichier(s) renomme(s)"
  contenu_vaut a.txt "texte"; contenu_vaut a.md "markdown"; }
t07_f() { nouveau_bac; fichier z.txt "z"; lancer txt md fantome.txt z.txt; code_vaut 1
  erreur_contient "introuvable : fantome.txt"; sortie_vaut "z.txt -> z.md"$'\n'"1 fichier(s) renomme(s)"; }
ex07() {
  cas "moins de 3 arguments : code 80" t07_a
  cas "renommage simple, espaces" t07_b
  cas "extensions avec point, dossier conserve" t07_c
  cas "mauvaise extension : ignore (pas une erreur)" t07_d
  cas "ne jamais ecraser : stderr, code 1" t07_e
  cas "un introuvable n'arrete pas les suivants" t07_f
}

# ---------------------------------------------------------------- ex08
t08_a() { nouveau_bac; lancer; code_vaut 80; erreur_affichee; lancer manger; code_vaut 80; erreur_affichee
  lancer ajouter; code_vaut 80; absent home/.taches; }
t08_b() { nouveau_bac; lancer ajouter acheter du pain; code_vaut 0; sortie_vaut "ajoute : acheter du pain (1 tache(s))"
  lancer ajouter "appeler le garage"; code_vaut 0; sortie_vaut "ajoute : appeler le garage (2 tache(s))"
  contenu_vaut home/.taches "acheter du pain"$'\n'"appeler le garage"; }
t08_c() { nouveau_bac; printf '%s\n' "pain" "garage" "impots" > home/.taches; lancer voir; code_vaut 0
  sortie_vaut "1. pain"$'\n'"2. garage"$'\n'"3. impots"; }
t08_d() { nouveau_bac; lancer voir; code_vaut 1; sortie_vaut "aucune tache"
  : > home/.taches; lancer voir; code_vaut 1; sortie_vaut "aucune tache"
  lancer retirer; code_vaut 1; sortie_vaut "aucune tache"; }
t08_e() { nouveau_bac; printf '%s\n' "pain" "garage" "impots" > home/.taches; lancer retirer; code_vaut 0
  sortie_vaut "retire : impots"; contenu_vaut home/.taches "pain"$'\n'"garage"; }
t08_f() { nouveau_bac; printf '%s\n' "pain" "garage" > home/.taches; lancer vider; code_vaut 0
  sortie_vaut "liste videe : 2 tache(s) supprimee(s)"; absent home/.taches
  lancer vider; code_vaut 0; sortie_vaut "liste videe : 0 tache(s) supprimee(s)"; }
t08_g() { nouveau_bac; export TACHES="$BAC/perso.txt"; lancer ajouter "relire le cours"; code_vaut 0
  contenu_vaut perso.txt "relire le cours"; absent home/.taches; lancer voir; sortie_vaut "1. relire le cours"; }
ex08() {
  cas "sous-commande absente ou inconnue, ajouter sans texte : 80" t08_a
  cas "ajouter : tous les mots, compte des taches" t08_b
  cas "voir : taches numerotees" t08_c
  cas "aucune tache (fichier absent ou vide) : code 1" t08_d
  cas "retirer : enleve la derniere" t08_e
  cas "vider" t08_f
  cas "la variable TACHES change le fichier" t08_g
}

# ---------------------------------------------------------------- ex09
t09_a() { nouveau_bac; lancer; code_vaut 80; erreur_affichee; lancer absente.txt; code_vaut 81; erreur_affichee
  fichier liste.txt "a"; lancer liste.txt . trop; code_vaut 80; lancer liste.txt nulle_part; code_vaut 81; }
t09_b() { nouveau_bac; fichier a.txt "a"; mkdir docs; printf '%s\n' a.txt docs > liste.txt; lancer liste.txt; code_vaut 0
  sortie_vaut "ok : a.txt"$'\n'"ok : docs"$'\n'"2 present(s), 0 manquant(s)"; }
t09_c() { nouveau_bac; fichier a.txt "a"; printf '%s\n' "# fichiers attendus" "" "a.txt" "b.txt" "  # fin" > liste.txt
  lancer liste.txt; code_vaut 1
  sortie_vaut "ok : a.txt"$'\n'"MANQUANT : b.txt"$'\n'"1 present(s), 1 manquant(s)"; }
t09_d() { nouveau_bac; fichier "mon fichier.txt" "x"; printf '%s\n' "  mon fichier.txt  " > liste.txt; lancer liste.txt; code_vaut 0
  sortie_vaut "ok : mon fichier.txt"$'\n'"1 present(s), 0 manquant(s)"; }
t09_e() { nouveau_bac; fichier a.txt "a"; fichier b.txt "b"; printf 'a.txt\nb.txt' > liste.txt; lancer liste.txt; code_vaut 0
  sortie_vaut "ok : a.txt"$'\n'"ok : b.txt"$'\n'"2 present(s), 0 manquant(s)"; }
t09_f() { nouveau_bac; fichier projet/src/main.sh "echo"; printf '%s\n' src/main.sh src/test.sh > liste.txt
  lancer liste.txt projet; code_vaut 1
  sortie_vaut "ok : src/main.sh"$'\n'"MANQUANT : src/test.sh"$'\n'"1 present(s), 1 manquant(s)"; }
ex09() {
  cas "arguments : 80 ; liste ou dossier absent : 81" t09_a
  cas "tout est present : code 0" t09_b
  cas "commentaires, lignes vides, un manquant : code 1" t09_c
  cas "espaces au debut et a la fin ignores" t09_d
  cas "derniere ligne sans retour a la ligne" t09_e
  cas "chemins relatifs au dossier donne" t09_f
}

# ---------------------------------------------------------------- ex10
t10_a() { nouveau_bac; fichier a.txt "a"; lancer depot; code_vaut 80; erreur_affichee; absent depot
  fichier depot.txt "x"; lancer depot.txt a.txt; code_vaut 81; erreur_affichee; contenu_vaut depot.txt "x"; }
t10_b() { nouveau_bac; fichier docs/rapport.pdf "r"; lancer depot docs/rapport.pdf; code_vaut 0
  sortie_vaut "docs/rapport.pdf -> depot/rapport.pdf"; contenu_vaut depot/rapport.pdf "r"; existe docs/rapport.pdf; }
t10_c() { nouveau_bac; fichier rapport.pdf "nouveau"; fichier depot/rapport.pdf "un"; fichier depot/rapport_1.pdf "deux"
  lancer depot/ rapport.pdf; code_vaut 0; sortie_vaut "rapport.pdf -> depot/rapport_2.pdf"
  contenu_vaut depot/rapport_2.pdf "nouveau"; contenu_vaut depot/rapport.pdf "un"; contenu_vaut depot/rapport_1.pdf "deux"; }
t10_d() { nouveau_bac; fichier photo.jpg "p"; lancer depot photo.jpg photo.jpg photo.jpg; code_vaut 0
  sortie_vaut "photo.jpg -> depot/photo.jpg"$'\n'"photo.jpg -> depot/photo_1.jpg"$'\n'"photo.jpg -> depot/photo_2.jpg"; }
t10_e() { nouveau_bac; fichier "mon fichier" "m"; fichier "depot/mon fichier" "ancien"; fichier .bashrc "b"; fichier depot/.bashrc "ancien"
  lancer depot "mon fichier" .bashrc; code_vaut 0
  sortie_vaut "mon fichier -> depot/mon fichier_1"$'\n'".bashrc -> depot/.bashrc_1"
  contenu_vaut "depot/mon fichier_1" "m"; contenu_vaut depot/.bashrc "ancien"; }
t10_f() { nouveau_bac; fichier a.txt "a"; lancer depot fantome.txt a.txt; code_vaut 1
  erreur_contient "introuvable : fantome.txt"; sortie_vaut "a.txt -> depot/a.txt"; }
ex10() {
  cas "arguments : 80 ; destination qui est un fichier : 81" t10_a
  cas "destination creee, copie sous le meme nom" t10_b
  cas "nom pris : premier numero libre, / final ignore" t10_c
  cas "le meme fichier depose trois fois" t10_d
  cas "sans extension, et fichier cache" t10_e
  cas "un introuvable n'arrete pas les suivants" t10_f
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
