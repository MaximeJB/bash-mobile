#!/usr/bin/env bash
# Ex 02 · version.sh — Garde des versions numerotees d'un fichier, et les liste dans le bon ordre.
#
# Usage : ./ex02_version.sh fichier       cree une nouvelle version
#         ./ex02_version.sh -l fichier    liste les versions existantes
#
# Regles (verifiees par ./verifier.sh 2) :
#  - Une version de f s'appelle f.v<numero> (f.v1, f.v2, f.v10).
#  - Sans -l : copie f en f.v<N>, ou N = (plus grand numero existant) + 1, ou 1 s'il n'y en a aucune.
#    Exemple : avec f.v1, f.v2 et f.v10, la nouvelle version est f.v11.
#    Affiche "copie : f.v<N>". Si f n'est pas un fichier : message sur la sortie d'erreur, code 81.
#  - Avec -l : affiche les versions existantes, une par ligne, dans l'ordre NUMERIQUE (f.v2 avant f.v10).
#    S'il n'y en a aucune : affiche "aucune version", code 1.
#  - Mauvais nombre d'arguments : message d'usage sur la sortie d'erreur, code 80.
#
# Competences : option en 1er argument + shift, motif de fichiers, ${var##*.v}, test d'entier, arithmetique, tri numerique.
# Verifier : ./verifier.sh 2

