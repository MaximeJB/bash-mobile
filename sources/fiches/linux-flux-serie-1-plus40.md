# Linux · Flux et filtres — Série 1 (+40 %) : Redirections

**Notions couvertes :** les 3 flux (0 = entrée, 1 = sortie, 2 = erreurs), la lecture du clavier et `Ctrl+D`, `<`, `>`, `>>`, `2>`, `2>>`, `2>&1`, `&>`, `/dev/null`, avec `echo`, `cat`, `wc` et `ls`. Hors cours, expliqués quand ils apparaissent : `<<` (ex 27), `&>>` (ex 28), `wc -m` (ex 29), `set -o noclobber` (ex 30).

**Difficulté +40 % :** chaque palier compte pour son niveau (P1 = 1, P2 = 2, P3 = 3, P5 = 4). La répartition normale d'une série 1 à 4 (P1 ×10, P2 ×10, P3 ×8, P5 ×2) fait en moyenne 2,07 ; celle-ci fait 2,90, soit +40 %. Les données et les questions sont nouvelles par rapport à la série 1 normale.

**Paliers :** P1 Échauffement ×8 · P3 Niveau cours ×9 · P5 Dépassement ×13. Un P1 par opérateur nouveau, pas de P2.

**Durée estimée :** préparation 10 min, exercices 1 h 30 à 1 h 45.

**Vérifié sur :** Ubuntu 24.04 (GNU coreutils 9.4, bash 5.2), compte non-root `maxime`, système en anglais (`C.UTF-8` et `en_US.UTF-8`) puis en français (`fr_FR.UTF-8`). Saisies au clavier simulées. Les erreurs affichées par le shell lui-même (ex 20, 25, 30) ont été relevées dans un shell interactif.

**Plan :** Mode d'emploi · 0. Préparation · Palier 1 (ex 1 à 8) · Palier 3 (ex 9 à 17) · Palier 5 (ex 18 à 30) · Mémo · Je sais faire

---

## Mode d'emploi

- **Version +40 % :** cette fiche suppose que tu as fait la série 1 normale, où `echo`, `cat`, `wc` et `ls` ont été vus.
- **Préparation (section 0) :** tu **copies-colles** 4 blocs gris, numérotés Bloc 1 à Bloc 4, dans l'ordre, sans rien modifier.
- **Exercices :** tu **tapes toi-même** tes commandes. Pour chaque exercice :
  1. lis la **Consigne** ;
  2. cherche la commande et lance-la ;
  3. compare avec le **Résultat attendu**. Il montre ce qui doit apparaître à l'écran et dans les fichiers, jamais la commande.
- **Si tu bloques,** ouvre les aides repliées, dans l'ordre :
  1. **Rappel**, quand il existe : la syntaxe d'une notion nouvelle ;
  2. **Indice** : une question qui oriente ;
  3. **Solution** : la commande, son explication morceau par morceau, et l'erreur classique.
- **Exercices de prédiction (18, 19, 21, 23, 24, 25, 26, 29) :** écris d'abord ta prédiction. Le résultat attendu est replié pour ne pas te la souffler.
- **Messages d'erreur :** ils sont donnés en anglais dans le bloc gris, avec la version française juste en dessous. Ton système affiche l'une ou l'autre selon sa langue (bloc 2).
- **Erreurs affichées par le shell lui-même :** elles commencent par `-bash:` dans l'appli Ubuntu, et par `bash:` (sans tiret) dans le terminal de VS Code. Les deux sont normaux.
- **Pour sauter à un exercice :** ouvre le `.md` dans l'éditeur de VS Code (pas l'aperçu), puis le panneau **Plan** (« Outline ») de l'explorateur, à gauche : il liste tous les titres.

---

## 0. Préparation (une seule fois, environ 10 min)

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

Si, après Entrée, l'invite devient un simple `> ` et que plus rien ne se passe, il manquait la dernière ligne `EOF` du bloc 3 dans ta sélection. Tape `EOF` puis Entrée : l'invite normale revient. Recolle ensuite le bloc 3 en entier.

### 0.3 Bloc 1 — créer le dossier de la série

Copie-colle ce bloc, puis Entrée :

```bash
mkdir -p ~/entrainement/flux/serie-1-plus40 && cd ~/entrainement/flux/serie-1-plus40
pwd
```

Tu dois voir :

```text
/home/maxime/entrainement/flux/serie-1-plus40
```

⚠️ Chaque nouveau terminal démarre dans ton dossier personnel `~`. Refais `cd ~/entrainement/flux/serie-1-plus40` à chaque fois. Si une commande répond `No such file or directory` à propos d'un fichier de données, c'est presque toujours ça.

### 0.4 Bloc 2 — vérifier les outils et le système

Copie-colle ce bloc, puis Entrée :

```bash
for o in cat wc ls ip less; do command -v $o >/dev/null && echo "$o OK" || echo "$o MANQUANT"; done
echo "LANG=$LANG"
ls --version
```

Tu dois voir ceci, suivi de quelques lignes de copyright de `ls --version`, à ignorer :

```text
cat OK
wc OK
ls OK
ip OK
less OK
LANG=C.UTF-8
ls (GNU coreutils) 9.4
```

- **Si `ip` ou `less` est `MANQUANT` :** tape `sudo apt update && sudo apt install -y iproute2 less`. Ton mot de passe Linux est demandé, et rien ne s'affiche pendant que tu le tapes : c'est normal. `ip` fait partie du paquet `iproute2`. Ces deux outils ne servent pas dans cette série, mais dans les suivantes.
- **Langue :** `LANG=C.UTF-8`, ou une valeur qui commence par `en_`, donne des messages en anglais (cas habituel sous WSL) ; `LANG=fr_FR.UTF-8` donne des messages en français.
- **Version, d'après la 1re ligne de `ls --version` :**
  - `GNU coreutils 9.4` : Ubuntu 24.04, tout est identique à cette fiche ;
  - `GNU coreutils 8.32` : Ubuntu 22.04, identique, sauf qu'en français les messages disent « de ce **type** » au lieu de « de ce **nom** » ;
  - `uutils coreutils` : Ubuntu 26.04 (outils réécrits en Rust). Mêmes commandes et mêmes contenus de fichiers, mais les messages et les alignements peuvent différer. Je n'ai pas pu tester cette version.

### 0.5 Bloc 3 — créer les fichiers de données

Ce bloc est long : vérifie que ta sélection va jusqu'au **dernier** `EOF`. Copie-colle-le, puis Entrée.

```bash
cd ~/entrainement/flux/serie-1-plus40
cat > benevoles_a.txt << 'EOF'
amina accueil
bastien buvette
chloe accueil
dylan parking
EOF
cat > benevoles_b.txt << 'EOF'
elsa buvette
farid parking
gina billetterie
hector accueil
iris billetterie
EOF
cat > stands.txt << 'EOF'
crepes;amina;12
vinyles;bastien;4
bd;chloe;9
plantes;dylan;10
bijoux;elsa;100
jeux;farid;7
livres;gina;25
miel;hector;3
EOF
mkdir -p affiches
cat > affiches/rock.txt << 'EOF'
concert rock samedi 21h
EOF
cat > affiches/jazz.txt << 'EOF'
concert jazz vendredi 20h
EOF
cat > affiches/electro.txt << 'EOF'
soiree electro samedi 23h
EOF
cat > sans_accent.txt << 'EOF'
fete
EOF
cat > avec_accent.txt << 'EOF'
fête
EOF
```

Tu dois voir : le terminal réaffiche les lignes collées (parfois avec `> ` devant), puis l'invite revient, **sans aucun message**. C'est normal : ce bloc crée des fichiers, il n'affiche rien.

Ce que contiennent ces fichiers (les bénévoles et les stands d'un festival de quartier) :

- `benevoles_a.txt` : le groupe A, 4 bénévoles, « prénom poste » séparés par un espace ;
- `benevoles_b.txt` : le groupe B, 5 bénévoles, même format ;
- `stands.txt` : 8 stands, champs `stand;responsable;places` séparés par `;` ;
- `affiches/` : un dossier de 3 affiches (`rock.txt`, `jazz.txt`, `electro.txt`), une ligne chacune ;
- `sans_accent.txt` et `avec_accent.txt` : le mot « fete » sans accent et avec accent, pour l'ex 29 seulement.

Ne crée jamais ces fichiers avec un éditeur Windows (Bloc-notes, VS Code côté Windows) : il ajoute des fins de ligne Windows (CRLF) qui faussent les comptages.

Ces noms ne doivent **pas** exister, ils servent à provoquer des erreurs : `fantome.txt`, `perdu.txt`, `absent.txt`, `affiches/blues.txt` et le dossier `decors`.

### 0.6 Bloc 4 — vérifier que tout est en place

Copie-colle ce bloc, puis Entrée :

```bash
ls -l
ls -l affiches
```

Tu dois voir ceci. La date et l'heure seront différentes chez toi, et les droits peuvent s'afficher `-rw-rw-r--` au lieu de `-rw-r--r--` :

```text
total 24
drwxr-xr-x 2 maxime maxime 4096 Nov  4 16:16 affiches
-rw-r--r-- 1 maxime maxime    6 Nov  4 16:16 avec_accent.txt
-rw-r--r-- 1 maxime maxime   58 Nov  4 16:16 benevoles_a.txt
-rw-r--r-- 1 maxime maxime   76 Nov  4 16:16 benevoles_b.txt
-rw-r--r-- 1 maxime maxime    5 Nov  4 16:16 sans_accent.txt
-rw-r--r-- 1 maxime maxime  120 Nov  4 16:16 stands.txt
total 12
-rw-r--r-- 1 maxime maxime 26 Nov  4 16:16 electro.txt
-rw-r--r-- 1 maxime maxime 26 Nov  4 16:16 jazz.txt
-rw-r--r-- 1 maxime maxime 24 Nov  4 16:16 rock.txt
```

- Ce qui compte, ce sont les **tailles** : `6`, `58`, `76`, `5` et `120` dans le dossier de la série ; `26`, `26` et `24` dans `affiches`.
- Une taille différente veut dire que le collage a été abîmé ou fait depuis Windows : recolle le bloc 3, il réécrit les fichiers.
- Si **seul** `avec_accent.txt` ne fait pas 6, ton terminal a mal transmis l'accent : ce fichier ne sert qu'à l'ex 29, tu peux continuer.
- Si un fichier de données est abîmé pendant la série, recolle simplement le bloc 3, puis Entrée.

---

## Palier 1 — Échauffement (ex 1 à 8)

Un opérateur nouveau par exercice, une seule commande à trouver. Sa syntaxe est dans le **Rappel** replié de l'exercice : ne l'ouvre que si tu en as besoin.

### Ex 1 · P1 · lecture du clavier

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** Sans fichier et sans `echo`, fais afficher par `wc` ses trois compteurs (lignes, mots, caractères) pour la phrase `la fete commence a midi`, que tu tapes toi-même sur une seule ligne.

**Résultat attendu :**

- Pendant la saisie : ta phrase s'affiche.
- Après la fin de la saisie :

```text
      1       5      24
```

<details><summary>Rappel</summary>

**Rappel · lecture du clavier (flux 0)** — lancée **sans nom de fichier**, une commande comme `cat` ou `wc` lit son entrée standard (flux 0), c'est-à-dire le clavier. Chaque ligne se termine par Entrée ; `Ctrl+D` sur une ligne vide signale la fin de la saisie (EOF).

Exemple d'une autre forme : `cat` lancé seul répète chaque ligne que tu tapes, jusqu'à `Ctrl+D`.

</details>

<details><summary>Indice</summary>

Que lit `wc` quand il ne reçoit aucun nom de fichier ? Et quelle touche lui dit que tu as fini ?

</details>

<details><summary>Solution</summary>

```bash
wc
```

Tape ensuite, ligne par ligne :

1. `la fete commence a midi`, puis Entrée ;
2. `Ctrl+D`.

**Décomposition**

- `wc` sans nom de fichier lit le flux 0, donc le clavier.
- `Ctrl+D` en début de ligne termine la saisie : `wc` affiche alors 1 ligne, 5 mots et 24 caractères (les 23 de la phrase, plus le retour à la ligne de la touche Entrée).
- Aucun nom de fichier n'est affiché, puisqu'il n'y en a pas.

**Erreurs classiques**

- `Ctrl+C` au lieu de `Ctrl+D` : la commande est **interrompue** et n'affiche rien.
- `Ctrl+D` juste après `midi`, sans Entrée : il faut l'appuyer deux fois, et tu obtiens `      0       5      23`. Sans Entrée, il n'y a aucun retour à la ligne, donc 0 ligne pour `wc`.

</details>

### Ex 2 · P1 · `<`

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** Affiche les trois compteurs de `stands.txt` **sans** que le nom du fichier apparaisse à côté.

**Résultat attendu :**

```text
  8   8 120
```

<details><summary>Rappel</summary>

**Rappel · `<`** — `cmd < f` : c'est le **shell** qui ouvre le fichier `f` et le branche sur l'entrée standard (flux 0) de la commande, à la place du clavier. La commande lit le contenu sans connaître le nom du fichier.

Exemple d'une autre forme : `cat < f` affiche le contenu de `f`, comme `cat f`.

</details>

<details><summary>Indice</summary>

`wc` affiche le nom parce qu'il le reçoit et ouvre le fichier lui-même. Comment lui faire lire le fichier sans le lui nommer ?

</details>

<details><summary>Solution</summary>

```bash
wc < stands.txt
```

**Décomposition**

- `wc` : les trois compteurs (8 lignes, 8 mots, 120 caractères).
- `< stands.txt` : le shell branche le fichier sur le flux 0. `wc` lit son entrée sans savoir d'où elle vient, donc il n'affiche pas de nom.
- Compare avec `wc stands.txt`, qui affiche `  8   8 120 stands.txt`.
- 8 mots pour 8 lignes : `wc` sépare les mots sur les espaces, pas sur `;`. Une ligne comme `crepes;amina;12` compte pour un seul mot.

**Erreur classique (dangereuse)**

- La flèche dans le mauvais sens : `wc > stands.txt`. Le shell **vide** `stands.txt` pour écrire dedans, puis `wc` attend le clavier. Sors avec `Ctrl+C`, puis recolle le bloc 3 pour recréer `stands.txt`.

</details>

### Ex 3 · P1 · `>`

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** Enregistre la liste des fichiers du dossier `affiches` dans `affiches_liste.txt`, sans rien afficher. Affiche ensuite le fichier.

**Résultat attendu :**

- À l'enregistrement : rien à l'écran, l'invite revient.
- Contenu de `affiches_liste.txt` :

```text
electro.txt
jazz.txt
rock.txt
```

<details><summary>Rappel</summary>

**Rappel · `>`** — `cmd > f` : la sortie standard (flux 1) de la commande part dans le fichier `f` au lieu de l'écran. `f` est **créé** s'il n'existe pas, **écrasé** s'il existe. `>` est l'abréviation de `1>`.

Exemple d'une autre forme : `echo bonjour > exemple.txt` n'affiche rien ; le mot est dans le fichier.

</details>

<details><summary>Indice</summary>

Quelle commande liste le contenu d'un dossier ? Où envoyer sa sortie standard ?

</details>

<details><summary>Solution</summary>

```bash
ls affiches > affiches_liste.txt
cat affiches_liste.txt
```

**Décomposition**

- `ls affiches` : la liste des 3 affiches, sur le flux 1.
- `> affiches_liste.txt` : le flux 1 part dans le fichier, donc rien ne s'affiche.
- À l'écran, `ls` aligne les noms sur une ligne ; vers un fichier, il écrit **un nom par ligne**.

**Erreur classique**

- Oublier le nom du dossier : `ls > affiches_liste.txt`. `ls` liste alors le dossier courant, et `affiches_liste.txt` apparaît **dans sa propre liste** : le shell crée le fichier avant de lancer `ls`. Relance la bonne commande, elle écrase le fichier.

</details>

### Ex 4 · P1 · `>>`

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** Ajoute à la fin de `affiches_liste.txt` (ex 3) la ligne `total : 3 affiches`, sans effacer la liste. Affiche le fichier.

**Résultat attendu :** contenu de `affiches_liste.txt` :

```text
electro.txt
jazz.txt
rock.txt
total : 3 affiches
```

<details><summary>Rappel</summary>

**Rappel · `>>`** — `cmd >> f` ajoute la sortie **à la fin** de `f`, sans effacer ce qu'il contient. Si `f` n'existe pas, il est créé.

Effet : si `f` contient 2 lignes et que `cmd` en produit 1, après `cmd >> f` le fichier en a 3. Avec `>`, il n'en aurait plus que 1.

</details>

<details><summary>Indice</summary>

Avec l'opérateur de l'ex 3, que deviendrait la liste déjà enregistrée ?

</details>

<details><summary>Solution</summary>

```bash
echo "total : 3 affiches" >> affiches_liste.txt
cat affiches_liste.txt
```

**Décomposition**

- `echo "total : 3 affiches"` : écrit la ligne sur le flux 1. Les guillemets gardent la phrase en un seul morceau.
- `>> affiches_liste.txt` : l'ajoute à la fin du fichier ; les 3 noms restent.

**Erreurs classiques**

- Un seul `>` : le fichier ne contient plus que `total : 3 affiches`. Relance l'ex 3, puis celui-ci.
- La ligne `total` apparaît deux fois : tu as lancé la commande deux fois, et chaque exécution ajoute une ligne. Relance l'ex 3 (qui recrée le fichier), puis celui-ci une seule fois.

</details>

### Ex 5 · P1 · `2>`

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** Dans `ls affiches/rock.txt affiches/blues.txt`, un des deux fichiers n'existe pas. Lance cette commande de façon que **seul le fichier trouvé** s'affiche, le message d'erreur étant rangé dans `erreur_affiche.txt`. Affiche ensuite ce fichier.

**Résultat attendu :**

- À l'écran :

```text
affiches/rock.txt
```

- Contenu de `erreur_affiche.txt` :

```text
ls: cannot access 'affiches/blues.txt': No such file or directory
```

En français : `ls: impossible d'accéder à 'affiches/blues.txt': Aucun fichier ou dossier de ce nom`

<details><summary>Rappel</summary>

**Rappel · `2>`** — les messages d'erreur sortent par le **flux 2**, séparé du flux 1, même si les deux arrivent à l'écran. `cmd 2> f` envoie seulement le flux 2 dans `f`. Version ajout : `cmd 2>> f`.

Exemple d'une autre forme : `cat absent.txt > vide.txt` affiche quand même l'erreur à l'écran, parce que `>` ne détourne que le flux 1.

</details>

<details><summary>Indice</summary>

Quel numéro porte le flux des erreurs ? Il s'écrit collé devant le chevron.

</details>

<details><summary>Solution</summary>

```bash
ls affiches/rock.txt affiches/blues.txt 2> erreur_affiche.txt
cat erreur_affiche.txt
```

**Décomposition**

- `ls affiches/rock.txt affiches/blues.txt` : le nom trouvé sort par le flux 1, le message d'erreur par le flux 2.
- `2> erreur_affiche.txt` : détourne seulement le flux 2 vers le fichier ; il ne reste que `affiches/rock.txt` à l'écran.

**Erreur classique**

- Un espace entre `2` et `>` : `ls affiches/rock.txt affiches/blues.txt 2 > erreur_affiche.txt`. Le `2` devient un nom de fichier à lister : deux erreurs s'affichent à l'écran (`affiches/blues.txt` et `'2'`), et c'est `affiches/rock.txt`, le flux 1, qui part dans le fichier.

</details>

### Ex 6 · P1 · `/dev/null`

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** `ls /root affiches` affiche le contenu du dossier `affiches` et un refus d'accès à `/root`. Lance-la de façon à ne voir **que** le contenu d'`affiches`, sans créer aucun fichier.

**Résultat attendu :**

```text
affiches:
electro.txt  jazz.txt  rock.txt
```

<details><summary>Rappel</summary>

**Rappel · `/dev/null`** — un fichier spécial qui avale tout ce qu'on y écrit. On l'utilise comme destination d'une redirection pour **jeter** un flux.

Exemple d'une autre forme : `echo test > /dev/null` n'affiche rien et ne crée aucun fichier.

</details>

<details><summary>Indice</summary>

Par quel flux sort le refus d'accès à `/root` ? Où l'envoyer pour qu'il disparaisse ?

</details>

<details><summary>Solution</summary>

```bash
ls /root affiches 2> /dev/null
```

**Décomposition**

- `ls /root affiches` : deux noms de dossiers ; `ls` affiche donc un titre (`affiches:`) au-dessus du contenu.
- `/root` est le dossier de l'administrateur, interdit aux autres comptes : le refus sort par le flux 2.
- `2> /dev/null` : ce flux part à la poubelle ; seul le contenu d'`affiches` reste.

**Exactitude**

- Le cours dit : `/dev/null` sert à jeter des données. En réalité : c'est un **fichier spécial** (un périphérique), pas un dossier. `ls -l /dev/null` affiche une ligne qui commence par `c` (périphérique), là où un dossier commencerait par `d`.

**Erreurs classiques**

- `> /dev/null` : c'est la liste qui disparaît, et le refus reste à l'écran.
- Aucun refus sur `/root`, même sans redirection : tu es connecté en administrateur (invite qui finit par `#`). Fais l'exercice avec `ls decors affiches` à la place.

</details>

### Ex 7 · P1 · `2>&1`

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** Range dans `tout_cat.txt` tout ce que produit `cat benevoles_a.txt perdu.txt`, le contenu **et** l'erreur, en utilisant `2>&1`. Rien ne doit s'afficher. Affiche ensuite le fichier.

**Résultat attendu :**

- À l'écran : rien.
- Contenu de `tout_cat.txt` :

```text
amina accueil
bastien buvette
chloe accueil
dylan parking
cat: perdu.txt: No such file or directory
```

En français, la dernière ligne est : `cat: perdu.txt: Aucun fichier ou dossier de ce nom`

<details><summary>Rappel</summary>

**Rappel · `2>&1`** — « le flux 2 va là où va le flux 1, **à ce moment-là** ». Le `&` indique qu'on parle du flux 1, et pas d'un fichier nommé `1`.

Exemple d'une autre forme : `ls fantome.txt 2>&1` affiche toujours le message à l'écran. Le flux 1 va à l'écran, donc le flux 2 le suit là.

</details>

<details><summary>Indice</summary>

Au moment où le shell lit `2>&1`, où doit déjà aller le flux 1 pour que les erreurs arrivent dans le fichier ?

</details>

<details><summary>Solution</summary>

```bash
cat benevoles_a.txt perdu.txt > tout_cat.txt 2>&1
cat tout_cat.txt
```

**Décomposition**

- `> tout_cat.txt` : le flux 1 va dans le fichier.
- `2>&1` : le flux 2 va là où va le flux 1, donc dans le même fichier.
- L'erreur est en dernier : `cat` traite ses fichiers dans l'ordre. Il recopie le groupe A, puis signale `perdu.txt`.

**Erreur classique**

- Oublier le `&` : `> tout_cat.txt 2>1`. Les erreurs partent dans un fichier nommé `1`. Supprime-le avec `rm 1`.

</details>

### Ex 8 · P1 · `&>`

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** Range dans `bilan_ls.txt` tout ce que produit `ls affiches fantome.txt`, avec **une seule** redirection. Rien ne doit s'afficher. Affiche ensuite le fichier.

**Résultat attendu :**

- À l'écran : rien.
- Contenu de `bilan_ls.txt` :

```text
ls: cannot access 'fantome.txt': No such file or directory
affiches:
electro.txt
jazz.txt
rock.txt
```

En français, la 1re ligne est : `ls: impossible d'accéder à 'fantome.txt': Aucun fichier ou dossier de ce nom`

<details><summary>Rappel</summary>

**Rappel · `&>`** — `cmd &> f` envoie les flux 1 **et** 2 ensemble dans `f`. C'est un raccourci propre à bash, qui équivaut à `cmd > f 2>&1`.

</details>

<details><summary>Indice</summary>

À l'ex 7, il fallait deux redirections. Quel opérateur fait les deux à la fois ?

</details>

<details><summary>Solution</summary>

```bash
ls affiches fantome.txt &> bilan_ls.txt
cat bilan_ls.txt
```

**Décomposition**

- `&> bilan_ls.txt` : les flux 1 et 2 vont dans le fichier.
- `ls` signale d'abord les noms introuvables, puis liste les dossiers, chacun sous un titre.

**Erreur classique**

- Un espace : `ls affiches fantome.txt & > bilan_ls.txt`. Tout seul, `&` lance la commande **en arrière-plan** : une ligne comme `[1] 12345` apparaît, les messages s'affichent à l'écran, et `bilan_ls.txt` est créé vide. Appuie sur Entrée pour retrouver une invite propre.

</details>

---

## Palier 3 — Niveau cours (ex 9 à 17)

Trois à cinq commandes à enchaîner, avec toutes les redirections de la série, par difficulté croissante. Pas de rappel : si tu as oublié une syntaxe, rouvre le rappel de l'exercice du palier 1 qui l'a introduite, ou regarde le mémo en fin de fiche.

### Ex 9 · P3 · fiche d'équipe

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** Crée `equipe.txt` contenant, dans l'ordre : la ligne `== equipe ==`, tous les bénévoles du groupe A, tous ceux du groupe B, puis la ligne `== fin ==`. Rien ne doit s'afficher pendant la création. Affiche ensuite **seulement le nombre** de lignes du fichier.

**Résultat attendu :**

- À l'écran, à la fin :

```text
11
```

- Contenu de `equipe.txt` :

```text
== equipe ==
amina accueil
bastien buvette
chloe accueil
dylan parking
elsa buvette
farid parking
gina billetterie
hector accueil
iris billetterie
== fin ==
```

<details><summary>Indice</summary>

Combien de commandes écrivent dans le fichier, et laquelle doit être la seule à écraser ? Pour le nombre seul, comment donner le fichier à `wc` sans le lui nommer ?

</details>

<details><summary>Solution</summary>

```bash
echo "== equipe ==" > equipe.txt
cat benevoles_a.txt benevoles_b.txt >> equipe.txt
echo "== fin ==" >> equipe.txt
wc -l < equipe.txt
```

**Décomposition**

- `echo "== equipe ==" > equipe.txt` : crée le fichier avec son titre, et le vide si tu relances l'exercice.
- `cat benevoles_a.txt benevoles_b.txt >> equipe.txt` : ajoute les deux groupes à la suite (4 + 5 lignes).
- `echo "== fin ==" >> equipe.txt` : ajoute la dernière ligne.
- `wc -l < equipe.txt` : le nombre seul, sans nom de fichier.

**Erreurs classiques**

- Un `>` en 2e ou 3e commande : les lignes précédentes disparaissent.
- `wc -l equipe.txt` : affiche `11 equipe.txt`, avec le nom.

</details>

### Ex 10 · P3 · réunir malgré un fichier manquant

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** Lance la commande `cat benevoles_a.txt perdu.txt benevoles_b.txt` telle quelle, en rangeant son contenu dans `fusion.txt` et son erreur dans `fusion_err.txt`, sans rien afficher. Affiche ensuite le nombre de lignes de chacun des deux fichiers, le nombre seul, avec une commande par fichier. Le groupe B a-t-il été copié malgré l'erreur ?

**Résultat attendu :**

- Pendant la fusion : rien à l'écran.
- Les deux comptages affichent, dans l'ordre :

```text
9
1
```

- Contenu de `fusion_err.txt` :

```text
cat: perdu.txt: No such file or directory
```

En français : `cat: perdu.txt: Aucun fichier ou dossier de ce nom`

<details><summary>Indice</summary>

Sur la ligne du `cat`, quelle destination pour chacun des deux flux ? Et comment compter sans que le nom du fichier s'affiche ?

</details>

<details><summary>Solution</summary>

```bash
cat benevoles_a.txt perdu.txt benevoles_b.txt > fusion.txt 2> fusion_err.txt
wc -l < fusion.txt
wc -l < fusion_err.txt
```

**Décomposition**

- `> fusion.txt` : le contenu (flux 1) va dans `fusion.txt`.
- `2> fusion_err.txt` : l'erreur (flux 2) va dans `fusion_err.txt`.
- `9` lignes : 4 + 5. Oui, le groupe B a été copié : `cat` signale `perdu.txt` et **continue** avec le fichier suivant.
- `1` ligne d'erreur, une par fichier manquant.

**Erreur classique**

- `wc -l fusion.txt` : affiche `9 fusion.txt`, avec le nom.

</details>

### Ex 11 · P3 · vérification silencieuse

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** Avec **un seul** `ls`, vérifie si `stands.txt`, `fantome.txt`, `affiches`, `perdu.txt` et `benevoles_b.txt` existent. Rien ne doit s'afficher : la sortie normale est jetée, les erreurs sont rangées dans `manquants.txt`. Affiche ensuite combien de noms manquent (le nombre seul), puis lesquels.

**Résultat attendu :** l'affichage final est :

```text
2
ls: cannot access 'fantome.txt': No such file or directory
ls: cannot access 'perdu.txt': No such file or directory
```

En français : `ls: impossible d'accéder à 'fantome.txt': Aucun fichier ou dossier de ce nom`, puis la même ligne pour `perdu.txt`.

<details><summary>Indice</summary>

Une ligne d'erreur correspond à un nom manquant. Sur la ligne du `ls`, quelle destination pour chacun des deux flux ?

</details>

<details><summary>Solution</summary>

```bash
ls stands.txt fantome.txt affiches perdu.txt benevoles_b.txt > /dev/null 2> manquants.txt
wc -l < manquants.txt
cat manquants.txt
```

**Décomposition**

- `> /dev/null` : la sortie normale (les noms trouvés et le contenu d'`affiches`) est jetée.
- `2> manquants.txt` : une ligne par nom manquant.
- `wc -l < manquants.txt` : `2`.
- Les erreurs suivent l'ordre des noms tapés : `fantome.txt`, puis `perdu.txt`.

**Erreur classique**

- Inverser les destinations (`> manquants.txt 2> /dev/null`) : `manquants.txt` contient alors les noms **trouvés**, et les erreurs sont jetées.

</details>

### Ex 12 · P3 · deux vérifications, deux journaux

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** Lance d'abord `ls benevoles_a.txt fantome.txt`, puis `ls stands.txt perdu.txt affiches/jazz.txt`. Les noms trouvés par les **deux** commandes doivent finir dans `presents.txt`, et les erreurs des deux dans `absents.txt`. La 1re commande écrase les fichiers, la 2e ajoute. Rien à l'écran pendant ces deux commandes. Termine par un seul `wc -l` sur les deux fichiers.

**Résultat attendu :**

- L'affichage final est :

```text
  3 presents.txt
  2 absents.txt
  5 total
```

- Contenu de `presents.txt` :

```text
benevoles_a.txt
affiches/jazz.txt
stands.txt
```

`affiches/jazz.txt` passe avant `stands.txt` : `ls` range les noms qu'il reçoit par ordre alphabétique.

<details><summary>Indice</summary>

Chaque commande a deux redirections. Laquelle des deux commandes les écrit en version ajout ?

</details>

<details><summary>Solution</summary>

```bash
ls benevoles_a.txt fantome.txt > presents.txt 2> absents.txt
ls stands.txt perdu.txt affiches/jazz.txt >> presents.txt 2>> absents.txt
wc -l presents.txt absents.txt
```

**Décomposition**

- Commande 1 : `presents.txt` reçoit `benevoles_a.txt`, `absents.txt` reçoit l'erreur sur `fantome.txt`.
- Commande 2 : `>>` et `2>>` ajoutent les 2 noms trouvés et l'erreur sur `perdu.txt`.
- Avec plusieurs fichiers, `wc` ajoute une ligne `total` et aligne les nombres à droite, d'où les espaces devant.

**Erreur classique**

- `>` et `2>` aussi dans la 2e commande : elle efface ce qu'a écrit la 1re. L'affichage final devient ` 2 presents.txt`, ` 1 absents.txt`, ` 3 total`.

</details>

### Ex 13 · P3 · copier puis compléter au clavier

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** Copie `stands.txt` dans `stands_v2.txt` avec `cat` et uniquement des redirections, sans écrire aucun nom de fichier comme argument de `cat`. Ajoute ensuite à la copie, **au clavier**, deux stands : `savon;iris;6` et `glaces;elsa;40`. Compare enfin, avec un seul `wc -l`, le nombre de lignes de l'original et de la copie.

**Résultat attendu :**

```text
  8 stands.txt
 10 stands_v2.txt
 18 total
```

<details><summary>Indice</summary>

Pour la copie : sans argument, `cat` recopie son entrée sur sa sortie. Pour l'ajout : quelle commande recopie ce que tu tapes, et avec quel chevron ne rien effacer ?

</details>

<details><summary>Solution</summary>

```bash
cat < stands.txt > stands_v2.txt
cat >> stands_v2.txt
```

Tape ensuite, ligne par ligne :

1. `savon;iris;6`, puis Entrée ;
2. `glaces;elsa;40`, puis Entrée ;
3. `Ctrl+D`.

Puis :

```bash
wc -l stands.txt stands_v2.txt
```

**Décomposition**

- `cat < stands.txt > stands_v2.txt` : le flux 0 lit l'original, le flux 1 écrit la copie.
- `cat >> stands_v2.txt` : `cat` lit le clavier et ajoute ce que tu tapes à la fin de la copie. `Ctrl+D` termine la saisie.
- L'original garde ses 8 lignes, la copie en a 10.

**Erreurs classiques**

- `cat > stands_v2.txt` pour l'ajout : la copie est écrasée, il ne reste que les 2 stands tapés.
- `cat >> stands.txt` : tu as modifié l'**original** (10 lignes). Recolle le bloc 3, puis recommence.

</details>

### Ex 14 · P3 · une liste en trois temps

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** Crée `courses.txt` **au clavier** avec les lignes `gobelets` et `serviettes`. Ajoute ensuite la ligne `sacs poubelle` **sans** clavier. Ajoute enfin la ligne `rallonge` **au clavier**. Affiche les trois compteurs de `courses.txt`, sans son nom.

**Résultat attendu :**

- L'affichage final est :

```text
 4  5 43
```

- Contenu de `courses.txt` :

```text
gobelets
serviettes
sacs poubelle
rallonge
```

<details><summary>Indice</summary>

Deux saisies au clavier et un `echo`, mais une seule de ces trois commandes doit créer le fichier : laquelle ?

</details>

<details><summary>Solution</summary>

```bash
cat > courses.txt
```

Tape ensuite, ligne par ligne :

1. `gobelets`, puis Entrée ;
2. `serviettes`, puis Entrée ;
3. `Ctrl+D`.

Puis :

```bash
echo "sacs poubelle" >> courses.txt
cat >> courses.txt
```

Tape ensuite, ligne par ligne :

1. `rallonge`, puis Entrée ;
2. `Ctrl+D`.

Puis :

```bash
wc < courses.txt
```

**Décomposition**

- `cat > courses.txt` : crée le fichier avec ta saisie.
- `echo "sacs poubelle" >> courses.txt` : ajoute une ligne sans clavier.
- `cat >> courses.txt` : ajoute ta nouvelle saisie.
- `wc < courses.txt` : 4 lignes, 5 mots (`sacs poubelle` en compte 2), 43 caractères, sans nom.

**Erreurs classiques**

- `cat > courses.txt` pour la 3e commande : il ne reste que `rallonge`.
- `Ctrl+D` sans Entrée après `rallonge` : `wc` compte 3 lignes au lieu de 4, car la dernière ligne n'a pas de retour à la ligne.

</details>

### Ex 15 · P3 · un journal dans l'ordre réel

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** Crée `journal.txt` avec la ligne `== journal ==`. Ajoute-y tout ce que produit `cat affiches/rock.txt affiches/blues.txt affiches/jazz.txt` (contenu et erreur), puis tout ce que produit `ls affiches decors`. Rien ne doit s'afficher pendant ces trois commandes. Affiche ensuite le nombre de lignes du journal (le nombre seul), puis le journal.

**Résultat attendu :** l'affichage final est :

```text
9
== journal ==
concert rock samedi 21h
cat: affiches/blues.txt: No such file or directory
concert jazz vendredi 20h
ls: cannot access 'decors': No such file or directory
affiches:
electro.txt
jazz.txt
rock.txt
```

En français, les deux lignes d'erreur sont : `cat: affiches/blues.txt: Aucun fichier ou dossier de ce nom` et `ls: impossible d'accéder à 'decors': Aucun fichier ou dossier de ce nom`

<details><summary>Indice</summary>

Les deux dernières commandes ajoutent leurs deux flux au même fichier. Quel chevron, et dans quel ordre écrire les deux redirections ?

</details>

<details><summary>Solution</summary>

```bash
echo "== journal ==" > journal.txt
cat affiches/rock.txt affiches/blues.txt affiches/jazz.txt >> journal.txt 2>&1
ls affiches decors >> journal.txt 2>&1
wc -l < journal.txt
cat journal.txt
```

**Décomposition**

- `echo "== journal ==" > journal.txt` : crée le journal.
- `>> journal.txt 2>&1` : le flux 1 s'ajoute au journal, puis le flux 2 le suit, en ajout lui aussi.
- L'erreur de `cat` arrive **au milieu** : `cat` traite ses fichiers dans l'ordre (rock, puis l'erreur sur blues, puis jazz).
- L'erreur de `ls` arrive **avant** la liste : `ls` signale les noms introuvables avant d'afficher les dossiers.
- Le fichier garde l'ordre réel des écritures.

**Erreur classique**

- `2>&1 >> journal.txt` : les deux erreurs s'affichent à l'écran au lieu d'aller dans le journal (l'ex 18 montre pourquoi).

</details>

### Ex 16 · P3 · inventaire en deux passages

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** Lance `ls affiches decors` en envoyant la sortie dans `inventaire.txt` et les erreurs dans `inventaire_err.txt`, en écrasant les deux et en **écrivant le numéro de chaque flux**. Ajoute ensuite au même fichier d'erreurs le refus produit par `ls /root`, sans rien afficher. Affiche le nombre de lignes d'erreurs (le nombre seul), puis les deux fichiers.

**Résultat attendu :**

- Nombre de lignes d'erreurs :

```text
2
```

- Contenu de `inventaire.txt` :

```text
affiches:
electro.txt
jazz.txt
rock.txt
```

- Contenu de `inventaire_err.txt` :

```text
ls: cannot access 'decors': No such file or directory
ls: cannot open directory '/root': Permission denied
```

En français : `ls: impossible d'accéder à 'decors': Aucun fichier ou dossier de ce nom`, puis `ls: impossible d'ouvrir le répertoire '/root': Permission non accordée`

<details><summary>Indice</summary>

La 1re commande a deux redirections numérotées. La 2e n'a qu'un flux à rediriger : lequel, et avec quel chevron pour ne rien effacer ?

</details>

<details><summary>Solution</summary>

```bash
ls affiches decors 1> inventaire.txt 2> inventaire_err.txt
ls /root 2>> inventaire_err.txt
wc -l < inventaire_err.txt
cat inventaire.txt
cat inventaire_err.txt
```

**Décomposition**

- `1> inventaire.txt` : le flux 1 (le contenu d'`affiches`, avec son titre) ; `1>` est la forme longue de `>`.
- `2> inventaire_err.txt` : l'erreur sur `decors`.
- `ls /root 2>> inventaire_err.txt` : le refus est ajouté à la suite. `ls /root` n'affiche rien d'autre, puisqu'il ne peut rien lister.
- `wc -l < inventaire_err.txt` : `2`.

**Erreur classique**

- `2>` dans la 2e commande : la 1re erreur est effacée, et il ne reste que la ligne `/root`.

</details>

### Ex 17 · P3 · une fiche d'état

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** Crée `fiche_etat.txt` contenant, dans l'ordre :

1. la ligne `etat du festival` ;
2. le **nombre** d'affiches du dossier `affiches` (le nombre seul) ;
3. **uniquement le message d'erreur** produit par `ls stands.txt decors`, la liste des noms trouvés étant jetée.

Tu peux passer par un fichier intermédiaire. Rien ne doit s'afficher pendant la création. Affiche la fiche.

**Résultat attendu :** contenu de `fiche_etat.txt` :

```text
etat du festival
3
ls: cannot access 'decors': No such file or directory
```

En français, la dernière ligne est : `ls: impossible d'accéder à 'decors': Aucun fichier ou dossier de ce nom`

<details><summary>Indice</summary>

Sans tube, comment compter les noms produits par `ls` ? Pense à les enregistrer d'abord dans un fichier intermédiaire. Pour la 3e ligne : sur la ligne du `ls`, quelle destination pour chacun des deux flux ?

</details>

<details><summary>Solution</summary>

```bash
echo "etat du festival" > fiche_etat.txt
ls affiches > liste_tmp.txt
wc -l < liste_tmp.txt >> fiche_etat.txt
ls stands.txt decors 2>> fiche_etat.txt > /dev/null
cat fiche_etat.txt
```

**Décomposition**

- `echo "etat du festival" > fiche_etat.txt` : crée la fiche.
- `ls affiches > liste_tmp.txt` : un nom par ligne dans un fichier intermédiaire.
- `wc -l < liste_tmp.txt >> fiche_etat.txt` : le nombre seul (`3`), ajouté à la fiche.
- `2>> fiche_etat.txt` : l'erreur sur `decors` est ajoutée à la fiche.
- `> /dev/null` : le nom trouvé (`stands.txt`) est jeté.

**Erreurs classiques**

- `2> fiche_etat.txt` au lieu de `2>>` : les deux premières lignes sont effacées.
- Oublier `> /dev/null` : `stands.txt` s'affiche à l'écran.
- `wc -l liste_tmp.txt >> fiche_etat.txt` : la 2e ligne devient `3 liste_tmp.txt`.

</details>

---

## Palier 5 — Dépassement (ex 18 à 30)

Un peu au-dessus du cours : ce que fait vraiment le shell quand il prépare une redirection, et quatre outils hors cours.

### Ex 18 · P5 · l'ordre des redirections (prédiction)

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** Ici, `2>&1` est écrit **avant** `> ordre.txt`. Écris ta prédiction : qu'est-ce qui s'affiche à l'écran, et que contiendra `ordre.txt` ? Lance la commande, puis affiche `ordre.txt`.

```bash
ls affiches/rock.txt fantome.txt 2>&1 > ordre.txt
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

- À l'écran :

```text
ls: cannot access 'fantome.txt': No such file or directory
```

- Contenu de `ordre.txt` :

```text
affiches/rock.txt
```

</details>

<details><summary>Indice</summary>

Lis les redirections de gauche à droite. Au moment où le shell lit `2>&1`, où va le flux 1 ?

</details>

<details><summary>Solution</summary>

```bash
ls affiches/rock.txt fantome.txt 2>&1 > ordre.txt
cat ordre.txt
```

**Décomposition**

- Le shell applique les redirections de gauche à droite :
  1. `2>&1` : le flux 2 va là où va le flux 1 **maintenant**, c'est-à-dire l'écran ;
  2. `> ordre.txt` : le flux 1 part ensuite vers le fichier.
- Le flux 2 ne « suit » pas le flux 1 par la suite : il reste branché sur l'écran.

**Exactitude**

- Le cours dit : « les erreurs sont traitées avant les sorties ». En réalité : les redirections sont appliquées **dans l'ordre où elles sont écrites**. Règle pratique : `> f 2>&1`, jamais `2>&1 > f`.

**Erreur classique**

- Croire que `2>&1` veut dire « les erreurs suivront la sortie où qu'elle aille ». Il copie la destination du flux 1 **au moment où il est lu**.

</details>

### Ex 19 · P5 · le même fichier ouvert deux fois (prédiction)

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** Les deux flux sont envoyés dans `double.txt`, avec deux redirections séparées. Écris ta prédiction : que contiendra `double.txt` ? Lance la commande, puis affiche le fichier.

```bash
ls affiches/rock.txt fantome.txt > double.txt 2> double.txt
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

Contenu de `double.txt` :

```text
affiches/rock.txt
'fantome.txt': No such file or directory
```

En français, la 2e ligne est : `ccéder à 'fantome.txt': Aucun fichier ou dossier de ce nom`

Le message d'erreur a perdu son début.

</details>

<details><summary>Indice</summary>

Combien de fois le fichier est-il ouvert ? Et chaque ouverture commence-t-elle à écrire au même endroit ?

</details>

<details><summary>Solution</summary>

```bash
ls affiches/rock.txt fantome.txt > double.txt 2> double.txt
cat double.txt
```

**Décomposition**

- `> double.txt` et `2> double.txt` ouvrent le fichier **deux fois**. Chaque ouverture a sa propre position d'écriture, placée au début du fichier.
- `ls` écrit d'abord le message d'erreur, depuis le début.
- Puis il écrit `affiches/rock.txt` et son retour à la ligne (18 caractères), eux aussi depuis le début : ils **écrasent** les 18 premiers caractères du message.
- La bonne méthode, `ls affiches/rock.txt fantome.txt &> double_ok.txt`, n'ouvre le fichier qu'une fois et garde les deux lignes entières.

**Exactitude**

- Le cours dit : le résultat est « aléatoire ». En réalité : le fichier est ouvert deux fois, et les écritures s'écrasent. Le résultat dépend de l'ordre et de la longueur des écritures, ce qui le rend imprévisible d'une commande à l'autre.

**Erreur classique**

- Écrire `> f 2> f` en pensant obtenir la même chose que `&> f`. Aucun message ne prévient.

</details>

### Ex 20 · P5 · faire taire une redirection qui échoue

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** `echo test > /etc/essai.txt` affiche une erreur : tu n'as pas le droit d'écrire dans `/etc`. Ajoute **une** redirection à cette commande pour qu'**aucun** message ne s'affiche. Le fichier ne sera pas créé, c'est normal.

**Résultat attendu :** rien à l'écran, l'invite revient.

Pour mémoire, sans ta redirection, la commande affiche :

```text
-bash: /etc/essai.txt: Permission denied
```

En français : `-bash: /etc/essai.txt: Permission non accordée`

<details><summary>Indice</summary>

Qui écrit ce message : `echo`, ou le shell lui-même au moment où il prépare `>` ? Et à ce moment-là, le flux 2 est-il déjà détourné ?

</details>

<details><summary>Solution</summary>

```bash
echo test 2> /dev/null > /etc/essai.txt
```

**Décomposition**

- Le message commence par `-bash:` : c'est le **shell** qui échoue en ouvrant `/etc/essai.txt`, avant même de lancer `echo`.
- Le shell traite les redirections de gauche à droite. Il faut donc que `2> /dev/null` soit appliqué **avant** que `> /etc/essai.txt` échoue.
- Quand une redirection échoue, la commande n'est pas lancée du tout.

**Erreur classique**

- `echo test > /etc/essai.txt 2> /dev/null` : le message s'affiche toujours. Le shell échoue sur `> /etc/essai.txt` et abandonne la ligne avant d'arriver à `2> /dev/null`.

</details>

### Ex 21 · P5 · lire et écrire le même fichier (prédiction)

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** On travaille sur une copie, jamais sur l'original. Écris ta prédiction : combien de lignes compte `copie.txt` à la fin de ces trois commandes ? Lance-les ensuite.

```bash
cat stands.txt > copie.txt
cat < copie.txt > copie.txt
wc -l copie.txt
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
0 copie.txt
```

Le fichier est **vide**, et aucun message d'erreur ne s'est affiché.

</details>

<details><summary>Indice</summary>

Dans la 2e commande, le shell prépare deux redirections avant de lancer `cat`. Que fait `> copie.txt` au fichier, avant que `cat` ait lu quoi que ce soit ?

</details>

<details><summary>Solution</summary>

```bash
cat stands.txt > copie.txt
cat < copie.txt > copie.txt
wc -l copie.txt
```

**Décomposition**

- La 1re commande crée une copie de 8 lignes.
- Dans la 2e, le shell prépare `> copie.txt`, qui **vide** le fichier, avant de lancer `cat`.
- `cat` lit alors un fichier déjà vide, et n'a rien à recopier : 0 ligne.
- Règle : ne jamais rediriger vers le fichier qu'on est en train de lire. Le même piège existe avec `sort f > f` (série 3).

**Erreur classique**

- Croire que `cat` lit le fichier avant que le shell ne le vide. Le shell agit toujours en premier.

**Pour aller plus loin**

- Avec `>>`, le fichier n'est pas vidé, et `cat` détecte le problème : après `cat stands.txt > copie.txt`, la commande `cat copie.txt >> copie.txt` affiche `cat: copie.txt: input file is output file` (en français : `cat: copie.txt : le fichier d'entrée est aussi celui de sortie`), et le fichier garde ses 8 lignes.

</details>

### Ex 22 · P5 · vider un fichier sans le supprimer

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** Copie `stands.txt` dans `a_vider.txt` avec `cat`. Vide ensuite `a_vider.txt` **sans le supprimer** et sans éditeur, en une commande qui n'utilise que des outils et des fichiers de la série. Vérifie enfin sa taille en caractères avec `wc -c`.

**Résultat attendu :**

- La vérification affiche :

```text
0 a_vider.txt
```

- Le fichier existe toujours : il apparaît dans `ls`.

<details><summary>Indice</summary>

`/dev/null` peut servir de destination, mais aussi de source : que lit-on quand on lit `/dev/null` ? Et que fait `>` au fichier qu'il reçoit ?

</details>

<details><summary>Solution</summary>

```bash
cat stands.txt > a_vider.txt
cat /dev/null > a_vider.txt
wc -c a_vider.txt
```

**Décomposition**

- `cat stands.txt > a_vider.txt` : un fichier de 120 caractères.
- `cat /dev/null` : lire `/dev/null` ne donne **rien** (on est immédiatement à la fin du fichier).
- `> a_vider.txt` : le shell vide le fichier, puis `cat` n'y écrit rien. Le fichier existe toujours, avec 0 caractère.

**Erreur classique**

- `cat a_vider.txt > /dev/null` : la flèche va dans l'autre sens. Le contenu est lu puis jeté, mais le fichier n'est pas modifié (`wc -c` affiche toujours `120 a_vider.txt`).

**Pour aller plus loin**

- Une redirection seule, sans commande, fait la même chose : `> a_vider.txt` vide le fichier (ou le crée vide).

</details>

### Ex 23 · P5 · un nom de fichier contre `<` (prédiction)

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** `wc` reçoit ici un nom de fichier **et** un autre fichier sur son entrée standard. Écris ta prédiction : quel fichier compte-t-il, et qu'affiche-t-il ? Lance la commande.

```bash
wc -l benevoles_a.txt < benevoles_b.txt
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
4 benevoles_a.txt
```

Seul le groupe A (4 lignes) est compté. Le groupe B (5 lignes) est ignoré.

</details>

<details><summary>Indice</summary>

Quand une commande comme `wc` reçoit un nom de fichier, a-t-elle encore besoin de lire son entrée standard ?

</details>

<details><summary>Solution</summary>

```bash
wc -l benevoles_a.txt < benevoles_b.txt
```

**Décomposition**

- `< benevoles_b.txt` : le shell branche bien le groupe B sur le flux 0 de `wc`.
- Mais `wc` a reçu un nom de fichier : il lit ce fichier et **n'ouvre jamais** son entrée standard.
- C'est la même règle qu'avec un tube (série 2) : une commande qui reçoit un nom de fichier ignore ce qui arrive sur son flux 0.

**Erreur classique**

- Croire que `<` « ajoute » un fichier à la commande. Il ne fait que remplacer le clavier ; si la commande ne lit pas le clavier, `<` ne sert à rien, sans aucun message.

</details>

### Ex 24 · P5 · où placer une redirection (prédiction)

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** Les redirections sont placées à des endroits inhabituels. Écris ta prédiction : ces commandes fonctionnent-elles, et que contiennent les deux fichiers ? Lance-les ensuite.

```bash
> position1.txt echo debut de ligne
echo milieu > position2.txt de ligne
cat position1.txt position2.txt
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

Les deux premières commandes n'affichent rien. La 3e affiche :

```text
debut de ligne
milieu de ligne
```

</details>

<details><summary>Indice</summary>

Le shell retire les redirections de la ligne avant de lancer la commande. Que reste-t-il comme arguments pour `echo` ?

</details>

<details><summary>Solution</summary>

```bash
> position1.txt echo debut de ligne
echo milieu > position2.txt de ligne
cat position1.txt position2.txt
```

**Décomposition**

- Le shell repère chaque redirection (le chevron et le nom qui le suit), l'applique, puis la **retire** de la ligne.
- Il reste `echo debut de ligne` et `echo milieu de ligne` : les redirections peuvent se placer n'importe où sur la ligne.
- C'est ce que dit le cours : les redirections sont interprétées par le shell, ce ne sont pas des arguments de la commande.
- L'usage habituel reste de les écrire à la fin, pour la lisibilité.

**Erreur classique**

- Croire que tout ce qui suit `>` part dans le fichier. Seul **un** mot suit le chevron : le nom du fichier.

</details>

### Ex 25 · P5 · des destinations impossibles (prédiction)

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** La 1re commande envoie la sortie vers un **dossier** qui existe ; la 2e vers un fichier placé dans un dossier qui **n'existe pas**. Écris ta prédiction : qu'affichent-elles, et `ls` est-il lancé ? Lance-les, puis vérifie que le dossier `affiches` est intact.

```bash
ls affiches > affiches
echo test > decors/note.txt
ls affiches
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

Les deux premières commandes affichent :

```text
-bash: affiches: Is a directory
-bash: decors/note.txt: No such file or directory
```

En français : `-bash: affiches: est un dossier`, puis `-bash: decors/note.txt: Aucun fichier ou dossier de ce nom`

La 3e affiche le dossier intact :

```text
electro.txt  jazz.txt  rock.txt
```

</details>

<details><summary>Indice</summary>

Qui ouvre la destination d'un `>` : la commande, ou le shell ? Que se passe-t-il pour la commande si cette ouverture échoue ?

</details>

<details><summary>Solution</summary>

```bash
ls affiches > affiches
echo test > decors/note.txt
ls affiches
```

**Décomposition**

- Les deux messages commencent par `-bash:` : c'est le **shell** qui échoue en préparant la redirection.
- Un dossier ne peut pas recevoir une sortie comme un fichier, et `>` ne crée jamais de dossier manquant.
- Quand une redirection échoue, la commande **n'est pas lancée** : ni `ls` ni `echo` n'ont tourné, rien n'a été modifié.

**Erreur classique**

- Taper le nom d'un dossier existant après `>` par réflexe : rien n'est perdu ici, mais rien n'est enregistré non plus.

</details>

### Ex 26 · P5 · `ls` n'est pas un filtre (prédiction)

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** Les deux commandes reçoivent le groupe A sur leur entrée standard. Écris ta prédiction : qu'affiche chacune ? Lance-les.

```bash
ls affiches < benevoles_a.txt
cat < benevoles_a.txt
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

1re commande :

```text
electro.txt  jazz.txt  rock.txt
```

2e commande :

```text
amina accueil
bastien buvette
chloe accueil
dylan parking
```

</details>

<details><summary>Indice</summary>

Le cours sépare les commandes qui lisent leur entrée standard (les filtres) de celles qui ne la lisent jamais. Dans quelle catégorie range-t-il `ls` ?

</details>

<details><summary>Solution</summary>

```bash
ls affiches < benevoles_a.txt
cat < benevoles_a.txt
```

**Décomposition**

- `ls` n'est **pas un filtre** : il ne lit jamais son entrée standard. Il liste `affiches` comme d'habitude, et le groupe A branché sur son flux 0 est ignoré.
- `cat` sans nom de fichier **est** un filtre : il lit son flux 0, donc le groupe A.

**Erreur classique**

- Vouloir « donner » des données à `ls` avec `<`. Ça ne produit ni erreur ni effet : `ls` ne travaille que sur les noms qu'il reçoit en argument.

</details>

### Ex 27 · P5 · écrire un fichier sans clavier ni `echo`

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** Crée `annonce.txt` contenant exactement ces 3 lignes : `festival du quartier`, `samedi 14 juin`, `entree libre`. Utilise **une seule commande**, sans `echo`, et sans terminer par `Ctrl+D`. Affiche le fichier.

**Résultat attendu :** contenu de `annonce.txt` :

```text
festival du quartier
samedi 14 juin
entree libre
```

<details><summary>Rappel</summary>

**Rappel · `<<` (hors cours)** — `cmd << 'MOT'` : le shell lit les lignes suivantes, jusqu'à une ligne qui contient **seulement** `MOT`, et les donne à la commande sur son entrée standard. On appelle ça un *here-document*. Les guillemets autour de `MOT` empêchent le shell de modifier le texte.

Exemple d'une autre forme : `wc -l << 'STOP'`, suivi de deux lignes de texte puis d'une ligne `STOP`, affiche `2`.

</details>

<details><summary>Indice</summary>

Le bloc 3 de la préparation crée tous ses fichiers de cette façon. Quelle commande écrit ce qu'elle reçoit, et où envoyer sa sortie ?

</details>

<details><summary>Solution</summary>

```bash
cat > annonce.txt << 'FIN'
festival du quartier
samedi 14 juin
entree libre
FIN
cat annonce.txt
```

Si tu tapes la commande au lieu de la coller : après la 1re ligne et Entrée, l'invite devient `> `. Tape les 3 lignes du texte, chacune suivie d'Entrée, puis `FIN` et Entrée.

**Décomposition**

- `cat > annonce.txt` : `cat` recopie son entrée standard dans le fichier.
- `<< 'FIN'` : cette entrée standard, ce sont les lignes qui suivent, jusqu'à `FIN`.
- `FIN` lui-même n'est pas écrit dans le fichier ; il marque seulement la fin.

**Erreur classique**

- Oublier la ligne `FIN`, ou écrire `FIN ` avec un espace derrière : le shell attend toujours la fin (invite `> `). Tape `FIN` seul sur une ligne, puis Entrée.

</details>

### Ex 28 · P5 · tout ajouter avec un seul opérateur

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** Crée d'abord `cumul.txt` **vide** (méthode de l'ex 22). Lance ensuite **deux fois** de suite `ls affiches/jazz.txt affiches/blues.txt`, en ajoutant à chaque fois sa sortie **et** son erreur à la fin de `cumul.txt`, avec **un seul** opérateur de redirection par commande. Affiche le fichier, puis son nombre de lignes (le nombre seul).

**Résultat attendu :** l'affichage final est :

```text
ls: cannot access 'affiches/blues.txt': No such file or directory
affiches/jazz.txt
ls: cannot access 'affiches/blues.txt': No such file or directory
affiches/jazz.txt
4
```

<details><summary>Rappel</summary>

**Rappel · `&>>` (hors cours)** — `cmd &>> f` **ajoute** les flux 1 et 2 à la fin de `f`. C'est la version ajout de `&>`, propre à bash, et elle équivaut à `cmd >> f 2>&1`.

</details>

<details><summary>Indice</summary>

`&>` écrase. Comment s'écrit sa version qui ajoute ?

</details>

<details><summary>Solution</summary>

```bash
cat /dev/null > cumul.txt
ls affiches/jazz.txt affiches/blues.txt &>> cumul.txt
ls affiches/jazz.txt affiches/blues.txt &>> cumul.txt
cat cumul.txt
wc -l < cumul.txt
```

**Décomposition**

- `cat /dev/null > cumul.txt` : un fichier vide, pour repartir de zéro à chaque essai.
- `&>> cumul.txt` : les deux flux sont ajoutés, 2 lignes par commande.

**Erreur classique**

- `&>` dans la 2e commande : le fichier ne contient plus que 2 lignes.

</details>

### Ex 29 · P5 · des caractères qui comptent double (prédiction)

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** `sans_accent.txt` contient `fete`, `avec_accent.txt` contient `fête`. Écris ta prédiction : quels nombres affiche cette commande ? Lance-la.

```bash
wc -c sans_accent.txt avec_accent.txt
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
 5 sans_accent.txt
 6 avec_accent.txt
11 total
```

</details>

<details><summary>Indice</summary>

Les deux mots ont 4 lettres, plus le retour à la ligne. Combien d'octets faut-il pour écrire `ê` dans un fichier texte moderne (UTF-8) ?

</details>

<details><summary>Solution</summary>

```bash
wc -c sans_accent.txt avec_accent.txt
```

**Décomposition**

- `fete` + retour à la ligne : 5 octets.
- `fête` + retour à la ligne : 6 octets, car `ê` s'écrit avec **2 octets** en UTF-8.
- `-c` compte des **octets**, pas des lettres.

**Exactitude**

- Le cours dit : `wc` compte les caractères. En réalité : `wc` sans option et `wc -c` comptent des **octets**. C'est identique tant qu'il n'y a pas d'accent.

**Erreur classique**

- Prédire `5` pour les deux : l'accent ne se voit pas, mais il pèse un octet de plus.

**Pour aller plus loin**

- `wc -m` (hors cours) compte les vrais caractères : `wc -m sans_accent.txt avec_accent.txt` affiche ` 5 sans_accent.txt`, ` 5 avec_accent.txt`, `10 total`.

</details>

### Ex 30 · P5 · se protéger d'un `>` malheureux

**Dossier :** `~/entrainement/flux/serie-1-plus40`

**Consigne :** Le shell peut refuser tout `>` vers un fichier qui existe déjà. Dans l'ordre :

1. crée `protege.txt` avec la ligne `version 1` ;
2. active cette protection ;
3. essaie d'écrire `version 2` dans `protege.txt` avec `>` ;
4. force l'écriture de `version 3` ;
5. désactive la protection, puis affiche le fichier.

**Résultat attendu :**

- L'étape 3 affiche :

```text
-bash: protege.txt: cannot overwrite existing file
```

En français : `-bash: protege.txt : impossible d'écraser le fichier existant`

- Contenu final de `protege.txt` :

```text
version 3
```

<details><summary>Rappel</summary>

**Rappel · `noclobber` (hors cours)** — `set -o noclobber` active la protection : un `>` vers un fichier existant est refusé. `cmd >| f` force l'écrasement malgré tout. `set +o noclobber` désactive la protection. Elle ne vaut que dans le terminal où tu l'as activée, jusqu'à sa fermeture.

</details>

<details><summary>Indice</summary>

Cinq commandes, une par étape. Pour l'étape 4, quel opérateur ressemble à `>` mais passe outre la protection ?

</details>

<details><summary>Solution</summary>

```bash
echo "version 1" > protege.txt
set -o noclobber
echo "version 2" > protege.txt
echo "version 3" >| protege.txt
set +o noclobber
cat protege.txt
```

**Décomposition**

- `set -o noclobber` : à partir de là, `>` refuse d'écraser un fichier existant ; il peut toujours créer un fichier nouveau.
- `echo "version 2" > protege.txt` : refusé par le shell, le fichier garde `version 1`.
- `>|` : écrase quand même, donc `version 3`.
- `set +o noclobber` : retour au comportement normal.
- `>>` n'est jamais concerné : ajouter ne détruit rien.

**Erreur classique**

- Oublier `set +o noclobber` : dans ce terminal, les `>` des autres exercices seront refusés à leur tour (`cannot overwrite existing file`). Tape `set +o noclobber`, ou ferme le terminal et rouvre-en un.

</details>

---

## Mémo de la série 1 (+40 %)

```text
cmd < f              → lire f à la place du clavier, sans afficher son nom
cmd > f / >> f       → sortie dans f, en écrasant / en ajoutant
cmd 2> f / 2>> f     → erreurs dans f, en écrasant / en ajoutant
cmd > f 2>&1         → les deux flux dans f (toujours dans cet ordre)
cmd &> f / &>> f     → les deux flux, un seul opérateur / en ajoutant (bash)
cmd 2> /dev/null     → jeter les erreurs (> /dev/null : jeter la sortie)
cat /dev/null > f    → vider f sans le supprimer
cmd << 'FIN'         → donner les lignes suivantes en entrée, jusqu'à FIN
set -o noclobber     → interdire à > d'écraser (>| force, set +o désactive)
Ctrl+D / Ctrl+C      → terminer une saisie / interrompre une commande
```

## Je sais faire

- [ ] Saisir du texte au clavier pour une commande, et terminer avec `Ctrl+D`
- [ ] Obtenir un nombre seul avec `wc -l < f`
- [ ] Créer, écraser et compléter un fichier en plusieurs commandes
- [ ] Séparer la sortie et les erreurs, ou les réunir de façon fiable
- [ ] Construire un journal qui garde l'ordre réel des messages
- [ ] Expliquer pourquoi `2>&1 > f` n'est pas `> f 2>&1`, et pourquoi `> f 2> f` abîme le fichier
- [ ] Reconnaître une erreur du shell (`-bash:`) et la faire taire
- [ ] Éviter de lire et d'écrire le même fichier, et vider un fichier proprement
- [ ] Savoir qu'une commande qui reçoit un nom de fichier, ou qui n'est pas un filtre, ignore `<`
- [ ] Écrire un fichier avec `<<`, et protéger ses fichiers avec `noclobber`

---

*Après la série, réponds : « suite », « encore », « plus facile », « plus dur », ou « bloqué ex N : ma commande → ce que j'obtiens ».*
