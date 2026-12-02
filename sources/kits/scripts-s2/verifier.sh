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
