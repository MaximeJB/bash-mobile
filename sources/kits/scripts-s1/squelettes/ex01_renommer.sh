#!/usr/bin/env bash
# Ex 01 · renommer.sh — Renomme des fichiers : minuscules, espaces remplaces par _, sans jamais ecraser.
#
# Usage : ./ex01_renommer.sh fichier...
#
# Regles (verifiees par ./verifier.sh 1) :
#  - Sans argument : un message d'usage sur la sortie d'erreur, code 80.
#  - Pour chaque fichier, dans l'ordre des arguments :
#      - s'il n'existe pas : "introuvable : <fichier>" sur la sortie d'erreur, et on passe au suivant ;
#      - le nouveau nom = le nom (sans le dossier) en minuscules, chaque espace remplace par _ ;
#        le fichier reste dans son dossier (rapports/A B.txt -> rapports/a_b.txt) ;
#      - si le nom ne change pas : rien a faire, rien a afficher ;
#      - si un fichier porte deja le nouveau nom : "existe deja : <nouveau>" sur la sortie d'erreur, on n'y touche pas ;
#      - sinon : on renomme et on affiche "<ancien> -> <nouveau>" (chemins tels que donnes).
#  - Code de retour : 0 si tout s'est bien passe, 1 si au moins un fichier a ete introuvable ou ignore.
#
# Competences : boucle sur "$@", tests de fichiers, ${var,,}, ${var// /_}, ${var##*/}, codes de retour.
# Verifier : ./verifier.sh 1

