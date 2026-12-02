#!/usr/bin/env bash
# Ex 05 · bak.sh — Fait une copie de sauvegarde <fichier>.bak, et sait la restaurer avec -r.
#
# Usage : ./ex05_bak.sh fichier...       sauvegarde
#         ./ex05_bak.sh -r fichier...    restaure
#
# Regles (verifiees par ./verifier.sh 5) :
#  - Aucun fichier donne (meme avec -r) : message d'usage sur la sortie d'erreur, code 80.
#  - Sans -r, pour chaque fichier :
#      - pas un fichier ordinaire : "introuvable : <fichier>" sur la sortie d'erreur, on continue ;
#      - sinon : copie <fichier> en <fichier>.bak en gardant sa date de modification ;
#        une ancienne .bak est remplacee. Affiche "sauvegarde : <fichier>.bak".
#  - Avec -r, pour chaque fichier :
#      - <fichier>.bak n'existe pas : "pas de sauvegarde : <fichier>" sur la sortie d'erreur, on continue ;
#      - sinon : <fichier>.bak redevient <fichier> (la version actuelle est remplacee, la .bak disparait ;
#        ca marche aussi si <fichier> a ete supprime). Affiche "restaure : <fichier>".
#  - Code de retour : 0 si tout s'est bien passe, 1 sinon.
#
# Competences : option en 1er argument + shift, boucle sur "$@", test -f, cp -p, mv, code de retour.
# Verifier : ./verifier.sh 5

