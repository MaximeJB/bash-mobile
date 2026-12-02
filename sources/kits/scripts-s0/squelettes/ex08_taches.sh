#!/usr/bin/env bash
# Ex 08 · taches.sh — Une liste de taches en ligne de commande : ajouter, voir, retirer, vider.
#
# Usage : ./ex08_taches.sh ajouter texte...
#         ./ex08_taches.sh voir
#         ./ex08_taches.sh retirer
#         ./ex08_taches.sh vider
#
# Regles (verifiees par ./verifier.sh 8) :
#  - Les taches sont dans le fichier donne par la variable TACHES, ou ~/.taches si elle n'existe pas.
#    Une tache par ligne.
#  - ajouter : ajoute une ligne avec le texte (tous les mots), puis affiche "ajoute : <texte> (<N> tache(s))",
#    N = nombre de taches apres l'ajout. Sans texte : code 80.
#  - voir : affiche les taches numerotees : "1. <tache>", "2. <tache>"...
#  - retirer : enleve la DERNIERE tache et affiche "retire : <tache>".
#  - voir et retirer, quand il n'y a aucune tache (fichier absent ou vide) : affichent "aucune tache", code 1.
#  - vider : supprime le fichier et affiche "liste videe : <N> tache(s) supprimee(s)" (0 s'il n'y en avait pas).
#  - Sous-commande absente ou inconnue : message d'usage sur la sortie d'erreur, code 80.
#
# Competences : case sur une sous-commande, ${VAR:-defaut}, fonction usage, "$*", ajout >>, lecture ligne par ligne, wc -l, tail, sed -i.
# Verifier : ./verifier.sh 8

