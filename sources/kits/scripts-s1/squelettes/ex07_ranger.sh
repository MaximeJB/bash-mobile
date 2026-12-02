#!/usr/bin/env bash
# Ex 07 · ranger.sh — Range les fichiers d'un dossier par type, et sait annuler le rangement.
#
# Usage : ./ex07_ranger.sh dossier       range
#         ./ex07_ranger.sh -u dossier    annule le dernier rangement
#
# Regles (verifiees par ./verifier.sh 7) :
#  - Fichiers ordinaires directement dans le dossier, non caches, dans l'ordre alphabetique.
#  - Selon l'extension, en minuscules : jpg, jpeg, png -> images/ ; pdf, txt, md, odt -> documents/ ;
#    tout le reste, et les noms sans extension -> autres/. Les sous-dossiers sont crees si besoin.
#  - Pour chaque fichier deplace : affiche "<nom> -> <sous-dossier>/" et ajoute au journal <dossier>/.ranger.log
#    la ligne "<sous-dossier>/<nom><TABULATION><nom>".
#  - Si le fichier existe deja dans le sous-dossier : "existe deja : <sous-dossier>/<nom>" sur la sortie d'erreur,
#    le fichier ne bouge pas, on continue, et le code de retour final sera 1.
#  - Derniere ligne : "<N> fichier(s) range(s)".
#  - Avec -u : relit le journal de la DERNIERE ligne a la premiere, remet chaque fichier a sa place
#    en affichant "<sous-dossier>/<nom> -> <nom>", supprime le journal, puis supprime images/, documents/
#    et autres/ s'ils sont vides. Pas de journal : affiche "rien a annuler", code 1.
#  - Sans argument : code 80. Dossier inexistant : code 81.
#
# Competences : case sur l'extension, journal d'operations, lecture avec IFS=$'\t', relecture a l'envers (tac), annulation.
# Verifier : ./verifier.sh 7

