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

