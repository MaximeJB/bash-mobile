<!-- Énoncés des 10 exercices de la série 1, tels que donnés en réponse dans la conversation 051b502e, tour 63 (transcription de la page lue). -->

Voici les 10 énoncés. Chacun figure aussi en commentaire en haut de son fichier dans le kit. Les codes de retour suivent la même convention partout : **80** pour une erreur d'usage (mauvais arguments), **81** pour un fichier ou un dossier introuvable. Les messages d'erreur s'affichent toujours sur la sortie d'erreur (stderr).

---

### Ex 01 · renommer.sh
Renommer des fichiers : tout en minuscules, chaque espace remplacé par `_`, sans jamais écraser un fichier.
`./ex01_renommer.sh fichier...`
- Sans argument : message d'usage, code 80.
- Fichier inexistant : `introuvable : <fichier>`, puis on passe au suivant.
- Le fichier reste dans son dossier : `rapports/A B.txt` devient `rapports/a_b.txt`.
- Si le nom ne change pas : rien à faire, rien à afficher.
- Si le nouveau nom existe déjà : `existe deja : <nouveau>`, et on ne touche pas au fichier.
- Sinon, on renomme et on affiche `<ancien> -> <nouveau>`.
- Code de retour : 0 si tout s'est bien passé, 1 si au moins un fichier a été introuvable ou ignoré.

### Ex 02 · version.sh
Garder des versions numérotées d'un fichier : `f.v1`, `f.v2`, `f.v10`…
`./ex02_version.sh fichier` ou `./ex02_version.sh -l fichier`
- Sans `-l` : copier `f` en `f.v<N>`, avec N = plus grand numéro existant + 1 (ou 1 s'il n'y a aucune version).
  - Exemple : avec v1, v2 et v10, la nouvelle version est `f.v11`.
  - Afficher `copie : f.v<N>`.
  - Si `f` n'est pas un fichier : code 81.
- Avec `-l` : lister les versions dans l'ordre **numérique** (v2 avant v10). S'il n'y en a aucune : afficher `aucune version`, code 1.
- Mauvais nombre d'arguments : code 80.

### Ex 03 · purge.sh
Supprimer les vieux fichiers d'un dossier, avec un mode simulation.
`./ex03_purge.sh [-n] dossier jours [motif]`
- Seulement les fichiers ordinaires placés directement dans le dossier, sans les sous-dossiers.
- Seulement ceux modifiés il y a plus de `jours` jours (au sens de `find -mtime +jours`).
- Seulement ceux dont le nom correspond au motif. Par défaut, le motif prend tout ; exemple : `'*.tmp'`.
- Traiter les fichiers dans l'ordre alphabétique des chemins.
- Avec `-n` : ne rien supprimer, afficher `a supprimer : <chemin>`.
- Sans `-n` : supprimer et afficher `supprime : <chemin>`.
- Dernière ligne, toujours : `<N> fichier(s)`.
- Mauvais arguments, ou `jours` qui n'est pas un entier : code 80. Dossier inexistant : code 81.

### Ex 04 · stats_ext.sh
Compter les fichiers d'un dossier par extension.
`./ex04_stats_ext.sh dossier`
- Seulement les fichiers ordinaires placés directement dans le dossier. Les fichiers cachés sont ignorés.
- L'extension est ce qui suit le **dernier** point, en minuscules.
  - Exemples : `archive.tar.gz` donne `gz`, `a.TXT` donne `txt`.
  - Un nom sans point a pour extension `(aucune)`.
- Afficher une ligne `<extension> <nombre>` par extension.
  - Tri par nombre décroissant, puis par ordre alphabétique en cas d'égalité.
- Dernière ligne : `total <N>`. Un dossier vide affiche `total 0`.
- Sans argument : code 80. Dossier inexistant : code 81.

### Ex 05 · carnet.sh
Un carnet de notes en ligne de commande, avec 4 sous-commandes.
`ajouter texte...` · `liste [n]` · `cherche motif` · `supprime numero`
- Le carnet est le fichier indiqué par la variable `CARNET`, ou `~/.carnet` si elle n'est pas définie.
- `ajouter` :
  - ajoute la ligne `AAAA-MM-JJ HH:MM | <texte>` avec l'heure du moment ;
  - affiche ensuite `ajoute (<N> notes)`.
- `liste` : afficher les n dernières notes (5 par défaut), chacune précédée de son numéro de ligne.
  - Exemple : `3. 2026-11-03 14:00 | reunion budget`.
- `cherche` : afficher, numérotées de la même façon, les notes qui contiennent le motif, sans tenir compte des majuscules.
  - Aucune note trouvée : `aucune note`, code 1.
- `supprime` : retirer la note et afficher `supprime : <la note>`.
  - Numéro inexistant : code 81, et le carnet reste inchangé.
- Sous-commande absente ou inconnue : code 80.

### Ex 06 · doublons.sh
Trouver les fichiers au contenu identique, et pouvoir supprimer les copies.
`./ex06_doublons.sh [-s] dossier`
- Deux fichiers sont des doublons s'ils ont la même empreinte `md5sum`.
- Chaque groupe de doublons donne une ligne, par exemple `doublons : a.txt, copie 1.txt, z.txt`.
  - Noms seuls, dans l'ordre alphabétique, séparés par `, `.
  - Les lignes des groupes sont elles aussi triées.
- Avec `-s` : après chaque ligne de groupe, supprimer tous les fichiers du groupe sauf le premier, en affichant `supprime : <nom>`.
- Dernière ligne : `<G> groupe(s) de doublons`. S'il n'y en a aucun, afficher 0 et renvoyer le code 0.
- Sans argument : code 80. Dossier inexistant : code 81.
- Attention aux noms avec des espaces.

### Ex 07 · ranger.sh
Ranger les fichiers par type, et pouvoir annuler le rangement.
`./ex07_ranger.sh dossier` ou `./ex07_ranger.sh -u dossier`
- Fichiers non cachés, traités dans l'ordre alphabétique. Le sous-dossier dépend de l'extension, en minuscules :
  - `jpg`, `jpeg`, `png` vont dans `images/` ;
  - `pdf`, `txt`, `md`, `odt` vont dans `documents/` ;
  - tout le reste va dans `autres/`.
- Pour chaque fichier déplacé :
  - afficher `<nom> -> <sous-dossier>/` ;
  - ajouter au journal `.ranger.log` la ligne `<sous-dossier>/<nom><TAB><nom>`.
- Si le fichier existe déjà dans le sous-dossier :
  - afficher `existe deja : <sous-dossier>/<nom>` ;
  - le fichier ne bouge pas, et le code de retour final sera 1.
- Dernière ligne : `<N> fichier(s) range(s)`.
- Avec `-u` :
  - relire le journal **de la fin au début** et remettre chaque fichier à sa place, en affichant `<sous-dossier>/<nom> -> <nom>` ;
  - supprimer ensuite le journal, puis les sous-dossiers restés vides.
  - Sans journal : afficher `rien a annuler`, code 1.
- Sans argument : code 80. Dossier inexistant : code 81.

### Ex 08 · gros_dossiers.sh
Classer les sous-dossiers par taille, et signaler ceux qui dépassent un seuil.
`./ex08_gros_dossiers.sh [-s seuil_ko] dossier`
- La taille d'un sous-dossier direct est la somme des tailles en octets de tous ses fichiers, sous-dossiers compris.
  - Elle est convertie en Ko par division entière par 1024.
  - N'utilise pas `du`.
- Afficher une ligne `<taille> <nom>` par sous-dossier, de la plus grande taille à la plus petite.
- Si la taille est ≥ au seuil (100 par défaut), la ligne finit par ` !`.
- Code de retour : 2 si au moins un sous-dossier atteint le seuil, 0 sinon.
- Seuil qui n'est pas un entier, ou mauvais arguments : code 80. Dossier inexistant : code 81.

### Ex 09 · rotation.sh
Faire tourner un journal (`f` devient `f.1`, qui devient `f.2`…) en gardant un nombre fixe de copies.
`./ex09_rotation.sh [-k garder] fichier`
- `garder` vaut 3 par défaut et doit être un entier ≥ 1, sinon code 80. Fichier absent : code 81.
- Les étapes de la rotation, dans l'ordre :
  1. supprimer `f.<garder>` ;
  2. renommer chaque `f.<i>` en `f.<i+1>`, **en commençant par le plus grand i** ;
  3. renommer `f` en `f.1` ;
  4. créer un nouveau `f` vide.
- Les trous dans la numérotation sont simplement sautés.
- Afficher `rotation de <f> : <garder> copie(s) gardee(s)`, puis les copies qui existent, de `f.1` à `f.<garder>`.

### Ex 10 · synchro.sh
Synchroniser un dossier vers un autre.
`./ex10_synchro.sh [-n] [-d] source destination` (options dans n'importe quel ordre)
- Fichiers non cachés de la source, traités dans l'ordre alphabétique. Pour chacun :
  - absent de la destination : le copier, afficher `copie : <nom>` ;
  - présent mais plus **ancien** dans la destination : le copier, afficher `maj : <nom>` ;
  - sinon : il compte comme inchangé.
- Les copies conservent la date de modification (`cp -p`).
- Avec `-d` : ensuite, supprimer les fichiers de la destination absents de la source, en affichant `supprime : <nom>`.
- Avec `-n` : simulation. Rien n'est modifié, et chaque ligne commence par `[simulation] `.
- La destination est créée si elle n'existe pas, sauf en simulation.
- Dernière ligne : `copies <a>, maj <b>, inchanges <c>, supprimes <d>`.
- Option inconnue ou mauvais arguments : code 80. Source qui n'est pas un dossier : code 81.
