# bash-mobile

Écrire et lancer de vrais scripts bash sur iPhone, et refaire tous les fichiers d'entraînement Linux, sans PC.

**L'app : https://maximejb.github.io/bash-mobile/** (à ajouter à l'écran d'accueil depuis Safari : Partager → Sur l'écran d'accueil). Une fois ouverte une première fois, elle marche aussi sans réseau.

## Ce qu'il y a dedans

| Groupe | Cours | Exercices |
|---|---|---|
| Écrire des scripts | Scripts 0, 1, 2 (les kits `kit-scripts-sN`) | 30 scripts, vérifiés par le `verifier.sh` d'origine |
| | Mix 5 (bases des scripts), Mix 6 (boucles, calculs, fonctions) | 120 |
| Fiches mix | Mix 1 à 4 (fichiers et droits, flux, environnement, archives et cron) | 240 |
| Flux et filtres | Flux 1, 1 +40 %, 2, 2 +40 %, 3, 4 | 180 |

Sur les 570 exercices : 443 se vérifient tout seuls dans l'app, 66 sont des prédictions (tu écris ce que tu crois, l'app montre la vraie réponse), 61 sont à faire sur ton PC (vi, démon cron, processus, réseau, xz…).

- **Scripts des kits** : le squelette du kit, puis **Vérifier** lance `verifier.sh N` (les mêmes tests que sur le PC), test par test. Aide graduée : ce qu'il faut savoir, points clés, solution.
- **Fiches** : la consigne, le résultat attendu de la fiche, puis **Lancer** et **Vérifier** (comparaison avec la solution lancée au même point de départ). Le dossier de chaque exercice est préparé : bloc 3 de la fiche, puis ce que laissent les exercices précédents. Les scripts à écrire ont leur onglet.
- **Script libre** : n'importe quel script, avec arguments, saisie au clavier et fichiers persistants (y compris archives et liens), plus un terminal qui garde le dossier courant et les variables.
- **Erreurs** : les messages sont ceux de bash sur Ubuntu (`./script.sh: line 4: syntax error near unexpected token `fi'`, `[: abc: integer expression expected`…), expliqués en français, avec un lien vers la ligne du script (et le bon onglet).
- **À faire sur ton PC** : la raison, et les commandes à copier-coller pour recréer sur ton PC le dossier de l'exercice.

## Le bash de l'app

[just-bash](https://github.com/vercel-labs/just-bash) 3.6.1 (Apache-2.0), un bash écrit en JavaScript, empaqueté pour le navigateur, avec une soixantaine de retouches pour coller au bash d'Ubuntu 24.04 (liste dans `tools/moteur/retouches.py` et `tools/moteur/retouches_tar.py`, chaque retouche vérifie qu'elle s'applique au bon endroit) : `ls` en colonnes, droits et `umask`, erreurs de syntaxe et de `[ ]` comme bash, `tar` comme GNU tar (`-r`, `-k`, `-d`, `--delete`, `--remove-files`, messages), `crontab` (sans démon), `diff -r`, `file`, `$RANDOM` identique à bash, arrêt au bout de 10 s d'une boucle sans fin…

Écarts connus avec le vrai bash (mesurés par `tools/tests/comparer.mjs`, 94 scripts d'apprenant : 79 identiques, 5 différents à cause de l'environnement seulement) : `$((2**63))` (pas de dépassement 64 bits), `${x.y}` et `$((3.5+1))`… gérés mais pas toujours au même moment que bash, `readonly` qui arrête le script, trace `set -x` des `for`, `$BASH_SOURCE`, `select`, `date -d "… + 1 day"`, avertissement de here-doc non fermé, `cut -c` qui compte des caractères (GNU compte des octets), alignement de `od -c`.

Rien n'est envoyé sur un serveur : tout tourne dans le téléphone, le code et la progression restent dans le navigateur.

## Reconstruire

```bash
bash tools/moteur/construire.sh     # vendor/just-bash.mjs et vendor/tar.mjs (node 18+ et npm)
bash tools/construire.sh             # data/*.json depuis sources/, contrôle de chaque exercice, version du code (?v=)
python3 tools/tester_navigateur.py --complet   # l'app dans Chrome (ou --webkit), toutes les solutions
node tools/tests/comparer.mjs tools/tests/cas1.json   # moteur contre le vrai bash (en root, sous Linux)
```

`sources/` contient les fichiers d'entraînement d'origine (fiches `.md`, données du bloc 3, kits de scripts). `docs/` contient le contrôle qualité, l'audit (note, décisions MOA et MOE) et le bilan des comparaisons.
