# Audit — bash-mobile

3 décembre 2026. La grille est `docs/CONTROLE-QUALITE.md`, écrite avant la construction (74 points). Les revues MOA (fonctionnel, côté Nas) et MOE (technique) ont été faites par deux agents séparés, en lecture seule ; leurs rapports complets sont résumés plus bas avec la décision prise pour chaque proposition, jugée contre la demande : « avant tout écrire des scripts et vérifier si ça tourne, s'il y a des erreurs », « les fichiers d'entraînement », « sans friction ».

## 1. Note du contrôle qualité : 71,5 / 74 (97 %)

OK = 100 %, Partiel = 50 %, KO = 0. « Non vérifiable ici » compte Partiel au mieux.

| ID | Critère | Poids | Résultat | Preuve |
|---|---|---|---|---|
| A1 | URL simple, sans installation ni compte | 3 | OK | Site en ligne chargé dans Chrome et WebKit (`tester_navigateur.py --url`) |
| A2 | Écrire un script, le lancer ; sortie, erreurs, code séparés | 3 | OK | Script libre en headless |
| A3 | Arguments et entrée clavier | 3 | OK | Script libre `bonjour $1` + champ Entrée ; exercices au clavier (flux-1 ex3) |
| A4 | Les erreurs se voient : syntaxe (ligne, message de bash), commande, fichier ; explication ; ligne marquée | 3 | OK | Erreurs de syntaxe au format exact de bash 5.2 (14 cas comparés), lignes d'avant exécutées, bloc non fermé retrouvé, bon onglet (mix-5 ex17) |
| A5 | Kits de scripts avec Vérifier, tests un par un | 3 | OK | Kit s0 ex1 : squelette refusé, solution 6/6 |
| A6 | Chaque script : solution OK, squelette KO, dans le vrai bash et l'app | 3 | OK | 30/30 dans le moteur (node) et dans le vrai bash ; 30/30 dans Chrome et WebKit |
| A7 | Toutes les fiches générées, avec leurs données | 3 | OK | 15 cours, 570 exercices (inventaire des sources) |
| A8 | Chaque commande : résultat comparé à l'attendu | 3 | OK | 443/443 solutions acceptées dans Chrome et WebKit ; 0 écart non expliqué dans `docs/controle-fiches.json` |
| A9 | Fichiers du bac à sable visibles, remis à neuf | 2 | OK | 📂 dans chaque exercice ; « Tout remettre à zéro » dans le script libre |
| A10 | Aide graduée jusqu'à la solution confirmée | 2 | OK | Fiches : rappel, indice, solution ; kits : ce qu'il faut savoir, points clés, solution |
| A11 | Code et progression sauvegardés | 2 | OK | Rechargement en headless ; avertissement si le téléphone refuse d'enregistrer |
| A12 | Ce que l'app ne sait pas faire est signalé, jamais faux en silence | 2 | Partiel | Exercices : 61 « à faire sur ton PC » avec la raison, 20 « revu » avec une note. Script libre : 10 écarts mineurs restants avec le vrai bash, listés dans le README, mais pas signalés au moment où ils arrivent |
| A13 | Menu des cours | 2 | OK | 15 cours dans le menu |
| B1 | 375 px sans défilement horizontal | 3 | OK | `scrollWidth` = 375 (Chrome, WebKit) |
| B2 | Pas de majuscule ni correction auto ; pas de zoom (≥ 16 px) | 3 | OK | Attributs posés ; éditeur et tous les champs à 16 px minimum |
| B3 | Barre de symboles sans fermer le clavier | 3 | Partiel | Testée en headless ; pas d'iPhone réel ici |
| B4 | Indentation automatique | 2 | OK | `editeur.js` (then, do, {, in ; fi, done, esac, } désindentent) |
| B5 | Prêt vite | 2 | OK | Bash prêt en 0,3 s (local) |
| B6 | Lancer / Vérifier en moins d'1 s | 2 | OK | Kit : 0,2 s ; rejeu du dernier exercice de mix-6 : 0,7 s au lieu de 8,5 s |
| B7 | Boucle infinie : arrêt et message clair | 2 | OK | Boucle de calcul arrêtée en ~1 s ; boucle avec `sleep` arrêtée à 10 s, ce qui s'est affiché est gardé |
| B8 | Navigation et reprise | 2 | OK | Précédent / suivant, dernier exercice ouvert |
| B9 | Confirmation avant d'effacer ou de voir la solution | 1 | OK | Dialogues |
| B10 | Français, tutoiement, rien qui suppose un PC pour utiliser l'app | 2 | OK | Les blocs « Prépare » des fiches sont lancés par l'app ; seuls les exercices marqués PC renvoient au PC |
| C1 | Bac à sable propre, résultats reproductibles | 3 | OK | `$RANDOM`, `mktemp` et horloge figés pendant une vérification |
| C2 | Moteur fidèle sur ce que les exercices utilisent, écarts documentés | 3 | OK | 540 fiches : 352 exactes, 55 même contenu (ordre sortie/erreurs), 20 fichier, 13 dates, 19 résultat calculé (la fiche n'en avait pas), 20 revues avec note, 61 PC |
| C3 | Accents | 1 | OK | Fichiers et sorties accentués corrects |
| C4 | Sous-chemin GitHub Pages, aucun service tiers | 2 | OK | Testé sur l'URL publique |
| C5 | Rien n'est envoyé | 1 | OK | Pas de réseau dans le moteur (ni curl, ni wget) ; relecture MOE |
| C6 | Données reconstruites par script | 1 | OK | `tools/construire.sh` |
| D1 | En ligne, testé de bout en bout (Chrome et WebKit) | 3 | OK | `tester_navigateur.py --url` en Chrome (avec le test hors connexion) et en WebKit |
| D2 | Mode d'emploi et README | 1 | OK | Bienvenue au premier lancement, README |
| D3 | MOA et MOE, propositions jugées, décisions écrites | 2 | OK | Sections 2 et 3 |
| D4 | Limites écrites | 1 | OK | Section 4 |

Points perdus : A12 (1), B3 (1,5).

## 2. MOA (revue fonctionnelle) : 15 propositions

| Proposition | Décision | Ce qui a été fait |
|---|---|---|
| MOA-1 (P1) Erreurs de syntaxe comme bash | **Fait** | `./script.sh: line 4: syntax error near unexpected token `fi'` + la ligne citée, code 2 ; les commandes d'avant l'erreur tournent, comme dans bash ; « unexpected end of file » dit quel bloc n'est pas fermé |
| MOA-2 (P1) Erreur de syntaxe dans un onglet → mauvais onglet | **Fait** | Le message porte le nom du script ; l'onglet s'ouvre et la ligne est marquée (testé) |
| MOA-3 Plusieurs scripts dans le script libre, copier / partager | **En partie** | Bouton « Copier le script ». Plusieurs scripts : possible avec « + Fichier » puis `bash autre.sh` ou `source` dans le terminal ; pas d'onglets en plus (beaucoup de travail pour un usage secondaire) |
| MOA-4 Avertir quand `read` ne reçoit rien | **Fait** | Note sous le résultat quand le script lit le clavier et que « Entrée » est vide |
| MOA-5 Trace `set -x` affichée comme une trace | **Fait** | Bloc « Trace » à part, qui ne compte plus comme une erreur |
| MOA-6 Aide graduée des kits | **Fait** | « Points clés » avant la solution |
| MOA-7 Exercices sur PC mieux intégrés | **Fait, sauf (b)** | Bandeau en haut ; « Préparer ton PC » : les commandes à copier pour recréer le dossier de l'exercice ; mix-3 ex44 se fait dans l'app avec une note. (b) « Suivant » qui saute les exercices PC : non retenu, la liste les signale déjà et Nas peut vouloir les lire |
| MOA-8 Faux « Fichiers créés ou modifiés » | **Fait** | Seuls les vrais changements du dossier |
| MOA-9 Lancer les exemples des consignes | Non retenu | Confort ; le terminal de l'exercice suffit |
| MOA-10 Hors connexion | **Fait** | Service worker (app + 15 cours en cache) et manifeste ; testé hors ligne |
| MOA-11 Terminal fidèle | **Fait** | `whoami` = maxime, `id`, `groups`, `hostname`, `uname` ; le terminal garde le dossier courant et les variables (pas les fonctions) ; invite `maxime@ubuntu:~$` |
| MOA-12 16 px partout | **Fait** | |
| MOA-13 Explications plus justes | **Fait** | « fantome » n'existe pas ; message interne du moteur retiré ; explications ajoutées pour `[ ]`, readonly, identifiant invalide, redirection ambiguë, etc. |
| MOA-14 Kits plus lisibles | **En partie** | Titres en français (« Créer des dossiers dans une base ») ; la mise en page des règles reste celle du squelette d'origine |
| MOA-15 AUDIT et limites | **Fait** | Ce document |

## 3. MOE (revue technique) : 19 propositions

| Proposition | Décision | Ce qui a été fait |
|---|---|---|
| MOE-1 (P1) Script avec `sleep` qui ne s'arrête jamais | **Fait** | Délai de 10 s (20 s pour la vérification d'un kit), sortie partielle gardée, message expliqué. Web Worker + bouton Stop : non retenu (1 à 2 jours) ; une boucle de calcul fige encore la page 1 à 4 s avant d'être arrêtée |
| MOE-2 (P1) Erreurs de `[ ]` | **Fait** | `integer expression expected`, `unary` / `binary operator expected`, `too many arguments`, `missing `]'`, avec `./script.sh: line N: [:` et une explication |
| MOE-3 (P1) Faux succès | **Fait en grande partie** | `m=08; $((m+1))` refusé comme bash ; `{1..20000}` complet ; `sed 's/a/b'` refusé. Restent : `printf %d 08`, `2**63` (noté dans mix-6 ex31) |
| MOE-4 Erreurs de syntaxe en jargon | **Fait** | Voir MOA-1 ; « Vérifier la syntaxe » analyse sans rien lancer ; apostrophe non fermée expliquée |
| MOE-5 Arrêt de tout le script là où bash continue | **En partie** | `$((3.5+1))` : erreur de la ligne seulement, le script continue. `${x.y}` et `readonly` : non (rare) |
| MOE-6 Script libre qui perd des fichiers | **Fait** | Fichiers binaires (.gz, .tar), liens et dates gardés |
| MOE-7 Stockage plein silencieux | **Fait** | Avertissement ; les gros fichiers ne sont pas gardés, le script oui |
| MOE-8 XSS sur soi-même | **Fait** | Échappé |
| MOE-9 Exécutions simultanées | **Fait** | File d'attente dans `executer` ; terminal bloqué pendant une commande |
| MOE-10 Vrai terminal | **Fait** | Voir MOA-11 |
| MOE-11 Versions et hors connexion | **Fait** | `tools/versionner.py` met la même empreinte dans tous les `?v=` à chaque construction ; service worker et manifeste |
| MOE-12 Kit qui boucle | **Fait** | « ✗ Ton script ne rend pas la main », au lieu du message interne |
| MOE-13 Rejeux lents (8,5 s) | **Fait** | Horloge virtuelle : les `sleep` des rejeux avancent l'heure sans attendre (dates toujours dans l'ordre). Mix-6 : 8,5 s → 0,7 s ; contrôle complet : 37 s → 6 s |
| MOE-14 Messages manquants | **En partie** | `printf`, `getopts`, `shift` comme bash ; explications ajoutées. Restent : division par zéro complète, `cd a b`, avertissement de here-doc |
| MOE-15 Vue terminal mêlée | **En partie** | Trace à part ; sortie et erreurs restent en deux blocs (le moteur ne date pas les écritures) |
| MOE-16 `$RANDOM` fixe dans le script libre | **Fait** | Vrai hasard dans le script libre et « Essayer » ; fixe dans les fiches (solution et élève tirent les mêmes nombres) |
| MOE-17 Commandes manquantes | **En partie** | `realpath`, `xargs -n1 / -I{}`, `whoami`, `id`, `uname`… ; pas `select`, `tput`, `date -d "+1 day"` |
| MOE-18 Robustesse de l'interface | **En partie** | Lien mal formé, progression notée dans le bon cours, `calculer.mjs` ; pas l'accessibilité fine (aria) |
| MOE-19 Test de non-régression | **Fait** | `tools/tests/comparer.mjs` : 94 scripts, 79 identiques au vrai bash (64 au départ), 5 écarts d'environnement |

En plus des revues, pendant ce tour : `crontab` (installer, lister, supprimer, erreurs exactes ; avec les corrections de `tar` ci-après, 31 exercices de mix-4 se font maintenant dans l'app au lieu d'être « sur ton PC »), `tar` aligné sur GNU tar (`-r`, `-k`, `-d`, `--delete`, `--remove-files`, `/` de tête, droits et umask à l'extraction, archives de 10 240 octets, messages), `diff -r`, `file` détaillé, `/proc/meminfo`, messages de `sh` (dash), et un défaut trouvé en route : charger `tar` réinitialisait des réglages du moteur.

## 4. Limites (ce qui n'a pas pu être vérifié ou fait)

- **Pas d'iPhone réel ici** : tout est testé dans WebKit (le moteur de Safari) en 375 px, écran tactile simulé. Le clavier iOS, la barre de symboles au-dessus du clavier et l'ajout à l'écran d'accueil restent à essayer sur ton téléphone.
- **61 exercices à faire sur ton PC** : vi / vim (éditeur plein écran), démon cron et `crontab -e`, processus (`ps`, `kill`, `top`), réseau (`ip`, `ping`), `tail -f`, `xz` / `zstd`, `df` / `free`, fichiers de démarrage du shell (`~/.profile`, `~/.bashrc` lus par `bash -l`).
- **Écarts du moteur** dans le script libre (liste dans le README) : dépassement 64 bits, `readonly` et `${x.y}` qui arrêtent le script, trace `set -x` des boucles, `select`, `date -d "… + 1 day"`, `cut -c` en caractères.
- Une boucle de pur calcul fige l'écran 1 à 4 s avant d'être arrêtée (pas de Web Worker).
