#!/usr/bin/env bash
# Ex 03 · purge.sh — Supprime les vieux fichiers d'un dossier, avec un mode simulation.
#
# Usage : ./ex03_purge.sh [-n] dossier jours [motif]
#
# Regles (verifiees par ./verifier.sh 3) :
#  - Concerne seulement les fichiers ordinaires directement dans le dossier (pas les sous-dossiers),
#    modifies il y a plus de <jours> jours au sens de find -mtime +<jours>,
#    et dont le nom correspond au motif (par defaut : tous). Exemple de motif : '*.tmp'.
#  - Traitement dans l'ordre alphabetique des chemins.
#  - Avec -n : ne supprime rien, affiche "a supprimer : <chemin>" pour chacun.
#    Sans -n : supprime, et affiche "supprime : <chemin>" pour chacun.
#  - Derniere ligne, toujours : "<N> fichier(s)".
#  - Nombre d'arguments incorrect, ou <jours> qui n'est pas un entier : message sur la sortie d'erreur, code 80.
#  - Dossier inexistant : message sur la sortie d'erreur, code 81.
#  - Les chemins affiches commencent par le dossier tel qu'il a ete donne (bac/vieux.tmp).
#
# Competences : option -n, validation d'entier, find (-maxdepth, -type, -name, -mtime), boucle sur une liste triee, compteur.
# Verifier : ./verifier.sh 3

