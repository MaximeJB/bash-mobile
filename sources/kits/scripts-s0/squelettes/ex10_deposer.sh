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

