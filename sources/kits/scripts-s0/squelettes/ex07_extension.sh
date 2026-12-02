#!/usr/bin/env bash
# Ex 07 · extension.sh — Change l'extension d'une liste de fichiers, sans jamais ecraser.
#
# Usage : ./ex07_extension.sh ancienne nouvelle fichier...
#
# Regles (verifiees par ./verifier.sh 7) :
#  - Moins de 3 arguments : message d'usage sur la sortie d'erreur, code 80.
#  - Les extensions se donnent avec ou sans point : txt ou .txt.
#  - Pour chaque fichier, dans l'ordre :
#      - pas un fichier ordinaire : "introuvable : <fichier>" sur la sortie d'erreur, on continue ;
#      - ne finit pas par .<ancienne> (majuscules comprises : .TXT n'est pas .txt) :
#        affiche "ignore : <fichier>" (ce n'est pas une erreur) ;
#      - le nouveau nom existe deja : "existe deja : <nouveau>" sur la sortie d'erreur, on n'y touche pas ;
#      - sinon : renomme et affiche "<fichier> -> <nouveau>". Le fichier reste dans son dossier (docs/a.txt -> docs/a.md).
#  - Derniere ligne : "<N> fichier(s) renomme(s)".
#  - Code de retour : 0, ou 1 si au moins un fichier etait introuvable ou n'a pas pu etre renomme.
#
# Competences : shift 2, ${var#.}, [[ "$f" == *."$ext" ]], ${f%."$ext"}, test -e avant mv, compteur, code de retour.
# Verifier : ./verifier.sh 7

