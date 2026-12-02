#!/usr/bin/env bash
# Ex 01 · plus_recent.sh — Affiche, parmi les fichiers donnes, celui qui a ete modifie le plus recemment.
#
# Usage : ./ex01_plus_recent.sh fichier...
#
# Regles (verifiees par ./verifier.sh 1) :
#  - Sans argument : un message d'usage sur la sortie d'erreur, code 80.
#  - Un argument qui n'est pas un fichier ordinaire (absent, dossier...) : "ignore : <argument>"
#    sur la sortie d'erreur ; il ne compte pas.
#  - Affiche "plus recent : <fichier>" : le fichier dont la date de modification est la plus recente.
#    En cas d'egalite, le premier dans l'ordre des arguments.
#  - Aucun fichier valable : affiche "aucun fichier", code 1. Sinon, code 0.
#
# Competences : boucle sur "$@", test -f, comparaison de dates avec -nt, garder "le meilleur jusqu'ici", continue.
# Verifier : ./verifier.sh 1

