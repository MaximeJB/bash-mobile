#!/usr/bin/env bash
# verifier.sh : lance les tests d'un exercice.
#   ./verifier.sh 3      teste ex03_*.sh
#   ./verifier.sh tout   teste les 10 exercices et affiche le bilan
# Les tests tournent dans des dossiers temporaires : tes fichiers ne sont jamais touches.
ICI="$(cd "$(dirname "$0")" && pwd)"
export LC_ALL=C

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
  trap 'rm -rf "$BAC" "$ERRF"' EXIT
  mkdir -p "$BAC/home"
  cd "$BAC" || exit 1
}
lancer() {
  OUT=$(HOME="$BAC/home" timeout 10 bash "$SCRIPT" "$@" 2>"$ERRF" </dev/null)
  CODE=$?
  ERR=$(cat "$ERRF")
  if (( CODE == 124 )); then
    probleme "le script n'a pas rendu la main en 10 s (boucle sans fin, ou attente d'une saisie ?)"
  fi
}
code_vaut() {
  [[ "$CODE" == "$1" ]] || probleme "code de retour attendu : $1, obtenu : $CODE"
}
sortie_vaut() {
  [[ "$OUT" == "$1" ]] || probleme "sortie attendue :" "$(montrer "$1")" "sortie obtenue :" "$(montrer "$OUT")"
}
sortie_correspond() {
  [[ "$OUT" =~ $1 ]] || probleme "sortie attendue, de la forme : $2" "sortie obtenue :" "$(montrer "$OUT")"
}
erreur_affichee() {
  [[ -n "$ERR" ]] || probleme "un message d'erreur etait attendu sur la sortie d'erreur (>&2)"
}
existe() {
  [[ -e "$1" ]] || probleme "« $1 » devrait exister"
}
absent() {
  [[ ! -e "$1" ]] || probleme "« $1 » ne devrait pas exister"
}
contenu_vaut() {
  local c
  c=$(cat -- "$1" 2>/dev/null)
  [[ "$c" == "$2" ]] || probleme "contenu de « $1 » attendu :" "$(montrer "$2")" "contenu obtenu :" "$(montrer "$c")"
}
fichier() { # fichier chemin contenu [date]
  mkdir -p "$(dirname "$1")"
  printf '%s\n' "$2" > "$1"
  [[ -n "${3:-}" ]] && touch -d "$3" "$1"
  return 0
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
t01_b() { nouveau_bac; fichier "Mon Fichier.TXT" "x"; lancer "Mon Fichier.TXT"
  code_vaut 0; sortie_vaut "Mon Fichier.TXT -> mon_fichier.txt"; existe mon_fichier.txt; absent "Mon Fichier.TXT"; }
t01_c() { nouveau_bac; fichier "rapports/Bilan Annuel.PDF" "x"; lancer "rapports/Bilan Annuel.PDF"
  code_vaut 0; sortie_vaut "rapports/Bilan Annuel.PDF -> rapports/bilan_annuel.pdf"; existe rapports/bilan_annuel.pdf; }
t01_d() { nouveau_bac; fichier A.txt "majuscule"; fichier a.txt "minuscule"; lancer A.txt
  code_vaut 1; erreur_affichee; sortie_vaut ""; contenu_vaut A.txt "majuscule"; contenu_vaut a.txt "minuscule"; }
t01_e() { nouveau_bac; fichier "X Y.txt" "x"; lancer fantome.txt "X Y.txt"
  code_vaut 1; erreur_affichee; sortie_vaut "X Y.txt -> x_y.txt"; existe x_y.txt; }
t01_f() { nouveau_bac; fichier propre.txt "x"; fichier "Sale Nom.txt" "x"; lancer propre.txt "Sale Nom.txt"
  code_vaut 0; sortie_vaut "Sale Nom.txt -> sale_nom.txt"; existe propre.txt; }
ex01() {
  cas "sans argument : usage sur stderr, code 80" t01_a
  cas "espaces et majuscules" t01_b
  cas "le dossier du fichier est conserve" t01_c
  cas "ne jamais ecraser : code 1, rien ne bouge" t01_d
  cas "un introuvable n'arrete pas les suivants" t01_e
  cas "un nom deja correct ne produit rien" t01_f
}

# ---------------------------------------------------------------- ex02
t02_a() { nouveau_bac; lancer; code_vaut 80; erreur_affichee; }
t02_b() { nouveau_bac; fichier notes.txt "contenu"; lancer notes.txt
  code_vaut 0; sortie_vaut "copie : notes.txt.v1"; contenu_vaut notes.txt.v1 "contenu"; }
t02_c() { nouveau_bac; fichier notes.txt "v11"; fichier notes.txt.v1 "1"; fichier notes.txt.v2 "2"; fichier notes.txt.v10 "10"
  lancer notes.txt; code_vaut 0; sortie_vaut "copie : notes.txt.v11"; contenu_vaut notes.txt.v11 "v11"; }
t02_d() { nouveau_bac; fichier notes.txt "x"; fichier notes.txt.v10 "10"; fichier notes.txt.v2 "2"; fichier notes.txt.v1 "1"
  lancer -l notes.txt; code_vaut 0; sortie_vaut "notes.txt.v1"$'\n'"notes.txt.v2"$'\n'"notes.txt.v10"; }
t02_e() { nouveau_bac; fichier notes.txt "x"; lancer -l notes.txt; code_vaut 1; sortie_vaut "aucune version"; }
t02_f() { nouveau_bac; lancer fantome.txt; code_vaut 81; erreur_affichee; absent fantome.txt.v1; }
ex02() {
  cas "sans argument : code 80" t02_a
  cas "premiere version" t02_b
  cas "numero suivant le plus grand (v10 -> v11)" t02_c
  cas "-l : liste dans l'ordre des numeros" t02_d
  cas "-l sans version : 'aucune version', code 1" t02_e
  cas "fichier absent : code 81" t02_f
}

# ---------------------------------------------------------------- ex03
prep03() { fichier bac/vieux.tmp "a" "20 days ago"; fichier "bac/vieux fichier.tmp" "b" "20 days ago"
  fichier bac/recent.tmp "c" "2 days ago"; fichier bac/vieux.log "d" "20 days ago"; }
t03_a() { nouveau_bac; prep03; lancer bac; code_vaut 80; erreur_affichee; }
t03_b() { nouveau_bac; prep03; lancer bac sept; code_vaut 80; erreur_affichee; }
t03_c() { nouveau_bac; lancer absent 7; code_vaut 81; erreur_affichee; }
t03_d() { nouveau_bac; prep03; lancer -n bac 7 '*.tmp'; code_vaut 0
  sortie_vaut "a supprimer : bac/vieux fichier.tmp"$'\n'"a supprimer : bac/vieux.tmp"$'\n'"2 fichier(s)"
  existe bac/vieux.tmp; existe "bac/vieux fichier.tmp"; }
t03_e() { nouveau_bac; prep03; lancer bac 7 '*.tmp'; code_vaut 0
  sortie_vaut "supprime : bac/vieux fichier.tmp"$'\n'"supprime : bac/vieux.tmp"$'\n'"2 fichier(s)"
  absent bac/vieux.tmp; absent "bac/vieux fichier.tmp"; existe bac/recent.tmp; existe bac/vieux.log; }
t03_f() { nouveau_bac; prep03; lancer bac 7; code_vaut 0; absent bac/vieux.log; existe bac/recent.tmp
  [[ "$OUT" == *"3 fichier(s)" ]] || probleme "derniere ligne attendue : 3 fichier(s)" "sortie obtenue :" "$(montrer "$OUT")"; }
ex03() {
  cas "arguments manquants : code 80" t03_a
  cas "nombre de jours invalide : code 80" t03_b
  cas "dossier absent : code 81" t03_c
  cas "-n : simulation, rien n'est supprime" t03_d
  cas "suppression des seuls vieux .tmp" t03_e
  cas "sans motif : tous les vieux fichiers" t03_f
}

# ---------------------------------------------------------------- ex04
prep04() { for f in a.TXT b.txt c.txt photo.jpg Photo2.JPG archive.tar.gz LISEZMOI .cache sous/x.txt; do fichier "d/$f" "x"; done; }
t04_a() { nouveau_bac; lancer; code_vaut 80; erreur_affichee; }
t04_b() { nouveau_bac; lancer absent; code_vaut 81; erreur_affichee; }
t04_c() { nouveau_bac; prep04; lancer d; code_vaut 0
  sortie_vaut "txt 3"$'\n'"jpg 2"$'\n'"(aucune) 1"$'\n'"gz 1"$'\n'"total 7"; }
t04_d() { nouveau_bac; mkdir vide; lancer vide; code_vaut 0; sortie_vaut "total 0"; }
ex04() {
  cas "sans argument : code 80" t04_a
  cas "dossier absent : code 81" t04_b
  cas "comptage, tri, cas particuliers" t04_c
  cas "dossier vide" t04_d
}

# ---------------------------------------------------------------- ex05
prep05() { printf '%s\n' "2026-11-01 09:00 | appeler le support" "2026-11-02 10:30 | commander des cables" \
  "2026-11-03 14:00 | reunion budget" "2026-11-04 16:45 | rappeler le Support technique" > notes.txt; export CARNET="$BAC/notes.txt"; }
t05_a() { nouveau_bac; lancer; code_vaut 80; erreur_affichee; }
t05_b() { nouveau_bac; lancer ajouter Appeler le support; code_vaut 0; sortie_vaut "ajoute (1 notes)"
  existe home/.carnet
  grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2} \| Appeler le support$' home/.carnet 2>/dev/null \
    || probleme "ligne attendue dans ~/.carnet, de la forme : AAAA-MM-JJ HH:MM | Appeler le support" "contenu obtenu :" "$(montrer "$(cat home/.carnet 2>/dev/null)")"; }
t05_c() { nouveau_bac; prep05; lancer liste 2; code_vaut 0
  sortie_vaut "3. 2026-11-03 14:00 | reunion budget"$'\n'"4. 2026-11-04 16:45 | rappeler le Support technique"; }
t05_d() { nouveau_bac; prep05; lancer cherche SUPPORT; code_vaut 0
  sortie_vaut "1. 2026-11-01 09:00 | appeler le support"$'\n'"4. 2026-11-04 16:45 | rappeler le Support technique"
  lancer cherche piscine; code_vaut 1; sortie_vaut "aucune note"; }
t05_e() { nouveau_bac; prep05; lancer supprime 2; code_vaut 0; sortie_vaut "supprime : 2026-11-02 10:30 | commander des cables"
  contenu_vaut notes.txt "2026-11-01 09:00 | appeler le support"$'\n'"2026-11-03 14:00 | reunion budget"$'\n'"2026-11-04 16:45 | rappeler le Support technique"; }
t05_f() { nouveau_bac; prep05; lancer supprime 9; code_vaut 81; erreur_affichee
  [[ $(wc -l < notes.txt) -eq 4 ]] || probleme "le carnet ne doit pas changer"; }
ex05() {
  cas "sans commande : code 80" t05_a
  cas "ajouter, dans ~/.carnet par defaut" t05_b
  cas "liste 2 : les 2 dernieres, numerotees" t05_c
  cas "cherche : sans tenir compte des majuscules ; aucune : code 1" t05_d
  cas "supprime une note par son numero" t05_e
  cas "numero inexistant : code 81, rien ne change" t05_f
}

# ---------------------------------------------------------------- ex06
prep06() { fichier d/a.txt "bonjour"; fichier "d/copie 1.txt" "bonjour"; fichier d/z.txt "bonjour"
  fichier d/b.txt "salut"; fichier d/c.txt "salut"; fichier d/unique.txt "seul"; mkdir -p d/sous; }
t06_a() { nouveau_bac; lancer; code_vaut 80; erreur_affichee; }
t06_b() { nouveau_bac; lancer absent; code_vaut 81; erreur_affichee; }
t06_c() { nouveau_bac; prep06; lancer d; code_vaut 0
  sortie_vaut "doublons : a.txt, copie 1.txt, z.txt"$'\n'"doublons : b.txt, c.txt"$'\n'"2 groupe(s) de doublons"
  existe "d/copie 1.txt"; existe d/c.txt; }
t06_d() { nouveau_bac; prep06; lancer -s d; code_vaut 0
  sortie_vaut "doublons : a.txt, copie 1.txt, z.txt"$'\n'"supprime : copie 1.txt"$'\n'"supprime : z.txt"$'\n'"doublons : b.txt, c.txt"$'\n'"supprime : c.txt"$'\n'"2 groupe(s) de doublons"
  existe d/a.txt; existe d/b.txt; existe d/unique.txt; absent "d/copie 1.txt"; absent d/z.txt; absent d/c.txt; }
t06_e() { nouveau_bac; fichier d/un.txt "1"; fichier d/deux.txt "2"; lancer d; code_vaut 0; sortie_vaut "0 groupe(s) de doublons"; }
ex06() {
  cas "sans argument : code 80" t06_a
  cas "dossier absent : code 81" t06_b
  cas "groupes affiches, rien supprime" t06_c
  cas "-s : garde le premier de chaque groupe" t06_d
  cas "aucun doublon" t06_e
}

# ---------------------------------------------------------------- ex07
prep07() { for f in Photo.JPG rapport.pdf notes.txt musique.mp3 LISEZMOI .cache; do fichier "d/$f" "$f"; done; }
t07_a() { nouveau_bac; lancer; code_vaut 80; erreur_affichee; lancer absent; code_vaut 81; }
t07_b() { nouveau_bac; prep07; lancer d; code_vaut 0
  sortie_vaut "LISEZMOI -> autres/"$'\n'"Photo.JPG -> images/"$'\n'"musique.mp3 -> autres/"$'\n'"notes.txt -> documents/"$'\n'"rapport.pdf -> documents/"$'\n'"5 fichier(s) range(s)"
  existe d/images/Photo.JPG; existe d/documents/rapport.pdf; existe d/documents/notes.txt; existe d/autres/musique.mp3; existe d/autres/LISEZMOI
  existe d/.cache; existe d/.ranger.log; }
t07_c() { nouveau_bac; prep07; lancer d; lancer -u d; code_vaut 0
  sortie_vaut "documents/rapport.pdf -> rapport.pdf"$'\n'"documents/notes.txt -> notes.txt"$'\n'"autres/musique.mp3 -> musique.mp3"$'\n'"images/Photo.JPG -> Photo.JPG"$'\n'"autres/LISEZMOI -> LISEZMOI"
  for f in Photo.JPG rapport.pdf notes.txt musique.mp3 LISEZMOI; do contenu_vaut "d/$f" "$f"; done
  absent d/images; absent d/documents; absent d/autres; absent d/.ranger.log; }
t07_d() { nouveau_bac; mkdir d; lancer -u d; code_vaut 1; sortie_vaut "rien a annuler"; }
t07_e() { nouveau_bac; fichier d/photo.png "nouvelle"; fichier d/images/photo.png "ancienne"; fichier d/cv.pdf "cv"; lancer d
  code_vaut 1; erreur_affichee; contenu_vaut d/photo.png "nouvelle"; contenu_vaut d/images/photo.png "ancienne"; existe d/documents/cv.pdf; }
ex07() {
  cas "arguments : codes 80 et 81" t07_a
  cas "rangement par extension, journal cree" t07_b
  cas "-u : tout revient, dossiers vides et journal supprimes" t07_c
  cas "-u sans journal : 'rien a annuler', code 1" t07_d
  cas "ne jamais ecraser : code 1, les autres sont ranges" t07_e
}

# ---------------------------------------------------------------- ex08
prep08() { mkdir -p d/videos/old d/docs d/vide "d/mes photos"
  head -c 307200 /dev/zero > d/videos/film.bin; head -c 51200 /dev/zero > d/videos/old/x.bin
  head -c 10240 /dev/zero > d/docs/a.odt; head -c 20480 /dev/zero > d/docs/b.odt
  head -c 102400 /dev/zero > "d/mes photos/p.jpg"; head -c 512000 /dev/zero > d/gros.bin; }
t08_a() { nouveau_bac; lancer; code_vaut 80; lancer absent; code_vaut 81; prep08; lancer -s beaucoup d; code_vaut 80; }
t08_b() { nouveau_bac; prep08; lancer d; code_vaut 2
  sortie_vaut "350 videos !"$'\n'"100 mes photos !"$'\n'"30 docs"$'\n'"0 vide"; }
t08_c() { nouveau_bac; prep08; lancer -s 400 d; code_vaut 0
  sortie_vaut "350 videos"$'\n'"100 mes photos"$'\n'"30 docs"$'\n'"0 vide"; }
ex08() {
  cas "arguments : codes 80, 81, seuil invalide 80" t08_a
  cas "seuil par defaut 100 Ko : tri, marques, code 2" t08_b
  cas "-s 400 : aucun au-dessus, code 0" t08_c
}

# ---------------------------------------------------------------- ex09
t09_a() { nouveau_bac; lancer; code_vaut 80; lancer absent.log; code_vaut 81
  fichier app.log "x"; lancer -k 0 app.log; code_vaut 80; lancer -k abc app.log; code_vaut 80; contenu_vaut app.log "x"; }
t09_b() { nouveau_bac; fichier app.log "jour 4"; fichier app.log.1 "jour 3"; fichier app.log.2 "jour 2"; fichier app.log.3 "jour 1"
  lancer app.log; code_vaut 0
  sortie_vaut "rotation de app.log : 3 copie(s) gardee(s)"$'\n'"app.log.1"$'\n'"app.log.2"$'\n'"app.log.3"
  contenu_vaut app.log.1 "jour 4"; contenu_vaut app.log.2 "jour 3"; contenu_vaut app.log.3 "jour 2"; absent app.log.4
  existe app.log; [[ -s app.log ]] && probleme "app.log doit exister et etre vide"; }
t09_c() { nouveau_bac; fichier app.log "B"; fichier app.log.2 "A"; lancer -k 5 app.log; code_vaut 0
  sortie_vaut "rotation de app.log : 5 copie(s) gardee(s)"$'\n'"app.log.1"$'\n'"app.log.3"
  contenu_vaut app.log.1 "B"; contenu_vaut app.log.3 "A"; absent app.log.2; }
t09_d() { nouveau_bac; fichier app.log "x"; lancer app.log; code_vaut 0; contenu_vaut app.log.1 "x"; existe app.log; }
ex09() {
  cas "arguments et options invalides : codes 80 et 81" t09_a
  cas "rotation complete, la plus vieille disparait" t09_b
  cas "-k 5 avec un trou dans la numerotation" t09_c
  cas "premiere rotation" t09_d
}

# ---------------------------------------------------------------- ex10
prep10() { fichier src/a.txt "A" "2026-01-01 10:00"; fichier src/b.txt "B2" "2026-03-01 10:00"; fichier "src/c d.txt" "C" "2026-02-01 10:00"
  fichier dst/a.txt "A" "2026-01-01 10:00"; fichier dst/b.txt "B1" "2026-02-01 10:00"; fichier dst/orphelin.txt "O"; }
t10_a() { nouveau_bac; prep10; lancer src; code_vaut 80; lancer -x src dst; code_vaut 80; lancer absent dst; code_vaut 81; }
t10_b() { nouveau_bac; prep10; lancer -n -d src dst; code_vaut 0
  sortie_vaut "[simulation] maj : b.txt"$'\n'"[simulation] copie : c d.txt"$'\n'"[simulation] supprime : orphelin.txt"$'\n'"copies 1, maj 1, inchanges 1, supprimes 1"
  contenu_vaut dst/b.txt "B1"; absent "dst/c d.txt"; existe dst/orphelin.txt; }
t10_c() { nouveau_bac; prep10; lancer src dst; code_vaut 0
  sortie_vaut "maj : b.txt"$'\n'"copie : c d.txt"$'\n'"copies 1, maj 1, inchanges 1, supprimes 0"
  contenu_vaut dst/b.txt "B2"; contenu_vaut "dst/c d.txt" "C"; existe dst/orphelin.txt; }
t10_d() { nouveau_bac; prep10; lancer -d src dst; code_vaut 0; absent dst/orphelin.txt
  [[ "$OUT" == *"supprimes 1" ]] || probleme "derniere ligne attendue : copies 1, maj 1, inchanges 1, supprimes 1" "sortie obtenue :" "$(montrer "$OUT")"; }
t10_e() { nouveau_bac; prep10; lancer src nouveau; code_vaut 0; existe nouveau/a.txt; existe "nouveau/c d.txt"
  [[ "$OUT" == *"copies 3, maj 0, inchanges 0, supprimes 0" ]] || probleme "derniere ligne attendue : copies 3, maj 0, inchanges 0, supprimes 0" "sortie obtenue :" "$(montrer "$OUT")"
  lancer src nouveau; sortie_vaut "copies 0, maj 0, inchanges 3, supprimes 0"; }
ex10() {
  cas "arguments, option inconnue, source absente" t10_a
  cas "-n -d : simulation complete, rien ne change" t10_b
  cas "copie des nouveaux, mise a jour des plus recents" t10_c
  cas "-d : suppression des orphelins" t10_d
  cas "destination creee, deuxieme passage sans effet" t10_e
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
