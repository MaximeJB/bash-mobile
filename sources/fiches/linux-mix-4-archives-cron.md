# Linux · Archives et tâches planifiées — Fiche mix-4

**Notions couvertes :** l'archivage avec `tar` (`-c`, `-t`, `-x`, `-v`, `-f`, `-C`, `--exclude`, `-r`, `--delete`), la compression (`-z` gzip, `-j` bzip2, `-J` xz, `--zstd`) et la reconnaissance automatique à l'extraction ; la planification avec `cron` (`crontab -e`, `-l`, `-r`, installation depuis un fichier, sauvegarde et restauration, les 5 champs, `*`, listes, plages, pas, raccourcis `@daily`, `@reboot`, l'« effet de bord » jour du mois / jour de la semaine, l'environnement réduit des tâches, le `%`). En liant : `find` (`-newer`, `-mtime`, `-delete`), `date`, redirections, tubes, `grep`, `cut`, `ls -t`. Hors cours, expliqués quand ils apparaissent : `tar -k`, `-O`, `-T`, `-d`, `-a`, `zcat`, `zgrep`, `file`, `env -i`, `MAILTO`.

**Paliers :** P1 Rappels ×5 · P2 Progression ×8 · P3 Niveau cours ×8 · P5 Dépassement ×39. Le dépassement représente 65 % de la fiche. Il construit pas à pas ce que fait un vrai service d'exploitation : une sauvegarde automatique, datée, vérifiée, avec rotation, et qu'on sait restaurer.

**Durée estimée :** préparation 15 min, exercices 4 h à 5 h, à découper en 3 ou 4 séances.

**Vérifié sur :** Ubuntu 24.04 (GNU tar 1.35, cron 3.0pl1, bash 5.2, GNU coreutils 9.4, zstd 1.5, xz 5.4), avec un compte non-root `maxime` et le service `cron` actif, en anglais (`C.UTF-8` et `en_US.UTF-8`) puis en français (`fr_FR.UTF-8`). La fiche a été exécutée en entier, dans l'ordre, et chaque résultat attendu vient de cette exécution : à l'ex 39, `cron` a réellement lancé les tâches de test ; l'ex 40 a été rejoué touche par touche dans `vi` ; chaque « Erreur classique » qui cite un message a été provoquée pour de vrai. Pas testé sur un vrai WSL : les ex 16, 27, 41 et 45 dépendent de ta machine ou de la date du jour et donnent une forme.

**Plan :** Mode d'emploi · 0. Préparation · Palier 1 (ex 1 à 5) · Palier 2 (ex 6 à 13) · Palier 3 (ex 14 à 21) · Palier 5 : A. Archives au quotidien (ex 22 à 31) · B. Une crontab maîtrisée (ex 32 à 41) · C. Sauvegardes automatiques (ex 42 à 50) · D. Formats et outils (ex 51 à 55) · E. Le plan de sauvegarde complet (ex 56 à 60) · Mémo · Je sais faire

---

## Mode d'emploi

- **Préparation (section 0) :** tu **copies-colles** 4 blocs gris, numérotés Bloc 1 à Bloc 4, dans l'ordre, sans rien modifier.
- **Exercices :** tu **tapes toi-même** tes commandes. Pour chaque exercice :
  1. lis la **Consigne** ;
  2. cherche la commande et lance-la ;
  3. compare avec le **Résultat attendu**. Il montre ce qui doit apparaître à l'écran et dans les fichiers, jamais la commande.
- **Si tu bloques,** ouvre les aides repliées, dans l'ordre :
  1. **Rappel**, quand il existe : la syntaxe d'une notion qui apparaît pour la première fois ;
  2. **Indice** : une question qui oriente ;
  3. **Solution** : la commande, son explication morceau par morceau, et l'erreur classique.
- **Ta vraie crontab :** les exercices `cron` installent et remplacent **ta** crontab. Si tu en avais déjà une avant cette fiche, sauvegarde-la d'abord : `crontab -l > ~/crontab.avant-mix4`. L'ex 60 supprime celle de la fiche. Aucune tâche de la fiche n'est dangereuse : elles écrivent dans `~/entrainement/mix-4` ou dans `/tmp`.
- **Ordre des fichiers dans une archive :** `tar` range les fichiers d'un dossier dans l'ordre où le disque les donne, qui change d'une machine à l'autre. Les listes d'archives sont donc toujours **triées** dans la fiche.
- **Lignes de crontab :** quand le résultat attendu est la ligne de crontab elle-même, il est replié, puisqu'il donnerait la réponse. Ouvre-le seulement pour comparer, une fois ta ligne installée.
- **Copie-colle autorisé :** quand une consigne contient un bloc gris « Prépare : », c'est une mise en place, pas la réponse.
- **Exercices de prédiction (22, 26, 39) :** la consigne donne les commandes. Écris d'abord ta prédiction, lance, puis ouvre le résultat attendu replié.
- **Messages d'erreur :** ils sont donnés en anglais dans le bloc gris, avec la version française juste en dessous quand elle existe (`crontab` n'est pas traduit). Ton système affiche l'une ou l'autre selon sa langue (bloc 2).
- **Pour sauter à un exercice :** ouvre le `.md` dans l'éditeur de VS Code (pas l'aperçu), puis le panneau **Plan** (« Outline ») de l'explorateur, à gauche : il liste tous les titres.

---

## 0. Préparation (une seule fois, environ 15 min)

### 0.1 Ouvrir un terminal Ubuntu (pas PowerShell)

- Ouvre l'appli **Ubuntu** depuis le menu Démarrer.
- Ou, dans une fenêtre VS Code ouverte depuis Ubuntu (`WSL: Ubuntu` en bas à gauche) : menu **Terminal → Nouveau terminal**.
- Regarde l'**invite**, c'est-à-dire le texte au début de la ligne où tu tapes. Elle doit commencer par `maxime@` et finir par `:~$`. Si elle commence par `PS C:\`, tu es dans PowerShell : aucune commande de cette fiche n'y fonctionnera.

### 0.2 La méthode pour copier-coller un bloc

Rien à coller pour l'instant : voici la méthode, que tu appliqueras aux blocs 1 à 4.

1. **Copier :** dans l'aperçu Markdown de VS Code, sélectionne à la souris **tout** le texte du bloc gris, du premier au dernier caractère, puis `Ctrl+C`.
2. **Coller :** clique dans le terminal, puis clic droit ou `Ctrl+Shift+V` dans l'appli Ubuntu, ou `Ctrl+V` dans le terminal de VS Code. Si Windows prévient que tu colles plusieurs lignes, confirme (« Coller quand même »).
3. **Lancer : appuie sur Entrée.** Le texte collé s'affiche mais **ne s'exécute pas tout seul**.
4. **Comparer** ce qui s'affiche avec « Tu dois voir ».

Si, après Entrée, l'invite devient un simple `> ` et que plus rien ne se passe, il manquait une ligne `EOF` du bloc 3 dans ta sélection. Tape `EOF` puis Entrée, autant de fois que nécessaire, jusqu'à retrouver l'invite normale. Recolle ensuite le bloc 3 en entier.

### 0.3 Bloc 1 — créer le dossier de la fiche

Copie-colle ce bloc, puis Entrée :

```bash
mkdir -p ~/entrainement/mix-4 && cd ~/entrainement/mix-4
pwd
```

Tu dois voir :

```text
/home/maxime/entrainement/mix-4
```

⚠️ Chaque nouveau terminal démarre dans ton dossier personnel `~`. Refais `cd ~/entrainement/mix-4` à chaque fois. Si une commande répond `No such file or directory` à propos d'un fichier de données, c'est presque toujours ça.

### 0.4 Bloc 2 — vérifier les outils et le service cron

Copie-colle ce bloc, puis Entrée :

```bash
for o in tar gzip bzip2 xz zstd file crontab; do command -v $o >/dev/null && echo "$o OK" || echo "$o MANQUANT"; done
pgrep -x cron >/dev/null && echo "cron actif" || echo "cron arrete"
echo "LANG=$LANG"
```

Tu dois voir ceci (seule la ligne `LANG=` peut différer) :

```text
@@PREP:2@@
```

- **Si un outil est `MANQUANT`** : tape `sudo apt update && sudo apt install -y tar gzip bzip2 xz-utils zstd file cron`. Ton mot de passe Linux est demandé, et rien ne s'affiche pendant que tu le tapes : c'est normal. Le programme `xz` est dans le paquet `xz-utils`, et `crontab` dans le paquet `cron`.
- **Si tu vois `cron arrete`** : le service qui lance les tâches planifiées ne tourne pas. Tape `sudo service cron start`, puis recolle le bloc 2. Sans lui, tu peux installer des crontabs (ex 11 à 21), mais rien ne s'exécute à l'heure dite (ex 39).
- **WSL et cron :** Ubuntu sous WSL s'arrête quelques secondes après la fermeture du **dernier** terminal. Les tâches planifiées ne tournent que pendant qu'un terminal Ubuntu (ou VS Code connecté à Ubuntu) est ouvert. Sur un vrai serveur, la machine ne s'arrête pas.
- **Langue :** `LANG=C.UTF-8`, ou une valeur qui commence par `en_`, donne des messages en anglais (cas habituel sous WSL) ; `LANG=fr_FR.UTF-8` donne des messages en français.

### 0.5 Bloc 3 — créer les fichiers de données

Vérifie que ta sélection va jusqu'au **dernier** `EOF`. Copie-colle le bloc, puis Entrée.

```bash
cd ~/entrainement/mix-4 && rm -rf ./* ./.[!.]* && mkdir -p site/css site/images site/.cache docs config bac/totoro sauvegarde bin
cat > site/index.html << 'EOF'
<html>
<body>bienvenue sur la boutique</body>
</html>
EOF
cat > site/css/style.css << 'EOF'
body { color: navy; }
EOF
head -c 2000 /dev/zero > site/images/logo.png
cat > site/.cache/page1.tmp << 'EOF'
cache de la page 1
EOF
cat > site/.cache/page2.tmp << 'EOF'
cache de la page 2
EOF
cat > site/notes.txt << 'EOF'
penser a renouveler le certificat
EOF
cat > docs/rapport.txt << 'EOF'
rapport annuel : chiffre en hausse
EOF
cat > docs/budget.csv << 'EOF'
poste;montant
materiel;1200
formation;800
EOF
cat > docs/photo.jpg << 'EOF'
photo de l'equipe
EOF
cat > config/app.conf << 'EOF'
port=8080
EOF
cat > config/db.conf << 'EOF'
base=clients
EOF
cat > bac/toto1.txt << 'EOF'
fichier temporaire 1
EOF
cat > bac/toto2.log << 'EOF'
fichier temporaire 2
EOF
cat > bac/garder.txt << 'EOF'
a conserver
EOF
cat > sauvegarde/contrat.txt << 'EOF'
contrat de maintenance
EOF
cat > sauvegarde/factures.csv << 'EOF'
numero;montant
f001;150
EOF
cat > bin/rapport_nuit << 'EOF'
#!/bin/bash
echo "rapport de nuit genere"
EOF
chmod u+x bin/rapport_nuit
for i in $(seq 1 3000); do echo "ligne $i : traitement termine sans erreur"; done > journal.log
```

Tu dois voir : le terminal réaffiche les lignes collées (parfois avec `> ` devant), puis l'invite revient, **sans aucun message**.

Ce que contiennent ces fichiers (la première ligne du bloc vide le dossier `mix-4` : tu peux le recoller à tout moment pour repartir de zéro) :

- `site/` : un petit site web, avec un dossier **caché** `.cache` plein de fichiers temporaires qu'on ne veut pas sauvegarder.
- `docs/` : trois documents à archiver.
- `config/` : deux fichiers de configuration.
- `bac/` : un bac à sable pour un nettoyage automatique : deux fichiers qui commencent par `toto`, un fichier à garder, et un **dossier** `totoro` qui ne doit pas être touché.
- `sauvegarde/` : le dossier à sauvegarder automatiquement (exercices de la planification).
- `bin/rapport_nuit` : un petit script, déjà exécutable.
- `journal.log` : un gros journal de 3 000 lignes très répétitives, idéal pour comparer les compressions. La boucle `for` qui le crée vient du cours de programmation Bash.

### 0.6 Bloc 4 — vérifier que tout est en place

Copie-colle ce bloc, puis Entrée :

```bash
find site docs config bac sauvegarde bin -type f | sort
wc -l journal.log
wc -c journal.log docs/budget.csv
```

Tu dois voir :

```text
bac/garder.txt
bac/toto1.txt
bac/toto2.log
bin/rapport_nuit
config/app.conf
config/db.conf
docs/budget.csv
docs/photo.jpg
docs/rapport.txt
sauvegarde/contrat.txt
sauvegarde/factures.csv
site/.cache/page1.tmp
site/.cache/page2.tmp
site/css/style.css
site/images/logo.png
site/index.html
site/notes.txt
3000 journal.log
130893 journal.log
    42 docs/budget.csv
130935 total
```

- Ce qui compte : la liste des 17 fichiers, les 3 000 lignes et les **tailles** du journal et de `budget.csv`.
- Une taille différente veut dire que le collage a été abîmé ou fait depuis Windows : recolle le bloc 3.

---

## Palier 1 — Rappels (ex 1 à 5)

Une commande à retrouver par exercice : créer, lister, extraire une archive, compresser, regarder sa crontab.

### Ex 1 · P1 · Mettre un dossier en archive

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Crée l'archive **non compressée** `docs.tar` qui contient le dossier `docs`, puis affiche les informations de ce fichier en format long.

**Résultat attendu :** la date et l'heure seront les tiennes.

```text
-rw-r--r-- 1 maxime maxime 10240 Dec  2 13:24 docs.tar
```

<details><summary>Rappel</summary>

**Rappel · `tar`** — `tar` regroupe des fichiers et dossiers dans un seul fichier, l'archive, en gardant leurs informations (droits, dates). Trois actions : `-c` crée, `-t` liste, `-x` extrait. `-f nom` donne le nom de l'archive : **toujours** suivi du nom. `-v` détaille ce qui est fait. Format : `tar -c -f archive.tar dossier fichier`.

Exemple d'une autre forme : `tar -cvf scripts.tar ~/scripts` archive un dossier en affichant chaque fichier ajouté.

</details>

<details><summary>Indice</summary>

Quelle lettre crée l'archive, et laquelle introduit son nom ? Dans quel ordre les écrire si on les colle ensemble ?

</details>

<details><summary>Solution</summary>

```bash
tar -cf docs.tar docs
ls -l docs.tar
```

**Décomposition**

- `-c` : créer ; `-f docs.tar` : le nom de l'archive, juste après `f`.
- `docs` : ce qu'on archive, le dossier et tout son contenu.
- `10240` octets : `tar` travaille par blocs de 512 octets et complète l'archive jusqu'à 10 240 octets. Pour trois petits fichiers, c'est beaucoup : sans compression, une archive n'est pas plus petite que ses fichiers.

**Erreur classique**

- Inverser l'archive et la source, `tar -cf docs docs.tar` : `tar` veut créer une archive nommée `docs`. Ici, c'est un dossier, d'où `tar: docs: Cannot open: Is a directory`. Si `docs` était un **fichier**, `tar` l'écraserait sans prévenir.

</details>

### Ex 2 · P1 · Ce que contient l'archive

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Affiche la liste triée des fichiers et dossiers contenus dans `docs.tar`, sans rien extraire.

**Résultat attendu :**

```text
docs/
docs/budget.csv
docs/photo.jpg
docs/rapport.txt
```

<details><summary>Indice</summary>

Quelle action liste au lieu de créer ? Et pourquoi trier ?

</details>

<details><summary>Solution</summary>

```bash
tar -tf docs.tar | sort
```

**Décomposition**

- `-t` : liste le contenu ; `-f docs.tar` : de cette archive.
- Les dossiers finissent par `/`.
- `| sort` : l'ordre de rangement dans l'archive dépend du disque où elle a été créée.

**Erreur classique**

- `tar -tf` sans nom d'archive : `tar: option requires an argument -- 'f'`. La lettre `f` attend **toujours** un nom juste après elle.

**Pour aller plus loin**

- `tar -tvf docs.tar` affiche le format long, avec droits, propriétaire, taille et date de chaque fichier.

</details>

### Ex 3 · P1 · Restaurer une archive ailleurs

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Crée le dossier `restauration`, puis extrais `docs.tar` **dans** ce dossier, sans te déplacer. Affiche enfin, triée, l'arborescence de `restauration`.

**Résultat attendu :**

```text
restauration
restauration/docs
restauration/docs/budget.csv
restauration/docs/photo.jpg
restauration/docs/rapport.txt
```

<details><summary>Rappel</summary>

**Rappel · choisir le dossier** — `-C dossier` fait travailler `tar` dans `dossier` : à l'extraction, c'est la destination, qui **doit exister**. À la création, c'est le dossier où `tar` va chercher les fichiers à archiver.

Exemple d'une autre forme : `tar -xvf sauvegarde.tar -C /tmp` extrait dans `/tmp` en affichant chaque fichier.

</details>

<details><summary>Indice</summary>

Quelle action extrait, et quelle option désigne le dossier de destination ?

</details>

<details><summary>Solution</summary>

```bash
mkdir -p restauration
tar -xf docs.tar -C restauration
find restauration | sort
```

**Décomposition**

- `-x` : extrait ; `-C restauration` : dans ce dossier.
- L'archive contient `docs/budget.csv`, donc on obtient `restauration/docs/budget.csv` : le chemin rangé dans l'archive est recréé sous la destination.

**Erreur classique**

- Oublier `mkdir` : `tar: restauration: Cannot open: No such file or directory`. `-C` ne crée pas la destination.

</details>

### Ex 4 · P1 · Une archive compressée

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Crée l'archive **compressée avec gzip** `journal.tar.gz` qui contient `journal.log`, puis liste son contenu.

**Résultat attendu :**

```text
journal.log
```

<details><summary>Rappel</summary>

**Rappel · compresser** — Une lettre de plus choisit l'algorithme : `-z` gzip (`.tar.gz`), `-j` bzip2 (`.tar.bz2`), `-J` xz (`.tar.xz`), `--zstd` zstd (`.tar.zst`). Le suffixe du nom n'est qu'une convention, mais le cours recommande fortement de l'écrire.

Exemple d'une autre forme : `tar -cjf photos.tar.bz2 photos` crée une archive compressée avec bzip2.

</details>

<details><summary>Indice</summary>

Quelle lettre, ajoutée à la création, choisit gzip ? Et pour lister, faut-il la remettre ?

</details>

<details><summary>Solution</summary>

```bash
tar -czf journal.tar.gz journal.log
tar -tzf journal.tar.gz
```

**Décomposition**

- `-z` : passe l'archive dans `gzip`.
- `tar -tzf` : liste ; le `-z` dit de décompresser à la lecture.
- `journal.log` fait 130 Ko ; l'archive compressée, quelques Ko seulement, parce que le texte est très répétitif.

**Exactitude**

- Le cours dit que GNU tar « reconnaît automatiquement l'algorithme » pour lister et extraire : `tar -tf journal.tar.gz` marche aussi. Mais à la **création**, `tar` n'ajoute aucune compression tant qu'on ne la demande pas.

**Erreur classique**

- `tar -cf journal.tar.gz journal.log` sans `-z` : le fichier s'appelle `.tar.gz`, mais il n'est pas compressé. L'ex 52 apprend à le détecter.

</details>

### Ex 5 · P1 · Tes tâches planifiées

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Affiche ta **crontab**, la liste de tes tâches planifiées.

**Résultat attendu :** si tu n'as encore jamais planifié de tâche :

```text
no crontab for maxime
```

Ce message n'est pas traduit, même sur un système en français.

<details><summary>Rappel</summary>

**Rappel · `crontab`** — Chaque utilisateur a sa propre crontab. `crontab -l` l'affiche (« list »), `crontab -e` l'ouvre dans un éditeur (« edit »), `crontab -r` la **supprime sans confirmation** (« remove »). `crontab fichier` remplace ta crontab par le contenu de `fichier`.

Exemple d'une autre forme : `crontab -l > ~/crontab.bak` sauvegarde ta crontab dans un fichier.

</details>

<details><summary>Indice</summary>

Quelle option, ajoutée à la commande qui gère les tâches planifiées, veut dire « lister » ?

</details>

<details><summary>Solution</summary>

```bash
crontab -l
```

**Décomposition**

- `-l` : affiche la crontab de l'utilisateur courant.
- Le message dit simplement qu'elle est vide.

**Exactitude**

- Le cours avertit que `r` et `e` sont voisins sur le clavier. C'est d'autant plus vrai qu'en QWERTY comme en AZERTY, ils sont **côte à côte**, et que `crontab -r` ne demande aucune confirmation.

**Erreur classique**

- `crontab` seul, sans option : la commande attend une crontab sur son entrée standard. `Ctrl+C` pour sortir **sans** valider ; `Ctrl+D` installerait une crontab vide.

</details>

---

## Palier 2 — Progression (ex 6 à 13)

Combiner : compter, extraire un seul fichier, comparer les compressions, exclure, et faire ses premières lignes de crontab.

### Ex 6 · P2 · Combien d'éléments dans l'archive ?

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Affiche le **nombre** d'éléments (fichiers et dossiers) contenus dans `docs.tar`.

**Résultat attendu :**

```text
4
```

<details><summary>Indice</summary>

La liste de l'archive a une ligne par élément. Quel filtre compte les lignes ?

</details>

<details><summary>Solution</summary>

```bash
tar -tf docs.tar | wc -l
```

**Décomposition**

- `tar -tf docs.tar` : une ligne par élément, dossier `docs/` compris.
- `wc -l` : 4 lignes, donc 3 fichiers et 1 dossier.

**Erreur classique**

- Compter avec `tar -tvf` : même nombre de lignes, mais on croit souvent que le format long ajoute un en-tête. Ce n'est pas le cas.

</details>

### Ex 7 · P2 · Récupérer un seul fichier

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Un collègue a abîmé son budget. Extrais **seulement** `docs/budget.csv` de `docs.tar`, dans un nouveau dossier `un_seul`, puis affiche les fichiers présents dans `un_seul`.

**Résultat attendu :**

```text
un_seul/docs/budget.csv
```

<details><summary>Indice</summary>

Après le nom de l'archive, que peut-on écrire pour limiter l'extraction ? Sous quel nom exact le fichier est-il rangé (ex 2) ?

</details>

<details><summary>Solution</summary>

```bash
mkdir -p un_seul
tar -xf docs.tar -C un_seul docs/budget.csv
find un_seul -type f
```

**Décomposition**

- `docs/budget.csv` : le nom **tel qu'il est rangé** dans l'archive.
- Seul ce fichier est extrait, avec son dossier parent `docs`.
- Usage réel : c'est le geste le plus fréquent avec une sauvegarde, rendre un fichier précis.

**Erreur classique**

- Demander `budget.csv` tout court : `tar: budget.csv: Not found in archive`, puis `tar: Exiting with failure status due to previous errors`.

</details>

### Ex 8 · P2 · Trois compressions, laquelle gagne ?

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Crée trois archives de `journal.log` : `j.tar.gz` (gzip), `j.tar.bz2` (bzip2) et `j.tar.xz` (xz). Affiche ensuite leurs noms **classés de la plus grosse à la plus petite**.

**Résultat attendu :**

```text
j.tar.gz  j.tar.bz2  j.tar.xz
```

<details><summary>Indice</summary>

Quelle lettre pour chaque algorithme ? Et quelle option de l'affichage des fichiers les trie par taille ?

</details>

<details><summary>Solution</summary>

```bash
tar -czf j.tar.gz journal.log
tar -cjf j.tar.bz2 journal.log
tar -cJf j.tar.xz journal.log
ls -S j.tar.*
```

**Décomposition**

- `-z`, `-j`, `-J` : gzip, bzip2, xz.
- `ls -S` (hors cours) : trie par taille, la plus grosse d'abord.
- Ici, xz compresse le mieux, gzip le moins bien, comme dans le tableau du cours (« taux de compression » : moyen pour gzip, bon pour bzip2, très bon pour xz).

**Exactitude**

- Le tableau du cours a raison sur les tendances, mais elles dépendent des données : sur un texte aussi répétitif, les écarts sont énormes ; sur des photos déjà compressées, aucun algorithme ne gagne grand-chose.

**Erreur classique**

- `-j` et `-J` confondus : `-j` est bzip2, `-J` majuscule est xz. Le nom de fichier ne corrige rien : `tar -cjf j.tar.xz` crée du bzip2 nommé `.xz`.

</details>

### Ex 9 · P2 · Archiver le contenu d'un dossier, sans le dossier

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Crée `config.tar` qui contient les fichiers **du** dossier `config`, mais sans que le nom `config/` apparaisse dans les chemins rangés. Affiche ensuite la liste triée.

**Résultat attendu :**

```text
./
./app.conf
./db.conf
```

<details><summary>Indice</summary>

Quelle option fait travailler l'archiveur **dans** un dossier avant d'archiver ? Et quel nom désigne alors « tout ce qui est ici » ?

</details>

<details><summary>Solution</summary>

```bash
tar -cf config.tar -C config .
tar -tf config.tar | sort
```

**Décomposition**

- `-C config` : `tar` se place dans `config` avant d'archiver.
- `.` : tout ce qui s'y trouve. Les chemins commencent par `./`.
- Usage réel : on pourra extraire ces fichiers directement dans un autre dossier de configuration, sans sous-dossier en trop.

**Erreur classique**

- `tar -cf config.tar config/*` : marche aussi, mais les chemins gardent `config/`, et les fichiers cachés de `config` sont oubliés (le `*` du shell ne les prend pas).

</details>

### Ex 10 · P2 · Sauvegarder un site sans son cache

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Crée `site.tar.gz` (gzip), qui contient le dossier `site` **sans** son dossier `.cache`. Affiche ensuite la liste triée de l'archive.

**Résultat attendu :**

```text
site/
site/css/
site/css/style.css
site/images/
site/images/logo.png
site/index.html
site/notes.txt
```

<details><summary>Rappel</summary>

**Rappel · exclure** — `--exclude='motif'` écarte de l'archive tout ce dont le nom correspond au motif, à n'importe quelle profondeur. On peut répéter l'option. Les apostrophes empêchent le shell d'interpréter le motif.

Exemple d'une autre forme : `tar -czf projet.tar.gz --exclude='*.o' projet` archive un projet sans ses fichiers compilés.

</details>

<details><summary>Indice</summary>

Quelle option écarte un nom de l'archive ? Où l'écrire par rapport au dossier à archiver ?

</details>

<details><summary>Solution</summary>

```bash
tar -czf site.tar.gz --exclude='.cache' site
tar -tzf site.tar.gz | sort
```

**Décomposition**

- `--exclude='.cache'` : le dossier `.cache` et tout son contenu sont écartés.
- Les autres fichiers, cachés ou non, restent.
- Usage réel : caches, fichiers temporaires, `node_modules`, dossiers de compilation : ce qui se recrée tout seul n'a rien à faire dans une sauvegarde.

**Erreur classique**

- Placer `--exclude` **après** le dossier : l'archive est créée **avec** le cache, et `tar` prévient : `tar: --exclude ‘.cache’ has no effect`. Écris les exclusions avant ce qu'on archive.

</details>

### Ex 11 · P2 · Ta première tâche planifiée

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Crée le fichier `ma_crontab` contenant **une** ligne qui ajoute la date au fichier `/home/maxime/entrainement/mix-4/date.log` **tous les jours à 7 h 30**. Installe ce fichier comme ta crontab, puis affiche ta crontab.

**Résultat attendu :** replié ci-dessous, car il montre la ligne à écrire. Ouvre-le pour comparer, une fois ta ligne installée.

<details><summary>Résultat attendu</summary>

```text
@@OUT@@
```

</details>

<details><summary>Rappel</summary>

**Rappel · une ligne de crontab** — Cinq champs de temps, puis la commande : `minute heure jour_du_mois mois jour_de_la_semaine commande`. Minutes 0-59, heures 0-23, jours 1-31, mois 1-12, jours de la semaine 0-7 (0 et 7 = dimanche). `*` veut dire « toutes les valeurs ».

Exemple d'une autre forme : `0 12 * * 1 commande` lance `commande` tous les lundis à midi.

</details>

<details><summary>Indice</summary>

Dans quel ordre écrire la minute et l'heure ? Quels champs restent à `*` ? Et pourquoi un chemin complet pour le fichier journal ?

</details>

<details><summary>Solution</summary>

```bash
echo '30 7 * * * date >> /home/maxime/entrainement/mix-4/date.log' > ma_crontab
crontab ma_crontab
crontab -l
```

**Décomposition**

- `30 7` : minute 30, heure 7. La minute vient **en premier**.
- `* * *` : tous les jours du mois, tous les mois, tous les jours de la semaine.
- `date >> /home/maxime/entrainement/mix-4/date.log` : la commande, avec un chemin **complet**, car une tâche planifiée ne démarre pas dans ton dossier de travail.
- `crontab ma_crontab` : remplace toute ta crontab par ce fichier.

**Erreur classique**

- `7 30 * * *` : heure et minute inversées. La ligne est refusée (`bad hour`, il n'y a pas de 30e heure), ou, avec d'autres valeurs, acceptée avec un sens différent de celui voulu.

</details>

### Ex 12 · P2 · Mettre ses tâches planifiées à l'abri

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Enregistre ta crontab actuelle dans le fichier `crontab.bak`, puis affiche ce fichier.

**Résultat attendu :**

- Contenu de `crontab.bak` :

```text
@@OUT@@
```

<details><summary>Indice</summary>

La commande qui affiche la crontab écrit sur sa sortie standard. Comment rediriger cette sortie dans un fichier ?

</details>

<details><summary>Solution</summary>

```bash
crontab -l > crontab.bak
cat crontab.bak
```

**Décomposition**

- `crontab -l` : affiche la crontab.
- `> crontab.bak` : dans un fichier. C'est la sauvegarde que le cours **recommande** avant toute modification.

**Erreur classique**

- Faire la sauvegarde **après** un `crontab -r` accidentel : `crontab -l` ne renvoie plus que `no crontab for maxime`, et le fichier de sauvegarde est vide.

</details>

### Ex 13 · P2 · Le geste qui sauve après une suppression malheureuse

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Supprime ta crontab, constate qu'elle a disparu, puis **restaure-la** à partir de `crontab.bak`, et affiche-la.

**Résultat attendu :**

```text
@@OUT@@
```

<details><summary>Indice</summary>

Quelle option supprime ? Et comment installer une crontab à partir d'un fichier (ex 11) ?

</details>

<details><summary>Solution</summary>

```bash
crontab -r
crontab -l
crontab crontab.bak
crontab -l
```

**Décomposition**

- `crontab -r` : supprime, sans question.
- `crontab -l` : `no crontab for maxime`.
- `crontab crontab.bak` : réinstalle. Le cours donne aussi `crontab < crontab.bak`, qui fait la même chose par l'entrée standard.

**Erreur classique**

- Taper `crontab -r` en voulant `crontab -e` : sans sauvegarde, toutes les tâches sont perdues. D'où le réflexe de l'ex 12 **avant** chaque modification.

</details>

---

## Palier 3 — Niveau cours (ex 14 à 21)

Les questions de l'exercice « Travaux asynchrones » du cours, et les manipulations d'archives de son support.

### Ex 14 · P3 · Toutes les deux minutes, en heures de bureau

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Écris dans le fichier `taches.cron` la ligne de crontab qui ajoute la phrase `ca marche le <date>` au fichier `/tmp/test.log`, **toutes les 2 minutes**, entre 8 h et 12 h et entre 13 h et 18 h, **du lundi au vendredi**. La date doit être calculée au moment de l'exécution. Installe le fichier, puis affiche ta crontab.

**Résultat attendu :** replié ci-dessous, car il montre la ligne à écrire. Ouvre-le pour comparer, une fois ta ligne installée.

<details><summary>Résultat attendu</summary>

```text
@@OUT@@
```

</details>

<details><summary>Rappel</summary>

**Rappel · listes, plages et pas** — Dans un champ : `1,10` = la 1re et la 10e ; `1-10` = de 1 à 10 ; `*/10` = toutes les 10 ; on peut combiner : `1-5,10-15`, `8-18/2`.

Exemple d'une autre forme : `0 9-17/2 * * *` lance une tâche à 9 h, 11 h, 13 h, 15 h et 17 h.

</details>

<details><summary>Indice</summary>

Quelles plages d'heures couvrent « de 8 h à 12 h » si la dernière exécution doit avoir lieu avant midi ? Comment empêcher le shell de calculer `$(date)` au moment où tu écris le fichier ?

</details>

<details><summary>Solution</summary>

```bash
echo '*/2 8-11,13-17 * * 1-5 echo "ca marche le $(date)" >> /tmp/test.log' > taches.cron
crontab taches.cron
crontab -l
```

**Décomposition**

- `*/2` : minutes 0, 2, 4, jusqu'à 58.
- `8-11,13-17` : de 8 h 00 à 11 h 58, puis de 13 h 00 à 17 h 58. Pour inclure **pile** 12 h 00 et 18 h 00, il faudrait une seconde ligne `0 12,18 * * 1-5`.
- `1-5` : du lundi (1) au vendredi (5).
- Les apostrophes autour de toute la ligne : `$(date)` arrive tel quel dans le fichier, et c'est `cron` qui le fera calculer à chaque exécution.

**Erreur classique**

- Écrire la ligne entre guillemets doubles : le shell remplace `$(date)` **tout de suite**, et la crontab contient pour toujours la date du jour où tu l'as écrite.

</details>

### Ex 15 · P3 · Un nettoyage automatique, testé avant d'être planifié

**Dossier :** `~/entrainement/mix-4`

**Consigne :** On veut supprimer, **le lundi, toutes les 5 minutes**, les fichiers ordinaires du dossier `bac` dont le nom commence par `toto`, sans toucher au dossier `bac/totoro`. D'abord, **teste** la recherche sans rien supprimer : affiche ce qui serait supprimé. Ensuite, ajoute la ligne de crontab à `taches.cron`, installe le fichier et affiche ta crontab.

**Résultat attendu :** replié ci-dessous, car il montre la ligne à écrire. Ouvre-le pour comparer, une fois ta ligne installée.

<details><summary>Résultat attendu</summary>

```text
@@OUT@@
```

</details>

<details><summary>Indice</summary>

La répétition générale de la fiche mix-1 (ex 50) : la même recherche, une fois sans action, une fois avec la suppression. Quels critères écartent le dossier `totoro` et les sous-dossiers ? Et dans la crontab, pourquoi un chemin complet ?

</details>

<details><summary>Solution</summary>

```bash
find /home/maxime/entrainement/mix-4/bac -maxdepth 1 -type f -name 'toto*' | sort
echo "*/5 * * * 1 find /home/maxime/entrainement/mix-4/bac -maxdepth 1 -type f -name 'toto*' -delete" >> taches.cron
crontab taches.cron
crontab -l
```

**Décomposition**

- `-maxdepth 1 -type f -name 'toto*'` : seulement les fichiers ordinaires directement dans `bac`. `totoro` est un dossier, il est écarté.
- La ligne de crontab reprend **exactement** la même recherche, avec `-delete` en dernier.
- `>> taches.cron` : on **ajoute** à la ligne de l'ex 14.
- `*/5 * * * 1` : toutes les 5 minutes, toute la journée, le lundi.

**Exactitude**

- L'énoncé du cours parle de nettoyer « votre répertoire de connexion ». La fiche le fait dans un bac à sable : une erreur de motif dans une tâche de suppression automatique, dans ton vrai dossier personnel, ne pardonne pas.

**Erreur classique**

- Écrire `find bac` dans la crontab, avec un chemin relatif : `cron` lance les tâches depuis ton dossier personnel (ex 39), pas depuis `mix-4`. `find` répond `find: ‘bac’: No such file or directory`, et rien n'est jamais nettoyé.

</details>

### Ex 16 · P3 · La mémoire libre, toutes les quinze minutes

**Dossier :** `~/entrainement/mix-4`

**Consigne :** On veut ajouter au fichier `/tmp/memoire.log` la valeur de la ligne `MemFree` de `/proc/meminfo` (nombre et unité seulement, par exemple `502288 kB`), toutes les 15 minutes entre 8 h et 19 h 45. Teste d'abord la commande dans le terminal. Puis ajoute la ligne de crontab à `taches.cron`, installe et affiche ta crontab.

**Résultat attendu :**

- À l'écran, le test affiche une valeur qui dépend de ta machine, de cette forme :

```text
502288 kB
```

- Puis ta crontab contient trois lignes. La dernière est repliée ci-dessous, car c'est la ligne à écrire : ouvre-la pour comparer, une fois ta ligne installée.

<details><summary>Résultat attendu</summary>

```text
*/15 8-19 * * * grep MemFree /proc/meminfo | tr -s ' ' | cut -d' ' -f2,3 >> /tmp/memoire.log
```

</details>

<details><summary>Rappel</summary>

**Rappel · comprimer les espaces** — `tr -s` suivi d'un espace entre apostrophes (vu dans un exemple du cours de programmation Bash) remplace chaque suite d'espaces par **un seul** espace. Après lui, `cut -d' '` retrouve des champs propres.

Exemple d'une autre forme : `echo "nom    prenom" | tr -s ' ' ';'` comprime les espaces **et** les remplace par `;`, et affiche `nom;prenom`.

</details>

<details><summary>Indice</summary>

La ligne `MemFree:` contient plusieurs espaces d'alignement. Que faut-il faire avant de découper ? Et quelle plage d'heures avec un pas de 15 minutes s'arrête à 19 h 45 ?

</details>

<details><summary>Solution</summary>

```bash
grep MemFree /proc/meminfo | tr -s ' ' | cut -d' ' -f2,3
echo "*/15 8-19 * * * grep MemFree /proc/meminfo | tr -s ' ' | cut -d' ' -f2,3 >> /tmp/memoire.log" >> taches.cron
crontab taches.cron
crontab -l
```

**Décomposition**

- `grep MemFree` : la ligne `MemFree:      502288 kB`.
- `tr -s ' '` : `MemFree: 502288 kB` ; `cut -d' ' -f2,3` : `502288 kB`.
- `*/15 8-19` : 8 h 00, 8 h 15, et ainsi de suite jusqu'à 19 h 45.
- Tester la commande seule **avant** de la planifier : une erreur se voit tout de suite, au lieu de se perdre la nuit.

**Erreur classique**

- `cut -d' ' -f2` sans `tr -s` : à cause des espaces d'alignement, le 2e champ est **vide**.

</details>

### Ex 17 · P3 · Minutes impaires, jours pairs

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Ajoute à `taches.cron` la ligne qui ajoute la sortie de `ip n` (la table des voisins réseau) à `/tmp/arp.log`, aux **minutes impaires**, de 10 h à 17 h, les **jours pairs** du mois. Installe et affiche seulement la **dernière** ligne de ta crontab.

**Résultat attendu :** replié ci-dessous, car il montre la ligne à écrire. Ouvre-le pour comparer, une fois ta ligne installée.

<details><summary>Résultat attendu</summary>

```text
@@OUT@@
```

</details>

<details><summary>Indice</summary>

Le pas `/2` part du **début** de la plage. Quelle plage de minutes commence par une minute impaire ? Et quel premier jour faut-il pour que les jours soient pairs ?

</details>

<details><summary>Solution</summary>

```bash
echo '1-59/2 10-16 2-30/2 * * ip n >> /tmp/arp.log' >> taches.cron
crontab taches.cron
crontab -l | tail -n 1
```

**Décomposition**

- `1-59/2` : 1, 3, 5, jusqu'à 59, les minutes impaires.
- `10-16` : de 10 h 01 à 16 h 59, donc « jusqu'à 17 h ». Avec `10-17`, la dernière exécution serait à 17 h 59.
- `2-30/2` : les jours 2, 4, jusqu'à 30.
- `ip` est rangé dans `/usr/bin`, que `cron` connaît (vérifie avec `command -v ip`). Sinon, il faudrait son chemin complet.

**Erreur classique**

- `*/2` dans le champ des jours : `*` vaut ici `1-31`, donc le pas part de 1, et la tâche tourne les jours **impairs**. Le même piège donne les minutes **paires** avec `*/2` dans le champ des minutes.

</details>

### Ex 18 · P3 · Le dimanche soir, en janvier et en juillet

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Le tableau du cours donne une sauvegarde à 23 h 30, **tous les dimanches** de **janvier et juillet**. Ajoute à `taches.cron` la ligne correspondante, qui lance le script `/home/maxime/entrainement/mix-4/bin/rapport_nuit`. Installe et affiche seulement la dernière ligne.

**Résultat attendu :** replié ci-dessous, car il montre la ligne à écrire. Ouvre-le pour comparer, une fois ta ligne installée.

<details><summary>Résultat attendu</summary>

```text
@@OUT@@
```

</details>

<details><summary>Indice</summary>

Quel numéro pour dimanche, quels numéros pour janvier et juillet, et quel séparateur pour une liste ? Quel champ reste à `*` ?

</details>

<details><summary>Solution</summary>

```bash
echo '30 23 * 1,7 0 /home/maxime/entrainement/mix-4/bin/rapport_nuit' >> taches.cron
crontab taches.cron
crontab -l | tail -n 1
```

**Décomposition**

- `30 23` : 23 h 30.
- `*` : le jour du mois n'est pas imposé.
- `1,7` : janvier et juillet ; `0` : dimanche (`7` marche aussi).

**Exactitude**

- Le tableau du cours écrit `./script.sh`. Dans une crontab, un chemin relatif est relatif au dossier personnel, pas à l'endroit où l'on a écrit la crontab : un chemin **complet** évite toute surprise.

**Erreur classique**

- Remplir aussi le jour du mois, `30 23 24-30 1,7 0` : voir l'ex 36, la tâche tournerait du 24 au 30 **et** tous les dimanches.

</details>

### Ex 19 · P3 · Les raccourcis de cron

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Ajoute à `taches.cron` deux lignes : l'une lance `rapport_nuit` (chemin complet) **une fois par jour, à minuit**, en utilisant le **raccourci** prévu pour ça ; l'autre le lance **au démarrage** de la machine. Installe et affiche les 2 dernières lignes de ta crontab.

**Résultat attendu :** replié ci-dessous, car il montre la ligne à écrire. Ouvre-le pour comparer, une fois ta ligne installée.

<details><summary>Résultat attendu</summary>

```text
@@OUT@@
```

</details>

<details><summary>Indice</summary>

Le cours donne cinq raccourcis qui commencent par `@`. Lesquels remplacent `0 0 * * *` et « au démarrage » ?

</details>

<details><summary>Solution</summary>

```bash
echo '@daily /home/maxime/entrainement/mix-4/bin/rapport_nuit' >> taches.cron
echo '@reboot /home/maxime/entrainement/mix-4/bin/rapport_nuit' >> taches.cron
crontab taches.cron
crontab -l | tail -n 2
```

**Décomposition**

- `@daily` : équivaut à `0 0 * * *`. Existent aussi `@weekly` (`0 0 * * 0`), `@monthly` (`0 0 1 * *`), `@yearly` (`0 0 1 1 *`).
- `@reboot` : une fois, au démarrage du service `cron`.

**Exactitude**

- Le cours précise que ces raccourcis ne sont pas disponibles partout. Sous WSL, `@reboot` se déclenche quand Ubuntu démarre, c'est-à-dire à l'ouverture du **premier** terminal après un arrêt, pas au démarrage de Windows.

**Erreur classique**

- `@daily 0 0 * * * commande` : le raccourci **remplace** les cinq champs. `cron` prend `0` pour la commande, et la tâche échoue chaque nuit.

</details>

### Ex 20 · P3 · L'archive de l'exemple du cours

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Comme dans l'exemple du cours, crée une archive compressée **avec bzip2** du dossier `site`, nommée `site.tar.bz2`. Puis affiche le nombre d'éléments qu'elle contient, en la listant **sans préciser** l'algorithme.

**Résultat attendu :**

```text
10
```

<details><summary>Indice</summary>

Quelle lettre pour bzip2 ? Et pour lister, le cours dit que GNU tar sait reconnaître seul la compression : quelle option peux-tu omettre ?

</details>

<details><summary>Solution</summary>

```bash
tar -cjf site.tar.bz2 site
tar -tf site.tar.bz2 | wc -l
```

**Décomposition**

- `-j` : bzip2, à la création, obligatoire.
- `tar -tf` sans `-j` : `tar` reconnaît la compression en lisant le début du fichier.
- 10 éléments : cette fois, le dossier `.cache` et ses deux fichiers sont dedans.

**Exactitude**

- L'exemple du cours ajoute `-v` (`tar -cjvf`) : utile pour suivre, mais dans une tâche planifiée, cette liste remplit le journal pour rien.

**Erreur classique**

- `tar -cfj site.tar.bz2 site` : `f` doit être **la dernière** lettre du groupe, car le mot suivant est le nom de l'archive. Ici, l'archive s'appellerait `j` (même piège qu'à l'ex 22).

</details>

### Ex 21 · P3 · Ajouter et retirer un fichier d'une archive

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Dans `docs.tar` (non compressée), **ajoute** `config/app.conf`, puis **retire** `docs/photo.jpg`. Affiche enfin la liste triée de l'archive.

**Résultat attendu :**

```text
config/app.conf
docs/
docs/budget.csv
docs/rapport.txt
```

<details><summary>Indice</summary>

Quelle option ajoute à la fin d'une archive ? Quelle option longue supprime un membre ? Pourquoi l'archive ne doit-elle pas être compressée ?

</details>

<details><summary>Solution</summary>

```bash
tar -rf docs.tar config/app.conf
tar --delete -f docs.tar docs/photo.jpg
tar -tf docs.tar | sort
```

**Décomposition**

- `-r` : ajoute à la fin de l'archive.
- `--delete` : retire un membre, désigné par son nom exact dans l'archive.
- Les deux ne marchent que sur une archive **non compressée** : `tar` doit pouvoir réécrire le fichier sur place.

**Erreur classique**

- Sur une archive compressée : `tar -rf journal.tar.gz x` répond `tar: Cannot update compressed archives`. Il faut décompresser, modifier, recompresser.

</details>

---

## Palier 5 — Dépassement · A. Archives au quotidien (ex 22 à 31)

Les pièges qui font une sauvegarde inutilisable, et les gestes qui la rendent fiable : vérifier, restaurer un seul fichier, ne rien écraser, garder les droits, ne sauvegarder que ce qui a changé.

### Ex 22 · P5 · Une lettre mal placée

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Lance ces commandes, mais **avant**, écris ta prédiction : quel fichier `tar` va-t-il créer ?

```bash
tar -cfv essai.tar docs
ls v essai.tar
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
tar: essai.tar: Cannot stat: No such file or directory
tar: Exiting with failure status due to previous errors
ls: cannot access 'essai.tar': No such file or directory
v
```

En français : @@FR@@

</details>

<details><summary>Indice</summary>

`f` prend toujours **le mot qui le suit** comme nom d'archive. Dans `-cfv`, qu'est-ce qui suit `f` ?

</details>

<details><summary>Solution</summary>

`tar` a lu `-c -f v` : l'archive s'appelle `v`, et `essai.tar` et `docs` sont les choses à archiver. `essai.tar` n'existe pas, d'où l'erreur. Pour réparer :

```bash
rm v
tar -cvf essai.tar docs
```

**Décomposition**

- Dans un groupe de lettres, `f` doit être en **dernier** : `-cvf essai.tar`.
- L'archive `v` contient quand même `docs` : `tar` archive ce qu'il trouve et signale le reste.

**Exactitude**

- Le cours dit que dans les « anciennes distributions », il faut séparer `-f` ou le mettre en dernier. En réalité, c'est vrai **partout**, aujourd'hui encore : c'est la règle de toutes les options qui prennent une valeur.

**Erreur classique**

- Ne pas remarquer le message et croire la sauvegarde faite : `essai.tar` n'existe pas. Après une sauvegarde, vérifie toujours l'archive (ex 24).

</details>

### Ex 23 · P5 · Un chemin absolu dans l'archive

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Archive le dossier `config` en le désignant par son **chemin absolu**, dans `config_abs.tar`. Lis le message affiché, puis liste l'archive, triée.

**Résultat attendu :**

```text
tar: Removing leading `/' from member names
home/maxime/entrainement/mix-4/config/
home/maxime/entrainement/mix-4/config/app.conf
home/maxime/entrainement/mix-4/config/db.conf
```

En français : @@FR@@

<details><summary>Indice</summary>

Quelle variable donne le début du chemin absolu sans le taper (fiche mix-3) ? Et que fait l'archiveur du `/` de tête ?

</details>

<details><summary>Solution</summary>

```bash
tar -cf config_abs.tar "$HOME/entrainement/mix-4/config"
tar -tf config_abs.tar | sort
```

**Décomposition**

- `tar` enlève le `/` de tête : les membres commencent par `home/maxime/entrainement`.
- Conséquence : à l'extraction, l'archive recrée `home/maxime/entrainement/mix-4/config` **sous le dossier courant**, et n'écrase jamais l'original.
- Pour des chemins courts et propres, préfère `-C` (ex 9) : `tar -cf config.tar -C "$HOME/entrainement/mix-4" config`.

**Erreur classique**

- Extraire avec `-C /` pour « remettre en place » : on écrase les fichiers actuels avec la version de l'archive, sans confirmation.

</details>

### Ex 24 · P5 · Vérifier une archive avant de lui faire confiance

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Prépare une copie **tronquée** de `site.tar.gz`, comme après une copie interrompue :

```bash
head -c 200 site.tar.gz > casse.tar.gz
```

Vérifie les deux archives en les lisant en entier sans rien extraire ni afficher : pour chacune, affiche `<nom> : OK` si la lecture réussit, rien sinon.

**Résultat attendu :** la bonne archive est validée, la cassée produit des erreurs :

```text
site.tar.gz : OK

gzip: stdin: unexpected end of file
tar: Unexpected EOF in archive
tar: Error is not recoverable: exiting now
```

En français : @@FR@@

<details><summary>Indice</summary>

Lister une archive oblige à la lire en entier. Où jeter la liste, et comment n'afficher `OK` que si la commande a réussi ?

</details>

<details><summary>Solution</summary>

```bash
tar -tzf site.tar.gz > /dev/null && echo "site.tar.gz : OK"
tar -tzf casse.tar.gz > /dev/null && echo "casse.tar.gz : OK"
```

**Décomposition**

- `tar -tzf site.tar.gz > /dev/null` : lit et décompresse toute l'archive, jette la liste ; seules les **erreurs** restent à l'écran.
- `&& echo` : le message ne s'affiche que si `tar` a réussi.
- Pour `casse.tar.gz`, `gzip` découvre la fin brutale du fichier, et `tar` abandonne.
- Usage réel : une sauvegarde qu'on n'a jamais relue n'est pas une sauvegarde. Ce test se met à la fin de tout script de sauvegarde.

**Erreur classique**

- Vérifier seulement que le fichier existe (`ls`) : une archive tronquée existe, avec une taille plausible.

</details>

### Ex 25 · P5 · Restaurer sans écraser

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Modifie `docs/rapport.txt` en lui ajoutant une ligne `correction du jour`. Puis tente d'extraire `docs/rapport.txt` de `docs.tar` **sans écraser** le fichier existant. Affiche enfin le fichier : ta correction doit être intacte.

**Résultat attendu :**

```text
tar: docs/rapport.txt: Cannot open: File exists
tar: Exiting with failure status due to previous errors
rapport annuel : chiffre en hausse
correction du jour
```

En français : @@FR@@

<details><summary>Rappel</summary>

**Rappel · ne pas écraser** (hors cours) — Par défaut, `tar -x` **écrase** sans prévenir les fichiers qui existent déjà. `-k` (« keep old files ») refuse de les remplacer et signale chaque refus.

Exemple d'une autre forme : `tar -xkf sauvegarde.tar` ne restaure que les fichiers qui ont disparu.

</details>

<details><summary>Indice</summary>

Quelle option demande de **garder** les fichiers déjà présents, au lieu de les remplacer ?

</details>

<details><summary>Solution</summary>

```bash
echo "correction du jour" >> docs/rapport.txt
tar -xkf docs.tar docs/rapport.txt
cat docs/rapport.txt
```

**Décomposition**

- `-k` : `docs/rapport.txt` existe, `tar` refuse de le remplacer et le signale.
- `cat` : la version modifiée est intacte.
- Usage réel : restaurer « ce qui manque » sans perdre le travail récent.

**Erreur classique**

- `tar -xf docs.tar` sans `-k`, lancé dans le mauvais dossier : tous les fichiers de travail reprennent leur ancienne version, en silence.

</details>

### Ex 26 · P5 · Les droits survivent-ils à l'archive ?

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Lance ces commandes, mais **avant**, écris ta prédiction : quels droits auront `secret.txt` et `outil.sh` après chacune des deux extractions ?

```bash
mkdir -p droits && cd droits
echo "x" > secret.txt && chmod 600 secret.txt
echo "x" > outil.sh && chmod 755 outil.sh
tar -cf droits.tar secret.txt outil.sh
mkdir -p a b
umask 077
tar -xf droits.tar -C a
tar -xpf droits.tar -C b
umask 022
ls -l a b | cut -c1-10
cd ..
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
a:
total 8
-rwx------
-rw-------

b:
total 8
-rwxr-xr-x
-rw-------
```

</details>

<details><summary>Indice</summary>

À l'extraction, un utilisateur ordinaire voit-il ses droits passer par son masque, comme pour un fichier créé ? Que change `-p` ?

</details>

<details><summary>Solution</summary>

Pour voir les noms à côté des droits :

```bash
ls -l droits/a droits/b
```

**Décomposition**

- L'archive contient bien `rw-------` et `rwxr-xr-x`.
- Extraction normale, avec le masque `077` : les droits passent par le masque, `outil.sh` devient `rwx------`.
- `-p` (« preserve ») : les droits de l'archive sont appliqués tels quels.
- `ls -l a b` liste `a` puis `b`, chacun trié (`outil.sh` avant `secret.txt`), avec une ligne `total` avant chaque liste.

**Exactitude**

- Le cours dit que `tar` « garde les informations de fichiers (droits, etc.) ». Il les **enregistre** toujours ; mais pour un utilisateur ordinaire, il ne les **restaure** exactement qu'avec `-p`, et il ne rend jamais le propriétaire d'origine. `root`, lui, restaure tout par défaut.

**Erreur classique**

- Restaurer des scripts avec un masque strict et sans `-p` : ils perdent leurs droits pour le groupe, et les tâches d'un autre compte échouent avec `Permission denied`.

</details>

### Ex 27 · P5 · Une archive datée

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Crée une archive gzip de `sauvegarde`, dont le nom contient la **date du jour** au format `AAAA-MM-JJ` : `sauvegarde_2026-11-07.tar.gz` par exemple. Affiche ensuite le nom des archives qui commencent par `sauvegarde_`.

**Résultat attendu :** une seule ligne, avec **ta** date du jour :

```text
sauvegarde_2026-11-07.tar.gz
```

<details><summary>Rappel</summary>

**Rappel · la date dans un nom** — `date +%F` affiche la date du jour au format `AAAA-MM-JJ`. Placé dans `$( )`, ce texte s'insère dans un nom de fichier. Autres formats utiles : `%Y` année, `%m` mois, `%d` jour, `%H` heure, `%M` minute.

Exemple d'une autre forme : `cp notes.txt "notes_$(date +%Y%m%d).txt"` donne `notes_20261107.txt`.

</details>

<details><summary>Indice</summary>

Comment insérer la sortie d'une commande, ici la date au bon format, au milieu du nom de l'archive ?

</details>

<details><summary>Solution</summary>

```bash
tar -czf "sauvegarde_$(date +%F).tar.gz" sauvegarde
ls sauvegarde_*.tar.gz
```

**Décomposition**

- `$(date +%F)` : remplacé par `2026-11-07`.
- Le format `AAAA-MM-JJ` a un grand avantage : l'ordre **alphabétique** des noms est aussi l'ordre **chronologique**. `ls` les affiche donc du plus ancien au plus récent.

**Erreur classique**

- `date +%d-%m-%Y` (jour en premier) : `01-12-2026` passe avant `02-11-2026` dans un tri, et les archives se mélangent.

</details>

### Ex 28 · P5 · Ne sauvegarder que ce qui a changé

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Prépare la situation : une sauvegarde complète vient d'être faite, puis un fichier a changé.

```bash
touch derniere_sauvegarde
sleep 1
echo "avenant signe" >> sauvegarde/contrat.txt
```

Crée l'archive `incremental.tar.gz` qui ne contient **que** les fichiers de `sauvegarde` modifiés depuis `derniere_sauvegarde`. Passe par une liste de fichiers, `liste.txt`. Affiche enfin le contenu de l'archive.

**Résultat attendu :**

```text
sauvegarde/contrat.txt
```

<details><summary>Rappel</summary>

**Rappel · archiver une liste** (hors cours) — `tar -T liste.txt` prend les noms à archiver dans `liste.txt`, un par ligne, au lieu de les lire sur la ligne de commande. Avec `find`, on choisit précisément ce qui entre dans l'archive.

Exemple d'une autre forme : `find . -name '*.conf' > a_sauver.txt` puis `tar -cf confs.tar -T a_sauver.txt`.

</details>

<details><summary>Indice</summary>

Quel critère de recherche compare à la date d'un fichier repère (fiche mix-1, ex 56) ? Et quelle option de l'archiveur lit les noms dans un fichier ?

</details>

<details><summary>Solution</summary>

```bash
find sauvegarde -type f -newer derniere_sauvegarde > liste.txt
tar -czf incremental.tar.gz -T liste.txt
tar -tzf incremental.tar.gz
```

**Décomposition**

- `-newer derniere_sauvegarde` : seulement `contrat.txt`, modifié après le repère.
- `-T liste.txt` : `tar` archive exactement cette liste.
- Usage réel : une sauvegarde complète le dimanche, puis chaque nuit une **incrémentale** beaucoup plus petite. Après chaque sauvegarde, on refait `touch derniere_sauvegarde`.

**Erreur classique**

- Oublier `-type f` : si un dossier a été modifié (un fichier y a été créé), `find` le liste, et `tar` archive le dossier **entier**.

</details>

### Ex 29 · P5 · Chercher dans un journal compressé

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Les vieux journaux sont souvent compressés en `.gz` (sans `tar`). Compresse `journal.log` avec `gzip` en **gardant** l'original, puis compte les lignes qui contiennent `ligne 25` **dans le fichier compressé**, sans le décompresser sur le disque.

**Résultat attendu :**

```text
111
```

<details><summary>Rappel</summary>

**Rappel · les fichiers `.gz` seuls** (hors cours) — `gzip f` remplace `f` par `f.gz` ; `gzip -k f` garde l'original. `gunzip f.gz` décompresse. `zcat f.gz` affiche le contenu décompressé sans toucher au disque, et `zgrep motif f.gz` cherche dedans comme `grep`.

Exemple d'une autre forme : `zcat /usr/share/doc/bash/NEWS.gz | head -n 5` affiche le début d'une documentation compressée.

</details>

<details><summary>Indice</summary>

Quelle option du compresseur garde l'original ? Et existe-t-il une variante du filtre de recherche qui lit directement les `.gz` ?

</details>

<details><summary>Solution</summary>

```bash
gzip -k journal.log
zgrep -c 'ligne 25' journal.log.gz
```

**Décomposition**

- `gzip -k` : crée `journal.log.gz` et garde `journal.log`.
- `zgrep -c 'ligne 25'` : 111 lignes : `ligne 25`, `ligne 250` à `ligne 259`, et `ligne 2500` à `ligne 2599`.
- Usage réel : `/var/log` contient des journaux tournés en `syslog.2.gz`, `syslog.3.gz`. `zgrep` y cherche sans rien décompresser.

**Erreur classique**

- `grep -c 'ligne 25' journal.log.gz` : `grep` lit les octets compressés, ne trouve rien, et affiche `0`.

</details>

### Ex 30 · P5 · Lister un seul dossier d'une archive

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Affiche, triés, seulement les membres de `site.tar.bz2` qui se trouvent sous `site/.cache`.

**Résultat attendu :**

```text
site/.cache/
site/.cache/page1.tmp
site/.cache/page2.tmp
```

<details><summary>Indice</summary>

Comme pour l'extraction d'un seul fichier (ex 7), que peut-on écrire après le nom de l'archive pour limiter la liste ?

</details>

<details><summary>Solution</summary>

```bash
tar -tf site.tar.bz2 site/.cache | sort
```

**Décomposition**

- `site/.cache` après le nom de l'archive : seuls ce dossier et son contenu sont listés.
- Usage réel : avant de restaurer, vérifier qu'une archive contient bien le dossier voulu, sans parcourir des milliers de lignes.

**Erreur classique**

- `tar -tf site.tar.bz2 .cache` : le nom doit être celui de l'archive, avec `site/` devant. `tar: .cache: Not found in archive`.

</details>

### Ex 31 · P5 · Jeter un œil à un fichier archivé

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Affiche **à l'écran** le contenu de `site/notes.txt` tel qu'il est dans `site.tar.gz`, sans rien extraire sur le disque. Puis enregistre ce même contenu sous le nom `notes_archivees.txt`.

**Résultat attendu :**

- À l'écran :

```text
penser a renouveler le certificat
```

- Contenu de `notes_archivees.txt` :

```text
penser a renouveler le certificat
```

<details><summary>Rappel</summary>

**Rappel · extraire vers l'écran** (hors cours) — `tar -xOf archive membre` (`O` majuscule) extrait le membre sur la **sortie standard** au lieu de le créer sur le disque. On peut alors le lire, le filtrer ou le rediriger.

Exemple d'une autre forme : `tar -xOf sauvegarde.tar etc/hosts | grep serveur` cherche dans un fichier archivé.

</details>

<details><summary>Indice</summary>

Quelle option envoie le membre extrait sur la sortie standard ? Et comment, ensuite, l'enregistrer sous un autre nom ?

</details>

<details><summary>Solution</summary>

```bash
tar -xzOf site.tar.gz site/notes.txt
tar -xzOf site.tar.gz site/notes.txt > notes_archivees.txt
```

**Décomposition**

- `-O` : le contenu sort à l'écran ; aucun fichier `site/notes.txt` n'est réécrit.
- `> notes_archivees.txt` : la même chose, dans un fichier au nom différent.
- Usage réel : comparer l'ancienne version d'un fichier de configuration avec l'actuelle, sans l'écraser.

**Erreur classique**

- `-o` minuscule : c'est une autre option, sans rapport. Le fichier est extrait sur le disque, à sa place d'origine.

</details>

---

## Palier 5 — Dépassement · B. Une crontab maîtrisée (ex 32 à 41)

Une tâche planifiée tourne sans toi, la nuit, dans un environnement réduit. Cette section apprend à écrire des lignes qui marchent du premier coup, et à les tester avant d'aller dormir.

### Ex 32 · P5 · Compter les tâches réellement actives

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Une vraie crontab contient des commentaires (lignes qui commencent par `#`) et des lignes vides. Prépare une crontab commentée :

```bash
printf '# taches de la fiche mix-4\n\n' > commentee.cron
cat taches.cron >> commentee.cron
echo '# 0 4 * * * tache mise en pause' >> commentee.cron
crontab commentee.cron
```

Affiche ensuite le **nombre** de tâches actives de ta crontab, sans compter ni les commentaires, ni les lignes vides.

**Résultat attendu :**

```text
@@OUT@@
```

<details><summary>Rappel</summary>

**Rappel · la classe négative** — Dans un motif de `grep`, `[abc]` veut dire « un caractère parmi a, b, c », et `[^abc]` « un caractère qui n'est **pas** a, b ou c ». Avec `^` devant le crochet, on parle du premier caractère de la ligne.

Exemple d'une autre forme : `grep '^[^ ]' fichier` affiche les lignes qui ne commencent pas par un espace.

</details>

<details><summary>Indice</summary>

Une ligne active commence par un caractère. Lequel est interdit ? Et une ligne vide, a-t-elle un premier caractère ?

</details>

<details><summary>Solution</summary>

```bash
crontab -l | grep -c '^[^#]'
```

**Décomposition**

- `^[^#]` : la ligne commence par un caractère qui n'est pas `#`.
- Une ligne vide n'a **aucun** premier caractère : elle ne correspond pas non plus.
- `-c` : compte les lignes trouvées. Les 7 tâches des ex 14 à 19 sont toujours là.
- Usage réel : sur un serveur, la première question est « qu'est-ce qui tourne vraiment ? ». Une tâche commentée est en pause, pas active.

**Erreur classique**

- `crontab -l | grep -vc '^#'` : les lignes vides sont comptées comme des tâches, et on obtient 8. Avec `wc -l`, on obtient 10.

</details>

### Ex 33 · P5 · Une ligne fausse dans un fichier de tâches

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Prépare une copie de `taches.cron` avec une ligne fausse à la fin :

```bash
cp taches.cron essai.cron
echo '0 25 * * * date' >> essai.cron
```

Tente d'installer `essai.cron` comme ta crontab. Puis vérifie, avec la commande de l'ex 32, que ta crontab active a toujours 7 tâches.

**Résultat attendu :**

```text
@@OUT@@
```

<details><summary>Indice</summary>

Que fait l'installation d'un fichier dont une ligne est fausse : elle installe les bonnes lignes, elle installe tout, ou elle refuse tout ?

</details>

<details><summary>Solution</summary>

```bash
crontab essai.cron
crontab -l | grep -c '^[^#]'
```

**Décomposition**

- `bad hour` : il n'y a pas de 25e heure (0 à 23).
- `"essai.cron":7` : le numéro de ligne commence à 0, donc 7 désigne la **8e** ligne, celle qu'on vient d'ajouter.
- `can't install` : **rien** n'est installé, et l'ancienne crontab reste active, intacte.

**Exactitude**

- Le cours dit que si la syntaxe est fausse, le fichier ne pourra pas être sauvegardé. C'est vrai pour les **champs de temps**. Mais `crontab` ne vérifie pas que la commande existe, ni qu'elle a un sens.

**Erreur classique**

- Croire qu'une ligne acceptée est une ligne juste : `@daily 0 0 * * * commande` (ex 19) est installé sans un mot, et échoue chaque nuit. Une ligne doit toujours être **testée** (ex 35 et 57).

</details>

### Ex 34 · P5 · Le jour courant, écrit chaque soir

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Ajoute à `taches.cron` une tâche qui, chaque soir à 23 h 55, écrit la date du jour au format `AAAA-MM-JJ` (ex 27) dans le fichier `/home/maxime/entrainement/mix-4/jour.txt`. Installe le fichier, puis affiche la dernière ligne de ta crontab.

**Résultat attendu :** replié ci-dessous, car il montre la ligne à écrire. Ouvre-le pour comparer, une fois ta ligne installée.

<details><summary>Résultat attendu</summary>

```text
@@OUT@@
```

</details>

<details><summary>Rappel</summary>

**Rappel · le `%` dans une crontab** (hors cours) — Dans la partie commande d'une ligne de crontab, `cron` lit `%` comme un **retour à la ligne** : la commande s'arrête au premier `%`, et la suite est envoyée sur son entrée standard. Pour un vrai `%`, on écrit `\%`.

Exemple d'une autre forme : `0 0 * * * touch /tmp/repere_$(date +\%Y\%m\%d)` crée chaque nuit un fichier repère daté.

</details>

<details><summary>Indice</summary>

Le format de date de l'ex 27 contient un caractère spécial pour `cron`. Comment le protéger ? Et quelles apostrophes autour de la ligne, pour que le shell n'y touche pas ?

</details>

<details><summary>Solution</summary>

```bash
echo '55 23 * * * date +\%F > /home/maxime/entrainement/mix-4/jour.txt' >> taches.cron
crontab taches.cron
crontab -l | tail -n 1
```

**Décomposition**

- `\%F` : `cron` enlève l'antislash et transmet `%F` à `date`.
- Les apostrophes autour de la ligne : `echo` écrit exactement `\%F` dans le fichier.

**Erreur classique**

- `date +%F` sans antislash : `cron` lance seulement `date +`, qui affiche une ligne vide, et envoie le reste de la ligne sur son entrée standard, où personne ne le lit. Le fichier `jour.txt` n'est **jamais** créé, et aucune erreur n'apparaît nulle part.

</details>

### Ex 35 · P5 · Garder une trace de chaque exécution

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Une tâche planifiée n'a pas d'écran : ce qu'elle affiche, messages d'erreur compris, est envoyé par courrier local ou perdu. On veut lancer `rapport_nuit` chaque nuit à 2 h, en **ajoutant** sa sortie **et ses erreurs** au journal `/home/maxime/entrainement/mix-4/rapport.log`.

1. Teste d'abord la commande exactement comme `cron` la lancera, avec `sh`, puis affiche le journal.
2. Ajoute ensuite la ligne à `taches.cron`, installe le fichier et affiche la dernière ligne de ta crontab.

**Résultat attendu :** replié ci-dessous, car il montre la ligne à écrire. Ouvre-le pour comparer, une fois ta ligne installée. On y voit le journal après le test, puis la dernière ligne de ta crontab.

<details><summary>Résultat attendu</summary>

```text
@@OUT@@
```

</details>

<details><summary>Rappel</summary>

**Rappel · tester comme `cron`** (hors cours) — `cron` confie la partie commande de chaque ligne à `/bin/sh`, pas à `bash`. `sh -c 'commande'` lance `commande` de la même façon : même shell, mêmes redirections. Si le test échoue dans le terminal, la tâche échouera la nuit.

Exemple d'une autre forme : `sh -c 'cd /tmp && ls'` teste un enchaînement tel que `cron` le lancera.

</details>

<details><summary>Indice</summary>

Quelle redirection ajoute la sortie standard à un fichier, et laquelle envoie ensuite les erreurs au même endroit (fiche mix-2) ? Dans quel ordre les écrire ?

</details>

<details><summary>Solution</summary>

```bash
sh -c '/home/maxime/entrainement/mix-4/bin/rapport_nuit >> /home/maxime/entrainement/mix-4/rapport.log 2>&1'
cat rapport.log
echo '0 2 * * * /home/maxime/entrainement/mix-4/bin/rapport_nuit >> /home/maxime/entrainement/mix-4/rapport.log 2>&1' >> taches.cron
crontab taches.cron
crontab -l | tail -n 1
```

**Décomposition**

- `>> rapport.log` : ajoute la sortie standard au journal, sans écraser les nuits précédentes.
- `2>&1` : envoie les erreurs **là où va déjà** la sortie standard, donc dans le journal.
- Le test avec `sh -c` utilise la même ligne, mot pour mot.

**Erreur classique**

- `2>&1 >> rapport.log` : l'ordre compte. `2>&1` copie la destination **actuelle** de la sortie standard. Écrit en premier, il envoie les erreurs vers l'ancienne destination, et seules les sorties normales arrivent dans le journal.

**Pour aller plus loin**

- Une ligne `MAILTO=""` en tête de crontab (ex 38) coupe l'envoi des sorties par courrier : il faut alors **toujours** rediriger.

</details>

### Ex 36 · P5 · Le premier lundi du mois

**Dossier :** `~/entrainement/mix-4`

**Consigne :** On veut lancer `rapport_nuit` (chemin complet) le **premier lundi** de chaque mois, à 9 h. Un collègue propose `0 9 1-7 * 1`. Explique pourquoi c'est faux, puis ajoute à `taches.cron` une ligne correcte, installe et affiche la dernière ligne de ta crontab.

**Résultat attendu :** replié ci-dessous, car il montre la ligne à écrire. Ouvre-le pour comparer, une fois ta ligne installée.

<details><summary>Résultat attendu</summary>

```text
@@OUT@@
```

</details>

<details><summary>Rappel</summary>

**Rappel · tester avant d'agir** — `[ "$(date +%u)" = 1 ]` est un **test** : il réussit si le jour de la semaine (`%u` : 1 pour lundi, 7 pour dimanche) vaut 1. Suivi de `&& commande`, la commande ne s'exécute que si le test réussit. Avec `sh`, on écrit `[ ]` et `=`, avec des espaces partout.

Exemple d'une autre forme : `[ "$(date +%d)" = 01 ] && echo "premier du mois"`.

</details>

<details><summary>Indice</summary>

Le tableau du cours (« effet de bord ») dit ce qui se passe quand on remplit à la fois le jour du mois et le jour de la semaine. Si `cron` ne peut pas exiger les deux, qui peut vérifier le lundi à sa place ?

</details>

<details><summary>Solution</summary>

```bash
echo '0 9 1-7 * * [ "$(date +\%u)" = 1 ] && /home/maxime/entrainement/mix-4/bin/rapport_nuit' >> taches.cron
crontab taches.cron
crontab -l | tail -n 1
```

**Décomposition**

- `0 9 1-7 * 1` lancerait la tâche du 1er au 7 **et** tous les lundis : quand les deux champs sont remplis, `cron` prend l'un **ou** l'autre. C'est l'« effet de bord » du tableau du cours.
- `0 9 1-7 * *` : `cron` lance la ligne les 7 premiers jours du mois.
- `[ "$(date +\%u)" = 1 ] &&` : la commande ne part que si ce jour est un lundi. Parmi 7 jours qui se suivent, il y a exactement un lundi.
- `\%u` : l'antislash de l'ex 34.

**Erreur classique**

- `[[ "$(date +\%u)" == 1 ]]` : `[[ ]]` n'existe pas dans `sh`. La nuit venue, la tâche échoue avec `/bin/sh: 1: [[: not found`.

</details>

### Ex 37 · P5 · Ça marche dans le terminal, pas dans cron

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Prépare la situation : tu as ajouté `bin` à ton `PATH` (pour ce terminal seulement), et `rapport_nuit` marche par son nom.

```bash
export PATH="$PATH:$HOME/entrainement/mix-4/bin"
rapport_nuit
```

Lance maintenant `rapport_nuit` **par son nom** dans un environnement identique à celui de `cron` : aucune variable, sauf `PATH=/usr/bin:/bin`, et `/bin/sh`. Puis lance-le de la même façon, mais avec son chemin complet.

**Résultat attendu :**

```text
/bin/sh: 1: rapport_nuit: not found
rapport de nuit genere
```

<details><summary>Rappel</summary>

**Rappel · un environnement vide** (hors cours) — `env -i VAR=valeur commande` lance `commande` **sans aucune** des variables du terminal, sauf celles qu'on écrit. C'est la meilleure imitation de `cron`, qui ne lit ni `~/.bashrc`, ni `~/.profile`.

Exemple d'une autre forme : `env -i /usr/bin/env` affiche un environnement vide, donc rien.

</details>

<details><summary>Indice</summary>

Quelles variables le cours dit-il que `cron` fournit ? Et comment lancer `/bin/sh` avec seulement celle-là ?

</details>

<details><summary>Solution</summary>

```bash
env -i PATH=/usr/bin:/bin /bin/sh -c 'rapport_nuit'
env -i PATH=/usr/bin:/bin /bin/sh -c '/home/maxime/entrainement/mix-4/bin/rapport_nuit'
```

**Décomposition**

- `env -i PATH=/usr/bin:/bin` : seule la variable `PATH` existe, avec la valeur que `cron` donne sur Ubuntu.
- `/bin/sh -c 'rapport_nuit'` : le shell de `cron`, qui lance la commande écrite entre apostrophes.
- Par son nom, `rapport_nuit` est introuvable : `bin` n'est que dans le `PATH` de **ton** terminal. Avec son chemin complet, il marche partout.

**Exactitude**

- Le cours dit que le shell de `cron` n'utilise que `/bin` et `/usr/bin`, « sans les variables utilisateurs créées ». C'est exactement ce que montre ce test : l'`export` du terminal n'existe pas pour `cron`.

**Erreur classique**

- Tester la tâche dans son terminal habituel, où tout marche, et conclure qu'elle marchera dans `cron`. Le test doit reproduire l'environnement de `cron`, pas le tien.

</details>

### Ex 38 · P5 · Régler l'environnement de toutes les tâches

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Une crontab peut commencer par des lignes `NOM=valeur`, qui valent pour toutes les tâches écrites **en dessous**. Crée `entete.cron`, avec ces trois réglages : le shell `/bin/bash`, le `PATH` `/usr/bin:/bin:/home/maxime/entrainement/mix-4/bin`, et aucun envoi de courrier. Construis ensuite `complet.cron` : l'en-tête, puis `taches.cron`. Ajoute à la fin de `complet.cron` une tâche qui lance `rapport_nuit` **par son nom** chaque jour à 6 h 30, avec sortie et erreurs ajoutées à `rapport.log` (chemin complet). Installe `complet.cron`, puis affiche les 3 premières lignes et la dernière de ta crontab.

**Résultat attendu :** replié ci-dessous, car il montre les lignes à écrire. Ouvre-le pour comparer, une fois ta crontab installée.

<details><summary>Résultat attendu</summary>

```text
@@OUT@@
```

</details>

<details><summary>Rappel</summary>

**Rappel · les variables de crontab** (hors cours) — `SHELL=` choisit le shell des tâches, `PATH=` les dossiers où chercher les commandes, `MAILTO=` l'adresse qui reçoit les sorties ; deux guillemets sans rien entre eux veulent dire « personne ». Ces lignes sont lues par `cron` lui-même, qui **ne remplace pas** les `$VARIABLE` qu'on y écrit.

Exemple d'une autre forme : `MAILTO=admin@exemple.fr` envoie les sorties des tâches à cette adresse.

</details>

<details><summary>Indice</summary>

Pour `entete.cron`, comment écrire trois lignes d'un coup dans un fichier (bloc 3) ? Pour `complet.cron`, quelle commande met deux fichiers bout à bout ?

</details>

<details><summary>Solution</summary>

```bash
cat > entete.cron << 'EOF'
SHELL=/bin/bash
PATH=/usr/bin:/bin:/home/maxime/entrainement/mix-4/bin
MAILTO=""
EOF
cat entete.cron taches.cron > complet.cron
echo '30 6 * * * rapport_nuit >> /home/maxime/entrainement/mix-4/rapport.log 2>&1' >> complet.cron
crontab complet.cron
crontab -l | head -n 3
crontab -l | tail -n 1
```

**Décomposition**

- `SHELL=/bin/bash` : les tâches tournent avec `bash`, et `[[ ]]` y devient possible.
- `PATH=` : `rapport_nuit` se lance par son nom. On garde `/usr/bin:/bin`, sinon même `date` ne serait plus trouvé.
- `MAILTO=""` : sous WSL, il n'y a de toute façon pas de serveur de courrier ; la ligne rend le choix explicite.
- `cat entete.cron taches.cron` : l'en-tête **avant** les tâches, sinon il ne s'appliquerait pas à elles.
- À partir d'ici, `complet.cron` est le fichier de référence de ta crontab.

**Erreur classique**

- `PATH=$PATH:/home/maxime/entrainement/mix-4/bin` : `cron` ne remplace pas `$PATH`. La variable commence **littéralement** par les 5 caractères `$PATH`, donc `/usr/bin` et `/bin` disparaissent, et `date` devient introuvable.

</details>

### Ex 39 · P5 · Où et comment cron exécute-t-il une tâche ?

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Il faut le service `cron` actif (bloc 2). Installe cette crontab de test, qui lance trois commandes **chaque minute** :

```bash
cat > test_env.cron << 'EOF'
* * * * * pwd > /home/maxime/entrainement/mix-4/cron_pwd.txt
* * * * * echo "$PATH" > /home/maxime/entrainement/mix-4/cron_path.txt
* * * * * date > ou_suis_je.txt
EOF
crontab test_env.cron
```

Attends **2 minutes**. Pendant ce temps, écris ta prédiction : que contiendront `cron_pwd.txt` et `cron_path.txt`, et dans quel dossier apparaîtra `ou_suis_je.txt` ? Puis lance :

```bash
cat cron_pwd.txt cron_path.txt
ls ~/ou_suis_je.txt ou_suis_je.txt
crontab complet.cron
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
@@OUT@@
```

En français : @@FR@@

</details>

<details><summary>Indice</summary>

D'où `cron` lance-t-il les tâches, puisqu'aucun terminal n'est ouvert pour lui ? Lit-il ton `~/.bashrc` ? Et un nom de fichier sans chemin, par rapport à quel dossier est-il compris ?

</details>

<details><summary>Solution</summary>

Range le fichier créé par la tâche :

```bash
rm ~/ou_suis_je.txt
```

**Décomposition**

- `cron_pwd.txt` : `/home/maxime`. `cron` lance chaque tâche depuis ton dossier personnel, jamais depuis l'endroit où tu as écrit la crontab.
- `cron_path.txt` : `/usr/bin:/bin`, le `PATH` minimal de l'ex 37. Ton `PATH` personnel n'existe pas pour `cron`.
- `ou_suis_je.txt` : créé dans `~`, pas dans `mix-4`. D'où l'erreur de `ls` pour le second nom.
- `crontab complet.cron` : remet la crontab de l'ex 38. Les lignes `* * * * *` ne doivent pas rester.

**Erreur classique**

- Rien n'apparaît après 2 minutes : le service `cron` est arrêté (bloc 2, `sudo service cron start`), ou Ubuntu s'est arrêté parce qu'aucun terminal n'était ouvert (WSL).

</details>

### Ex 40 · P5 · Mettre une tâche en pause sans la perdre

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Mets en pause la tâche qui lance `ip n` en la **commentant** : ouvre ta crontab avec l'outil d'édition de `crontab`, **dans `vi`** pour cette commande seulement, même si un autre éditeur est réglé ; ajoute `#` au début de cette ligne, enregistre et quitte. Affiche ensuite les lignes commentées de ta crontab. Enfin, mets à jour `complet.cron` avec ta nouvelle crontab.

**Résultat attendu :**

```text
@@OUT@@
```

<details><summary>Indice</summary>

Quelle variable choisit l'éditeur, et comment lui donner une valeur pour une seule commande (fiche mix-3) ? Dans l'éditeur, comment aller à la ligne voulue sans compter les lignes ?

</details>

<details><summary>Solution</summary>

```bash
EDITOR=vi crontab -e
```

Touches, dans `vi` :

```text
/ip n
Entrée
0
i
#
Échap
:wq
Entrée
```

```bash
crontab -l | grep '^#'
crontab -l > complet.cron
```

**Décomposition**

- `EDITOR=vi crontab -e` : la variable ne vaut que pour cette commande.
- `/ip n` puis `Entrée` : le curseur va sur la ligne de la tâche ; `0` : au début de la ligne ; `i#` puis `Échap` : ajoute `#`.
- `:wq` : à la fermeture de `vi`, `crontab` vérifie la syntaxe et installe la nouvelle version. C'est le message affiché.
- `crontab -l > complet.cron` : le fichier de référence reste identique à la crontab active.

**Erreur classique**

- Supprimer la ligne (`dd`) au lieu de la commenter : pour la remettre, il faut la retrouver et la retaper. Une ligne commentée se réactive en enlevant un seul caractère.

**Pour aller plus loin**

- Sans `EDITOR`, le premier `crontab -e` demande de choisir un éditeur dans une liste (`Select an editor`). `select-editor` refait ce choix plus tard.

</details>

### Ex 41 · P5 · Les tâches du système

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Le système a ses propres tâches, en dehors des crontabs des utilisateurs. Affiche les lignes actives (ni commentaire, ni ligne vide) du fichier `/etc/crontab`, puis la liste des scripts que le système lance **chaque jour**, rangés dans `/etc/cron.daily`.

**Résultat attendu :** le contenu dépend de ta version d'Ubuntu et des paquets installés. Sur Ubuntu 24.04, de cette forme, avec souvent plus de scripts dans la dernière ligne (`logrotate`, `man-db`) :

```text
grep: /etc/crontab: No such file or directory
apt-compat  dpkg
```

<details><summary>Rappel</summary>

**Rappel · les crontabs du système** (hors cours) — `/etc/crontab` et les fichiers de `/etc/cron.d/` ont un **6e champ** : le compte qui exécute la commande. Les dossiers `/etc/cron.hourly`, `/etc/cron.daily`, `/etc/cron.weekly` et `/etc/cron.monthly` contiennent des scripts lancés toutes les heures, chaque jour, chaque semaine, chaque mois.

Exemple d'une autre forme : `ls -l /etc/cron.d` liste, en format long, les tâches déposées par les paquets installés.

</details>

<details><summary>Indice</summary>

Le motif de l'ex 32 s'applique-t-il à un autre fichier ? Et pour la liste des scripts, un simple affichage de dossier suffit-il ?

</details>

<details><summary>Solution</summary>

```bash
grep '^[^#]' /etc/crontab
ls /etc/cron.daily
```

**Décomposition**

- `root` : le 6e champ, absent des crontabs personnelles.
- `run-parts --report /etc/cron.daily` : lance l'un après l'autre tous les scripts du dossier, chaque jour à 6 h 25.
- `test -x /usr/sbin/anacron ||` : si `anacron` est installé, c'est lui qui s'en charge, et il rattrape les tâches manquées quand la machine était éteinte.
- `logrotate`, quand il est présent, est la rotation des journaux du système : le même principe que les ex 43 et 44.

**Exactitude**

- Le cours dit que chaque utilisateur a sa propre crontab. C'est vrai, mais un serveur a aussi ces tâches système : quand « quelque chose tourne la nuit », c'est ici qu'il faut chercher aussi.

**Erreur classique**

- Copier une ligne de `/etc/crontab` dans sa crontab personnelle, avec le champ `root` : `cron` prend `root` pour la commande, et la tâche échoue avec `/bin/sh: 1: root: not found`.

</details>

---

## Palier 5 — Dépassement · C. Sauvegardes automatiques (ex 42 à 50)

Les briques d'une vraie sauvegarde : une archive datée qu'on peut lancer de n'importe où, une rotation qui empêche le disque de se remplir, une vérification, et la preuve qu'on sait restaurer.

### Ex 42 · P5 · Une sauvegarde datée, prête pour cron

**Dossier :** `~/entrainement/mix-4`

**Consigne :**

1. Crée le dossier `archives`.
2. Place-toi dans ton dossier personnel. De là, crée dans `archives` l'archive gzip `sauvegarde_<date du jour>.tar.gz` du dossier `sauvegarde` : chemins **absolus** sur la ligne de commande, mais des chemins **courts** dans l'archive (`sauvegarde/contrat.txt`, par exemple).
3. Reviens dans `mix-4` et affiche la liste triée de l'archive du jour.
4. Ajoute à `complet.cron` la tâche qui fait cette sauvegarde chaque nuit à 1 h 30. Installe le fichier et affiche la dernière ligne de ta crontab.

**Résultat attendu :** replié ci-dessous, car il montre la ligne à écrire. Ouvre-le pour comparer, une fois ta ligne installée.

<details><summary>Résultat attendu</summary>

```text
@@OUT@@
```

</details>

<details><summary>Indice</summary>

Quelle option fait travailler l'archiveur dans un autre dossier (ex 9) ? Et entre le terminal et la crontab, qu'est-ce qui change dans l'écriture de la date (ex 34) ?

</details>

<details><summary>Solution</summary>

```bash
mkdir -p archives
cd ~
tar -czf /home/maxime/entrainement/mix-4/archives/sauvegarde_$(date +%F).tar.gz -C /home/maxime/entrainement/mix-4 sauvegarde
cd ~/entrainement/mix-4
tar -tzf archives/sauvegarde_$(date +%F).tar.gz | sort
echo '30 1 * * * tar -czf /home/maxime/entrainement/mix-4/archives/sauvegarde_$(date +\%F).tar.gz -C /home/maxime/entrainement/mix-4 sauvegarde' >> complet.cron
crontab complet.cron
crontab -l | tail -n 1
```

**Décomposition**

- Le test depuis `~` prouve que la commande ne dépend pas du dossier courant, comme la nuit dans `cron` (ex 39).
- `-C /home/maxime/entrainement/mix-4 sauvegarde` : chemins courts dans l'archive, donc une restauration simple.
- Dans la crontab, `\%F` ; dans le terminal, `%F`.

**Erreur classique**

- Des chemins relatifs dans la crontab, comme `tar -czf archives/sauvegarde.tar.gz sauvegarde` : `cron` les comprend depuis `/home/maxime`, où ni `archives` ni `sauvegarde` n'existent. `tar` mélange plusieurs messages, dont `Cannot open: No such file or directory`, s'arrête avec `tar: Error is not recoverable: exiting now`, et aucune archive n'est créée.

</details>

### Ex 43 · P5 · Ne garder que les trois dernières

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Une sauvegarde par nuit remplit le disque : il faut une **rotation**. Prépare six archives, une par jour, du 1er au 6 octobre :

```bash
mkdir -p rotation
for j in 1 2 3 4 5 6; do touch -d "2026-10-0$j 01:30" rotation/sauve_2026-10-0$j.tar.gz; done
```

On ne garde que les **3 plus récentes**. Affiche d'abord celles qui seraient supprimées, puis supprime-les, puis affiche ce qui reste dans `rotation`.

**Résultat attendu :**

```text
rotation/sauve_2026-10-03.tar.gz
rotation/sauve_2026-10-02.tar.gz
rotation/sauve_2026-10-01.tar.gz
sauve_2026-10-04.tar.gz  sauve_2026-10-05.tar.gz  sauve_2026-10-06.tar.gz
```

<details><summary>Indice</summary>

Quelle option de l'affichage des fichiers les classe du plus récent au plus ancien ? Quelle forme du filtre de fin de fichier affiche tout **à partir** d'une ligne (fiche mix-2) ? Et comment donner cette liste à la suppression ?

</details>

<details><summary>Solution</summary>

```bash
ls -t rotation/sauve_*.tar.gz | tail -n +4
rm $(ls -t rotation/sauve_*.tar.gz | tail -n +4)
ls rotation
```

**Décomposition**

- `ls -t` : du plus récent au plus ancien, d'après la date de modification.
- `tail -n +4` : à partir de la 4e ligne, donc tout sauf les 3 premières.
- `rm $( )` : la liste devient les arguments de `rm`. Le test d'abord, la suppression ensuite : la même méthode qu'avec `find`.

**Erreur classique**

- Quand il y a 3 archives ou moins, la liste est vide et `rm` répond `rm: missing operand`. Dans une tâche planifiée, `rm -f` évite ce message inutile.

</details>

### Ex 44 · P5 · Supprimer selon l'âge

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Autre rotation : supprimer les archives de **plus de 7 jours**. Prépare trois archives d'âges différents :

```bash
mkdir -p age
touch -d '20 days ago' age/sauve_a.tar.gz
touch -d '10 days ago' age/sauve_b.tar.gz
touch -d '2 days ago' age/sauve_c.tar.gz
```

Affiche d'abord, triées, celles qui seraient supprimées, puis supprime-les, puis affiche ce qui reste dans `age`.

**Résultat attendu :**

```text
age/sauve_a.tar.gz
age/sauve_b.tar.gz
sauve_c.tar.gz
```

<details><summary>Indice</summary>

Quel critère de recherche porte sur l'âge en jours (fiche mix-1) ? Avec quel signe pour « plus de » ? Et quelle action supprime ?

</details>

<details><summary>Solution</summary>

```bash
find age -name 'sauve_*.tar.gz' -mtime +7 | sort
find age -name 'sauve_*.tar.gz' -mtime +7 -delete
ls age
```

**Décomposition**

- `-mtime +7` : modifié il y a plus de 7 jours **entiers**, c'est-à-dire au moins 8 jours.
- `-name 'sauve_*.tar.gz'` : on ne touche qu'aux archives, jamais au reste du dossier.

**Erreur classique**

- La rotation par âge a un piège : si la sauvegarde s'arrête (service arrêté, disque plein), la rotation, elle, continue. Au bout de 8 jours, il ne reste **plus aucune** archive. La rotation par nombre (ex 43) garde toujours les dernières.

</details>

### Ex 45 · P5 · Vérifier la sauvegarde et le noter

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Écris une commande qui vérifie la **plus récente** archive de `archives`, et qui ajoute au journal `verif.log` une ligne `<date du jour> OK` si elle est lisible, `<date du jour> ECHEC` sinon, sans aucun message à l'écran. Lance-la. Puis piège-la : copie `casse.tar.gz` (ex 24) dans `archives` sous le nom `piege.tar.gz`, relance la même commande, supprime `piege.tar.gz`, et affiche le journal.

**Résultat attendu :** avec **ta** date du jour :

```text
2026-11-07 OK
2026-11-07 ECHEC
```

<details><summary>Indice</summary>

Comment obtenir le nom de l'archive la plus récente (ex 43) ? Comment vérifier une archive sans rien afficher (ex 24) ? Et comment écrire « si ça réussit, ceci, sinon, cela » sur une seule ligne ?

</details>

<details><summary>Solution</summary>

```bash
tar -tzf "$(ls -t archives/*.tar.gz | head -n 1)" > /dev/null 2>&1 && echo "$(date +%F) OK" >> verif.log || echo "$(date +%F) ECHEC" >> verif.log
cp casse.tar.gz archives/piege.tar.gz
tar -tzf "$(ls -t archives/*.tar.gz | head -n 1)" > /dev/null 2>&1 && echo "$(date +%F) OK" >> verif.log || echo "$(date +%F) ECHEC" >> verif.log
rm archives/piege.tar.gz
cat verif.log
```

**Décomposition**

- `ls -t archives/*.tar.gz | head -n 1` : l'archive la plus récente. `cp` donne à la copie la date de maintenant, donc `piege.tar.gz` devient la plus récente.
- `> /dev/null 2>&1` : ni liste, ni erreur à l'écran. Le journal seul raconte ce qui s'est passé.
- `a && b || c` : `b` si `a` réussit, `c` sinon.

**Erreur classique**

- Oublier les guillemets autour de `$( )` : avec un nom qui contient un espace, `tar` reçoit deux morceaux de nom. Ici, les noms n'en ont pas, mais l'habitude évite le jour où ça arrive.

**Pour aller plus loin**

- `a && b || c` lance aussi `c` si `b` échoue. Ici, `b` est un simple `echo`, qui ne rate pas ; avec une vraie commande, il faudra un `if` (fiche mix-5).

</details>

### Ex 46 · P5 · Qu'est-ce qui a changé depuis la sauvegarde ?

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Prépare une sauvegarde, puis une modification faite après :

```bash
tar -cf compare.tar sauvegarde
sleep 1
echo "f002;90" >> sauvegarde/factures.csv
```

Sans rien extraire, fais dire à `tar` en quoi les fichiers actuels diffèrent de ceux de `compare.tar`.

**Résultat attendu :**

```text
sauvegarde/factures.csv: Mod time differs
sauvegarde/factures.csv: Size differs
```

En français : @@FR@@

<details><summary>Rappel</summary>

**Rappel · comparer avec le disque** (hors cours) — `tar -d -f archive` (`-d` : « diff ») compare chaque membre de l'archive avec le fichier du même nom sur le disque, et signale ce qui diffère : contenu, taille, date, droits, ou fichier disparu. Rien ne s'affiche si tout est identique.

Exemple d'une autre forme : `tar -dzf sauvegarde.tar.gz -C /` compare une archive compressée avec les fichiers d'origine.

</details>

<details><summary>Indice</summary>

En plus de créer, lister et extraire, l'archiveur a une quatrième action, qui compare. Quelle lettre ?

</details>

<details><summary>Solution</summary>

```bash
tar -df compare.tar
```

**Décomposition**

- `Mod time differs` : la date de modification a changé.
- `Size differs` : la taille aussi, puisqu'une ligne a été ajoutée.
- `contrat.txt` n'apparaît pas : il est identique.
- Usage réel : avant de restaurer, savoir ce qu'on va écraser ; ou vérifier qu'un fichier de configuration n'a pas été modifié depuis la dernière sauvegarde.

**Erreur classique**

- Lancer la comparaison depuis un autre dossier : les chemins de l'archive sont relatifs, et `tar` répond `Warning: Cannot stat: No such file or directory` pour chaque fichier.

</details>

### Ex 47 · P5 · Une complète le dimanche, des incrémentales en semaine

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Le principe : le **dimanche** à 1 h, une archive complète de `sauvegarde`, suivie d'un `touch` du fichier repère `archives/repere` ; du **lundi au samedi** à 1 h, une archive des seuls fichiers modifiés depuis ce repère. Prépare l'état d'un lundi matin :

```bash
tar -czf archives/complete_test.tar.gz sauvegarde && touch archives/repere
sleep 1
echo "avenant 2" >> sauvegarde/contrat.txt
```

1. Crée `archives/incr_test.tar.gz` qui contient les fichiers de `sauvegarde` modifiés depuis le repère, **sans** fichier de liste intermédiaire, puis liste cette archive.
2. Ajoute à `complet.cron` les deux tâches, complète et incrémentale, avec des noms datés et un `cd` vers `mix-4` en début de commande. Installe et affiche les 2 dernières lignes de ta crontab.

**Résultat attendu :** replié ci-dessous, car il montre les lignes à écrire. Ouvre-le pour comparer, une fois tes lignes installées.

<details><summary>Résultat attendu</summary>

```text
@@OUT@@
```

</details>

<details><summary>Indice</summary>

À l'ex 28, `-T` lisait la liste dans un fichier. Quel nom de fichier spécial veut dire « l'entrée standard » ? Et pour enchaîner `cd` puis la sauvegarde seulement si `cd` a réussi ?

</details>

<details><summary>Solution</summary>

```bash
find sauvegarde -type f -newer archives/repere | tar -czf archives/incr_test.tar.gz -T -
tar -tzf archives/incr_test.tar.gz
echo '0 1 * * 0 cd /home/maxime/entrainement/mix-4 && tar -czf archives/complete_$(date +\%F).tar.gz sauvegarde && touch archives/repere' >> complet.cron
echo '0 1 * * 1-6 cd /home/maxime/entrainement/mix-4 && find sauvegarde -type f -newer archives/repere | tar -czf archives/incr_$(date +\%F).tar.gz -T -' >> complet.cron
crontab complet.cron
crontab -l | tail -n 2
```

**Décomposition**

- `-T -` : le `-` désigne l'entrée standard ; `tar` archive la liste que `find` lui envoie par le tube.
- `cd /home/maxime/entrainement/mix-4 &&` : les chemins relatifs deviennent sûrs, et si `cd` échoue, rien d'autre ne s'exécute.
- `&& touch archives/repere` : le repère n'avance que si la complète a **réussi**.
- Pour restaurer un mardi : la complète du dimanche, puis l'incrémentale de lundi, puis celle de mardi, dans cet ordre.

**Erreur classique**

- Faire avancer le repère après chaque incrémentale : chaque archive ne contient plus que les changements de la veille, et une restauration exige **toutes** les archives de la semaine. C'est une autre méthode, plus fragile.

</details>

### Ex 48 · P5 · Prouver qu'on sait restaurer

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Une sauvegarde jamais restaurée ne prouve rien. Crée l'archive `test.tar.gz` de `sauvegarde`, restaure-la dans un nouveau dossier `test_resto`, puis compare **récursivement** l'original et la copie restaurée : affiche `restauration identique` seulement s'il n'y a aucune différence.

**Résultat attendu :**

```text
restauration identique
```

<details><summary>Rappel</summary>

**Rappel · comparer deux dossiers** (hors cours) — `diff -r`, suivi de deux dossiers, compare deux arborescences fichier par fichier. Il n'affiche **rien** si elles sont identiques, et réussit ; sinon, il affiche les différences et les fichiers présents d'un seul côté (lignes `Only in`), et échoue.

Exemple d'une autre forme : `diff -rq ancien nouveau` donne seulement les noms des fichiers qui diffèrent.

</details>

<details><summary>Indice</summary>

Après l'extraction dans `test_resto`, où se trouve exactement la copie de `sauvegarde` ? Et comment afficher un message seulement si la comparaison a réussi ?

</details>

<details><summary>Solution</summary>

```bash
tar -czf test.tar.gz sauvegarde
mkdir -p test_resto
tar -xzf test.tar.gz -C test_resto
diff -r sauvegarde test_resto/sauvegarde && echo "restauration identique"
```

**Décomposition**

- `test_resto/sauvegarde` : l'archive contient `sauvegarde/contrat.txt` et `sauvegarde/factures.csv`, donc la copie est un niveau plus bas.
- `diff -r` : rien à signaler, il réussit, et `&&` affiche le message.
- Usage réel : dans les services sérieux, un test de restauration est **planifié**, lui aussi, par exemple une fois par mois.

**Erreur classique**

- `diff -r sauvegarde test_resto` : un niveau de décalage. `diff` compare `sauvegarde/contrat.txt` avec un `test_resto/contrat.txt` qui n'existe pas, et affiche une série de `Only in`.

</details>

### Ex 49 · P5 · Une liste d'exclusions dans un fichier

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Les motifs à exclure changent souvent : on les range dans un fichier, plutôt que de modifier la tâche planifiée. Crée `exclusions.txt`, qui contient deux motifs, un par ligne : `.cache`, puis `*.png`. Crée ensuite `site_leger.tar.gz` du dossier `site`, en utilisant ce fichier. Affiche enfin la liste triée de l'archive.

**Résultat attendu :**

- À l'écran :

```text
site/
site/css/
site/css/style.css
site/images/
site/index.html
site/notes.txt
```

- Contenu de `exclusions.txt` :

```text
.cache
*.png
```

<details><summary>Rappel</summary>

**Rappel · exclure depuis un fichier** (hors cours) — `tar -X fichier` (forme longue `--exclude-from=fichier`) lit les motifs à exclure dans `fichier`, un par ligne. C'est l'équivalent de plusieurs `--exclude`.

Exemple d'une autre forme : `tar -czf projet.tar.gz --exclude-from=.exclusions projet` exclut ce qui est listé dans `.exclusions`.

</details>

<details><summary>Indice</summary>

Comment écrire deux lignes dans un fichier, la première en créant le fichier, la seconde en ajoutant ? Pourquoi des apostrophes autour de `*.png` ?

</details>

<details><summary>Solution</summary>

```bash
echo '.cache' > exclusions.txt
echo '*.png' >> exclusions.txt
tar -czf site_leger.tar.gz -X exclusions.txt site
tar -tzf site_leger.tar.gz | sort
```

**Décomposition**

- `'*.png'` : sans apostrophes, le shell remplacerait le motif par les noms de fichiers `.png` du dossier courant, s'il y en avait.
- `-X exclusions.txt` : `.cache` et `logo.png` sont écartés ; le dossier `images/` reste, vide.
- Usage réel : la tâche planifiée ne change plus ; on modifie seulement `exclusions.txt`.

**Erreur classique**

- Écrire les apostrophes **dans** `exclusions.txt` (`'*.png'`) : dans le fichier, le shell n'intervient pas, les apostrophes font partie du motif, qui ne correspond plus à rien. `logo.png` est archivé quand même, sans aucun message.

</details>

### Ex 50 · P5 · Archiver les vieux journaux, puis libérer la place

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Prépare un dossier de journaux d'âges différents :

```bash
mkdir -p logs
for j in 1 2 3 4 5; do echo "journal $j" > logs/app$j.log; done
touch -d '15 days ago' logs/app1.log logs/app2.log
touch -d '9 days ago' logs/app3.log
```

Mets dans `vieux_logs.tar.gz` les journaux de `logs` qui ont plus de 7 jours, en passant par la liste triée `vieux.txt`, **et** supprime-les du disque dans la même commande `tar`. Affiche ensuite ce qui reste dans `logs`, puis le contenu de l'archive.

**Résultat attendu :**

```text
app4.log  app5.log
logs/app1.log
logs/app2.log
logs/app3.log
```

<details><summary>Rappel</summary>

**Rappel · archiver puis supprimer** (hors cours) — `tar --remove-files` supprime chaque fichier du disque **après** l'avoir ajouté à l'archive. Si l'archivage échoue, les fichiers restent.

Exemple d'une autre forme : `tar -czf export.tar.gz --remove-files export` archive le dossier `export` puis le fait disparaître.

</details>

<details><summary>Indice</summary>

Quelle recherche donne les journaux de plus de 7 jours (ex 44) ? Quelle option de l'archiveur lit une liste (ex 28) ? Et quelle option longue supprime les originaux ?

</details>

<details><summary>Solution</summary>

```bash
find logs -name '*.log' -mtime +7 | sort > vieux.txt
tar -czf vieux_logs.tar.gz -T vieux.txt --remove-files
ls logs
tar -tzf vieux_logs.tar.gz
```

**Décomposition**

- `vieux.txt` : `app1.log`, `app2.log`, `app3.log`.
- `--remove-files` : les trois disparaissent du disque une fois archivés.
- Usage réel : c'est ce que fait `logrotate` sur les journaux du système (ex 41) : on garde l'historique, compressé, et on libère la place.

**Erreur classique**

- `find logs -mtime +7 -delete`, puis `tar` : les journaux sont supprimés **avant** d'être archivés. Toujours archiver d'abord, et laisser `tar` supprimer.

</details>

---

## Palier 5 — Dépassement · D. Formats et outils (ex 51 à 55)

Reconnaître ce qu'on a réellement entre les mains : un nom de fichier n'est qu'une étiquette, et une archive reçue d'ailleurs peut éparpiller ses fichiers dans ton dossier.

### Ex 51 · P5 · Le quatrième compresseur

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Ajoute à la comparaison de l'ex 8 une archive `j.tar.zst` de `journal.log`, compressée avec **zstd**. Affiche ensuite les noms des quatre archives `j.tar.*`, de la plus grosse à la plus petite.

**Résultat attendu :**

```text
@@OUT@@
```

<details><summary>Indice</summary>

Pour zstd, il n'y a pas de lettre courte : quelle option longue le cours donne-t-il ?

</details>

<details><summary>Solution</summary>

```bash
tar --zstd -cf j.tar.zst journal.log
ls -S j.tar.*
```

**Décomposition**

- `--zstd` : compression zstd, suffixe `.tar.zst`.
- Sur ce journal, zstd compresse mieux que gzip ou bzip2, sans égaler xz.
- Sa vraie force est la **vitesse** : sur de gros volumes, il compresse et décompresse bien plus vite que xz. C'est pour ça que de plus en plus de systèmes l'adoptent.

**Erreur classique**

- `tar -cZf j.tar.zst journal.log` : `-Z` majuscule est l'ancien `compress` (suffixe `.Z`), sans rapport avec zstd, et absent d'Ubuntu : `/bin/sh: 1: compress: not found`, puis `tar: Child returned status 127`.

**Pour aller plus loin**

- `time tar --zstd -cf j.tar.zst journal.log` puis `time tar -cJf j.tar.xz journal.log` : la ligne `real` donne la durée de chaque compression. Sur un fichier de 130 Ko, les deux sont instantanés ; sur des gigaoctets, l'écart se compte en minutes.

</details>

### Ex 52 · P5 · Ce que contient vraiment un fichier

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Prépare une archive au nom trompeur, créée **sans** compression :

```bash
tar -cf faux.tar.gz docs
```

Fais dire au système ce que sont réellement `faux.tar.gz`, `journal.tar.gz` et `j.tar.xz`, en ne gardant que le début de chaque description, jusqu'à la première virgule.

**Résultat attendu :**

```text
faux.tar.gz:    POSIX tar archive (GNU)
journal.tar.gz: gzip compressed data
j.tar.xz:       XZ compressed data
```

<details><summary>Rappel</summary>

**Rappel · reconnaître un format** (hors cours) — `file fichier` lit le **début** du fichier et en déduit son type, sans tenir compte du nom. Avec plusieurs fichiers, il aligne les descriptions.

Exemple d'une autre forme : `file /usr/bin/ls` répond qu'il s'agit d'un programme (`ELF 64-bit`).

</details>

<details><summary>Indice</summary>

Quel outil examine le contenu plutôt que le nom ? Et quel filtre coupe chaque ligne à la première virgule (fiche mix-2) ?

</details>

<details><summary>Solution</summary>

```bash
file faux.tar.gz journal.tar.gz j.tar.xz | cut -d, -f1
```

**Décomposition**

- `faux.tar.gz` : une archive `tar` simple, malgré son nom.
- `journal.tar.gz` : vraiment compressé par gzip ; `j.tar.xz` : par xz.
- `cut -d, -f1` : la suite de la description (taille d'origine, options) ne sert pas ici.
- Usage réel : avant de passer une heure sur « l'archive est corrompue », vérifier ce qu'elle est.

**Erreur classique**

- `tar -tzf faux.tar.gz` : on fait confiance au nom. `gzip: stdin: not in gzip format`, puis `tar: Child returned status 1`. Ici, `tar -tf`, sans `-z`, reconnaît le vrai format et marche.

</details>

### Ex 53 · P5 · Laisser le nom choisir la compression

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Crée `docs.tar.xz`, l'archive du dossier `docs`, **sans** écrire de lettre de compression : `tar` doit la déduire du suffixe du nom. Vérifie ensuite le vrai format du fichier, comme à l'ex 52.

**Résultat attendu :**

```text
docs.tar.xz: XZ compressed data
```

<details><summary>Rappel</summary>

**Rappel · compression automatique** (hors cours) — `tar -a` (« auto-compress ») choisit la compression d'après le suffixe du nom de l'archive : `.gz`, `.bz2`, `.xz`, `.zst`. Sans `-a`, le suffixe n'est qu'une étiquette (ex 52).

Exemple d'une autre forme : `tar -caf bureau.tar.zst docs config` crée une archive zstd de deux dossiers.

</details>

<details><summary>Indice</summary>

Quelle option ajouter à la création pour que le nom décide ?

</details>

<details><summary>Solution</summary>

```bash
tar -caf docs.tar.xz docs
file docs.tar.xz | cut -d, -f1
```

**Décomposition**

- `-a` : `.xz` dans le nom, donc compression xz.
- Usage réel : dans une tâche planifiée, on change de compression en changeant seulement le nom, sans toucher aux options.

**Erreur classique**

- `tar -cf docs.tar.xz docs`, sans `-a` : le piège de l'ex 52, un `tar` simple nommé `.xz`.

</details>

### Ex 54 · P5 · Les deux couches d'une archive compressée

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Un `.tar.xz`, c'est une archive `tar` **dans** une couche de compression xz. Retire seulement la couche de compression de `j.tar.xz`, **en gardant** l'original : tu obtiens `j.tar`. Affiche le type de `j.tar`, puis son contenu.

**Résultat attendu :**

```text
j.tar: POSIX tar archive (GNU)
journal.log
```

<details><summary>Indice</summary>

À l'ex 29, quelle option de gzip gardait l'original ? Le programme xz a la même, plus une option qui décompresse au lieu de compresser : laquelle ?

</details>

<details><summary>Solution</summary>

```bash
xz -dk j.tar.xz
file j.tar
tar -tf j.tar
```

**Décomposition**

- `xz -d` : décompresse ; `-k` : garde `j.tar.xz`.
- `j.tar` : une archive `tar` simple, qui contient `journal.log`.
- C'est ce que fait `tar -xJf` en une seule commande : décompresser, puis désarchiver. Même chose pour `gzip -d`, `bzip2 -d` et `zstd -d`.

**Erreur classique**

- `xz -d j.tar.xz` sans `-k` : `j.tar.xz` disparaît, remplacé par `j.tar`. Sur une sauvegarde, on perd l'original compressé.

</details>

### Ex 55 · P5 · Une archive reçue d'ailleurs

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Prépare une archive comme on en reçoit, rangée **sans** dossier commun :

```bash
tar -cf livraison.tar -C site index.html notes.txt css
```

Un prestataire t'envoie `livraison.tar`. Avant d'extraire, affiche la liste des éléments de **premier niveau** de l'archive, sans doublon. S'il y en a plus d'un, l'archive s'éparpillerait dans ton dossier courant. Extrais-la donc dans un dossier `livraison` créé pour l'occasion, puis affiche son arborescence triée.

**Résultat attendu :**

```text
css
index.html
notes.txt
livraison
livraison/css
livraison/css/style.css
livraison/index.html
livraison/notes.txt
```

<details><summary>Indice</summary>

Dans la liste de l'archive, le premier niveau est ce qui précède le premier `/`. Quels filtres de la fiche mix-2 découpent avant le `/`, puis trient en supprimant les doublons ?

</details>

<details><summary>Solution</summary>

```bash
tar -tf livraison.tar | cut -d/ -f1 | sort -u
mkdir -p livraison
tar -xf livraison.tar -C livraison
find livraison | sort
```

**Décomposition**

- `cut -d/ -f1` : garde ce qui précède le premier `/` ; `sort -u` : trie et enlève les doublons.
- Trois éléments de premier niveau : l'archive n'a pas de dossier commun.
- `-C livraison` : tout atterrit dans un dossier neuf, rien ne se mélange ni ne s'écrase.

**Erreur classique**

- `tar -xf livraison.tar` dans un dossier de travail : les fichiers s'éparpillent, et un `index.html` existant est **écrasé sans question**. Une archive de ce genre s'appelle une « tarbomb ».

</details>

---

## Palier 5 — Dépassement · E. Le plan de sauvegarde complet (ex 56 à 60)

Un cabinet te confie ses dossiers `docs` et `config`. Il veut : une archive par nuit à 1 h 15, datée, sans les photos `.jpg` ; une vérification à 1 h 45, notée dans un journal ; une rotation à 2 h qui garde 14 jours ; et la certitude qu'on sait restaurer un fichier. Tu écris le plan dans un fichier, tu le testes comme `cron` l'exécutera, puis tu l'installes.

### Ex 56 · P5 · Écrire le plan

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Crée le dossier `plan`. Écris le fichier `plan.cron` : trois lignes de réglages (shell `/bin/sh`, `PATH` `/usr/bin:/bin`, aucun courrier), puis la tâche de 1 h 15, qui se place dans `mix-4` puis crée `plan/cabinet_<date du jour>.tar.gz` à partir de `docs` et `config`, sans les fichiers `*.jpg`. N'installe pas encore : affiche le fichier.

**Résultat attendu :** replié ci-dessous, car il montre les lignes à écrire. Ouvre-le pour comparer, une fois ton fichier écrit.

<details><summary>Résultat attendu</summary>

- Contenu de `plan.cron` :

```text
SHELL=/bin/sh
PATH=/usr/bin:/bin
MAILTO=""
15 1 * * * cd /home/maxime/entrainement/mix-4 && tar -czf plan/cabinet_$(date +\%F).tar.gz --exclude='*.jpg' docs config
```

</details>

<details><summary>Indice</summary>

Les ex 38 et 47 ont tous les morceaux : l'en-tête, le `cd` en début de commande, le `\%`. Quelle option exclut un motif (ex 10) ?

</details>

<details><summary>Solution</summary>

```bash
mkdir -p plan
cat > plan.cron << 'EOF'
SHELL=/bin/sh
PATH=/usr/bin:/bin
MAILTO=""
15 1 * * * cd /home/maxime/entrainement/mix-4 && tar -czf plan/cabinet_$(date +\%F).tar.gz --exclude='*.jpg' docs config
EOF
cat plan.cron
```

**Décomposition**

- L'en-tête rend l'environnement **explicite** : quiconque lit le fichier sait dans quelles conditions tournent les tâches.
- `cd /home/maxime/entrainement/mix-4 &&` : les chemins `plan`, `docs` et `config` deviennent sûrs (ex 47).
- `--exclude='*.jpg'` avant les dossiers à archiver.
- `<< 'EOF'` avec apostrophes : le shell ne touche ni à `$(date)`, ni à `\%F`.

**Erreur classique**

- `<< EOF` sans apostrophes : le shell exécute `$(date +\%F)` **en écrivant le fichier**. La ligne contient alors une date fixe, et chaque nuit écrase la même archive.

</details>

### Ex 57 · P5 · Tester le plan comme cron l'exécutera

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Sans attendre la nuit, lance la **commande** de la dernière ligne de `plan.cron` (sans ses 5 champs de temps) dans l'environnement de `cron` (ex 37), en la lisant directement dans le fichier, pour tester exactement ce qui est écrit. Affiche ensuite le nombre d'éléments du dossier `plan`, puis la liste triée de l'archive créée. Si tout est juste, installe `plan.cron` comme ta crontab : il remplace les tâches d'entraînement de la fiche.

**Résultat attendu :**

```text
@@OUT@@
```

<details><summary>Indice</summary>

Une ligne de crontab est faite de champs séparés par un espace : à partir de quel numéro de champ commence la commande ? Comment donner ce texte à `/bin/sh`, dans l'environnement de l'ex 37 ?

</details>

<details><summary>Solution</summary>

```bash
env -i PATH=/usr/bin:/bin /bin/sh -c "$(tail -n 1 plan.cron | cut -d' ' -f6-)"
ls plan | wc -l
tar -tzf plan/cabinet_*.tar.gz | sort
crontab plan.cron
```

**Décomposition**

- `tail -n 1 plan.cron | cut -d' ' -f6-` : la dernière ligne, à partir du 6e champ, donc la commande seule.
- `"$( )"` : ce texte devient la commande donnée à `sh -c`. C'est `sh` qui calcule alors `$(date +\%F)`, en enlevant l'antislash, comme `cron`.
- Une seule archive, sans `photo.jpg`, avec des chemins courts.
- On teste le **fichier**, pas une commande retapée à la main : une faute de frappe dans `plan.cron` apparaît maintenant, pas dans un mois.

**Erreur classique**

- Deux espaces entre deux champs de temps (`15  1 * * *`) : `cron` l'accepte, mais `cut -d' '` compte un champ vide de plus, et le test lance un morceau de ligne. Dans un fichier de crontab, garde un seul espace.

</details>

### Ex 58 · P5 · Vérification et rotation dans le plan

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Prépare une vieille archive, pour que la rotation ait quelque chose à faire :

```bash
touch -d '20 days ago' plan/cabinet_2026-01-01.tar.gz
```

Ajoute à `plan.cron` deux tâches :

- à 1 h 45, depuis `mix-4`, vérifier l'archive **du jour** et ajouter `<date> OK` ou `<date> ECHEC` à `plan/verif.log`, sans rien afficher ;
- à 2 h, supprimer les archives `cabinet_*.tar.gz` de `plan` de plus de 14 jours.

Teste chacune des deux commandes comme à l'ex 57, en les retrouvant dans le fichier par le début de leur ligne. Affiche ensuite le 2e champ de `plan/verif.log`, le nombre d'éléments de `plan`, puis réinstalle `plan.cron` et affiche le nombre de tâches actives (les lignes qui commencent par un chiffre).

**Résultat attendu :**

```text
@@OUT@@
```

<details><summary>Indice</summary>

La vérification reprend l'ex 45, avec le nom daté de l'ex 56 à la place du classement par date. La rotation reprend l'ex 44. Pour retrouver une ligne par son début, quel filtre et quel motif ?

</details>

<details><summary>Solution</summary>

```bash
cat >> plan.cron << 'EOF'
45 1 * * * cd /home/maxime/entrainement/mix-4 && tar -tzf plan/cabinet_$(date +\%F).tar.gz > /dev/null 2>&1 && echo "$(date +\%F) OK" >> plan/verif.log || echo "$(date +\%F) ECHEC" >> plan/verif.log
0 2 * * * find /home/maxime/entrainement/mix-4/plan -name 'cabinet_*.tar.gz' -mtime +14 -delete
EOF
env -i PATH=/usr/bin:/bin /bin/sh -c "$(grep '^45 1 ' plan.cron | cut -d' ' -f6-)"
env -i PATH=/usr/bin:/bin /bin/sh -c "$(grep '^0 2 ' plan.cron | cut -d' ' -f6-)"
cut -d' ' -f2 plan/verif.log
ls plan | wc -l
crontab plan.cron
crontab -l | grep -c '^[0-9]'
```

**Décomposition**

- `cat >> plan.cron << 'EOF'` : **ajoute** deux lignes à la fin du fichier.
- `OK` : l'archive du jour est lisible.
- `2` : il reste l'archive du jour et `verif.log` ; la vieille archive a été supprimée par la rotation.
- `3` : trois tâches actives. Les lignes de réglages commencent par une lettre et ne sont pas comptées.
- L'ordre des heures compte : sauvegarde à 1 h 15, vérification à 1 h 45, rotation à 2 h. La rotation ne passe qu'**après** la vérification de la nuit.

**Erreur classique**

- Vérifier une archive par `ls -t` (ex 45) dans le plan : si la sauvegarde de la nuit a échoué, on vérifie celle de la veille, et le journal dit `OK`. Le nom daté du jour fait échouer la vérification s'il n'y a pas d'archive du jour.

</details>

### Ex 59 · P5 · Restaurer un fichier de la dernière nuit

**Dossier :** `~/entrainement/mix-4`

**Consigne :** Le cabinet a écrasé son budget. Sans connaître le nom exact de l'archive, extrais `docs/budget.csv` de la **plus récente** archive `cabinet_*.tar.gz` de `plan`, dans un nouveau dossier `retour`, puis affiche le fichier restauré.

**Résultat attendu :**

- Contenu de `retour/docs/budget.csv` :

```text
poste;montant
materiel;1200
formation;800
```

<details><summary>Indice</summary>

Comment obtenir le nom de l'archive la plus récente (ex 43) ? Pourquoi limiter la recherche aux noms `cabinet_*` ?

</details>

<details><summary>Solution</summary>

```bash
mkdir -p retour
tar -xzf "$(ls -t plan/cabinet_*.tar.gz | head -n 1)" -C retour docs/budget.csv
cat retour/docs/budget.csv
```

**Décomposition**

- `ls -t plan/cabinet_*.tar.gz | head -n 1` : la plus récente des archives, quel que soit son nom.
- `-C retour docs/budget.csv` : un seul fichier, à part. On compare avant de le remettre en place, pour ne rien écraser d'autre.

**Erreur classique**

- `ls -t plan/*` : le fichier le plus récent du dossier est `verif.log`, écrit après l'archive. `tar` tente de le décompresser : `gzip: stdin: not in gzip format`.

</details>

### Ex 60 · P5 · Ranger sans rien laisser tourner

**Dossier :** `~/entrainement/mix-4`

**Consigne :** La fiche est finie. Garde une copie de ta crontab actuelle dans `plan_final.cron`, pour pouvoir la réinstaller plus tard. Supprime ensuite ta crontab, vérifie qu'elle a disparu, et supprime, **sans message d'erreur** s'ils n'existent pas, les fichiers que les tâches des ex 14 à 17 ont pu créer dans `/tmp` : `test.log`, `memoire.log` et `arp.log`.

**Résultat attendu :**

```text
@@OUT@@
```

- Contenu de `plan_final.cron` : les 6 lignes de `plan.cron`.

<details><summary>Indice</summary>

Dans quel ordre : la copie, puis la suppression, ou l'inverse (ex 12) ? Quelle option de la suppression ne dit rien quand un fichier n'existe pas ?

</details>

<details><summary>Solution</summary>

```bash
crontab -l > plan_final.cron
crontab -r
crontab -l
rm -f /tmp/test.log /tmp/memoire.log /tmp/arp.log
```

**Décomposition**

- La copie **avant** `crontab -r` : le réflexe de l'ex 12.
- `rm -f` : aucun message pour un fichier absent ; ces fichiers n'existent que si `cron` a tourné aux heures prévues.
- Une tâche oubliée continue de tourner des mois : sur un vrai serveur, on ne laisse jamais de tâche d'essai derrière soi.

**Erreur classique**

- `crontab -r` d'abord : la crontab est perdue. La copie affiche alors `no crontab for maxime` à l'écran, car c'est un message d'erreur, qui ne va pas dans le fichier, et `plan_final.cron` est vide.

**Pour aller plus loin**

- Si tu avais sauvegardé ta crontab avant la fiche (Mode d'emploi), réinstalle-la maintenant : `crontab ~/crontab.avant-mix4`.

</details>

---

## Mémo de la fiche

```text
tar -czf a.tar.gz -C dir d       → créer, compresser, chemins courts
tar -tf a.tar.gz | sort          → lister (compression reconnue seule)
tar -xf a.tar -C dest membre     → extraire un seul fichier, ailleurs
tar -xkf  -xOf  -df              → sans écraser, vers l'écran, comparer au disque
find d -newer r | tar -czf a -T -   → sauvegarde incrémentale
crontab -l > f ; crontab f       → sauvegarder, installer sa crontab
m h jm mois js commande          → */2  1-5  1,7  @daily ; \% ; chemins complets
env -i PATH=/usr/bin:/bin /bin/sh -c 'cmd'   → tester comme cron
ls -t | tail -n +4 ; find -mtime +7 -delete  → rotation par nombre, par âge
file a.tar.gz ; diff -r a b      → vrai format ; restauration identique
```

## Je sais faire

- [ ] créer, lister, extraire une archive, compressée ou non, et restaurer un seul fichier ailleurs ;
- [ ] choisir ce qui entre dans une archive : `-C`, exclusions, liste de fichiers ;
- [ ] vérifier une archive, la comparer au disque, et prouver qu'une restauration est identique ;
- [ ] écrire une ligne de crontab avec listes, plages, pas et raccourcis, sans l'effet de bord jour du mois / jour de la semaine ;
- [ ] protéger `%`, écrire des chemins complets, envoyer sortie et erreurs dans un journal ;
- [ ] tester une tâche dans l'environnement de `cron` avant de la planifier ;
- [ ] sauvegarder, modifier et restaurer ma crontab sans rien perdre ;
- [ ] mettre en place une sauvegarde datée, vérifiée, avec rotation par nombre ou par âge.

*Après la fiche, réponds : « suite », « encore », « plus facile », « plus dur », ou « bloqué ex N : ma commande → ce que j'obtiens ».*
