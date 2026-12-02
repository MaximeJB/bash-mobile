#!/usr/bin/env bash
# Ex 07 · chercher.sh — Cherche des fichiers selon des options : extension, taille, profondeur ; ou les compte.
#
# Usage : ./ex07_chercher.sh [-e ext] [-m octets] [-p profondeur] [-c] dossier
#
# Regles (verifiees par ./verifier.sh 7) :
#  - Cherche les fichiers ordinaires du dossier et de ses sous-dossiers (fichiers caches compris).
#  - -e ext : seulement ceux dont le nom finit par .ext (ext donnee avec ou sans point).
#  - -m N   : seulement ceux de plus de N octets (strictement).
#  - -p N   : profondeur maximale ; -p 1 = seulement ce qui est directement dans le dossier. N entier >= 1.
#  - -c     : n'affiche pas les chemins, seulement la derniere ligne.
#  - Les options viennent avant le dossier, dans n'importe quel ordre, et peuvent se grouper : -ce txt = -c -e txt.
#  - Affiche les chemins trouves dans l'ordre alphabetique (ils commencent par le dossier tel qu'il a ete donne),
#    puis la derniere ligne : "<N> fichier(s)".
#  - Option inconnue, valeur manquante ou non entiere, pas de dossier : code 80. Dossier inexistant : code 81.
#
# AU-DELA DU COURS : getopts, et construire une commande dans un tableau (expliques ci-dessous).
#
# Notion : getopts lit les options une par une.
#   while getopts "ce:m:p:" opt; do      # c : option seule ; e: m: p: (suivies de :) attendent une valeur
#     case "$opt" in
#       c) compter=oui ;;
#       e) ext="$OPTARG" ;;            # la valeur de l'option est dans OPTARG
#       *) exit 80 ;;                   # option inconnue ou valeur manquante : getopts met "?" dans opt
#     esac
#   done
#   shift $(( OPTIND - 1 ))             # OPTIND = numero du premier argument qui n'est pas une option
#   En cas d'erreur, getopts affiche lui-meme un message sur la sortie d'erreur.
#
# Notion : une commande construite dans un tableau garde chaque morceau intact (espaces, *).
#   criteres=(-type f)
#   criteres+=(-name "*.txt")           # += ajoute des elements a la fin
#   find "$dossier" "${criteres[@]}"    # "${tab[@]}" : un argument par element
#   Dans une simple chaine, *.txt serait remplace par les fichiers du dossier courant, et les espaces couperaient tout.
#
# Competences : getopts, OPTARG, OPTIND, tableaux, find (-maxdepth en premier, -type, -name, -size +Nc), validation d'entier.
# Verifier : ./verifier.sh 7

