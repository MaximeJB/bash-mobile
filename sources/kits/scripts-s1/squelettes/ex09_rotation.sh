#!/usr/bin/env bash
# Ex 09 · rotation.sh — Fait tourner un journal : f -> f.1 -> f.2 ..., en gardant un nombre fixe de copies.
#
# Usage : ./ex09_rotation.sh [-k garder] fichier
#
# Regles (verifiees par ./verifier.sh 9) :
#  - garder vaut 3 par defaut ; il doit etre un entier >= 1, sinon code 80.
#  - Fichier absent : code 81. Mauvais arguments : code 80. Messages sur la sortie d'erreur.
#  - La rotation :
#      1. f.<garder> est supprime s'il existe ;
#      2. chaque f.<i> qui existe devient f.<i+1>, en commencant par le plus grand i (sinon on ecrase) ;
#      3. f devient f.1 ;
#      4. un nouveau f vide est cree.
#    Les copies manquantes (un trou dans la numerotation) sont simplement sautees.
#  - Affiche "rotation de <f> : <garder> copie(s) gardee(s)", puis les copies qui existent apres la rotation,
#    une par ligne, de f.1 a f.<garder>.
#
# Competences : boucle for (( )) decroissante, arithmetique, tests d'existence, mv dans le bon ordre, creation de fichier vide.
# Verifier : ./verifier.sh 9

