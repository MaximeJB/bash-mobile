#!/usr/bin/env bash
# Ex 05 · comparer.sh — Compare deux dossiers : fichiers presents d'un seul cote, ou differents.
#
# Usage : ./ex05_comparer.sh [-q] dossier1 dossier2
#
# Regles (verifiees par ./verifier.sh 5) :
#  - Seulement les fichiers ordinaires non caches, directement dans chaque dossier.
#  - On prend tous les noms des deux dossiers, sans doublon, dans l'ordre alphabetique. Pour chacun :
#      - seulement dans dossier1 : "< <nom>" ;
#      - seulement dans dossier2 : "> <nom>" ;
#      - dans les deux, contenus differents : "! <nom>" ;
#      - dans les deux, contenus identiques : rien n'est affiche.
#  - Derniere ligne : "<a> a gauche seulement, <b> a droite seulement, <c> different(s), <d> identique(s)".
#  - Code de retour : 0 si les deux dossiers ont les memes fichiers avec les memes contenus, 1 sinon
#    (comme diff : le script peut servir dans un if).
#  - Avec -q : rien n'est affiche, seul le code de retour repond.
#  - Mauvais arguments : code 80. Un des dossiers n'existe pas : code 81. Messages sur la sortie d'erreur.
#
# Competences : deux motifs dans une meme boucle, sort -u, cmp -s, quatre cas, compteurs, un code de retour qui repond.
# Verifier : ./verifier.sh 5

