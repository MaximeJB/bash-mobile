#!/usr/bin/env bash
# Ex 01 · quel_type.sh — Dit, pour chaque chemin donne, si c'est un dossier ou un fichier (avec sa taille).
#
# Usage : ./ex01_quel_type.sh chemin...
#
# Regles (verifiees par ./verifier.sh 1) :
#  - Sans argument : un message d'usage sur la sortie d'erreur, code 80.
#  - Pour chaque chemin, dans l'ordre des arguments :
#      - dossier : affiche "<chemin> : dossier" ;
#      - fichier ordinaire : affiche "<chemin> : fichier, <N> octet(s)" (N = taille en octets) ;
#      - existe, mais n'est ni l'un ni l'autre (un tube, par exemple) : affiche "<chemin> : autre" ;
#      - n'existe pas : "introuvable : <chemin>" sur la sortie d'erreur, et on passe au suivant.
#  - Code de retour : 0 si tous les chemins existent, 1 sinon.
#
# Competences : $#, boucle sur "$@", tests -d -f -e (et leur ordre), wc -c < fichier, sortie d'erreur, code de retour.
# Verifier : ./verifier.sh 1

