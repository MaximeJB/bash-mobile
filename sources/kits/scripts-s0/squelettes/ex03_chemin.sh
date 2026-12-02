#!/usr/bin/env bash
# Ex 03 · chemin.sh — Decoupe des chemins en dossier, nom, base et extension, avec les seules expansions de bash.
#
# Usage : ./ex03_chemin.sh chemin...
#
# Regles (verifiees par ./verifier.sh 3) :
#  - Sans argument : message d'usage sur la sortie d'erreur, code 80.
#  - Une ligne par chemin : "dossier=<d> | nom=<n> | base=<b> | ext=<e>"
#    Exemple : rapports/bilan.pdf -> dossier=rapports | nom=bilan.pdf | base=bilan | ext=pdf
#  - dossier : ce qui precede le dernier / ; "." s'il n'y a pas de / ; "/" pour un chemin de la forme /nom.
#  - nom : ce qui suit le dernier / (tout le chemin s'il n'y a pas de /).
#  - ext : ce qui suit le dernier point du nom ; "(aucune)" si le nom n'a pas de point,
#    ou si son seul point est le premier caractere (fichier cache comme .bashrc).
#  - base : le nom sans ".<ext>" (archive.tar.gz -> archive.tar) ; le nom entier s'il n'a pas d'extension.
#  - Le chemin n'a pas besoin d'exister. Les chemins donnes ne finissent pas par /.
#  - Contrainte : aucune commande externe (ni basename, ni dirname, ni sed, ni cut). Un test lance le script
#    sans PATH : seules les commandes internes de bash marchent (echo, printf, [[ ]], if...).
#
# Competences : ${var##*/}, ${var%/*}, ${var##*.}, ${var%.*}, ${var#.}, cas particuliers.
# Verifier : ./verifier.sh 3

