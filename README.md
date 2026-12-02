# bash-mobile

Écrire et lancer de vrais scripts bash sur iPhone, et refaire tous les fichiers d'entraînement Linux, sans PC.

**L'app : https://maximejb.github.io/bash-mobile/** (à ajouter à l'écran d'accueil depuis Safari : Partager → Sur l'écran d'accueil).

## Ce qu'il y a dedans

| Groupe | Cours | Exercices |
|---|---|---|
| Écrire des scripts | Scripts 0, 1, 2 (les kits `kit-scripts-sN`, corbeille.sh) | 30 scripts, vérifiés par le `verifier.sh` d'origine |
| | Mix 5 (bases des scripts), Mix 6 (boucles, calculs, fonctions) | 120 |
| Fiches mix | Mix 1 à 4 (fichiers et droits, flux, environnement, archives) | 240 |
| Flux et filtres | Flux 1, 1 +40 %, 2, 2 +40 %, 3, 4 | 180 |

- **Scripts des kits** : le squelette du kit, puis **Vérifier** lance `verifier.sh N` (les mêmes tests que sur le PC), test par test.
- **Fiches** : la consigne, le résultat attendu de la fiche, puis **Lancer** et **Vérifier** (comparaison avec la solution lancée au même point de départ). Le dossier de chaque exercice est préparé : bloc 3 de la fiche, puis ce que laissent les exercices précédents. Les scripts à écrire ont leur onglet.
- **Script libre** : n'importe quel script, avec arguments, saisie au clavier et fichiers persistants, plus un terminal.
- **Erreurs** : chaque message est expliqué en français, avec un lien vers la ligne du script.
- Ce qui ne peut pas tourner dans un navigateur (vi, cron, ps, ip, tail -f, xz…) est marqué **à faire sur ton PC**, avec la raison ; on peut le cocher une fois fait.

## Le bash de l'app

[just-bash](https://github.com/vercel-labs/just-bash) 3.6.1 (Apache-2.0), un bash écrit en JavaScript, empaqueté pour le navigateur, avec une cinquantaine de retouches pour coller au bash d'Ubuntu 24.04 : `ls` en colonnes, droits et `umask`, liens symboliques, `trap … EXIT`, `find -type l -mmin -readable`, `$0`, messages `-bash:` et `./script.sh: line N:`, `"$@"` en position de commande, `$RANDOM` identique à bash, `tar`… La liste est dans `tools/moteur/retouches.py`, chaque retouche vérifie qu'elle s'applique au bon endroit.

Rien n'est envoyé sur un serveur : tout tourne dans le téléphone, le code et la progression restent dans le navigateur.

## Reconstruire

```bash
bash tools/moteur/construire.sh     # vendor/just-bash.mjs et vendor/tar.mjs (node 18+ et npm)
python3 tools/construire_donnees.py  # data/*.json depuis sources/ (les fichiers d'entraînement d'origine)
node tools/calculer.mjs              # prépare les exercices et compare chaque solution au résultat de la fiche
python3 tools/tester_navigateur.py --complet   # l'app dans Chrome (ou --webkit), toutes les solutions
```

`sources/` contient les fichiers d'entraînement d'origine (fiches `.md`, données du bloc 3, kits de scripts). `docs/` contient le contrôle qualité, l'audit et le bilan des comparaisons.
