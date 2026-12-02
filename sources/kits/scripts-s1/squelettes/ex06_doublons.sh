#!/usr/bin/env bash
# Ex 06 · doublons.sh — Trouve les fichiers au contenu identique, et peut supprimer les copies.
#
# Usage : ./ex06_doublons.sh [-s] dossier
#
# Regles (verifiees par ./verifier.sh 6) :
#  - Seulement les fichiers ordinaires directement dans le dossier. Deux fichiers sont des doublons
#    s'ils ont la meme empreinte md5sum (md5sum fichier affiche "<empreinte>  <fichier>").
#  - Chaque groupe de doublons donne UNE ligne : "doublons : a.txt, copie 1.txt, z.txt"
#    (noms seuls, sans le dossier, dans l'ordre alphabetique, separes par ", ").
#    Les lignes des groupes sont elles-memes dans l'ordre alphabetique.
#  - Avec -s : apres chaque ligne de groupe, supprime tous les fichiers du groupe sauf le premier,
#    en affichant "supprime : <nom>" pour chacun.
#  - Derniere ligne : "<G> groupe(s) de doublons" (0 s'il n'y en a aucun, code 0).
#  - Sans argument : code 80. Dossier inexistant : code 81. Messages sur la sortie d'erreur.
#  - Attention aux noms avec des espaces.
#
# Competences : boucle de lecture avec etat (valeur precedente), regroupement, tri, noms avec espaces, option -s.
# Verifier : ./verifier.sh 6

