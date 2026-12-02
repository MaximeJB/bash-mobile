#!/usr/bin/env bash
# Ex 06 · utilisateurs.sh — Lit un fichier au format /etc/passwd et affiche le tableau des comptes "humains".
#
# Usage : ./ex06_utilisateurs.sh [-s shell] [fichier]       (fichier par defaut : /etc/passwd)
#
# Format d'une ligne : login:x:uid:gid:commentaire:home:shell
#   exemple : jdupont:x:1000:1000:Jean Dupont,,,:/home/jdupont:/bin/bash
#
# Regles (verifiees par ./verifier.sh 6) :
#  - Comptes gardes : uid >= 1000, sauf 65534 (nobody). Lignes vides et lignes commencant par # ignorees.
#  - Avec -s shell : seulement les comptes dont le shell (7e champ) est exactement celui-la.
#  - Le NOM est le commentaire (5e champ) jusqu'a la premiere virgule ; "-" s'il est vide.
#  - Affichage, trie par uid croissant : une ligne d'en-tete (LOGIN, UID, NOM), puis une ligne par compte.
#    Chaque ligne : le login sur 12 caracteres aligne a gauche, un espace, l'uid sur 5 caracteres
#    aligne a droite, deux espaces, le nom. Exemple :
#      LOGIN          UID  NOM
#      jdupont       1000  Jean Dupont
#  - Derniere ligne : "<N> compte(s)".
#  - -s sans valeur, option inconnue, trop d'arguments : code 80. Fichier introuvable : code 81.
#
# Competences : IFS=: read avec plusieurs variables, _ pour un champ inutile, ${var%%,*}, tests numeriques, sort -n, printf avec largeurs (%-12s, %5s).
# Verifier : ./verifier.sh 6

