#!/usr/bin/env bash
# Ex 05 · carnet.sh — Un carnet de notes en ligne de commande, avec des sous-commandes.
#
# Usage : ./ex05_carnet.sh ajouter texte...
#         ./ex05_carnet.sh liste [n]
#         ./ex05_carnet.sh cherche motif
#         ./ex05_carnet.sh supprime numero
#
# Regles (verifiees par ./verifier.sh 5) :
#  - Le carnet est le fichier donne par la variable CARNET, ou ~/.carnet si elle n'existe pas.
#  - ajouter : ajoute la ligne "AAAA-MM-JJ HH:MM | <texte>" (date et heure du moment, tous les mots du texte),
#    puis affiche "ajoute (<N> notes)", N = nombre de notes du carnet apres l'ajout.
#  - liste : affiche les n dernieres notes (5 par defaut), chacune precedee de son numero de ligne :
#    "3. 2026-11-03 14:00 | reunion budget".
#  - cherche : affiche, numerotees de la meme facon, les notes qui contiennent le motif,
#    sans tenir compte des majuscules. Aucune : affiche "aucune note", code 1.
#  - supprime : retire la note de ce numero et affiche "supprime : <la note>".
#    Numero qui n'existe pas : message sur la sortie d'erreur, code 81, carnet inchange.
#  - Sous-commande absente ou inconnue : message d'usage sur la sortie d'erreur, code 80.
#
# Competences : case sur des sous-commandes, valeur par defaut ${VAR:-...}, "$*", date +format, grep -n -i, ajout >>.
# Verifier : ./verifier.sh 5

