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

