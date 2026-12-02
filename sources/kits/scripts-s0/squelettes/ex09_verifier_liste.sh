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

