# Contrôle qualité — bash-mobile

Écrit **avant** la construction. Chaque critère a un poids (1 à 3) et une preuve attendue.
Note finale = points obtenus / points possibles (OK = 100 %, Partiel = 50 %, KO = 0 %).
« Non vérifiable ici » = compté Partiel au mieux, jamais OK.

La demande de Nas (2 décembre) : « exactement la même chose [que java-mobile] pour bash », même méthode, même rigueur ; **avant tout écrire des scripts et vérifier s'ils tournent, s'il y a des erreurs** ; **aussi les fichiers d'entraînement générés depuis longtemps** ; un **contrôle qualité** ; deux agents, un **MOA** et un **MOE** ; un rendu **sans friction**. Dépôt : `MaximeJB/bash-mobile`.

## A. Ce que la demande exige (fonctionnel)

| ID | Critère | Poids | Preuve attendue |
|---|---|---|---|
| A1 | L'app s'ouvre par une simple URL (GitHub Pages), sans installation, sans compte | 3 | URL en ligne chargée dans un navigateur headless |
| A2 | **Écrire un script** dans un éditeur et le **lancer** : sortie, erreurs (stderr) et code de retour affichés séparément | 3 | Script libre exécuté en headless |
| A3 | Un script lancé **avec des arguments** (`$1`, `$#`, `$@`) et une **entrée** (`read`, tube) | 3 | Script avec arguments et `read` exécuté |
| A4 | **Les erreurs se voient** : erreur de syntaxe (ligne, message), commande introuvable, fichier absent ; message expliqué en français ; ligne marquée dans l'éditeur | 3 | Script faux exécuté en headless, capture |
| A5 | Les **séries de scripts** (niveau corbeille.sh) sont là, avec un bouton **Vérifier** : tests un par un (OK / ÉCHEC), attendu et obtenu | 3 | Exercice raté puis réussi en headless |
| A6 | Pour **chaque** exercice de script : la solution passe tous les tests et le squelette échoue, **dans le vrai bash et dans le moteur de l'app** | 3 | Vérification automatique : vrai bash, moteur (node), navigateur |
| A7 | Les **fiches d'entraînement** générées (séries « mix », commandes à taper) sont là, avec leurs données (le bac à sable de fichiers) | 3 | Compte des exercices par série |
| A8 | Pour chaque exercice de commande : on tape la commande, on voit le résultat, l'app dit si c'est le **résultat attendu** | 3 | Vérification automatique sur toutes les solutions |
| A9 | Les fichiers du bac à sable sont **visibles** (liste, contenu) et **remis à neuf** sur demande | 2 | Test en headless |
| A10 | Aide graduée : rappel, indice, puis solution (sur demande, avec confirmation) | 2 | Présence dans chaque exercice |
| A11 | Le code tapé et la progression sont sauvegardés (fermer Safari ne fait rien perdre) | 2 | Rechargement de page en headless |
| A12 | Ce que le bash de l'app ne sait pas faire (vi, cron, utilisateurs, processus…) est **signalé** dans l'exercice, jamais faux en silence | 2 | Liste des exercices marqués ; contrôle des différences vrai bash / moteur |
| A13 | Un **menu des cours** pour choisir la série, comme dans java-mobile | 2 | Test du menu |

## B. Sans friction (mobile)

| ID | Critère | Poids | Preuve attendue |
|---|---|---|---|
| B1 | Utilisable en portrait sur un écran de 375 px : pas de défilement horizontal de la page | 3 | Mesure `scrollWidth` à 375 px |
| B2 | Clavier iPhone : pas de majuscule auto, pas de correction auto, pas de vérification orthographique, pas de zoom au focus (police ≥ 16 px) | 3 | Attributs de l'éditeur + taille de police |
| B3 | Barre de symboles bash au-dessus du clavier (`$ " ' \| > < & ; [ ] { } ( ) ~ / - * # = !` et tabulation, `//`→`#` pour commenter) qui ne ferme pas le clavier | 3 | Insertion testée, focus conservé (test réel sur iPhone impossible ici) |
| B4 | Indentation automatique après `then`, `do`, `{`, `in` ; `fi`, `done`, `esac`, `}` désindentent | 2 | Test de saisie |
| B5 | Prêt tout de suite : pas de longue préparation (le moteur se charge en moins de 3 s sur une connexion normale) | 2 | Mesure en headless |
| B6 | « Vérifier » et « Lancer » répondent en moins d'1 s pour un script d'exercice | 2 | Mesures chronométrées |
| B7 | Une boucle infinie ne bloque pas l'app : arrêt automatique et message clair | 2 | Test boucle infinie en headless |
| B8 | Navigation simple : liste → exercice → précédent / suivant, reprise au dernier exercice ouvert | 2 | Test en headless |
| B9 | Aucune action destructrice sans confirmation (réinitialiser, voir la solution, tout effacer) | 1 | Test en headless |
| B10 | Tout en français, en tutoyant ; aucune consigne qui demande un PC (VS Code, WSL, `/mnt/c`, copier-coller des blocs de préparation) | 2 | Relecture automatique des textes |

## C. Fiabilité technique

| ID | Critère | Poids | Preuve attendue |
|---|---|---|---|
| C1 | Chaque exécution part d'un bac à sable propre : un exercice n'abîme pas un autre, deux essais de suite donnent le même résultat | 3 | Deux exécutions successives comparées |
| C2 | Le moteur se comporte comme le vrai bash sur ce que les exercices utilisent ; chaque écart connu est documenté | 3 | Comparaison automatique vrai bash / moteur sur toutes les solutions |
| C3 | Accents corrects dans le code, les fichiers et la sortie | 1 | Test `é à ç` |
| C4 | Fonctionne sous le sous-chemin `/bash-mobile/` de GitHub Pages, sans service tiers à l'exécution | 2 | Test sur l'URL en ligne |
| C5 | Aucune donnée envoyée nulle part : tout reste dans le navigateur | 1 | Relecture du code |
| C6 | Les données sont reconstruites par des scripts (pas à la main), et vérifiables à nouveau | 1 | Scripts `tools/` |

## D. Livraison

| ID | Critère | Poids | Preuve attendue |
|---|---|---|---|
| D1 | En ligne sur `https://maximejb.github.io/bash-mobile/` et testé de bout en bout sur cette URL (Chrome et WebKit) | 3 | Test headless sur l'URL publique |
| D2 | Mode d'emploi court dans l'app (premier lancement) et README dans le dépôt | 1 | Fichiers présents |
| D3 | Agents MOA et MOE lancés, leurs propositions jugées une par une contre la demande, décisions écrites | 2 | `docs/AUDIT.md` |
| D4 | Ce qui n'a pas pu être vérifié est écrit noir sur blanc (notamment : iPhone réel) | 1 | Section « Limites » |

Total possible : A 34 + B 22 + C 11 + D 7 = **74 points**.
