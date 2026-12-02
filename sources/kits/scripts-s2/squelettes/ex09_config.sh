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

