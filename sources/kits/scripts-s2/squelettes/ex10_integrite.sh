#!/usr/bin/env bash
# Ex 10 · integrite.sh — Enregistre l'empreinte de chaque fichier d'une arborescence, puis detecte les changements.
#
# Usage : ./ex10_integrite.sh enregistrer dossier etat
#         ./ex10_integrite.sh verifier dossier etat
#
# Regles (verifiees par ./verifier.sh 10) :
#  - Concerne tous les fichiers ordinaires du dossier et de ses sous-dossiers (caches compris),
#    designes par leur chemin RELATIF au dossier (sous/b.txt). Le fichier etat est en dehors du dossier.
#  - enregistrer : ecrit dans etat une ligne par fichier, exactement comme md5sum l'affiche :
#    "<empreinte>  <chemin relatif>" (deux espaces), triee par chemin ; affiche "<N> fichier(s) enregistre(s)".
#  - verifier : recalcule les empreintes et compare avec etat :
#      - d'abord "modifie : <chemin>" pour chaque fichier dont le CONTENU a change (une simple date ne compte pas),
#      - puis "nouveau : <chemin>" pour chaque fichier absent de etat,
#      - puis "supprime : <chemin>" pour chaque fichier de etat qui n'existe plus ;
#      chaque groupe dans l'ordre alphabetique des chemins.
#    Derniere ligne : "<m> modifie(s), <n> nouveau(x), <s> supprime(s)", ou "aucun changement" s'il n'y a rien.
#  - Code de retour de verifier : 0 sans changement, 1 sinon.
#  - Mauvais arguments ou action inconnue : code 80. Dossier inexistant, ou etat introuvable pour verifier : code 81.
#  - Les noms peuvent contenir des espaces (mais ni \ ni retour a la ligne).
#
# AU-DELA DU COURS : les tableaux associatifs (expliques ci-dessous).
#
# Notion : un tableau associatif range des valeurs sous des cles texte (un dictionnaire).
#   declare -A age                       # obligatoire avant usage
#   age["jean dupont"]=42                # ecrire
#   echo "${age["jean dupont"]}"         # lire : 42
#   [[ -n "${age[paul]+x}" ]]            # la cle paul existe-t-elle ? (+x donne "x" si elle existe, rien sinon)
#   unset -v 'age[$nom]'                 # retirer une cle (entre ' ' : bash ne lit $nom qu'une fois)
#   "${!age[@]}" : toutes les cles ; "${age[@]}" : toutes les valeurs ; ${#age[@]} : le nombre de cles
#   Les cles ne sont pas rangees dans l'ordre : printf '%s\n' "${!age[@]}" | sort pour un ordre stable.
#
# Competences : sous-commandes, find -printf '%P\n', md5sum, ${ligne:0:32} et ${ligne:34}, declare -A, comparer deux ensembles, code de retour.
# Verifier : ./verifier.sh 10

