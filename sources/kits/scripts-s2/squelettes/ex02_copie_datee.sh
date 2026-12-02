#!/usr/bin/env bash
# Ex 02 · copie_datee.sh — Fait une copie datee de chaque fichier : rapport.pdf -> rapport_2026-11-23.pdf.
#
# Usage : ./ex02_copie_datee.sh fichier...
#
# Regles (verifiees par ./verifier.sh 2) :
#  - Sans argument : un message d'usage sur la sortie d'erreur, code 80.
#  - La date est celle du jour, au format AAAA-MM-JJ (date +%F).
#  - La copie est dans le meme dossier que le fichier : <base>_<date>.<ext>, ou <nom>_<date> sans extension.
#    L'extension est ce qui suit le dernier point du NOM, pas du dossier (v1.0/notes n'a pas d'extension).
#    Un point en premiere position ne compte pas (.bashrc -> .bashrc_<date>) ; archive.tar.gz -> archive.tar_<date>.gz.
#  - La copie garde la date de modification de l'original.
#  - Pour chaque fichier, dans l'ordre :
#      - pas un fichier ordinaire : "introuvable : <fichier>" sur la sortie d'erreur, on continue ;
#      - la copie existe deja : "existe deja : <copie>" sur la sortie d'erreur, on n'y touche pas ;
#      - sinon : copie, et affiche "<fichier> -> <copie>".
#  - Code de retour : 0 si tout s'est bien passe, 1 sinon.
#
# Competences : $(date +%F), ${f##*/}, ${f%/*}, ${nom%.*}, ${nom##*.}, ${nom#.}, cp -p, ne jamais ecraser.
# Verifier : ./verifier.sh 2

