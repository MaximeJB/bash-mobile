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

