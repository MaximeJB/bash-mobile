#!/usr/bin/env bash
# Ex 10 · synchro.sh — Synchronise un dossier vers un autre : nouveaux fichiers, mises a jour, orphelins.
#
# Usage : ./ex10_synchro.sh [-n] [-d] source destination      (les options dans n'importe quel ordre)
#
# Regles (verifiees par ./verifier.sh 10) :
#  - Fichiers ordinaires directement dans source, non caches, dans l'ordre alphabetique.
#  - Absent de la destination : copie, affiche "copie : <nom>".
#  - Present mais plus ANCIEN que celui de la source : copie, affiche "maj : <nom>".
#  - Sinon : rien a faire, compte comme inchange.
#  - Les copies conservent la date de modification (cp -p).
#  - Avec -d : ensuite, chaque fichier de la destination absent de la source est supprime,
#    affiche "supprime : <nom>".
#  - Avec -n : simulation ; rien n'est copie, supprime ni cree, et chaque ligne commence par "[simulation] ".
#  - La destination est creee si elle n'existe pas (sauf en simulation).
#  - Derniere ligne : "copies <a>, maj <b>, inchanges <c>, supprimes <d>".
#  - Option inconnue ou mauvais nombre d'arguments : code 80. Source qui n'est pas un dossier : code 81.
#  - Attention aux noms avec des espaces.
#
# Competences : options multiples avec while/case/shift, test -nt, compteurs, deux passes, mode simulation.
# Verifier : ./verifier.sh 10

