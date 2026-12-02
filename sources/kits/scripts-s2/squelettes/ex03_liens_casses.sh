#!/usr/bin/env bash
# Ex 03 · liens_casses.sh — Trouve les liens symboliques casses d'une arborescence ; -s pour les supprimer.
#
# Usage : ./ex03_liens_casses.sh [-s] dossier
#
# Rappel : ln -s cible lien cree un lien symbolique ; readlink lien affiche sa cible.
#          Un lien est casse quand sa cible n'existe pas : -L lien est vrai (c'est un lien),
#          -e lien est faux (-e suit le lien jusqu'a sa cible).
#
# Regles (verifiees par ./verifier.sh 3) :
#  - Cherche dans le dossier ET ses sous-dossiers ; traite les liens dans l'ordre alphabetique des chemins.
#  - Sans -s : pour chaque lien casse, affiche "casse : <chemin> -> <cible>".
#    Avec -s : le supprime, et affiche "supprime : <chemin>".
#  - Les liens valides, les fichiers et les dossiers ne sont ni touches ni affiches.
#  - Derniere ligne : "<N> lien(s) casse(s)".
#  - Code de retour : 1 s'il reste des liens casses (sans -s), 0 sinon.
#  - Mauvais arguments : code 80. Dossier inexistant : code 81. Messages sur la sortie d'erreur.
#  - Les chemins affiches commencent par le dossier tel qu'il a ete donne (bac/vieux).
#
# Competences : option -s, find -type l, tests -L et -e, readlink, while read sur une liste triee, code de retour.
# Verifier : ./verifier.sh 3

