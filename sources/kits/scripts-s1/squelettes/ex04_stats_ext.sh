#!/usr/bin/env bash
# Ex 04 · stats_ext.sh — Compte les fichiers d'un dossier par extension.
#
# Usage : ./ex04_stats_ext.sh dossier
#
# Regles (verifiees par ./verifier.sh 4) :
#  - Seulement les fichiers ordinaires directement dans le dossier ; les fichiers caches (.xxx) sont ignores.
#  - L'extension est ce qui suit le DERNIER point, en minuscules (archive.tar.gz -> gz, a.TXT -> txt).
#    Un nom sans point a pour extension "(aucune)".
#  - Affiche une ligne "<extension> <nombre>" par extension, triees par nombre decroissant,
#    puis par extension dans l'ordre alphabetique en cas d'egalite.
#  - Derniere ligne : "total <N>" (meme pour un dossier vide : "total 0").
#  - Sans argument : code 80. Dossier inexistant : code 81. Messages sur la sortie d'erreur.
#
# Competences : boucle sur un motif de fichiers, ${var##*.}, ${var,,}, sort, uniq -c, tri sur deux cles.
# Verifier : ./verifier.sh 4

