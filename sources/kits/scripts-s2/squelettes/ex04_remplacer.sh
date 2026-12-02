#!/usr/bin/env bash
# Ex 04 · remplacer.sh — Remplace un mot par un autre dans des fichiers, garde l'original, compte les lignes modifiees.
#
# Usage : ./ex04_remplacer.sh ancien nouveau fichier...
#
# Regles (verifiees par ./verifier.sh 4) :
#  - Moins de 3 arguments : message d'usage sur la sortie d'erreur, code 80.
#  - ancien ne doit pas etre vide. ancien et nouveau ne contiennent que des lettres sans accent, des chiffres,
#    des espaces, _ et - (nouveau peut etre vide : le mot est alors efface). Sinon : code 80, rien n'est modifie.
#  - Pour chaque fichier, dans l'ordre :
#      - pas un fichier ordinaire : "introuvable : <fichier>" sur la sortie d'erreur, on continue ;
#      - aucune ligne ne contient ancien : affiche "inchange : <fichier>", le fichier n'est pas touche ;
#      - sinon : AVANT toute modification, copie l'original en <fichier>.orig, en gardant sa date ;
#        si <fichier>.orig existe deja, on le laisse tel quel (il contient le tout premier original).
#        Puis remplace TOUTES les occurrences et affiche "<fichier> : <N> ligne(s) modifiee(s)"
#        (N = nombre de lignes qui contenaient ancien).
#  - Derniere ligne : "<total> ligne(s) modifiee(s) dans <n> fichier(s)".
#  - Code de retour : 0, ou 1 si au moins un fichier etait introuvable.
#
# Competences : validation avec case et [!...], shift 2, grep -c -F, sed -i "s/.../.../g", cp -p, compteurs.
# Verifier : ./verifier.sh 4

