#!/usr/bin/env bash
# Ex 08 · gros_dossiers.sh — Classe les sous-dossiers par taille et signale ceux qui depassent un seuil.
#
# Usage : ./ex08_gros_dossiers.sh [-s seuil_ko] dossier
#
# Regles (verifiees par ./verifier.sh 8) :
#  - Pour chaque sous-dossier DIRECT du dossier : taille = somme des tailles en octets de tous les fichiers
#    qu'il contient, sous-dossiers compris, convertie en Ko par division entiere par 1024.
#    (N'utilise pas du : il donne la place occupee sur le disque, qui depend du systeme de fichiers.)
#  - Affiche une ligne "<taille> <nom>" par sous-dossier, de la plus grande taille a la plus petite.
#    Si la taille est superieure ou egale au seuil (100 par defaut), la ligne finit par " !".
#  - Code de retour : 2 si au moins un sous-dossier atteint le seuil, 0 sinon.
#  - Seuil qui n'est pas un entier, ou mauvais arguments : code 80. Dossier inexistant : code 81.
#  - Les fichiers places directement dans le dossier sont ignores. Attention aux noms avec des espaces.
#
# Competences : option avec valeur (-s 400), boucle sur les sous-dossiers, find -printf '%s\n' (ou wc -c), somme, tri numerique decroissant.
# Verifier : ./verifier.sh 8

