# Linux · Flux et filtres — Série 1 : Redirections

**Notions couvertes :** les 3 flux et leurs numéros (0 = entrée, 1 = sortie, 2 = erreurs), `<`, `>`, `>>`, `2>`, `2>>`, `2>&1`, `&>`, `/dev/null`, saisie au clavier terminée par `Ctrl+D`. Outils : `echo`, `cat`, `wc`, `ls`.

**Paliers :** P1 Échauffement ×10 · P2 Assemblage ×10 · P3 Niveau cours ×8 · P5 Dépassement ×2

**Durée estimée :** 1 h à 1 h 15 (préparation 10 min, puis 1 à 3 min par exercice).

**Vérifié sur :** Ubuntu 24.04 (GNU coreutils 9.4, bash 5.2), utilisateur non-root, système en anglais puis en français. Chaque résultat attendu est la sortie réelle des commandes.

**Plan :** Mode d'emploi · 0. Préparation · Palier 1 (ex 1 à 10) · Palier 2 (ex 11 à 20) · Palier 3 (ex 21 à 28) · Palier 5 (ex 29 et 30) · Mémo · Je sais faire

---

## Mode d'emploi

- **Préparation (section 0) :** tu **copies-colles** 4 blocs gris, numérotés Bloc 1 à Bloc 4, dans l'ordre, sans rien modifier.
- **Exercices :** tu **tapes toi-même** tes commandes. Pour chaque exercice :
  1. lis la **Consigne** ;
  2. cherche la commande et lance-la ;
  3. compare avec le **Résultat attendu**. Il montre ce qui doit apparaître à l'écran ou dans les fichiers, jamais la commande ;
  4. si tu bloques, ouvre les aides repliées, dans l'ordre :
     - **Rappel** (exercices 1 à 10 seulement) : la syntaxe de la notion nouvelle, si tu l'as oubliée ;
     - **Indice** : une piste, pas la réponse ;
     - **Solution** en dernier : la commande, son explication morceau par morceau, et l'erreur classique.
- **Exercices de prédiction (11, 24, 29, 30) :** écris d'abord ta prédiction. Le résultat attendu est replié pour ne pas te la souffler.
- **Messages d'erreur :** ils sont donnés en anglais, avec la version française juste en dessous. Ton système affiche l'une ou l'autre selon sa langue (voir 0.4).
- **Exemples dans les rappels :** tu peux les lancer pour voir, ils ne gênent pas les exercices.

---

## 0. Préparation (une seule fois, environ 10 min)

### 0.1 Ouvrir un terminal Ubuntu (pas PowerShell)

- Ouvre l'appli **Ubuntu** depuis le menu Démarrer.
- Ou, dans une fenêtre VS Code ouverte depuis Ubuntu (`WSL: Ubuntu` en bas à gauche) : menu **Terminal → Nouveau terminal**.
- Regarde l'**invite**, c'est-à-dire le texte au début de la ligne où tu tapes. Elle doit finir par `maxime@…:~$`. Si tu vois `PS C:\…>`, tu es dans PowerShell : aucune commande de cette fiche n'y fonctionnera.

### 0.2 La méthode pour copier-coller un bloc

Rien à coller pour l'instant : voici la méthode, que tu appliqueras aux blocs 1 à 4.

1. **Copier :** dans l'aperçu Markdown de VS Code, sélectionne à la souris **tout** le texte du bloc gris, du premier au dernier caractère, puis `Ctrl+C`.
2. **Coller :** clique dans le terminal, puis clic droit ou `Ctrl+Shift+V` dans l'appli Ubuntu, ou `Ctrl+V` dans le terminal de VS Code. Si Windows prévient que tu colles plusieurs lignes, confirme (« Coller quand même »).
3. **Lancer : appuie sur Entrée.** Le texte collé s'affiche mais **ne s'exécute pas tout seul**. C'est Entrée qui lance toutes les lignes collées.
4. **Comparer** ce qui s'affiche avec « Tu dois voir ».

Si, après Entrée, l'invite devient un simple `> ` (au lieu de `maxime@…$`) et que plus rien ne se passe, il manquait la dernière ligne `EOF` du bloc 3 dans ta sélection. Tape `EOF` puis Entrée : l'invite normale revient. Recolle alors le bloc 3 en entier.

### 0.3 Bloc 1 — créer le dossier de travail

Copie-colle ce bloc, puis Entrée :

```bash
mkdir -p ~/entrainement/flux && cd ~/entrainement/flux
pwd
```

Tu dois voir :

```text
/home/maxime/entrainement/flux
```

⚠️ Chaque nouveau terminal démarre dans ton dossier personnel `~`. Refais `cd ~/entrainement/flux` à chaque fois. Si une commande répond `No such file or directory` à propos de `stock.txt`, c'est presque toujours ça.

### 0.4 Bloc 2 — vérifier les outils et le système

Copie-colle ce bloc, puis Entrée :

```bash
for o in ip less; do command -v $o >/dev/null && echo "$o OK" || echo "$o MANQUANT"; done
echo "LANG=$LANG"
ls --version
```

Tu dois voir ceci, suivi de quelques lignes de copyright de `ls --version`, à ignorer :

```text
ip OK
less OK
LANG=C.UTF-8
ls (GNU coreutils) 9.4
```

- **Si un outil est `MANQUANT` :** tape `sudo apt update && sudo apt install -y iproute2 less`. Ton mot de passe Linux est demandé, et rien ne s'affiche pendant que tu le tapes : c'est normal. `ip` fait partie du paquet `iproute2`. Ces deux outils ne servent pas dans cette série, mais dans les suivantes.
- **Langue :** elle décide de la langue des messages d'erreur. `LANG=C.UTF-8`, ou une valeur qui commence par `en_` (comme `en_US.UTF-8`) → anglais, le cas habituel sous WSL. `LANG=fr_FR.UTF-8` → français.
- **Version (1re ligne de `ls --version`) :**
  - `GNU coreutils 9.4` → Ubuntu 24.04 : tout est identique à cette fiche.
  - `GNU coreutils 8.32` → Ubuntu 22.04 : identique, sauf qu'en français le message dit « de ce **type** » au lieu de « de ce **nom** ».
  - `uutils coreutils` → Ubuntu 26.04 (outils réécrits en Rust) : mêmes commandes et mêmes contenus de fichiers. En français, les messages sont formulés autrement (« Aucun fichier ou répertoire de ce type », « Permission refusée »). Je n'ai pas pu exécuter cette version : si un affichage de `wc` diffère d'un espace d'alignement, ce n'est pas une erreur de ta part.

### 0.5 Bloc 3 — créer les fichiers de données

Ce bloc est long : vérifie que ta sélection va jusqu'au **dernier** `EOF`. Copie-colle-le, puis Entrée.

```bash
cd ~/entrainement/flux
cat > stock.txt << 'EOF'
pommes;fruits;120;2
lait;cremerie;45;1
riz;epicerie;9;3
laitue;legumes;25;2
beurre;cremerie;30;4
bananes;fruits;100;2
pates;epicerie;10;1
yaourts;cremerie;64;3
oranges;fruits;8;5
EOF
cat > trains.txt << 'EOF'
numero:depart:arrivee:heure
tgv8512:paris:lyon:07h12
ter4401:lyon:grenoble:08h05
tgv6203:marseille:paris:09h30
ic3610:bordeaux:toulouse:10h45
ter8807:nantes:rennes:12h20
EOF
cat > notes_a.txt << 'EOF'
alice 14
bruno 9
chloe 17
david 11
EOF
cat > notes_b.txt << 'EOF'
emma 15
farid 8
gael 12
hugo 19
ines 10
EOF
mkdir -p archives
cat > archives/janvier.txt << 'EOF'
ventes janvier 1200
EOF
cat > archives/fevrier.txt << 'EOF'
ventes fevrier 950
EOF
cat > archives/mars.txt << 'EOF'
ventes mars 1430
EOF
```

Tu dois voir : le terminal réaffiche les lignes collées (parfois avec `> ` devant), puis l'invite revient, **sans aucun message**. C'est normal : ce bloc crée des fichiers, il n'affiche rien. La vérification se fait avec le bloc 4.

Ce que contiennent ces fichiers :

- `stock.txt` : produit;rayon;quantite;prix, séparés par `;` (9 produits) ;
- `trains.txt` : une ligne d'en-tête, puis 5 trains, champs séparés par `:` ;
- `notes_a.txt` et `notes_b.txt` : deux groupes d'élèves, « prénom note » séparés par un espace ;
- `archives/` : un petit fichier de ventes par mois.

Ne crée jamais ces fichiers avec un éditeur Windows (Bloc-notes, VS Code côté Windows) : il ajoute des fins de ligne Windows (CRLF) qui faussent `wc`, `grep`, `sort` et `uniq`.

Ces noms ne doivent **pas** exister, ils servent à provoquer des erreurs : `fantome.txt`, `absent.txt`, `absent1.txt`, `absent2.txt`, `archives/avril.txt`.

### 0.6 Bloc 4 — vérifier que tout est en place

Copie-colle ce bloc, puis Entrée :

```bash
ls -l
ls archives
cat notes_a.txt
```

Tu dois voir ceci. Chez toi, la date et l'heure seront différentes, et les droits peuvent s'afficher `-rw-rw-r--` au lieu de `-rw-r--r--` :

```text
total 20
drwxr-xr-x 2 maxime maxime 4096 Nov  1 11:40 archives
-rw-r--r-- 1 maxime maxime   35 Nov  1 11:40 notes_a.txt
-rw-r--r-- 1 maxime maxime   40 Nov  1 11:40 notes_b.txt
-rw-r--r-- 1 maxime maxime  179 Nov  1 11:40 stock.txt
-rw-r--r-- 1 maxime maxime  170 Nov  1 11:40 trains.txt
fevrier.txt  janvier.txt  mars.txt
alice 14
bruno 9
chloe 17
david 11
```

Ce qui compte, ce sont les **tailles 35, 40, 179 et 170**. Une taille différente (par exemple 188 pour `stock.txt`) veut dire que le collage a été abîmé ou fait depuis Windows : recolle le bloc 3, il réécrit les fichiers.

Si un fichier de données est abîmé pendant la série (c'est possible, voir ex 4 et ex 13), recolle simplement le bloc 3, puis Entrée.

---

## Palier 1 — Échauffement (ex 1 à 10)

Une notion nouvelle par exercice, une seule commande à trouver. Sa syntaxe est dans le **Rappel** replié de l'exercice : ne l'ouvre que si tu en as besoin.

### Ex 1 · P1 · wc

**Dossier :** `~/entrainement/flux`

**Consigne :** Avec **une seule** commande, affiche les trois compteurs (lignes, mots, caractères) de `stock.txt` **et** de `notes_a.txt`. Puis explique : pourquoi `stock.txt` a-t-il autant de mots que de lignes, alors que `notes_a.txt` en a deux fois plus ?

**Résultat attendu :**

```text
  9   9 179 stock.txt
  4   8  35 notes_a.txt
 13  17 214 total
```

<details><summary>Rappel</summary>

**Rappel · `wc`** — `wc f` affiche 3 compteurs (lignes, mots, caractères), puis le nom de `f`. L'option `-l` limite l'affichage aux lignes.

Exemple : `wc -l notes_b.txt` affiche `5 notes_b.txt`.

</details>

<details><summary>Indice</summary>

`-l` *limite* l'affichage aux lignes : ici, tu veux les trois compteurs. `wc` accepte plusieurs noms de fichiers à la suite. Pour la question, compare une ligne de chaque fichier : qu'est-ce qui sépare les morceaux ?

</details>

<details><summary>Solution</summary>

```bash
wc stock.txt notes_a.txt
```

**Décomposition**

- `wc` sans option affiche les 3 compteurs de chaque fichier : lignes, mots, caractères, puis le nom.
- Avec plusieurs fichiers, `wc` ajoute une ligne `total` et aligne les nombres à droite.
- `wc` sépare les mots sur les espaces et les retours à la ligne, pas sur `;`.
  - Dans `notes_a.txt`, `alice 14` contient un espace : 2 mots par ligne, donc 8 mots.
  - Dans `stock.txt`, `pommes;fruits;120;2` ne contient aucun espace : **1 seul** mot par ligne, donc 9 mots.

**Exactitude**

- Le cours parle de « caractères ». En réalité, `wc` compte des **octets**. C'est identique ici, car les données n'ont pas d'accents, mais un `é` compterait pour 2.

**Erreur classique**

- `wc: stock.txt: No such file or directory` : tu n'es pas dans le bon dossier. Fais `cd ~/entrainement/flux`.

</details>

### Ex 2 · P1 · cat plusieurs fichiers

**Dossier :** `~/entrainement/flux`

**Consigne :** Affiche les deux groupes d'élèves à la suite, avec une seule commande : **le groupe B** (`notes_b.txt`) **d'abord**, puis le groupe A (`notes_a.txt`).

**Résultat attendu :**

```text
emma 15
farid 8
gael 12
hugo 19
ines 10
alice 14
bruno 9
chloe 17
david 11
```

<details><summary>Rappel</summary>

**Rappel · `cat`** — `cat f` affiche le fichier `f`. Avec plusieurs noms, `cat` affiche les fichiers les uns après les autres : c'est la **concaténation**.

Exemple : `cat archives/mars.txt` affiche `ventes mars 1430`.

</details>

<details><summary>Indice</summary>

Une seule commande peut recevoir plusieurs noms de fichiers. Qu'est-ce qui décide de l'ordre d'affichage ?

</details>

<details><summary>Solution</summary>

```bash
cat notes_b.txt notes_a.txt
```

**Décomposition**

- `cat` reçoit deux noms et les affiche dans l'ordre où ils sont écrits : B, puis A.

**Erreur classique**

- Une virgule entre les noms : `cat notes_b.txt, notes_a.txt`. Le shell coupe sur les espaces, donc `cat` cherche un fichier nommé `notes_b.txt,` :
  `cat: notes_b.txt,: No such file or directory`
  (FR : `cat: notes_b.txt,: Aucun fichier ou dossier de ce nom`)
  Il affiche quand même le groupe A.

</details>

### Ex 3 · P1 · lecture du clavier

**Dossier :** `~/entrainement/flux`

**Consigne :** Sans créer de fichier, fais compter par `wc` les lignes que tu tapes toi-même : `farine`, `sucre`, `oeufs`. Seul le nombre de lignes doit s'afficher.

**Résultat attendu :** pendant la frappe, tes trois mots s'affichent, un par ligne. Après la fin de la saisie :

```text
3
```

<details><summary>Rappel</summary>

**Rappel · lecture du clavier (flux 0)** — lancée **sans nom de fichier**, une commande comme `cat` ou `wc` lit son entrée standard (flux 0), c'est-à-dire le clavier. Tape tes lignes avec Entrée après chacune, puis `Ctrl+D` sur une ligne vide pour signaler la fin (EOF).

Exemple : lance `cat` seul, tape `bonjour` puis Entrée : `cat` répète `bonjour`. Termine avec `Ctrl+D`.

</details>

<details><summary>Indice</summary>

Que lit `wc` quand on ne lui donne aucun fichier ? Quelle option garde seulement le nombre de lignes ? Et quelle touche dit « j'ai fini » ?

</details>

<details><summary>Solution</summary>

```bash
wc -l
```

Tape ensuite `farine` Entrée, `sucre` Entrée, `oeufs` Entrée, puis `Ctrl+D`.

**Décomposition**

- `wc` sans nom de fichier lit le flux 0, qui est le clavier par défaut.
- `-l` : seulement le nombre de lignes.
- `Ctrl+D` sur une ligne vide = fin de saisie. `wc` affiche alors son résultat, sans nom de fichier puisqu'il n'y en a pas.

**Erreurs classiques**

- `Ctrl+C` au lieu de `Ctrl+D` : la commande est **interrompue**, aucun résultat ne s'affiche.
- `Ctrl+D` juste après `oeufs`, sans Entrée : il faut l'appuyer deux fois, et tu obtiens `2`. `wc -l` compte les retours à la ligne, et la dernière ligne n'en a pas.

</details>

### Ex 4 · P1 · `<`

**Dossier :** `~/entrainement/flux`

**Consigne :** Affiche le nombre de lignes de `stock.txt`, **sans** que le nom du fichier apparaisse à côté.

**Résultat attendu :**

```text
9
```

<details><summary>Rappel</summary>

**Rappel · `<`** — `cmd < f` : c'est le **shell** qui ouvre `f` et le branche sur l'entrée standard (flux 0), à la place du clavier. La commande lit le contenu sans connaître le nom du fichier.

Exemple : `cat < archives/mars.txt` affiche `ventes mars 1430`, comme `cat archives/mars.txt`.

</details>

<details><summary>Indice</summary>

`wc` affiche le nom parce qu'il le connaît : c'est lui qui ouvre le fichier. Et si le fichier lui arrivait par son entrée standard, comme le clavier de l'ex 3 ?

</details>

<details><summary>Solution</summary>

```bash
wc -l < stock.txt
```

**Décomposition**

- `wc -l` : nombre de lignes.
- `< stock.txt` : le shell ouvre le fichier et le branche sur le flux 0. `wc` lit son entrée sans savoir d'où elle vient, donc il n'affiche pas de nom.
- Compare avec `wc -l stock.txt`, qui affiche `9 stock.txt` : là, `wc` reçoit le nom et ouvre le fichier lui-même.

**Erreur classique (dangereuse)**

- La flèche dans le mauvais sens : `wc -l > stock.txt`. Le shell **vide** `stock.txt` pour écrire dedans, puis `wc` attend le clavier. Sors avec `Ctrl+C`, puis recolle le bloc 3 pour recréer `stock.txt`.

</details>

### Ex 5 · P1 · `>`

**Dossier :** `~/entrainement/flux`

**Consigne :** Crée le fichier `titre.txt` contenant la phrase `inventaire du lundi`, sans éditeur et sans que rien ne s'affiche. Affiche ensuite le fichier pour vérifier.

**Résultat attendu :**

- À la création : rien à l'écran, l'invite revient.
- Contenu de `titre.txt` :

```text
inventaire du lundi
```

<details><summary>Rappel</summary>

**Rappel · `>` et `echo`** — `cmd > f` : la sortie standard (flux 1) part dans le fichier `f` au lieu de l'écran. `f` est **créé** s'il n'existe pas, **écrasé** s'il existe. `>` est l'abréviation de `1>`. La commande `echo texte` écrit `texte` sur le flux 1.

Exemple : `ls archives > liste_archives.txt` n'affiche rien ; la liste est dans le fichier.

</details>

<details><summary>Indice</summary>

Quelle commande écrit un texte sur la sortie standard ? Il reste à envoyer cette sortie ailleurs qu'à l'écran.

</details>

<details><summary>Solution</summary>

```bash
echo "inventaire du lundi" > titre.txt
cat titre.txt
```

**Décomposition**

- `echo "inventaire du lundi"` écrit la phrase sur le flux 1. Les guillemets gardent la phrase en un seul morceau.
- `> titre.txt` envoie le flux 1 dans `titre.txt` au lieu de l'écran : rien ne s'affiche.
- `cat titre.txt` sert à vérifier.

**Erreur classique**

- Oublier le `>` : `echo inventaire du lundi titre.txt` affiche `inventaire du lundi titre.txt` à l'écran. Le nom est devenu du texte, et aucun fichier n'est créé.

</details>

### Ex 6 · P1 · `>>`

**Dossier :** `~/entrainement/flux`

**Consigne :** Ajoute à `titre.txt` (créé à l'ex 5) une deuxième ligne, `inventaire du mardi`, sans perdre la première. Affiche le fichier.

**Résultat attendu :** contenu de `titre.txt` :

```text
inventaire du lundi
inventaire du mardi
```

<details><summary>Rappel</summary>

**Rappel · `>>`** — `cmd >> f` ajoute la sortie **à la fin** de `f`, sans effacer ce qu'il contient. Si `f` n'existe pas, il est créé.

Exemple : si `f` contient 2 lignes et que `cmd` en produit 1, après `cmd >> f` le fichier en a 3. Avec `>` à la place, il n'en aurait plus que 1.

</details>

<details><summary>Indice</summary>

Avec l'opérateur de l'ex 5, que deviendrait la première ligne ?

</details>

<details><summary>Solution</summary>

```bash
echo "inventaire du mardi" >> titre.txt
cat titre.txt
```

**Décomposition**

- `echo "inventaire du mardi"` écrit la ligne sur le flux 1.
- `>> titre.txt` l'ajoute à la fin du fichier, et la 1re ligne reste.

**Erreurs classiques**

- Un seul `>` : le fichier ne contient plus que `inventaire du mardi`.
- `inventaire du mardi` apparaît deux fois : tu as lancé la commande deux fois, et chaque exécution ajoute une ligne. Pour repartir de zéro, relance la commande de l'ex 5 (`>` recrée le fichier), puis celle-ci une seule fois.

</details>

### Ex 7 · P1 · `2>`

**Dossier :** `~/entrainement/flux`

**Consigne :** `ls stock.txt fantome.txt` affiche deux lignes : un nom trouvé et un message d'erreur. Relance-la pour que **seul le nom trouvé** reste à l'écran, le message d'erreur étant rangé dans `erreurs.txt`. Affiche ensuite `erreurs.txt`.

**Résultat attendu :**

- À l'écran :

```text
stock.txt
```

- Contenu de `erreurs.txt` :

```text
ls: cannot access 'fantome.txt': No such file or directory
```

En français : `ls: impossible d'accéder à 'fantome.txt': Aucun fichier ou dossier de ce nom`

<details><summary>Rappel</summary>

**Rappel · `2>`** — les messages d'erreur sortent par le **flux 2**, séparé du flux 1, même si les deux arrivent à l'écran. `cmd 2> f` envoie seulement le flux 2 dans `f`. Version ajout : `cmd 2>> f`.

Exemple : `cat absent.txt > vide.txt` affiche quand même l'erreur à l'écran, parce que `>` ne capture que le flux 1. `vide.txt` est créé, mais vide.

</details>

<details><summary>Indice</summary>

Quel numéro porte le flux des erreurs ? Il s'écrit collé devant le chevron, sans espace.

</details>

<details><summary>Solution</summary>

```bash
ls stock.txt fantome.txt 2> erreurs.txt
cat erreurs.txt
```

**Décomposition**

- `ls stock.txt fantome.txt` : `stock.txt` sort par le flux 1, le message sur `fantome.txt` par le flux 2.
- `2> erreurs.txt` détourne seulement le flux 2 vers le fichier : il ne reste que `stock.txt` à l'écran.
- Sans redirection, le message apparaît **avant** `stock.txt` : `ls` signale d'abord les noms introuvables, puis affiche ce qu'il a trouvé.

**Erreur classique**

- Un espace entre `2` et `>` : `ls stock.txt fantome.txt 2 > erreurs.txt`. Le `2` devient un nom de fichier à lister. Deux erreurs s'affichent à l'écran (`fantome.txt` et `'2'`), et c'est `stock.txt`, le flux 1, qui part dans `erreurs.txt`.

</details>

### Ex 8 · P1 · `/dev/null`

**Dossier :** `~/entrainement/flux`

**Consigne :** `ls /root` affiche un message d'erreur de droits. Lance-la de façon à ce que **rien** ne s'affiche, sans créer aucun fichier.

**Résultat attendu :** rien à l'écran, l'invite revient.

Pour mémoire, sans redirection la commande affiche :

```text
ls: cannot open directory '/root': Permission denied
```

En français : `ls: impossible d'ouvrir le répertoire '/root': Permission non accordée`

<details><summary>Rappel</summary>

**Rappel · `/dev/null`** — un fichier spécial qui avale tout ce qu'on y écrit. On l'utilise comme destination d'une redirection, pour **jeter** un flux.

Exemple : `echo test > /dev/null` n'affiche rien, et ne crée aucun fichier.

</details>

<details><summary>Indice</summary>

Par quel flux sort ce message, 1 ou 2 ? Le rappel montre la destination ; à toi de choisir le bon flux à y envoyer.

</details>

<details><summary>Solution</summary>

```bash
ls /root 2> /dev/null
```

**Décomposition**

- `ls /root` : `/root` est le dossier personnel de l'administrateur, interdit aux autres utilisateurs. Le refus est un message d'erreur, sur le flux 2.
- `2> /dev/null` envoie ce flux à la poubelle : l'écran reste vide.

**Exactitude**

- On présente souvent `/dev/null` comme un dossier poubelle. En réalité, c'est un **fichier spécial** (un périphérique). `ls -l /dev/null` affiche une ligne qui commence par `c` (périphérique « caractère »), là où un dossier commencerait par `d` :
  `crw-rw-rw- 1 root root 1, 3 <date> /dev/null`

**Erreurs classiques**

- `ls /root > /dev/null` : le message s'affiche toujours, parce que `>` ne jette que le flux 1.
- `ls /root` n'affiche **aucune** erreur : tu es connecté en `root` (invite qui finit par `#`). Fais l'exercice avec `ls /dossier_inexistant` à la place.

</details>

### Ex 9 · P1 · `2>&1`

**Dossier :** `~/entrainement/flux`

**Consigne :** Range la sortie normale **et** les erreurs de `ls stock.txt fantome.txt` dans `tout.txt`, en utilisant `2>&1`. Rien ne doit s'afficher. Affiche ensuite `tout.txt`.

**Résultat attendu :**

- À l'écran : rien.
- Contenu de `tout.txt` :

```text
ls: cannot access 'fantome.txt': No such file or directory
stock.txt
```

<details><summary>Rappel</summary>

**Rappel · `2>&1`** — « le flux 2 va là où va le flux 1, **à ce moment-là** ». Le `&` indique qu'on parle du flux 1, pas d'un fichier nommé `1`.

Exemple : `ls fantome.txt 2>&1` affiche toujours le message à l'écran. Le flux 1 va à l'écran, donc le flux 2 le suit là.

</details>

<details><summary>Indice</summary>

`2>&1` ne crée aucun fichier : il envoie le flux 2 là où va *déjà* le flux 1. Il faut donc qu'à ce moment-là, le flux 1 aille déjà dans `tout.txt`. Dans quel ordre écrire les deux redirections ?

</details>

<details><summary>Solution</summary>

```bash
ls stock.txt fantome.txt > tout.txt 2>&1
cat tout.txt
```

**Décomposition**

- `> tout.txt` : le flux 1 va dans `tout.txt`.
- `2>&1` : le flux 2 va là où va le flux 1 à ce moment-là, donc dans `tout.txt` lui aussi.
- Le message est en 1re ligne, parce que `ls` signale les erreurs avant d'afficher.

**Exactitude**

- Le cours dit : « les erreurs sont traitées avant les sorties ». En réalité, le shell lit les redirections **de gauche à droite**. C'est pour ça que `2>&1` doit venir **après** `> tout.txt`. Tu le vérifieras à l'ex 29.

**Erreur classique**

- Oublier le `&` : `… > tout.txt 2>1`. Les erreurs partent dans un fichier nommé `1`. Supprime-le avec `rm 1`.

</details>

### Ex 10 · P1 · `&>`

**Dossier :** `~/entrainement/flux`

**Consigne :** Range la sortie et les erreurs de `ls trains.txt absent.txt` dans `bilan.txt`, avec **une seule** redirection. Rien ne doit s'afficher. Affiche ensuite `bilan.txt`.

**Résultat attendu :**

- À l'écran : rien.
- Contenu de `bilan.txt` :

```text
ls: cannot access 'absent.txt': No such file or directory
trains.txt
```

<details><summary>Rappel</summary>

**Rappel · `&>`** — `cmd &> f` envoie les flux 1 **et** 2 ensemble dans `f`. C'est un raccourci propre à bash, qui équivaut à `cmd > f 2>&1`.

</details>

<details><summary>Indice</summary>

À l'ex 9, il fallait deux redirections. Le rappel de cet exercice donne un opérateur qui fait les deux à la fois.

</details>

<details><summary>Solution</summary>

```bash
ls trains.txt absent.txt &> bilan.txt
cat bilan.txt
```

**Décomposition**

- `&> bilan.txt` envoie les flux 1 et 2 dans `bilan.txt` : même résultat qu'avec la méthode de l'ex 9.

**Erreur classique**

- Un espace : `ls trains.txt absent.txt & > bilan.txt`. Tout seul, `&` lance la commande **en arrière-plan**. Tu vois une ligne comme `[1] 12345`, les messages s'affichent à l'écran, et `bilan.txt` est créé vide. Appuie sur Entrée pour retrouver une invite propre.

</details>

---

## Palier 2 — Assemblage (ex 11 à 20)

Deux notions déjà vues à combiner, donc pas de rappel. Si tu as oublié une syntaxe, rouvre le rappel de l'exercice du palier 1 qui l'a introduite, ou regarde le mémo en fin de fichier.

### Ex 11 · P2 · `>` + `>>` (prédiction)

**Dossier :** `~/entrainement/flux`

**Consigne :** Avant de lancer ces trois commandes, écris ta prédiction : que contiendra `rayons.txt` à la fin ? Lance-les ensuite, puis affiche `rayons.txt` pour vérifier.

```bash
echo "rayon fruits" > rayons.txt
echo "rayon cremerie" >> rayons.txt
echo "rayon epicerie" > rayons.txt
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

Contenu de `rayons.txt` :

```text
rayon epicerie
```

</details>

<details><summary>Indice</summary>

Suis le fichier commande par commande. Regarde surtout le chevron de la **dernière**.

</details>

<details><summary>Solution</summary>

```bash
cat rayons.txt
```

**Décomposition**

- Après la 1re commande (`>`), le fichier contient `rayon fruits`.
- Après la 2e (`>>`), il contient `rayon fruits` puis `rayon cremerie`.
- La 3e (`>`) **écrase** le fichier : il ne reste que `rayon epicerie`.

**Erreur classique**

- Penser que `>` « ajoute une ligne ». Il repart toujours d'un fichier vide.

</details>

### Ex 12 · P2 · cat + `>`

**Dossier :** `~/entrainement/flux`

**Consigne :** Crée `classe.txt` contenant tout le groupe A, puis tout le groupe B, sans rien afficher. Vérifie ensuite son nombre de lignes.

**Résultat attendu :**

- À la création : rien à l'écran.
- `classe.txt` contient les 4 lignes de `notes_a.txt` suivies des 5 lignes de `notes_b.txt`, soit **9 lignes**.

<details><summary>Indice</summary>

Une seule commande peut produire ces 9 lignes à la suite. Il ne reste qu'à les envoyer ailleurs qu'à l'écran.

</details>

<details><summary>Solution</summary>

```bash
cat notes_a.txt notes_b.txt > classe.txt
wc -l classe.txt
```

**Décomposition**

- `cat notes_a.txt notes_b.txt` produit les 9 lignes à la suite.
- `> classe.txt` les envoie dans le fichier.
- `wc -l classe.txt` affiche `9 classe.txt`.

**Erreur classique**

- Deux commandes avec `>` : `cat notes_a.txt > classe.txt`, puis `cat notes_b.txt > classe.txt`. La 2e écrase la 1re, et il ne reste que 5 lignes.

</details>

### Ex 13 · P2 · `<` + `>` (copie)

**Dossier :** `~/entrainement/flux`

**Consigne :** Copie `trains.txt` dans `trains_copie.txt` avec `cat`, **sans écrire aucun nom de fichier comme argument de `cat`** : uniquement des redirections. Vérifie que la copie a autant de lignes que l'original.

**Résultat attendu :**

- À la copie : rien à l'écran.
- `trains_copie.txt` contient les mêmes **6 lignes** que `trains.txt`, en-tête compris.

<details><summary>Indice</summary>

Sans argument, `cat` recopie son entrée standard sur sa sortie standard. Il faut brancher l'une sur l'original et l'autre sur la copie.

</details>

<details><summary>Solution</summary>

```bash
cat < trains.txt > trains_copie.txt
wc -l trains_copie.txt
```

**Décomposition**

- `cat` sans argument recopie le flux 0 sur le flux 1.
- `< trains.txt` : le flux 0 lit l'original.
- `> trains_copie.txt` : le flux 1 écrit la copie.
- `wc -l trains_copie.txt` affiche `6 trains_copie.txt`.

**Erreurs classiques**

- Inverser les noms : le fichier placé après `>` est celui qui sera **écrasé**. Si c'est ton original qui a été écrasé, recolle le bloc 3.
- Un nom inexistant après `<` : c'est **le shell** qui proteste, avant même de lancer `cat` : `-bash: pas_la.txt: No such file or directory` (ou `bash:` selon le terminal). Le message commence par `bash` et non par `cat:` : c'est la preuve que les redirections sont faites par le shell.

</details>

### Ex 14 · P2 · clavier + `>`

**Dossier :** `~/entrainement/flux`

**Consigne :** Crée `a_acheter.txt` en tapant toi-même au clavier les lignes `sel`, `huile`, `cafe` (ni `echo`, ni éditeur). Affiche ensuite le fichier.

**Résultat attendu :**

- Pendant la saisie : tes lignes s'affichent. Après la fin de saisie, l'invite revient.
- Contenu de `a_acheter.txt` :

```text
sel
huile
cafe
```

<details><summary>Indice</summary>

Laquelle des commandes de la série recopie simplement ce qu'elle lit au clavier (rappel de l'ex 3) ? Où envoyer ce qu'elle recopie ?

</details>

<details><summary>Solution</summary>

```bash
cat > a_acheter.txt
```

Tape ensuite `sel` Entrée, `huile` Entrée, `cafe` Entrée, puis `Ctrl+D`. Vérifie avec :

```bash
cat a_acheter.txt
```

**Décomposition**

- `cat` sans argument lit le clavier (flux 0).
- `> a_acheter.txt` envoie ce qu'il recopie dans le fichier au lieu de l'écran.
- `Ctrl+D` termine la saisie et rend l'invite.

**Erreur classique**

- Croire que le terminal est bloqué. Il attend simplement ta saisie : termine par `Ctrl+D`.

</details>

### Ex 15 · P2 · `<` + `>`

**Dossier :** `~/entrainement/flux`

**Consigne :** Écris dans `nb_produits.txt` le nombre de produits de `stock.txt` (une ligne = un produit) : le nombre seul, sans nom de fichier. Rien ne doit s'afficher.

**Résultat attendu :**

- À l'écran : rien.
- Contenu de `nb_produits.txt` :

```text
9
```

<details><summary>Indice</summary>

Comment as-tu obtenu le nombre seul à l'ex 4 ? Il reste à envoyer ce résultat dans un fichier.

</details>

<details><summary>Solution</summary>

```bash
wc -l < stock.txt > nb_produits.txt
cat nb_produits.txt
```

**Décomposition**

- `wc -l < stock.txt` : nombre de lignes sans le nom (le fichier arrive par le flux 0).
- `> nb_produits.txt` : ce nombre va dans le fichier.

**Erreur classique**

- `wc -l stock.txt > nb_produits.txt` : le fichier contient `9 stock.txt`.

</details>

### Ex 16 · P2 · `1>` + `2>`

**Dossier :** `~/entrainement/flux`

**Consigne :** Pour `ls stock.txt trains.txt fantome.txt`, range les noms trouvés dans `trouves.txt` et les erreurs dans `manquants.txt`, en écrivant **le numéro de chaque flux**. Rien ne doit s'afficher.

**Résultat attendu :**

- À l'écran : rien.
- Contenu de `trouves.txt` :

```text
stock.txt
trains.txt
```

- Contenu de `manquants.txt` :

```text
ls: cannot access 'fantome.txt': No such file or directory
```

<details><summary>Indice</summary>

Le rappel de l'ex 5 donne la forme numérotée de `>`. Deux redirections peuvent se suivre sur la même ligne.

</details>

<details><summary>Solution</summary>

```bash
ls stock.txt trains.txt fantome.txt 1> trouves.txt 2> manquants.txt
cat trouves.txt
cat manquants.txt
```

**Décomposition**

- `1> trouves.txt` : le flux 1 (noms trouvés) va dans `trouves.txt`.
- `2> manquants.txt` : le flux 2 (erreurs) va dans `manquants.txt`.
- À observer : à l'écran, `ls` aligne les noms sur une ligne (`stock.txt  trains.txt`) ; vers un fichier, il écrit **un nom par ligne**.

**Erreur classique**

- Le même nom de fichier pour les deux flux : `1> f 2> f`. Le fichier s'abîme (tu verras pourquoi à l'ex 24).

</details>

### Ex 17 · P2 · `2>` + `>>`

**Dossier :** `~/entrainement/flux`

**Consigne :** Construis `journal_erreurs.txt` avec les erreurs de deux commandes lancées l'une après l'autre : `ls absent1.txt`, puis `ls absent2.txt`. La 1re repart d'un journal vide, la 2e le complète. Rien ne doit s'afficher.

**Résultat attendu :**

- À l'écran : rien.
- Contenu de `journal_erreurs.txt` :

```text
ls: cannot access 'absent1.txt': No such file or directory
ls: cannot access 'absent2.txt': No such file or directory
```

<details><summary>Indice</summary>

Les deux commandes redirigent le même flux. Seule la manière d'écrire change : écraser pour la 1re, ajouter pour la 2e (voir le rappel de l'ex 7).

</details>

<details><summary>Solution</summary>

```bash
ls absent1.txt 2> journal_erreurs.txt
ls absent2.txt 2>> journal_erreurs.txt
cat journal_erreurs.txt
```

**Décomposition**

- `2> journal_erreurs.txt` crée (ou vide) le journal et y écrit la 1re erreur.
- `2>> journal_erreurs.txt` ajoute la 2e erreur à la suite.
- Commencer par `2>` rend l'exercice rejouable : relancé, il redonne toujours 2 lignes.

**Erreur classique**

- `2>` deux fois : il ne reste qu'une ligne, celle de `absent2.txt`.

</details>

### Ex 18 · P2 · `>` + `/dev/null`

**Dossier :** `~/entrainement/flux`

**Consigne :** Lance `ls stock.txt fantome.txt` de façon à ne voir **que** les erreurs à l'écran.

**Résultat attendu :**

```text
ls: cannot access 'fantome.txt': No such file or directory
```

<details><summary>Indice</summary>

À l'ex 8, tu as jeté un flux. Lequel faut-il jeter cette fois ?

</details>

<details><summary>Solution</summary>

```bash
ls stock.txt fantome.txt > /dev/null
```

**Décomposition**

- `> /dev/null` jette le flux 1 (`stock.txt`).
- Le flux 2 n'est pas redirigé : il s'affiche.
- Usage réel : ne voir que les problèmes d'une commande bavarde.

**Erreur classique**

- `2> /dev/null` : c'est l'inverse, tu ne vois plus que `stock.txt`.

</details>

### Ex 19 · P2 · `>>` + `2>&1`

**Dossier :** `~/entrainement/flux`

**Consigne :** `journal.txt` doit contenir, dans l'ordre : la ligne `journal du jour`, puis tout ce que produit `ls notes_a.txt absent.txt` (sortie et erreurs). Rien ne doit s'afficher.

**Résultat attendu :**

- À l'écran : rien.
- Contenu de `journal.txt` :

```text
journal du jour
ls: cannot access 'absent.txt': No such file or directory
notes_a.txt
```

<details><summary>Indice</summary>

Il faut deux commandes. La 2e ne doit pas effacer la 1re ligne, et ses deux flux doivent arriver au même endroit.

</details>

<details><summary>Solution</summary>

```bash
echo "journal du jour" > journal.txt
ls notes_a.txt absent.txt >> journal.txt 2>&1
cat journal.txt
```

**Décomposition**

- `echo … > journal.txt` crée le journal avec sa 1re ligne.
- `>> journal.txt` : le flux 1 de `ls` s'ajoute au journal.
- `2>&1` : le flux 2 va là où va le flux 1, donc lui aussi en ajout dans le journal.

**Erreur classique**

- `> journal.txt 2>&1` dans la 2e commande : `journal du jour` est effacé.

</details>

### Ex 20 · P2 · `&>` + `/dev/null`

**Dossier :** `~/entrainement/flux`

**Consigne :** Lance `ls stock.txt fantome.txt` sans que **rien** ne s'affiche, ni la sortie ni l'erreur, avec **une seule** redirection.

**Résultat attendu :** rien à l'écran, l'invite revient.

<details><summary>Indice</summary>

Quel opérateur redirige les deux flux à la fois ? Et quelle destination fait disparaître ce qu'elle reçoit ?

</details>

<details><summary>Solution</summary>

```bash
ls stock.txt fantome.txt &> /dev/null
```

**Décomposition**

- `&> /dev/null` envoie les flux 1 et 2 à la poubelle.
- Équivalent en deux redirections : `ls stock.txt fantome.txt > /dev/null 2>&1`.
- C'est ce que fait la vérification du bloc 2 : `command -v $o >/dev/null` cache le chemin trouvé, pour n'afficher que `OK` ou `MANQUANT`.

**Erreur classique**

- `> /dev/null` seul : l'erreur s'affiche encore (ex 18).

</details>

---

## Palier 3 — Niveau cours (ex 21 à 28)

Trois ou quatre commandes à enchaîner, avec toutes les redirections de la série.

### Ex 21 · P3 · un rapport en trois étapes

**Dossier :** `~/entrainement/flux`

**Consigne :** Fabrique `rapport.txt` qui contient exactement 3 lignes : `rapport stock`, puis le nombre de lignes de `stock.txt` (le nombre seul), puis `fin du rapport`. Affiche-le.

**Résultat attendu :** contenu de `rapport.txt` :

```text
rapport stock
9
fin du rapport
```

<details><summary>Indice</summary>

Trois commandes écrivent dans le même fichier. Une seule doit écraser : laquelle ? Le nombre seul s'obtient comme à l'ex 4.

</details>

<details><summary>Solution</summary>

```bash
echo "rapport stock" > rapport.txt
wc -l < stock.txt >> rapport.txt
echo "fin du rapport" >> rapport.txt
cat rapport.txt
```

**Décomposition**

- Ligne 1 : `>` crée le rapport, et le vide si tu relances l'exercice.
- Ligne 2 : `< stock.txt` donne le nombre sans le nom, et `>>` l'ajoute.
- Ligne 3 : `>>` ajoute la dernière ligne.

**Erreurs classiques**

- Un `>` en ligne 2 ou 3 : les lignes précédentes disparaissent.
- `wc -l stock.txt >> rapport.txt` : la 2e ligne devient `9 stock.txt`.

</details>

### Ex 22 · P3 · effectif complet

**Dossier :** `~/entrainement/flux`

**Consigne :** Crée `effectif.txt` avec le groupe A puis le groupe B, ajoute l'élève `jules 13` à la fin, puis affiche le nombre d'élèves (le nombre seul).

**Résultat attendu :**

```text
10
```

<details><summary>Indice</summary>

Trois étapes : rassembler dans un fichier, compléter ce fichier, compter sans afficher le nom.

</details>

<details><summary>Solution</summary>

```bash
cat notes_a.txt notes_b.txt > effectif.txt
echo "jules 13" >> effectif.txt
wc -l < effectif.txt
```

**Décomposition**

- `cat … > effectif.txt` : les 4 + 5 élèves dans un nouveau fichier.
- `echo "jules 13" >> effectif.txt` : un 10e élève à la fin.
- `wc -l < effectif.txt` : le nombre seul.

**Erreur classique**

- Tu obtiens `11` : tu as relancé seulement la 2e commande, et jules a été ajouté deux fois. Relance les trois commandes : la 1re (`>`) remet le fichier à zéro.

</details>

### Ex 23 · P3 · deux commandes, deux journaux

**Dossier :** `~/entrainement/flux`

**Consigne :** Lance `ls stock.txt fantome.txt` puis `ls trains.txt absent.txt`. Les noms trouvés par les **deux** commandes doivent finir dans `ok.txt`, et les erreurs des deux dans `ko.txt` : la 1re commande écrase, la 2e ajoute. Rien à l'écran pendant ces deux commandes. Termine en affichant, avec une seule commande, le nombre de lignes de chacun des deux fichiers.

**Résultat attendu :**

```text
  2 ok.txt
  2 ko.txt
  4 total
```

<details><summary>Indice</summary>

Les deux commandes ont deux redirections chacune ; seule la 2e ajoute au lieu d'écraser, pour ses deux flux. La commande de comptage accepte plusieurs noms de fichiers.

</details>

<details><summary>Solution</summary>

```bash
ls stock.txt fantome.txt > ok.txt 2> ko.txt
ls trains.txt absent.txt >> ok.txt 2>> ko.txt
wc -l ok.txt ko.txt
```

**Décomposition**

- Commande 1 : `ok.txt` reçoit `stock.txt`, `ko.txt` reçoit l'erreur sur `fantome.txt`.
- Commande 2 : `>>` et `2>>` ajoutent `trains.txt` et l'erreur sur `absent.txt`.
- Avec plusieurs fichiers, `wc` ajoute une ligne `total` et aligne les nombres à droite, d'où les espaces devant.
- Pour voir le détail : `cat ok.txt` affiche `stock.txt` et `trains.txt`, et `cat ko.txt` les deux messages d'erreur.

**Erreur classique**

- `>` et `2>` aussi dans la 2e commande : elle efface ce qu'a écrit la 1re. Il reste une ligne par fichier, et `2 total`.

</details>

### Ex 24 · P3 · trois façons de tout capturer (prédiction)

**Dossier :** `~/entrainement/flux`

**Consigne :** Ces trois commandes veulent toutes ranger la sortie **et** les erreurs dans un fichier. Écris ta prédiction : les trois fichiers auront-ils le même contenu ? Lance-les, puis affiche les trois fichiers.

```bash
ls stock.txt fantome.txt > methode1.txt 2>&1
ls stock.txt fantome.txt &> methode2.txt
ls stock.txt fantome.txt > methode3.txt 2> methode3.txt
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

`methode1.txt` et `methode2.txt` sont identiques :

```text
ls: cannot access 'fantome.txt': No such file or directory
stock.txt
```

`methode3.txt` est **abîmé** :

```text
stock.txt
 access 'fantome.txt': No such file or directory
```

En français, `methode3.txt` contient `stock.txt`, puis `ible d'accéder à 'fantome.txt': Aucun fichier ou dossier de ce nom`.

</details>

<details><summary>Indice</summary>

Les deux premières méthodes sont celles des ex 9 et 10. La troisième nomme deux fois le même fichier : combien de fois est-il ouvert ?

</details>

<details><summary>Solution</summary>

```bash
cat methode1.txt
cat methode2.txt
cat methode3.txt
```

**Décomposition**

- `> methode3.txt` et `2> methode3.txt` ouvrent le fichier **deux fois**. Chaque ouverture a son propre curseur, placé au début du fichier.
- `ls` écrit d'abord le message d'erreur, depuis le début. Puis il écrit `stock.txt` et son retour à la ligne (10 caractères), eux aussi depuis le début : ils **écrasent** les 10 premiers caractères du message (`ls: cannot`).
- `> f 2>&1` et `&> f` n'ouvrent le fichier qu'une fois, et les deux flux écrivent l'un à la suite de l'autre : c'est fiable.

**Exactitude**

- Le cours parle de « résultat aléatoire ». En réalité, le fichier est ouvert deux fois et les écritures s'écrasent. Le résultat dépend de l'ordre et de la longueur des écritures, donc il change d'une commande à l'autre.

</details>

### Ex 25 · P3 · une liste au clavier en deux fois

**Dossier :** `~/entrainement/flux`

**Consigne :** Crée `liste.txt` au clavier avec `pain` et `lait`. Avec une 2e commande, ajoute `miel` au clavier, sans effacer le reste. Affiche ensuite le nombre de lignes (le nombre seul), puis le contenu.

**Résultat attendu :** l'affichage final est :

```text
3
pain
lait
miel
```

<details><summary>Indice</summary>

Reprends la saisie au clavier de l'ex 14, puis fais-en une version qui ajoute au lieu d'écraser. Chaque saisie se termine par `Ctrl+D`.

</details>

<details><summary>Solution</summary>

```bash
cat > liste.txt
```

Tape `pain` Entrée, `lait` Entrée, puis `Ctrl+D`.

```bash
cat >> liste.txt
```

Tape `miel` Entrée, puis `Ctrl+D`.

```bash
wc -l < liste.txt
cat liste.txt
```

**Décomposition**

- `cat > liste.txt` crée le fichier avec ta saisie.
- `cat >> liste.txt` ajoute ta nouvelle saisie à la fin.
- `wc -l < liste.txt` donne le nombre seul ; `cat liste.txt` affiche le contenu.

**Erreurs classiques**

- `cat > liste.txt` la 2e fois : il ne reste que `miel`.
- `Ctrl+D` sans Entrée après `miel` : `wc -l` affiche `2`, car la dernière ligne n'a pas de retour à la ligne.

</details>

### Ex 26 · P3 · copier puis modifier la copie

**Dossier :** `~/entrainement/flux`

**Consigne :** Copie `trains.txt` dans `trains_v2.txt` (avec `cat` et deux redirections). Ajoute à la copie le train `tgv9001:lille:paris:18h40`. Compare ensuite le nombre de lignes de l'original et de la copie avec un seul `wc -l`.

**Résultat attendu :**

```text
  6 trains.txt
  7 trains_v2.txt
 13 total
```

<details><summary>Indice</summary>

La copie se fait comme à l'ex 13. L'ajout vise la copie, jamais l'original.

</details>

<details><summary>Solution</summary>

```bash
cat < trains.txt > trains_v2.txt
echo "tgv9001:lille:paris:18h40" >> trains_v2.txt
wc -l trains.txt trains_v2.txt
```

**Décomposition**

- `cat < trains.txt > trains_v2.txt` : la copie.
- `echo … >> trains_v2.txt` : un 7e train ajouté à la copie seulement.
- `wc -l` avec deux noms : un compteur par fichier, plus le total.
- L'original garde ses 6 lignes : on a modifié la copie sans toucher à l'original, c'est le but.

**Erreur classique**

- `trains.txt` affiche 7 : le `>>` visait l'original. Recolle le bloc 3, puis recommence.

</details>

### Ex 27 · P3 · vérification silencieuse

**Dossier :** `~/entrainement/flux`

**Consigne :** Avec un seul `ls`, vérifie si `stock.txt`, `fantome.txt`, `trains.txt` et `absent.txt` existent : rien à l'écran, la sortie normale jetée, les erreurs rangées dans `absents.txt`. Affiche ensuite combien de fichiers manquent (le nombre seul), puis lesquels.

**Résultat attendu :** l'affichage final est :

```text
2
ls: cannot access 'fantome.txt': No such file or directory
ls: cannot access 'absent.txt': No such file or directory
```

<details><summary>Indice</summary>

Une ligne d'erreur = un fichier manquant. Sur la ligne du `ls`, chaque flux a sa propre destination.

</details>

<details><summary>Solution</summary>

```bash
ls stock.txt fantome.txt trains.txt absent.txt > /dev/null 2> absents.txt
wc -l < absents.txt
cat absents.txt
```

**Décomposition**

- `> /dev/null` jette les noms trouvés.
- `2> absents.txt` garde une ligne par fichier manquant.
- `wc -l < absents.txt` compte ces lignes : `2`.
- Les erreurs suivent l'ordre des noms tapés : `fantome.txt`, puis `absent.txt`.

**Erreur classique**

- Inverser les deux destinations : `absents.txt` contient alors les fichiers **trouvés**, et les erreurs sont jetées.

</details>

### Ex 28 · P3 · contrôle des archives

**Dossier :** `~/entrainement/flux`

**Consigne :** Crée `controle.txt` avec la ligne `== controle ==`. Ajoute-y tout ce que produit `cat archives/janvier.txt archives/avril.txt` (contenu et erreurs), puis tout ce que produit `cat archives/mars.txt`. Affiche le nombre de lignes (le nombre seul), puis le fichier.

**Résultat attendu :** l'affichage final est :

```text
4
== controle ==
ventes janvier 1200
cat: archives/avril.txt: No such file or directory
ventes mars 1430
```

En français, la 4e ligne est : `cat: archives/avril.txt: Aucun fichier ou dossier de ce nom`

<details><summary>Indice</summary>

Même structure qu'à l'ex 19, avec deux commandes qui ajoutent au lieu d'une.

</details>

<details><summary>Solution</summary>

```bash
echo "== controle ==" > controle.txt
cat archives/janvier.txt archives/avril.txt >> controle.txt 2>&1
cat archives/mars.txt >> controle.txt 2>&1
wc -l < controle.txt
cat controle.txt
```

**Décomposition**

- `echo … > controle.txt` crée le fichier avec son titre.
- `>> controle.txt 2>&1` ajoute les deux flux de chaque `cat`.
- `avril.txt` n'existe pas, exprès : son erreur passe par le flux 2, que `2>&1` envoie dans le fichier.
- À observer : l'erreur arrive **au milieu**. `cat` traite ses fichiers dans l'ordre (janvier, puis l'erreur sur avril), alors que `ls` signale ses erreurs avant d'afficher (ex 9). Le fichier garde l'ordre réel des écritures.

**Erreur classique**

- Oublier le préfixe `archives/` : `cat` cherche les fichiers dans `~/entrainement/flux` et ne les trouve pas.

</details>

---

## Palier 5 — Dépassement (ex 29 et 30)

Un peu au-dessus du cours : ce qui se passe vraiment dans le shell.

### Ex 29 · P5 · l'ordre des redirections compte (prédiction)

**Dossier :** `~/entrainement/flux`

**Consigne :** Compare avec l'ex 9 : ici, `2>&1` est placé **avant** `> ordre.txt`. Écris ta prédiction : qu'est-ce qui s'affichera à l'écran, et que contiendra `ordre.txt` ? Lance la commande, puis affiche `ordre.txt`.

```bash
ls stock.txt fantome.txt 2>&1 > ordre.txt
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

- À l'écran :

```text
ls: cannot access 'fantome.txt': No such file or directory
```

- Contenu de `ordre.txt` :

```text
stock.txt
```

</details>

<details><summary>Indice</summary>

Lis les redirections de gauche à droite. Au moment où le shell lit `2>&1`, où va le flux 1 ?

</details>

<details><summary>Solution</summary>

```bash
cat ordre.txt
```

**Décomposition**

- Le shell lit de gauche à droite :
  1. `2>&1` : le flux 2 va là où va le flux 1 **maintenant**, c'est-à-dire l'écran ;
  2. `> ordre.txt` : le flux 1 part ensuite vers le fichier.
- Le flux 2 ne « suit » pas le flux 1 par la suite : il reste branché sur l'écran.

**Exactitude**

- Le cours dit : « les erreurs sont traitées avant les sorties ». En réalité, les redirections sont appliquées **dans l'ordre où elles sont écrites**. Règle pratique : `> f 2>&1`, jamais `2>&1 > f`.

</details>

### Ex 30 · P5 · lire et écrire le même fichier (prédiction)

**Dossier :** `~/entrainement/flux`

**Consigne :** On travaille sur une copie, jamais sur l'original. Crée la copie et vérifie qu'elle a 9 lignes :

```bash
cat stock.txt > piege.txt
wc -l piege.txt
```

Écris ta prédiction : que contiendra `piege.txt` après la commande ci-dessous ? Lance-la, puis compte à nouveau ses lignes.

```bash
cat piege.txt > piege.txt
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

Avant, puis après :

```text
9 piege.txt
0 piege.txt
```

Le fichier est **vide**, et aucun message d'erreur ne s'est affiché.

</details>

<details><summary>Indice</summary>

Qui agit en premier : le shell, qui prépare `> piege.txt`, ou `cat`, qui lit `piege.txt` ?

</details>

<details><summary>Solution</summary>

```bash
wc -l piege.txt
```

**Décomposition**

- Le shell prépare les redirections **avant** de lancer la commande : `> piege.txt` vide le fichier.
- `cat` lit ensuite un fichier déjà vide, et n'a donc rien à recopier.
- Règle : ne jamais rediriger vers le fichier qu'on est en train de lire. Écris dans un autre fichier. Le même piège existe avec `sort f > f` (série 3).

**Pour aller plus loin**

- Avec `>>`, le fichier n'est pas vidé, et `cat` détecte le problème :

```bash
cat stock.txt > piege2.txt
cat piege2.txt >> piege2.txt
wc -l piege2.txt
```

- `cat` affiche `cat: piege2.txt: input file is output file` (FR : `cat: piege2.txt : le fichier d'entrée est aussi celui de sortie`), et `wc` affiche `9 piege2.txt` : le fichier n'a pas bougé.
- `stock.txt` n'a jamais été touché, puisqu'on a travaillé sur des copies.

</details>

---

## Mémo de la série 1

```text
wc f / wc -l f        → lignes, mots, caractères de f / lignes seules
cat f1 f2             → afficher f1 puis f2 (concaténer)
cmd < f               → lire f à la place du clavier (flux 0), sans le nom
cmd > f               → sortie (flux 1) dans f, en écrasant
cmd >> f              → sortie ajoutée à la fin de f
cmd 2> f / 2>> f      → erreurs (flux 2) dans f / ajoutées à f
cmd 1> ok 2> err      → sortie et erreurs dans deux fichiers
cmd > f 2>&1 / &> f   → les deux flux dans le même fichier (dans cet ordre)
cmd 2> /dev/null      → jeter les erreurs (&> /dev/null : tout jeter)
Ctrl+D / Ctrl+C       → terminer une saisie / interrompre une commande
```

## Je sais faire

- [ ] Dire ce que sont les flux 0, 1 et 2, et où ils vont par défaut
- [ ] Compter les lignes d'un fichier avec son nom (`wc -l f`) et sans (`wc -l < f`)
- [ ] Créer, écraser et compléter un fichier (`>`, `>>`)
- [ ] Saisir du texte au clavier et terminer avec `Ctrl+D`
- [ ] Séparer sortie et erreurs dans deux fichiers
- [ ] Mettre sortie et erreurs dans un seul fichier, de façon fiable
- [ ] Faire taire les erreurs, la sortie, ou tout
- [ ] Expliquer pourquoi `2>&1 > f` n'est pas `> f 2>&1`
- [ ] Éviter le piège `cat f > f`

---

*Après la série, réponds : « suite », « encore », « plus facile », « plus dur », ou « bloqué ex N : ma commande → ce que j'obtiens ».*
