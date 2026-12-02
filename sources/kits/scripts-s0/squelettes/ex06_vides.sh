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

