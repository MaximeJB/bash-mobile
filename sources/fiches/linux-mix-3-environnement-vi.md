# Linux · Environnement du shell et vi — Fiche mix-3

**Notions couvertes :** les variables du shell (création, guillemets, accolades, `unset`, `set`, `env`, `export`, `export -n`, portée entre shell parent et shell fils, affectation pour une seule commande, `$?`, `${var:-défaut}`, `${#var}`), la variable `PATH` et la recherche des commandes (`command -v`, `type`, ordre de recherche, danger de `.`), `PS1`, la persistance (`~/.bashrc`, `~/.profile`, `~/.bash_profile`, `source`, shell de connexion, ordinaire, non interactif), l'éditeur `vi`/`vim` (modes, déplacements `h j k l 0 $ w b G nG`, insertion `i a o`, édition `x dd dw d$ yy p P u .`, `:w :q :wq :q!`, recherche `/ ? n N`, substitution `:s`, `:r!`, `:!`, `:set number`) et `vimtutor`. En liant : redirections, tubes, `grep`, `cut`, `chmod`. Hors cours, expliqués quand ils apparaissent : `alias`, `tr`, `${var^^}`, `~/.local/bin`.

**Paliers :** P1 Rappels ×5 · P2 Progression ×8 · P3 Niveau cours ×8 · P5 Dépassement ×39. Le dépassement représente 65 % de la fiche. Chaque exercice de dépassement correspond à un geste réel d'administration : régler son shell une fois pour toutes, comprendre pourquoi une commande « n'existe pas », corriger un fichier de configuration sur un serveur qui n'a que `vi`.

**Durée estimée :** préparation 10 min, exercices 4 h à 5 h, à découper en 3 ou 4 séances.

**Vérifié sur :** Ubuntu 24.04 (bash 5.2, vim 9.1, GNU coreutils 9.4), avec un compte non-root `maxime` dont le `~/.bashrc` et le `~/.profile` sont ceux d'Ubuntu, en anglais (`C.UTF-8` et `en_US.UTF-8`) puis en français (`fr_FR.UTF-8`). La fiche a été exécutée en entier, dans l'ordre ; les exercices `vi` ont été rejoués touche par touche (`vim -s`), et chaque contenu de fichier attendu vient de ce rejeu. Pas testé sur un vrai WSL : les ex 2, 25, 36 et 44 dépendent de ta machine ou de ton terminal et donnent une forme ; les ex 17, 48, 56 et 58, interactifs, ont été vérifiés étape par étape.

**Plan :** Mode d'emploi · 0. Préparation · Palier 1 (ex 1 à 5) · Palier 2 (ex 6 à 13) · Palier 3 (ex 14 à 21) · Palier 5 : A. Variables et guillemets (ex 22 à 28) · B. Où le shell trouve ses commandes (ex 29 à 35) · C. Une configuration qui dure (ex 36 à 44) · D. vi au quotidien (ex 45 à 56) · E. Situations complètes (ex 57 à 60) · Mémo · Je sais faire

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
- **Exercices `vi` :** la solution donne les **touches** à taper, dans l'ordre. `Échap` veut dire la touche Échap, `Entrée` la touche Entrée ; le reste se tape tel quel, en respectant majuscules et minuscules. Si tu ne sais plus où tu en es dans `vi` : `Échap`, puis `:q!` et `Entrée` quitte sans rien enregistrer, et tu recommences.
- **Ton vrai `~/.bashrc` :** les ex 37 à 39 et 58 le modifient, après une sauvegarde faite à l'ex 37, et l'ex 60 le remet dans son état d'origine. Fais-les dans l'ordre.
- **Copie-colle autorisé :** quand une consigne contient un bloc gris « Prépare : », c'est une mise en place, pas la réponse.
- **Exercices de prédiction (14, 26, 30, 31, 40) :** la consigne donne les commandes. Écris d'abord ta prédiction, lance, puis ouvre le résultat attendu replié.
- **Messages d'erreur :** ils sont donnés en anglais dans le bloc gris, avec la version française juste en dessous. Ton système affiche l'une ou l'autre selon sa langue (bloc 2). Bash les fait commencer par `-bash:` dans l'appli Ubuntu, et par `bash:` dans le terminal de VS Code : c'est la même chose.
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

Si, après Entrée, l'invite devient un simple `> ` et que plus rien ne se passe, il manquait une ligne `EOF` du bloc 3 dans ta sélection. Tape `EOF` puis Entrée, autant de fois que nécessaire, jusqu'à retrouver l'invite normale. Recolle ensuite le bloc 3 en entier.

### 0.3 Bloc 1 — créer le dossier de la fiche

Copie-colle ce bloc, puis Entrée :

```bash
mkdir -p ~/entrainement/mix-3 && cd ~/entrainement/mix-3
pwd
```

Tu dois voir :

```text
/home/maxime/entrainement/mix-3
```

⚠️ Chaque nouveau terminal démarre dans ton dossier personnel `~`. Refais `cd ~/entrainement/mix-3` à chaque fois. Et dans cette fiche plus que dans les autres : **un nouveau terminal oublie aussi les variables** que tu as créées. Chaque exercice recrée celles dont il a besoin.

### 0.4 Bloc 2 — vérifier les outils et le système

Copie-colle ce bloc, puis Entrée :

```bash
for o in bash vi vim vimtutor; do command -v $o >/dev/null && echo "$o OK" || echo "$o MANQUANT"; done
echo "LANG=$LANG"
vim --version | head -n 1 | cut -c1-15
```

Tu dois voir ceci (seule la ligne `LANG=` peut différer, et le numéro de version de `vim` peut être `9.0` ou `9.1`) :

```text
bash OK
vi OK
vim OK
vimtutor OK
LANG=C.UTF-8
VIM - Vi IMprov
```

- **Si `vim` ou `vimtutor` est `MANQUANT`** : tape `sudo apt update && sudo apt install -y vim`. Ton mot de passe Linux est demandé, et rien ne s'affiche pendant que tu le tapes : c'est normal. Le paquet `vim` fournit `vim` et `vimtutor`, et remplace la version minimale de `vi`.
- **Langue :** `LANG=C.UTF-8`, ou une valeur qui commence par `en_`, donne des messages en anglais (cas habituel sous WSL) ; `LANG=fr_FR.UTF-8` donne des messages en français.

### 0.5 Bloc 3 — créer les fichiers de données

Vérifie que ta sélection va jusqu'au **dernier** `EOF`. Copie-colle le bloc, puis Entrée.

```bash
cd ~/entrainement/mix-3 && rm -rf ./* ./.[!.]* && mkdir -p bin bin2 faux_home
cat > notes.txt << 'EOF'
reunion lundi 9h
appeler le support
commander des cables
EOF
cat > app.conf << 'EOF'
# configuration de l'application
nom=boutique
hote=localhost
port=8080
base_hote=localhost
base_port=5432
journal=/var/log/boutique.log
EOF
cat > bin/salut << 'EOF'
#!/bin/bash
echo "salut $USER, je viens de bin"
EOF
cat > bin2/salut << 'EOF'
#!/bin/bash
echo "salut $USER, je viens de bin2"
EOF
chmod u+x bin/salut bin2/salut
cat > faux_home/.profile << 'EOF'
echo "lu : .profile"
EOF
cat > faux_home/.bashrc << 'EOF'
echo "lu : .bashrc"
EOF
cat > conf.sh << 'EOF'
couleur=bleu
EOF
```

Tu dois voir : le terminal réaffiche les lignes collées (parfois avec `> ` devant), puis l'invite revient, **sans aucun message**.

Ce que contiennent ces fichiers (la première ligne du bloc vide le dossier `mix-3` : tu peux le recoller à tout moment pour repartir de zéro) :

- `notes.txt` : trois lignes de notes, pour les premiers pas dans `vi`.
- `app.conf` : un fichier de configuration `clé=valeur` de 7 lignes, comme on en corrige sur un serveur.
- `bin/salut` et `bin2/salut` : deux petits scripts **du même nom**, déjà exécutables, qui disent de quel dossier ils viennent.
- `faux_home/` : un faux dossier personnel, avec un `.profile` et un `.bashrc` qui annoncent quand ils sont lus. Il sert à étudier les fichiers de démarrage **sans toucher** à ta vraie configuration.
- `conf.sh` : un fichier qui définit une variable.

Ces noms ne doivent **pas** exister au départ : `courses.txt`, `fantome.txt`, `faux_home/.bash_profile`.

### 0.6 Bloc 4 — vérifier que tout est en place

Copie-colle ce bloc, puis Entrée :

```bash
ls -A . bin bin2 faux_home
wc -c notes.txt app.conf bin/salut
```

Tu dois voir :

```text
.:
app.conf  bin  bin2  conf.sh  faux_home  notes.txt

bin:
salut

bin2:
salut

faux_home:
.bashrc  .profile
 57 notes.txt
136 app.conf
 48 bin/salut
241 total
```

- Ce qui compte : les noms et les **tailles**.
- Une taille différente veut dire que le collage a été abîmé ou fait depuis Windows : recolle le bloc 3.

---

## Palier 1 — Rappels (ex 1 à 5)

Une commande ou un geste à retrouver par exercice. La syntaxe est dans le **Rappel** replié.

### Ex 1 · P1 · Retenir le nom d'une ville

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Crée une variable nommée `ville` qui contient `Toulouse`, puis affiche sa valeur.

**Résultat attendu :**

```text
Toulouse
```

<details><summary>Rappel</summary>

**Rappel · variables** — `nom=valeur` crée ou modifie une variable, **sans espace** autour du `=`. Le nom ne contient que des lettres, des chiffres et `_` ; par usage, on l'écrit en minuscules, car les majuscules sont réservées aux variables du système. `${nom}` (ou `$nom`) est remplacé par la valeur ; on le met entre guillemets doubles.

Exemple d'une autre forme : `dossier="$HOME/entrainement"` puis `ls "${dossier}"`.

</details>

<details><summary>Indice</summary>

Où placer le signe `=`, et quel caractère faut-il devant le nom pour obtenir sa valeur ?

</details>

<details><summary>Solution</summary>

```bash
ville="Toulouse"
echo "${ville}"
```

**Décomposition**

- `ville="Toulouse"` : crée la variable. Rien ne s'affiche.
- `"${ville}"` : le shell remplace l'expression par `Toulouse` avant de lancer `echo`.

**Exactitude**

- Le cours conseille `echo {$var}`. C'est une coquille : la bonne écriture est `echo ${var}`, avec le `$` **avant** l'accolade. `echo {$var}` affiche `{Toulouse}`.

**Erreur classique**

- `echo ville` : affiche le mot `ville`. Sans `$`, le shell ne remplace rien.

</details>

### Ex 2 · P1 · Où le shell cherche-t-il les commandes ?

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Affiche la liste des dossiers où le shell cherche les commandes que tu tapes.

**Résultat attendu :** une longue ligne de dossiers séparés par `:`. Elle commence en général ainsi :

```text
/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
```

Sous WSL, elle continue souvent par des dossiers Windows (`/mnt/c/WINDOWS/system32`, `/mnt/c/Users/maxym/AppData/Local/Programs/Microsoft VS Code/bin`). C'est ce qui permet de lancer `code` ou `explorer.exe` depuis Ubuntu.

<details><summary>Rappel</summary>

**Rappel · variables d'environnement** — Certaines variables, écrites en **majuscules**, sont transmises à tous les programmes : `HOME` (ton dossier), `USER` (ton login), `PWD` (le dossier courant), `PATH` (où chercher les commandes), `LANG` (la langue). On les lit comme les autres, avec `$`.

Exemple d'une autre forme : `echo "Je suis ${USER} et je travaille dans ${PWD}"`.

</details>

<details><summary>Indice</summary>

Quelle variable d'environnement contient ce « chemin de recherche » ?

</details>

<details><summary>Solution</summary>

```bash
echo "$PATH"
```

**Décomposition**

- `PATH` : la liste des dossiers, séparés par `:`.
- Quand tu tapes `ls`, le shell regarde `/usr/local/sbin/ls`, puis `/usr/local/bin/ls`, et ainsi de suite, **de gauche à droite**, et lance le premier qu'il trouve.

**Erreur classique**

- `echo PATH` affiche le mot `PATH` ; `$path` en minuscules est une autre variable, vide. Les noms sont sensibles à la casse.

</details>

### Ex 3 · P1 · Ouvrir un fichier dans vi, et en sortir

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Ouvre `notes.txt` avec `vi`, regarde-le, puis quitte **sans rien modifier**.

**Résultat attendu :** `vi` occupe tout le terminal : les 3 lignes du fichier en haut, des `~` au début des lignes vides (elles ne font pas partie du fichier), et en bas une ligne d'état qui donne le nom du fichier et sa taille. Après la sortie, l'invite revient et le fichier n'a pas changé :

- Contenu de `notes.txt` :

```text
reunion lundi 9h
appeler le support
commander des cables
```

<details><summary>Rappel</summary>

**Rappel · `vi`** — `vi f` ouvre `f`. On démarre en **mode commande** : chaque touche est un ordre, rien ne s'écrit. `:` ouvre la ligne de commande en bas de l'écran, et `Entrée` la valide. `:q` quitte, `:w` enregistre, `:wq` enregistre puis quitte, `:q!` quitte en abandonnant les modifications. `Échap` ramène toujours au mode commande.

Exemple d'une autre forme : `vi /etc/hosts` ouvre le fichier des noms d'hôtes, en lecture seule pour toi.

</details>

<details><summary>Indice</summary>

Pour quitter, il faut d'abord ouvrir la ligne de commande de l'éditeur. Quel caractère l'ouvre, et quelle lettre veut dire « quitter » ?

</details>

<details><summary>Solution</summary>

```bash
vi notes.txt
```

Touches, dans `vi` :

```text
:q
Entrée
```

**Décomposition**

- `:` : le curseur descend sur la dernière ligne de l'écran, qui affiche `:`.
- `q` puis `Entrée` : quitte. Rien n'a été modifié, donc `vi` accepte sans discuter.

**Exactitude**

- Le cours dit que `vi` lance en réalité `vim` sur la plupart des distributions. C'est le cas sur Ubuntu une fois le paquet `vim` installé (bloc 2) ; sans lui, `vi` est une version minimale de `vim`.

**Erreur classique**

- Taper `q` sans `:` : rien ne se passe, ou `vim` commence l'enregistrement d'une macro (`recording` en bas de l'écran). `Échap`, puis `:q`.

</details>

### Ex 4 · P1 · Écrire un fichier avec vi

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Avec `vi`, crée le fichier `courses.txt` contenant exactement ces deux lignes, enregistre, et quitte :

```text
pain
lait
```

**Résultat attendu :**

- Contenu de `courses.txt` :

```text
pain
lait
```

<details><summary>Rappel</summary>

**Rappel · mode insertion** — Depuis le mode commande, `i` passe en **mode insertion** (`-- INSERT --` ou `-- INSERTION --` en bas de l'écran) : les touches tapées s'écrivent dans le fichier, et `Entrée` passe à la ligne. `Échap` revient au mode commande. `a` insère après le curseur, `o` ouvre une nouvelle ligne en dessous.

Exemple d'une autre forme : dans un fichier ouvert, `o` puis `merci` puis `Échap` ajoute une ligne `merci` sous la ligne courante.

</details>

<details><summary>Indice</summary>

Un fichier qui n'existe pas encore s'ouvre vide. Quelle touche fait passer en mode où l'on écrit, et laquelle en fait sortir avant d'enregistrer ?

</details>

<details><summary>Solution</summary>

```bash
vi courses.txt
```

Touches, dans `vi` :

```text
i
pain
Entrée
lait
Échap
:wq
Entrée
```

**Décomposition**

- `vi courses.txt` : le fichier n'existe pas ; `vi` l'ouvre vide et ne le créera qu'à l'enregistrement.
- `i` : mode insertion. `pain`, `Entrée`, `lait` s'écrivent.
- `Échap` : retour au mode commande, sinon `:wq` s'écrirait dans le fichier.
- `:wq` + `Entrée` : enregistre et quitte.

**Erreur classique**

- Oublier `Échap` : le texte `:wq` apparaît dans le fichier. Supprime-le avec `Retour arrière` (vim l'accepte en mode insertion), puis `Échap`, `:wq`.

</details>

### Ex 5 · P1 · Faire disparaître une variable

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Recrée la variable `ville` avec la valeur `Toulouse`, puis **supprime-la**. Vérifie enfin qu'elle est vide en affichant sa valeur entre crochets.

**Résultat attendu :**

```text
[]
```

<details><summary>Rappel</summary>

**Rappel · supprimer une variable** — `unset nom` supprime la variable `nom`. On donne le **nom**, sans `$`. Une variable qui n'existe pas vaut une chaîne vide quand on la lit.

Exemple d'une autre forme : `unset a b c` supprime trois variables d'un coup.

</details>

<details><summary>Indice</summary>

Pourquoi faut-il écrire le nom de la variable **sans** `$` quand on la supprime ?

</details>

<details><summary>Solution</summary>

```bash
ville="Toulouse"
unset ville
echo "[${ville}]"
```

**Décomposition**

- `unset ville` : la variable n'existe plus.
- `"[${ville}]"` : les crochets rendent visible une valeur vide ; on voit `[]`.

**Erreur classique**

- `unset $ville` : le shell remplace d'abord `$ville` par `Toulouse`, et `unset` essaie de supprimer une variable nommée `Toulouse`. `ville` reste intacte.

</details>

---

## Palier 2 — Progression (ex 6 à 13)

Deux notions à combiner : guillemets et variables, portée et `export`, premiers gestes d'édition dans `vi`.

### Ex 6 · P2 · Une valeur qui contient des espaces

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Crée la variable `message` qui contient `bonjour tout le monde`, puis affiche-la.

**Résultat attendu :**

```text
bonjour tout le monde
```

<details><summary>Indice</summary>

Après `=`, le shell s'arrête au premier espace. Comment lui dire que les quatre mots forment une seule valeur ?

</details>

<details><summary>Solution</summary>

```bash
message="bonjour tout le monde"
echo "${message}"
```

**Décomposition**

- Les guillemets font de `bonjour tout le monde` **une seule** valeur, espaces compris.
- `echo "${message}"` : les guillemets à l'usage gardent aussi les espaces tels quels.

**Erreur classique**

- `message=bonjour tout le monde` : le shell lit « mettre `bonjour` dans `message`, **pour la seule commande** `tout` avec les arguments `le` et `monde` ». Il répond `-bash: tout: command not found`, et `message` reste vide.

</details>

### Ex 7 · P2 · Coller une variable à du texte

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Crée la variable `fichier` qui contient `rapport`, puis affiche le nom `rapport_2026.txt` en collant `_2026.txt` **directement** derrière la valeur de la variable.

**Résultat attendu :**

```text
rapport_2026.txt
```

<details><summary>Indice</summary>

Le `_` peut faire partie d'un nom de variable. Comment montrer au shell où le nom s'arrête ?

</details>

<details><summary>Solution</summary>

```bash
fichier="rapport"
echo "${fichier}_2026.txt"
```

**Décomposition**

- `${fichier}` : les accolades délimitent le nom ; `_2026.txt` est du texte collé derrière.
- C'est pour ça que le cours conseille les accolades systématiquement.

**Erreur classique**

- `echo "$fichier_2026.txt"` : le shell cherche une variable nommée `fichier_2026`, qui n'existe pas, et affiche seulement `.txt`.

</details>

### Ex 8 · P2 · Une variable que le shell fils ne voit pas

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Crée la variable `projet` avec la valeur `mix3`. Lance ensuite un **shell fils** qui affiche la valeur de `projet` entre crochets.

**Résultat attendu :**

```text
[]
```

<details><summary>Rappel</summary>

**Rappel · portée** — Une variable créée dans le shell n'existe **que** dans ce shell. Tout programme qu'il lance, y compris un autre `bash`, ne la voit pas. `bash -c 'commandes'` lance un shell fils qui exécute les commandes puis se termine ; entre apostrophes, c'est le fils qui lit les variables, pas le parent.

Exemple d'une autre forme : `bash -c 'echo "Je suis le shell $$"'` affiche le numéro de processus du fils.

</details>

<details><summary>Indice</summary>

Avec des apostrophes autour des commandes du fils, quel shell remplace `$projet` : le parent ou le fils ?

</details>

<details><summary>Solution</summary>

```bash
projet="mix3"
bash -c 'echo "[$projet]"'
```

**Décomposition**

- `projet="mix3"` : une variable du shell **parent**.
- `bash -c 'echo "[$projet]"'` : un shell **fils**. Les apostrophes l'empêchent d'être remplacée par le parent.
- Le fils ne connaît pas `projet` : il affiche `[]`.

**Erreur classique**

- `bash -c "echo [$projet]"` avec des guillemets doubles : le **parent** remplace `$projet` avant de lancer le fils, qui reçoit `echo [mix3]`. On croit à tort que le fils voit la variable.

</details>

### Ex 9 · P2 · Transmettre une variable aux programmes lancés

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Recrée `projet` avec la valeur `mix3`, puis fais en sorte qu'un shell fils la voie. Vérifie avec le même shell fils qu'à l'ex 8.

**Résultat attendu :**

```text
[mix3]
```

<details><summary>Rappel</summary>

**Rappel · `export`** — `export nom` marque la variable pour qu'elle soit **copiée** dans l'environnement de chaque programme lancé ensuite. On donne le nom, sans `$`. `export nom=valeur` crée et exporte en une fois. La copie va du parent vers le fils, jamais dans l'autre sens.

Exemple d'une autre forme : `export EDITOR=vim` fait de `vim` l'éditeur des programmes qui en demandent un.

</details>

<details><summary>Indice</summary>

Quel mot du shell rend une variable visible des processus fils ?

</details>

<details><summary>Solution</summary>

```bash
projet="mix3"
export projet
bash -c 'echo "[$projet]"'
```

**Décomposition**

- `export projet` : `projet` devient une variable d'**environnement**, recopiée dans chaque fils.
- Le fils affiche `[mix3]`.

**Erreur classique**

- `export $projet` : le shell remplace d'abord `$projet` par `mix3` et exporte une variable nommée `mix3`, qui n'existe pas. `projet` n'est pas exportée.

</details>

### Ex 10 · P2 · Apostrophes ou guillemets ?

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Affiche, sur deux lignes, le texte `Mon dossier : $HOME` d'abord **tel quel**, avec le `$`, puis avec la variable **remplacée** par sa valeur.

**Résultat attendu :**

```text
Mon dossier : $HOME
Mon dossier : /home/maxime
```

<details><summary>Indice</summary>

Laquelle des deux sortes de guillemets laisse le shell remplacer les variables, et laquelle les protège ?

</details>

<details><summary>Solution</summary>

```bash
echo 'Mon dossier : $HOME'
echo "Mon dossier : $HOME"
```

**Décomposition**

- `'texte'` (apostrophes) : **rien** n'est interprété, le `$` reste un caractère.
- `"texte"` (guillemets doubles) : les variables (`$nom`) et les substitutions de commande (`$(cmd)`) sont remplacées, mais les espaces sont gardés.

**Erreur classique**

- Écrire un motif `grep` qui contient `$` entre guillemets doubles : le shell le remplace avant que `grep` le voie. Entre apostrophes, il arrive intact.

</details>

### Ex 11 · P2 · Ajouter une ligne en fin de fichier avec vi

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Ouvre `notes.txt` avec `vi`, et ajoute **à la fin** la ligne `envoyer le compte rendu`, quelle que soit la position du curseur à l'ouverture. Enregistre et quitte.

**Résultat attendu :**

- Contenu de `notes.txt` :

```text
reunion lundi 9h
appeler le support
commander des cables
envoyer le compte rendu
```

<details><summary>Rappel</summary>

**Rappel · se déplacer dans `vi`** — En mode commande : `h` gauche, `j` bas, `k` haut, `l` droite ; `0` début de ligne, `$` fin de ligne ; `w` mot suivant, `b` mot précédent ; `G` dernière ligne du fichier, `5G` ligne 5.

Exemple d'une autre forme : `1G` ramène le curseur sur la première ligne.

</details>

<details><summary>Indice</summary>

Quelle touche saute à la dernière ligne, et laquelle ouvre une nouvelle ligne **sous** le curseur en passant en insertion ?

</details>

<details><summary>Solution</summary>

```bash
vi notes.txt
```

Touches, dans `vi` :

```text
G
o
envoyer le compte rendu
Échap
:wq
Entrée
```

**Décomposition**

- `G` : dernière ligne du fichier.
- `o` : ouvre une ligne en dessous **et** passe en insertion, en une seule touche.
- `Échap`, `:wq` : retour au mode commande, enregistrement, sortie.

**Erreur classique**

- Taper `i` puis `Entrée` à la fin de la dernière ligne : ça marche si le curseur est bien **au bout** de la ligne ; sinon la ligne est coupée en deux. `o` évite ce piège.

</details>

### Ex 12 · P2 · Supprimer une ligne avec vi

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Dans `notes.txt`, supprime la **2e ligne** (`appeler le support`), enregistre et quitte.

**Résultat attendu :**

- Contenu de `notes.txt` :

```text
reunion lundi 9h
commander des cables
envoyer le compte rendu
```

<details><summary>Rappel</summary>

**Rappel · supprimer dans `vi`** — En mode commande : `x` supprime le caractère sous le curseur, `dd` la ligne entière, `dw` jusqu'au mot suivant, `d$` jusqu'à la fin de la ligne. Ce qui est supprimé est gardé en mémoire : `p` le recolle sous le curseur.

Exemple d'une autre forme : sur une ligne, `0` puis `x` efface son premier caractère.

</details>

<details><summary>Indice</summary>

Comment aller directement à la ligne 2, et quelle commande à deux lettres efface une ligne entière ?

</details>

<details><summary>Solution</summary>

```bash
vi notes.txt
```

Touches, dans `vi` :

```text
2G
dd
:wq
Entrée
```

**Décomposition**

- `2G` : ligne 2.
- `dd` : supprime la ligne ; les suivantes remontent.
- Pas besoin de `Échap` : on n'est jamais passé en insertion.

**Erreur classique**

- Taper `dd` en mode insertion : `dd` s'écrit dans le texte. `Échap` d'abord, toujours.

</details>

### Ex 13 · P2 · Ce que montrent set et env

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Crée la variable `secret` avec la valeur `42`, **sans** l'exporter. Compte ensuite combien de lignes de `set` commencent par `secret=`, puis combien de lignes de `env` commencent par `secret=`.

**Résultat attendu :**

```text
1
0
```

<details><summary>Rappel</summary>

**Rappel · lister les variables** — `set` sans argument affiche **toutes** les variables du shell, et aussi ses fonctions : la liste est longue, `set | less` aide. `env` n'affiche que les variables d'**environnement**, celles qui seront transmises aux programmes lancés.

Exemple d'une autre forme : `env | grep -c '^LC_'` compte les réglages de langue transmis aux programmes.

</details>

<details><summary>Indice</summary>

Quel motif de recherche veut dire « la ligne commence par » ? Laquelle des deux listes contient les variables non exportées ?

</details>

<details><summary>Solution</summary>

```bash
secret=42
set | grep -c '^secret='
env | grep -c '^secret='
```

**Décomposition**

- `set` : toutes les variables du shell, y compris `secret`. Le compte vaut 1.
- `env` : seulement les exportées. `secret` n'y est pas : 0.
- `^` : ancre le motif en début de ligne, pour ne pas attraper une autre variable dont la **valeur** contient `secret=`.

**Erreur classique**

- Conclure qu'une variable « n'existe pas » parce que `env` ne la montre pas : elle existe dans le shell, elle n'est simplement pas exportée.

</details>

---

## Palier 3 — Niveau cours (ex 14 à 21)

Le niveau du cours : portée des variables exportées, modifier `PATH` et le réparer, personnaliser l'invite, corriger un fichier de configuration avec `vi`.

### Ex 14 · P3 · Le fils peut-il changer la variable du père ?

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Lance ces commandes, mais **avant**, écris ta prédiction pour les deux lignes affichées.

```bash
export niveau=1
bash -c 'niveau=2; export niveau; echo "dans le fils : $niveau"'
echo "dans le pere : $niveau"
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
dans le fils : 2
dans le pere : 1
```

</details>

<details><summary>Indice</summary>

L'export copie une variable vers les **fils**. Dans quel sens va cette copie, et que devient le fils quand il se termine ?

</details>

<details><summary>Solution</summary>

Le fils a reçu une **copie** de `niveau`. Il l'a modifiée et exportée, mais seulement pour ses propres fils, et il s'est terminé. Pour le vérifier :

```bash
echo "$niveau"
```

**Décomposition**

- `export niveau=1` : crée et exporte dans le père.
- Dans le fils : `niveau=2` modifie **sa** copie ; `export` la transmettrait à ses propres fils.
- Le fils se termine, sa copie disparaît. Le père n'a jamais vu le changement.

**Exactitude**

- Le cours le montre avec `bash`, puis `exit`. C'est le même mécanisme : `bash -c` lance un fils qui se termine tout seul après ses commandes.

**Erreur classique**

- Écrire un script qui fait `cd` ou modifie une variable, puis s'étonner que le terminal n'ait pas changé : le script tourne dans un **fils**. Pour agir sur le shell courant, il faut `source` (ex 42).

</details>

### Ex 15 · P3 · Rendre une commande disponible partout

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Tape `salut` : le shell ne trouve pas la commande. Ajoute ensuite le dossier `bin` de `mix-3` **à la fin** de `PATH`, en chemin absolu, puis relance `salut`.

**Résultat attendu :**

```text
-bash: salut: command not found
salut maxime, je viens de bin
```

En français : @@FR@@

<details><summary>Rappel</summary>

**Rappel · modifier `PATH`** — On ajoute un dossier en reconstruisant la valeur : `PATH="$PATH:/nouveau/dossier"` (à la fin) ou `PATH="/nouveau/dossier:$PATH"` (au début). Le `:` sépare les dossiers. La modification ne vaut que pour le terminal en cours.

Exemple d'une autre forme : `PATH="$HOME/scripts:$PATH"` fait passer tes scripts **avant** ceux du système.

</details>

<details><summary>Indice</summary>

Comment réécrire `PATH` en gardant son ancienne valeur, suivie d'un `:` et du nouveau dossier ? Quelle variable donne le début du chemin absolu sans le taper ?

</details>

<details><summary>Solution</summary>

```bash
salut
PATH="$PATH:$HOME/entrainement/mix-3/bin"
salut
```

**Décomposition**

- Premier `salut` : aucun dossier de `PATH` ne contient de commande de ce nom.
- `"$PATH:$HOME/entrainement/mix-3/bin"` : l'ancienne valeur, puis le nouveau dossier. `$HOME` donne `/home/maxime`.
- Second `salut` : le shell parcourt `PATH`, trouve `bin/salut`, et le lance.

**Exactitude**

- Le cours écrit la forme `« PATH »=$PATH:nouveau_repertoire`. Les guillemets français sont une erreur de mise en page : le nom ne s'entoure de rien, ce sont les **valeurs** qu'on met entre guillemets doubles.

**Erreur classique**

- `PATH="bin"` : `PATH` ne contient plus **que** `bin`. Plus aucune commande ne marche (`ls: command not found`). L'ex 16 montre comment réparer.

</details>

### Ex 16 · P3 · Réparer un PATH cassé

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Casse volontairement `PATH` en lui donnant la valeur `/rien`, et constate que `ls` ne marche plus. Puis restaure `PATH` à partir du fichier système qui contient sa valeur par défaut, et vérifie que `ls` remarche en listant `bin`.

**Résultat attendu :**

```text
-bash: ls: command not found
salut
```

En français : @@FR@@

<details><summary>Rappel</summary>

**Rappel · relire un fichier de réglages** — `source f` (ou `. f`) exécute les lignes de `f` **dans le shell courant**, comme si on les tapait. Les variables qu'il définit restent donc après. `/etc/environment` contient la ligne `PATH=` par défaut du système. `source` est une commande interne du shell : elle marche même quand `PATH` est cassé.

Exemple d'une autre forme : `. ~/.bashrc` (avec un point) relit ta configuration sans fermer le terminal.

</details>

<details><summary>Indice</summary>

Quel fichier système le cours donne-t-il pour retrouver le `PATH` par défaut, et quelle commande interne le relit dans le shell courant ?

</details>

<details><summary>Solution</summary>

```bash
PATH=/rien
ls bin
source /etc/environment
ls bin
```

**Décomposition**

- `PATH=/rien` : le shell ne cherche plus que dans `/rien`, qui n'existe pas.
- Premier `ls` : introuvable.
- `source /etc/environment` : relit la ligne `PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games:/usr/local/games:/snap/bin"` dans le shell courant.
- Second `ls` : retrouvé.

**Exactitude**

- Le cours présente `source /etc/environment` comme la restauration de `PATH`. Sous WSL, ce n'est pas tout à fait l'original : les dossiers Windows (ceux qui commencent par `/mnt/c/`) ajoutés au démarrage ne reviennent pas, et `code` ou `explorer.exe` restent introuvables. Le plus simple et le plus sûr : **fermer le terminal et en ouvrir un nouveau**.

**Erreur classique**

- `bash /etc/environment` : le fichier est lu par un shell **fils**, qui se termine aussitôt. `PATH` reste cassé dans ton terminal.

</details>

### Ex 17 · P3 · Une invite plus courte

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Change ton invite pour qu'elle n'affiche que ton nom d'utilisateur, `:`, le **nom** du dossier courant (pas son chemin complet), puis `$ `. Ferme ensuite le terminal pour retrouver l'invite d'origine.

**Résultat attendu :** dès la commande validée, l'invite devient :

```text
maxime:mix-3$ 
```

Dans un nouveau terminal, l'invite d'origine, qui commence par `maxime@`, revient.

<details><summary>Rappel</summary>

**Rappel · `PS1`** — La variable `PS1` définit l'invite. On l'écrit entre apostrophes, car elle contient des séquences que le **shell** remplace à chaque affichage : `\u` utilisateur, `\h` nom de la machine, `\w` chemin du dossier courant, `\W` son nom seul, `\d` la date, `\t` l'heure, `\$` le signe `$` (ou `#` pour `root`).

Exemple d'une autre forme : `PS1='[\t] \w\$ '` affiche l'heure et le chemin complet.

</details>

<details><summary>Indice</summary>

Quelles séquences donnent l'utilisateur et le nom court du dossier ? Pourquoi des apostrophes plutôt que des guillemets ?

</details>

<details><summary>Solution</summary>

```bash
PS1='\u:\W\$ '
```

**Décomposition**

- `\u` : `maxime` ; `\W` : `mix-3`, le nom seul ; `\$` : `$`, suivi d'un espace pour séparer ce que tu tapes.
- Les apostrophes gardent les `\` intacts : c'est le shell qui les interprète, à chaque nouvelle invite.
- Un nouveau terminal relit `~/.bashrc`, qui redéfinit `PS1` : l'ancienne invite revient.

**Erreur classique**

- Oublier l'espace final : ce que tu tapes se colle au `$`, ce qui rend les commandes difficiles à relire.

</details>

### Ex 18 · P3 · Changer le port d'une application

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Avec `vi`, remplace dans `app.conf` le port `8080` par `9090`. Utilise la **recherche** pour placer le curseur sur `8080`, au lieu de te déplacer ligne par ligne. Enregistre et quitte.

**Résultat attendu :**

- Contenu de `app.conf` :

```text
# configuration de l'application
nom=boutique
hote=localhost
port=9090
base_hote=localhost
base_port=5432
journal=/var/log/boutique.log
```

<details><summary>Rappel</summary>

**Rappel · chercher dans `vi`** — En mode commande, `/texte` puis `Entrée` place le curseur sur la prochaine occurrence de `texte` ; `n` passe à la suivante, `N` à la précédente. `?texte` cherche dans l'autre sens.

Exemple d'une autre forme : `/journal` puis `Entrée` saute à la ligne du fichier journal.

</details>

<details><summary>Indice</summary>

Une fois le curseur sur le premier chiffre de `8080`, quelle commande à deux lettres supprime le mot entier ? Après cette suppression, sur quel caractère est le curseur, et faut-il insérer avant ou après lui ?

</details>

<details><summary>Solution</summary>

```bash
vi app.conf
```

Touches, dans `vi` :

```text
/8080
Entrée
dw
a
9090
Échap
:wq
Entrée
```

**Décomposition**

- `/8080` + `Entrée` : le curseur se place sur le `8` de `8080`.
- `dw` : supprime le mot sous le curseur. La ligne devient `port=` ; comme plus rien ne suit, le curseur **recule** sur le `=`.
- `a`, `9090`, `Échap` : `a` insère **après** le curseur, donc juste derrière le `=`.

**Exactitude**

- Le cours dit que `/` cherche « à partir de la fin » et `?` « à partir du début ». C'est l'inverse : `/` cherche **vers le bas** (vers la fin du fichier) et `?` **vers le haut**. L'aide-mémoire du cours, lui, a raison (« en descendant », « en montant »).

**Erreur classique**

- Utiliser `i` au lieu de `a` : `i` insère **avant** le curseur, qui est sur le `=`, et la ligne devient `port9090=`. `u` annule.
- Taper `/8080` sans `Entrée` : la recherche n'est pas lancée, et le `dw` suivant supprime le mot où se trouvait le curseur.

</details>

### Ex 19 · P3 · Préparer une deuxième entrée

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Dans `app.conf`, duplique la ligne `hote=localhost` juste **en dessous** d'elle-même, sans la retaper. Enregistre et quitte.

**Résultat attendu :**

- Contenu de `app.conf` :

```text
# configuration de l'application
nom=boutique
hote=localhost
hote=localhost
port=9090
base_hote=localhost
base_port=5432
journal=/var/log/boutique.log
```

<details><summary>Rappel</summary>

**Rappel · copier-coller dans `vi`** — `yy` copie la ligne courante (« yank ») ; `yw` un mot ; `p` colle **sous** la ligne courante, `P` au-dessus.

Exemple d'une autre forme : `yy` puis `G` puis `p` recopie une ligne à la fin du fichier.

</details>

<details><summary>Indice</summary>

Comment amener le curseur sur la bonne ligne sans compter, puis copier la ligne entière et la coller juste en dessous ?

</details>

<details><summary>Solution</summary>

```bash
vi app.conf
```

Touches, dans `vi` :

```text
/hote
Entrée
yy
p
:wq
Entrée
```

**Décomposition**

- `/hote` : la première ligne qui contient `hote`, c'est-à-dire `hote=localhost` (la ligne 3, avant `base_hote`).
- `yy` : copie la ligne entière.
- `p` : la colle en dessous.

**Erreur classique**

- `p` après un `yw` : on colle un **mot** au milieu de la ligne, pas une ligne entière. `u` annule.

</details>

### Ex 20 · P3 · Rattraper une fausse manœuvre

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Dans `app.conf`, supprime par erreur la 1re ligne (le commentaire), **annule** cette suppression, puis supprime la **dernière** ligne (celle qui commence par `journal=`). Enregistre et quitte.

**Résultat attendu :**

- Contenu de `app.conf` :

```text
# configuration de l'application
nom=boutique
hote=localhost
hote=localhost
port=9090
base_hote=localhost
base_port=5432
```

<details><summary>Rappel</summary>

**Rappel · annuler** — `u` annule la dernière modification, et on peut l'appuyer plusieurs fois. `U` restaure la ligne courante dans l'état où elle était quand on est arrivé dessus. Dans `vim`, `Ctrl+R` refait ce qui a été annulé.

Exemple d'une autre forme : après trois `x` de trop, `u` trois fois les annule un par un.

</details>

<details><summary>Indice</summary>

Quelle touche annule ? Quelle touche mène à la dernière ligne ?

</details>

<details><summary>Solution</summary>

```bash
vi app.conf
```

Touches, dans `vi` :

```text
1G
dd
u
G
dd
:wq
Entrée
```

**Décomposition**

- `1G`, `dd` : la fausse manœuvre.
- `u` : le commentaire revient.
- `G`, `dd` : supprime la dernière ligne.

**Erreur classique**

- Paniquer et enregistrer avec `:wq` après la fausse manœuvre : l'annulation n'est plus possible une fois le fichier fermé. En cas de doute : `:q!` quitte sans rien enregistrer, et tu recommences.

</details>

### Ex 21 · P3 · Remplacer partout d'un coup

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Dans `app.conf`, remplace **toutes** les occurrences de `localhost` par `127.0.0.1`, en une seule commande de `vi`. Enregistre et quitte.

**Résultat attendu :**

- Contenu de `app.conf` :

```text
# configuration de l'application
nom=boutique
hote=127.0.0.1
hote=127.0.0.1
port=9090
base_hote=127.0.0.1
base_port=5432
```

<details><summary>Rappel</summary>

**Rappel · substituer** — `:debut,fins/ancien/nouveau/g` remplace `ancien` par `nouveau` sur les lignes `debut` à `fin` ; `$` désigne la dernière ligne, et le `g` final remplace **toutes** les occurrences de chaque ligne, pas seulement la première. Sans plage, `:s/ancien/nouveau/` agit sur la ligne courante.

Exemple d'une autre forme : `:3,5s/oui/non/g` ne remplace que sur les lignes 3 à 5.

</details>

<details><summary>Indice</summary>

Quelle plage désigne « de la première à la dernière ligne » ? Et quelle lettre finale remplace toutes les occurrences d'une ligne ?

</details>

<details><summary>Solution</summary>

```bash
vi app.conf
```

Touches, dans `vi` :

```text
:1,$s/localhost/127.0.0.1/g
Entrée
:wq
Entrée
```

**Décomposition**

- `1,$` : de la ligne 1 à la dernière.
- `s/localhost/127.0.0.1/` : remplace.
- `g` : toutes les occurrences de chaque ligne. Ici les trois lignes concernées n'en contiennent qu'une, mais c'est le bon réflexe.
- `vim` affiche en bas le nombre de substitutions faites.

**Erreur classique**

- `:s/localhost/127.0.0.1/` sans plage : seule la ligne du curseur change. Les autres `localhost` restent.

**Pour aller plus loin**

- `:%s/ancien/nouveau/g` est le raccourci de `vim` pour `1,$`.

</details>

---

## Palier 5 — Dépassement · A. Variables et guillemets (ex 22 à 28)

Ce qui sert tous les jours dans un terminal et dans les scripts : capturer un résultat, prévoir une valeur par défaut, obtenir un message en anglais, éviter les pièges du `=`.

### Ex 22 · P5 · Mettre un résultat dans une variable

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Mets dans la variable `nb` le **nombre** de lignes de `app.conf`, puis affiche la phrase `app.conf contient N lignes`, avec le bon nombre à la place de `N`.

**Résultat attendu :**

```text
app.conf contient 7 lignes
```

<details><summary>Rappel</summary>

**Rappel · substitution de commande** — `$(commande)` est remplacé par ce que la commande affiche, sans le saut de ligne final. On peut le mettre dans une variable, `var=$(commande)`, ou directement dans un texte entre guillemets doubles.

Exemple d'une autre forme : `jour=$(date +%A)` met le nom du jour dans `jour`.

</details>

<details><summary>Indice</summary>

Comment obtenir le nombre seul, sans le nom du fichier (fiche mix-2, ex 2) ? Et comment ranger ce que la commande affiche dans une variable ?

</details>

<details><summary>Solution</summary>

```bash
nb=$(wc -l < app.conf)
echo "app.conf contient ${nb} lignes"
```

**Décomposition**

- `wc -l < app.conf` : le nombre seul, sans nom de fichier.
- `$( )` : capture ce nombre ; `nb` vaut `7`.
- Usage réel : c'est la brique de base des scripts qui écrivent des rapports.

**Erreur classique**

- `nb=wc -l < app.conf` sans `$( )` : le shell lance `-l` comme une commande, avec `nb` valant `wc` pour elle seule : `-bash: -l: command not found`.

</details>

### Ex 23 · P5 · Une valeur par défaut

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Affiche la phrase `editeur : X`, où `X` est la valeur de la variable `EDITOR` si elle a une valeur, ou le texte `non defini` sinon. Utilise une seule expression de variable.

**Résultat attendu :** sur une installation neuve d'Ubuntu, `EDITOR` n'est pas définie :

```text
editeur : non defini
```

<details><summary>Rappel</summary>

**Rappel · valeur par défaut** — `${var:-defaut}` vaut la valeur de `var` si elle existe et n'est pas vide, sinon le texte `defaut`. La variable elle-même n'est pas modifiée.

Exemple d'une autre forme : `cd "${dossier:-$HOME}"` va dans `dossier`, ou dans ton dossier personnel si `dossier` est vide.

</details>

<details><summary>Indice</summary>

Quelle écriture avec `:-` dans les accolades fournit un texte de secours ?

</details>

<details><summary>Solution</summary>

```bash
echo "editeur : ${EDITOR:-non defini}"
```

**Décomposition**

- `${EDITOR:-non defini}` : `EDITOR` est vide, donc le texte de secours est utilisé.
- L'ex 39 définira `EDITOR` pour de bon : cette même commande affichera alors `editeur : vim`.

**Exactitude**

- Le cours présente `$EDITOR` comme « l'éditeur par défaut ». Sur Ubuntu, la variable **n'existe pas** au départ : les programmes qui en ont besoin (`crontab -e`, `git`) prennent alors un éditeur de secours, souvent `nano`. Il faut la définir soi-même.

**Erreur classique**

- `${EDITOR-non defini}` sans `:` : le texte de secours ne sert que si la variable **n'existe pas**. Une variable qui existe mais vide afficherait une valeur vide (ex 27).

</details>

### Ex 24 · P5 · Longueur et majuscules

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Crée la variable `code` qui contient `abc12`. Affiche sur une ligne son **nombre de caractères**, puis sur une autre sa valeur entièrement **en majuscules**, sans modifier `code`.

**Résultat attendu :**

```text
5
ABC12
```

<details><summary>Rappel</summary>

**Rappel · manipuler une valeur** — `${#var}` donne le nombre de caractères de `var`. `${var^^}` donne sa valeur en majuscules, `${var,,}` en minuscules, `${var^}` avec seulement la première lettre en majuscule. Rien n'est modifié dans la variable.

Exemple d'une autre forme : `nom="dupont"; echo "${nom^}"` affiche `Dupont`.

</details>

<details><summary>Indice</summary>

Quel caractère placé avant le nom, dans les accolades, donne une longueur ? Combien de `^` pour mettre **toutes** les lettres en majuscules ?

</details>

<details><summary>Solution</summary>

```bash
code="abc12"
echo "${#code}"
echo "${code^^}"
```

**Décomposition**

- `${#code}` : 5 caractères.
- `${code^^}` : `ABC12` ; les chiffres ne changent pas.
- Usage réel : vérifier qu'un code saisi a la bonne longueur, comparer deux saisies sans tenir compte de la casse.

**Erreur classique**

- `${code^}` avec un seul `^` : seule la première lettre change, `Abc12`.

</details>

### Ex 25 · P5 · Un message d'erreur en anglais, juste une fois

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Tu veux chercher un message d'erreur sur internet, où l'on trouve surtout des réponses en anglais. Lance `ls fantome.txt` avec la langue forcée à `C` (anglais) **pour cette seule commande**, puis montre que `LANG` n'a pas changé dans ton terminal.

**Résultat attendu :** la première ligne est toujours en anglais ; la seconde montre ta valeur habituelle de `LANG` :

```text
ls: cannot access 'fantome.txt': No such file or directory
LANG=C.UTF-8
```

<details><summary>Rappel</summary>

**Rappel · affectation pour une seule commande** — `VAR=valeur commande` lance `commande` avec `VAR` modifiée dans **son** environnement seulement. Le shell courant garde l'ancienne valeur.

Exemple d'une autre forme : `TZ=Asia/Tokyo date` affiche l'heure de Tokyo sans changer ton fuseau.

</details>

<details><summary>Indice</summary>

Où écrire l'affectation de `LANG` pour qu'elle ne vaille que pour la commande de listage ?

</details>

<details><summary>Solution</summary>

```bash
LANG=C ls fantome.txt
echo "LANG=$LANG"
```

**Décomposition**

- `LANG=C ls fantome.txt` : `ls` tourne avec `LANG=C`, la langue neutre, en anglais.
- `echo "LANG=$LANG"` : dans le shell, `LANG` a gardé sa valeur.

**Erreur classique**

- `LANG=C; ls fantome.txt` avec un `;` : ce sont deux commandes, et `LANG` est modifiée pour **tout** le terminal. Les messages restent en anglais jusqu'à sa fermeture.

</details>

### Ex 26 · P5 · Les espaces autour du égal

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Lance ces commandes, mais **avant**, écris ta prédiction pour chacune : affectation réussie, ou erreur ? Et quelle erreur ?

```bash
ville =Paris
ville= Paris
ville=Paris
echo "[$ville]"
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
-bash: ville: command not found
-bash: Paris: command not found
[Paris]
```

En français : @@FR@@

</details>

<details><summary>Indice</summary>

Le shell découpe la ligne aux espaces. Dans chaque cas, quel est le premier mot, et qu'est-ce que le shell en conclut ?

</details>

<details><summary>Solution</summary>

Seule la forme collée est une affectation. Pour vérifier :

```bash
echo "$ville"
```

**Décomposition**

- `ville =Paris` : le premier mot est `ville`, pris pour une **commande**, avec l'argument `=Paris`.
- `ville= Paris` : `ville=` est une affectation (vide) **pour la seule commande** `Paris`, qui n'existe pas.
- `ville=Paris` : la seule affectation réussie.

**Exactitude**

- Le cours liste ces cas avec des messages en français (« commande introuvable »). C'est bien ce qu'affiche un système en français ; en anglais, c'est `command not found`.

**Erreur classique**

- Mettre des espaces « pour faire joli », comme dans d'autres langages : en Bash, c'est toujours une erreur.

</details>

### Ex 27 · P5 · Absente ou vide ?

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Supprime la variable `option`, et affiche sa valeur avec le texte de secours `absente` **seulement si elle n'existe pas**. Puis crée-la **vide**, et refais exactement le même affichage, entre crochets.

**Résultat attendu :**

```text
[absente]
[]
```

<details><summary>Indice</summary>

Laquelle des deux écritures de valeur par défaut, avec ou sans `:`, distingue « n'existe pas » de « existe mais vide » ?

</details>

<details><summary>Solution</summary>

```bash
unset option
echo "[${option-absente}]"
option=
echo "[${option-absente}]"
```

**Décomposition**

- `${option-absente}` sans `:` : le secours ne sert que si la variable n'existe **pas du tout**.
- Après `option=`, la variable existe, vide : le secours n'est pas utilisé, on voit `[]`.
- Usage réel : distinguer « l'utilisateur n'a rien configuré » de « il a volontairement laissé vide ».

**Erreur classique**

- Utiliser `${option:-absente}` en croyant tester l'existence : avec `:`, une variable vide est traitée comme absente.

</details>

### Ex 28 · P5 · Ne plus transmettre une variable

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Crée et exporte `projet` avec la valeur `mix3`. Retire-lui ensuite la propriété d'export **sans la supprimer**. Montre qu'un shell fils ne la voit plus, alors que le shell courant la connaît toujours.

**Résultat attendu :**

```text
fils : []
courant : [mix3]
```

<details><summary>Indice</summary>

Le cours de programmation Bash donne une option pour enlever la propriété d'exportation d'une variable. Laquelle ?

</details>

<details><summary>Solution</summary>

```bash
export projet=mix3
export -n projet
bash -c 'echo "fils : [$projet]"'
echo "courant : [$projet]"
```

**Décomposition**

- `export projet=mix3` : créée et exportée.
- `export -n projet` : elle reste dans le shell, mais n'est plus transmise.
- Le fils affiche `[]`, le shell courant `[mix3]`.

**Erreur classique**

- `unset projet` : la variable disparaît complètement, du shell courant aussi.

</details>

---

## Palier 5 — Dépassement · B. Où le shell trouve ses commandes (ex 29 à 35)

Comprendre `command not found` une fois pour toutes : l'ordre de `PATH`, les commandes internes, le danger du dossier courant, et le `PATH` réduit des tâches planifiées.

### Ex 29 · P5 · Où se trouve vraiment une commande ?

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Affiche le **chemin complet** du programme qui sera lancé quand tu tapes `grep`.

**Résultat attendu :**

```text
/usr/bin/grep
```

<details><summary>Rappel</summary>

**Rappel · trouver une commande** — `command -v nom` affiche ce que le shell lancerait pour `nom` : le chemin complet d'un programme trouvé dans `PATH`, ou seulement le nom si c'est une commande interne. `type nom` donne la même information en phrase, alias compris. Ce sont deux commandes internes du shell.

Exemple d'une autre forme : `type ll` montre qu'il s'agit d'un alias et ce qu'il remplace.

</details>

<details><summary>Indice</summary>

Quelle commande interne, avec l'option `-v`, répond à « qu'est-ce qui sera lancé ? » ?

</details>

<details><summary>Solution</summary>

```bash
command -v grep
```

**Décomposition**

- `command -v grep` : parcourt `PATH` comme le ferait le shell, et affiche le premier `grep` trouvé.
- Usage réel : écrire le chemin complet d'une commande dans une tâche planifiée (fiche mix-4), ou vérifier quelle version d'un outil est vraiment utilisée.

**Erreur classique**

- `which grep` (hors cours) donne souvent la même chose, mais ne connaît ni les commandes internes ni les alias : `which cd` ne répond rien, alors que `cd` existe bien.

</details>

### Ex 30 · P5 · Deux commandes du même nom

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Lance ces commandes, mais **avant**, écris ta prédiction : quel `salut` répond à chaque fois ?

```bash
PATH="$HOME/entrainement/mix-3/bin:$HOME/entrainement/mix-3/bin2:$PATH"
salut
PATH="$HOME/entrainement/mix-3/bin2:$PATH"
salut
command -v salut
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
salut maxime, je viens de bin
salut maxime, je viens de bin2
/home/maxime/entrainement/mix-3/bin2/salut
```

</details>

<details><summary>Indice</summary>

Le shell parcourt les dossiers de `PATH` dans quel sens, et s'arrête quand ?

</details>

<details><summary>Solution</summary>

Le premier dossier de `PATH` qui contient un `salut` gagne. Pour voir les dossiers dans l'ordre :

```bash
echo "$PATH"
```

**Décomposition**

- Après la 1re ligne, `bin` est avant `bin2` : c'est `bin/salut` qui répond.
- La 3e ligne place `bin2` **tout au début** : il passe devant `bin`.
- `command -v` le confirme.
- Usage réel : c'est ainsi qu'on fait passer une version récente d'un outil, installée dans `~/.local/bin`, devant celle du système.

**Erreur classique**

- Ajouter un dossier **à la fin** de `PATH` pour remplacer une commande du système : la version du système, trouvée avant, continue de répondre.

</details>

### Ex 31 · P5 · Pourquoi le dossier courant n'est jamais dans PATH

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Lance ces commandes, mais **avant**, écris ta prédiction : qu'affiche le `ls` lancé dans `piege` ?

```bash
mkdir -p piege
printf '#!/bin/bash\necho "faux ls : je pourrais tout effacer"\n' > piege/ls
chmod u+x piege/ls
cd piege
PATH=".:$PATH"
ls
cd ..
PATH="${PATH#.:}"
ls -d piege
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
faux ls : je pourrais tout effacer
piege
```

</details>

<details><summary>Indice</summary>

Avec `.` en tête de `PATH`, où le shell cherche-t-il la commande de listage en premier, quand tu es dans `piege` ?

</details>

<details><summary>Solution</summary>

`.` désigne le dossier **où tu te trouves**. N'importe quel fichier nommé comme une commande courante, déposé là par quelqu'un d'autre, serait lancé à ta place. La ligne `PATH="${PATH#.:}"` a retiré le `.:` du début. Pour vérifier :

```bash
command -v ls
```

**Décomposition**

- Dans `piege`, avec `.` en tête de `PATH`, le shell trouve `./ls` **avant** `/usr/bin/ls`.
- `${PATH#.:}` : supprime `.:` au début de la valeur (cours de programmation Bash).
- Le dernier `ls -d piege` est le vrai `ls`.

**Exactitude**

- Le cours de programmation Bash le dit en gras : le répertoire courant ne doit jamais faire partie de `PATH`. C'est pour ça qu'on lance un script du dossier courant avec `./script`.

**Erreur classique**

- Ajouter `.` à `PATH` dans `~/.bashrc` « pour ne plus taper `./` » : chaque dossier où tu entres devient un piège possible.

</details>

### Ex 32 · P5 · Installer un script pour de bon

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Installe `bin/salut` dans le dossier standard des commandes personnelles, `~/.local/bin`, en créant ce dossier s'il n'existe pas. Vérifie ensuite qu'un **nouveau shell de connexion** trouve `salut` à cet endroit, sans que tu touches à `PATH`.

**Résultat attendu :**

```text
/home/maxime/.local/bin/salut
```

<details><summary>Rappel</summary>

**Rappel · `~/.local/bin`** (hors cours) — Sur Ubuntu, `~/.profile` ajoute `~/.local/bin` au début de `PATH`, **si ce dossier existe** au moment de la connexion. C'est l'endroit prévu pour les commandes personnelles. `bash -l` lance un shell de **connexion**, qui lit `~/.profile`.

Exemple d'une autre forme : `bash -l -c 'echo "$PATH"'` montre le `PATH` d'un shell de connexion tout neuf.

</details>

<details><summary>Indice</summary>

Il faut trois gestes : créer le dossier (avec ses parents), y copier le script, puis interroger un shell de connexion neuf. Quelle commande demande « où est `salut` ? » ?

</details>

<details><summary>Solution</summary>

```bash
mkdir -p ~/.local/bin
cp bin/salut ~/.local/bin/
bash -l -c 'command -v salut'
```

**Décomposition**

- `mkdir -p ~/.local/bin` : crée le dossier s'il manque, sans erreur s'il existe.
- `cp bin/salut ~/.local/bin/` : la copie garde le droit `x` du script.
- `bash -l -c 'command -v salut'` : un shell de connexion relit `~/.profile`, qui ajoute `~/.local/bin` à `PATH`.
- À partir de maintenant, tout **nouveau** terminal connaît `salut`.

**Exactitude**

- `~/.profile` ne teste l'existence du dossier qu'à la connexion. Si tu crées `~/.local/bin` pour la première fois, les terminaux **déjà ouverts** ne le connaissent pas : ouvre-en un nouveau.

**Erreur classique**

- Copier le script dans `/usr/local/bin` : il faut `sudo`, et ton script devient une commande pour **tous** les comptes de la machine.

</details>

### Ex 33 · P5 · Le PATH réduit des tâches planifiées

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Les tâches planifiées (fiche mix-4) tournent avec un `PATH` réduit à `/usr/bin:/bin`. Lance `salut` avec ce `PATH`, **pour cette seule commande**, et constate l'échec. Puis lance-le avec le même `PATH` réduit, mais en l'appelant par son **chemin complet** dans `~/.local/bin`.

**Résultat attendu :**

```text
-bash: salut: command not found
salut maxime, je viens de bin
```

En français : @@FR@@

<details><summary>Indice</summary>

Comment modifier une variable pour une seule commande (ex 25) ? Et quand une commande contient un `/`, le shell consulte-t-il encore `PATH` ?

</details>

<details><summary>Solution</summary>

```bash
PATH=/usr/bin:/bin salut
PATH=/usr/bin:/bin ~/.local/bin/salut
```

**Décomposition**

- `PATH=/usr/bin:/bin salut` : le shell cherche `salut` avec ce `PATH`-là, et ne le trouve pas.
- `~/.local/bin/salut` : un chemin qui contient un `/` est lancé tel quel, sans consulter `PATH`.
- Règle des tâches planifiées : chemins complets partout.

**Erreur classique**

- Tester une tâche planifiée dans son terminal, où tout marche, puis découvrir qu'elle échoue la nuit : le `PATH` n'est pas le même.

</details>

### Ex 34 · P5 · Une commande sans fichier

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Montre que `cd` n'est **pas** un programme rangé dans un dossier : affiche ce qu'est `cd` pour le shell, puis tente de lister `/usr/bin/cd`.

**Résultat attendu :**

```text
cd is a shell builtin
ls: cannot access '/usr/bin/cd': No such file or directory
```

En français : @@FR@@

<details><summary>Indice</summary>

Quelle commande interne décrit en une phrase ce qu'est un nom de commande ?

</details>

<details><summary>Solution</summary>

```bash
type cd
ls /usr/bin/cd
```

**Décomposition**

- `type cd` : `cd` est une commande **interne** de Bash (« builtin »).
- `ls /usr/bin/cd` : aucun fichier de ce nom.
- Pourquoi : un programme séparé tourne dans un **fils**, et ne peut pas changer le dossier courant du shell parent (ex 14). `cd`, `export`, `source`, `umask` doivent donc être internes.

**Erreur classique**

- Chercher le manuel avec `man cd` : souvent rien, parce que `cd` est interne. C'est `help cd` qui le documente.

</details>

### Ex 35 · P5 · La dernière commande a-t-elle réussi ?

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Liste `app.conf`, puis affiche le **code de retour** de cette commande. Fais de même avec `fantome.txt`.

**Résultat attendu :**

```text
app.conf
0
ls: cannot access 'fantome.txt': No such file or directory
2
```

En français : @@FR@@

<details><summary>Rappel</summary>

**Rappel · code de retour** — Chaque commande se termine avec un nombre : `0` si tout s'est bien passé, autre chose en cas de problème. `$?` contient le code de la **dernière** commande, et il est écrasé par la suivante.

Exemple d'une autre forme : `grep -q root /etc/passwd` puis `echo "code : $?"` affiche `code : 0` si `root` est trouvé.

</details>

<details><summary>Indice</summary>

Quelle variable spéciale contient le code de la commande précédente ? Quand faut-il l'afficher ?

</details>

<details><summary>Solution</summary>

```bash
ls app.conf
echo $?
ls fantome.txt
echo $?
```

**Décomposition**

- `0` : succès.
- `2` : pour `ls`, un fichier introuvable est une erreur « sérieuse ». Chaque commande choisit ses codes (son `man` les décrit).
- Usage réel : c'est sur ce code que reposent `&&`, `||` et les `if` des scripts (fiche mix-5).

**Erreur classique**

- Lancer une autre commande entre les deux, même un `echo` : `$?` contient alors le code de cet `echo`, `0`.

</details>

---

## Palier 5 — Dépassement · C. Une configuration qui dure (ex 36 à 44)

Ce qu'on règle dans le terminal disparaît à sa fermeture. Pour que ça dure, il faut savoir **quel fichier** est lu, **quand**, et par **quel** shell.

### Ex 36 · P5 · Quel genre de shell est ouvert ?

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Affiche le **nom** sous lequel ton shell a été lancé. Fais-le dans l'appli Ubuntu, puis dans un terminal de VS Code, et compare.

**Résultat attendu :** dans l'appli Ubuntu, un tiret au début (shell de **connexion**) :

```text
-bash
```

Dans le terminal de VS Code, sans tiret (shell **ordinaire**) :

```text
bash
```

<details><summary>Rappel</summary>

**Rappel · trois sortes de shells** — Un shell de **connexion** (ouverture de session, SSH, appli Ubuntu) lit `/etc/profile`, puis `~/.bash_profile`, ou à défaut `~/.profile`. Un shell **ordinaire** (nouveau terminal dans une session déjà ouverte) lit `~/.bashrc`. Un shell **non interactif** (`bash -c`, un script, une tâche planifiée) ne lit aucun des deux. Sur Ubuntu, `~/.profile` lit aussi `~/.bashrc`.

Exemple d'une autre forme : `shopt login_shell` affiche `on` dans un shell de connexion.

</details>

<details><summary>Indice</summary>

`$0` contient le nom sous lequel un programme a été lancé. Que vaut-il pour le shell lui-même ?

</details>

<details><summary>Solution</summary>

```bash
echo "$0"
```

**Décomposition**

- `$0` : le nom du programme en cours, ici le shell.
- Le `-` devant `bash` est la marque, posée au lancement, d'un shell de connexion.
- C'est aussi pour ça que les messages d'erreur commencent par `-bash:` dans l'appli Ubuntu et par `bash:` dans VS Code.

**Erreur classique**

- Mettre un réglage dans `~/.profile` et ne pas le retrouver dans VS Code : un shell ordinaire ne lit pas `~/.profile`. Les réglages du quotidien vont dans `~/.bashrc`.

</details>

### Ex 37 · P5 · Sauvegarder sa configuration avant d'y toucher

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Avant de modifier ton `~/.bashrc` (ex 38, 39 et 58), fais-en une copie **fidèle** (date et droits compris) nommée `~/.bashrc.avant-mix3`. Vérifie ensuite que les deux fichiers sont identiques, avec l'outil de comparaison `cmp` (hors cours) : il ne dit rien, et réussit, quand deux fichiers sont identiques.

**Résultat attendu :**

```text
identiques
```

<details><summary>Indice</summary>

Quelle option de copie garde la date et les droits (fiche mix-1) ? Comment n'afficher un message que si la comparaison a réussi ?

</details>

<details><summary>Solution</summary>

```bash
cp -p ~/.bashrc ~/.bashrc.avant-mix3
cmp ~/.bashrc ~/.bashrc.avant-mix3 && echo "identiques"
```

**Décomposition**

- `cp -p` : la copie garde la date d'origine, utile pour savoir plus tard de quand date ta configuration.
- `cmp` (hors cours) : compare deux fichiers ; il ne dit rien et réussit s'ils sont identiques.
- `&& echo` : le message ne s'affiche que si `cmp` a réussi.

**Erreur classique**

- `cp ~/.bashrc ~/.bashrc` « pour faire une copie » : `cp: '/home/maxime/.bashrc' and '/home/maxime/.bashrc' are the same file`. Il faut un autre nom.

</details>

### Ex 38 · P5 · Un raccourci permanent vers ton dossier de travail

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Ajoute à la fin de ton `~/.bashrc` un **alias** nommé `mix3` qui fait `cd ~/entrainement/mix-3`. Relis ta configuration sans fermer le terminal, va dans ton dossier personnel, utilise `mix3`, puis affiche où tu es.

**Résultat attendu :**

```text
/home/maxime/entrainement/mix-3
```

<details><summary>Rappel</summary>

**Rappel · alias** (hors cours) — `alias nom='commande'` crée un raccourci : taper `nom` lance `commande`. Un alias ne vaut que pour le shell où il est défini, et **seulement** dans un shell interactif : les scripts ne voient pas tes alias. `alias` seul les liste tous, `unalias nom` en supprime un.

Exemple d'une autre forme : `alias ll='ls -alF'`, déjà présent dans le `~/.bashrc` d'Ubuntu.

</details>

<details><summary>Indice</summary>

Comment **ajouter** une ligne à la fin d'un fichier sans l'ouvrir ? Quelles guillemets autour de la ligne entière, quelles apostrophes autour de la commande de l'alias ? Et quelle commande relit `~/.bashrc` dans le shell courant ?

</details>

<details><summary>Solution</summary>

```bash
echo "alias mix3='cd ~/entrainement/mix-3'" >> ~/.bashrc
source ~/.bashrc
cd ~
mix3
pwd
```

**Décomposition**

- `echo "alias mix3='cd ~/entrainement/mix-3'" >> ~/.bashrc` : ajoute la ligne de l'alias **à la fin**, sans toucher au reste.
- Les guillemets doubles entourent toute la ligne ; les apostrophes à l'intérieur font partie de ce qui est écrit dans le fichier.
- `source ~/.bashrc` : l'alias existe tout de suite, sans attendre un nouveau terminal.

**Erreur classique**

- `>` au lieu de `>>` : ton `~/.bashrc` est **remplacé** par cette seule ligne, et tu perds l'invite en couleur, l'historique réglé, les alias d'Ubuntu. La sauvegarde de l'ex 37 sert à ça : `cp -p ~/.bashrc.avant-mix3 ~/.bashrc`.

</details>

### Ex 39 · P5 · Choisir son éditeur une fois pour toutes

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Ajoute à ton `~/.bashrc` la ligne qui **définit et exporte** `EDITOR` avec la valeur `vim`. Relis la configuration, puis refais l'affichage de l'ex 23.

**Résultat attendu :**

```text
editeur : vim
```

<details><summary>Indice</summary>

Pourquoi faut-il **exporter** `EDITOR`, et pas seulement la définir, pour que des programmes comme `crontab -e` la voient ?

</details>

<details><summary>Solution</summary>

```bash
echo 'export EDITOR=vim' >> ~/.bashrc
source ~/.bashrc
echo "editeur : ${EDITOR:-non defini}"
```

**Décomposition**

- `export EDITOR=vim` : `crontab -e`, `git` ou `visudo` sont des **programmes fils** du shell ; ils ne voient que les variables exportées.
- Écrite dans `~/.bashrc`, la ligne est rejouée à chaque nouveau terminal.
- Usage réel : la fiche mix-4 utilise `crontab -e`, qui ouvrira directement `vim` au lieu de demander quel éditeur choisir.

**Erreur classique**

- `echo "export EDITOR=$EDITOR"` avec des guillemets doubles : le shell remplace `$EDITOR` par sa valeur **actuelle**, vide, et le fichier reçoit `export EDITOR=`.

</details>

### Ex 40 · P5 · Le fichier qui en cache un autre

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Le dossier `faux_home` imite un dossier personnel. Lance ces commandes, mais **avant**, écris ta prédiction : quels fichiers le shell de connexion lit-il, la 1re fois puis la 2e ?

```bash
HOME=~/entrainement/mix-3/faux_home bash -l -c true
echo 'echo "lu : .bash_profile"' > faux_home/.bash_profile
HOME=~/entrainement/mix-3/faux_home bash -l -c true
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
lu : .profile
lu : .bash_profile
```

</details>

<details><summary>Indice</summary>

Un shell de connexion Bash cherche plusieurs fichiers dans un ordre précis, et s'arrête au **premier** trouvé. Lequel vient avant `.profile` ?

</details>

<details><summary>Solution</summary>

Dès que `.bash_profile` existe, `.profile` n'est **plus lu** du tout. Pour voir les fichiers en présence :

```bash
ls -A faux_home
```

**Décomposition**

- `HOME=~/entrainement/mix-3/faux_home bash -l -c true` : un shell de connexion qui croit que `faux_home` est ton dossier personnel, et qui ne fait rien (`true`) après avoir lu ses fichiers.
- 1re fois : seul `.profile` existe, il est lu.
- 2e fois : Bash lit `.bash_profile` et s'arrête là.

**Exactitude**

- Le cours dit que « les fichiers `~/.bash_profile` sont utilisés pour bash ». Plus précisément : un shell de connexion Bash lit **le premier qui existe** parmi `~/.bash_profile`, `~/.bash_login` et `~/.profile`. Créer un `~/.bash_profile` masque donc tout `~/.profile`, et avec lui l'ajout de `~/.local/bin` (ex 32) et la lecture de `~/.bashrc`.

**Erreur classique**

- Suivre un tutoriel qui dit « crée un `~/.bash_profile` » sur Ubuntu : au terminal suivant, plus d'alias, plus de `~/.local/bin`. Ajoute plutôt tes lignes à `~/.bashrc`, ou fais lire `~/.profile` par ton `~/.bash_profile`.

</details>

### Ex 41 · P5 · Pourquoi les scripts ne voient pas tes alias

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Avec le même `faux_home`, lance un shell **interactif** qui ne fait rien, puis un shell **non interactif** (comme un script) qui ne fait rien. Observe lequel lit `.bashrc`.

**Résultat attendu :** une seule ligne s'affiche, pour le premier shell :

```text
lu : .bashrc
```

<details><summary>Indice</summary>

Quelle option du shell force le mode interactif ? Un shell qui exécute seulement une commande passée en argument est-il interactif ?

</details>

<details><summary>Solution</summary>

```bash
HOME=~/entrainement/mix-3/faux_home bash -i -c true
HOME=~/entrainement/mix-3/faux_home bash -c true
```

**Décomposition**

- `bash -i -c true` : interactif, il lit `.bashrc`.
- `bash -c true` : non interactif, il ne lit rien. C'est le cas des scripts et des tâches planifiées.
- Conséquence : un alias ou une variable définis dans `~/.bashrc` n'existent pas dans un script. Le script doit définir lui-même ce dont il a besoin.

**Erreur classique**

- Utiliser l'alias `ll` dans un script : `ll: command not found`. Dans un script, écris la vraie commande, `ls -alF`.

</details>

### Ex 42 · P5 · Relire un fichier de réglages sans fermer le terminal

**Dossier :** `~/entrainement/mix-3`

**Consigne :** `conf.sh` définit la variable `couleur`. Exécute-le d'abord comme un script avec `bash`, et affiche `couleur` entre crochets. Puis **relis-le dans le shell courant**, et refais le même affichage.

**Résultat attendu :**

```text
[]
[bleu]
```

<details><summary>Indice</summary>

Quand le script se termine, où est passée la variable qu'il a créée ? Quelle commande fait exécuter les lignes **par le shell courant** ?

</details>

<details><summary>Solution</summary>

```bash
bash conf.sh
echo "[$couleur]"
source conf.sh
echo "[$couleur]"
```

**Décomposition**

- `bash conf.sh` : un **fils** crée `couleur`, puis se termine, et la variable avec lui.
- `source conf.sh` : les lignes sont exécutées **dans** ton shell ; `couleur` y reste.
- Usage réel : `source ~/.bashrc` après une modification, `source venv/bin/activate` en Python, ou les bibliothèques de fonctions des scripts (fiche mix-6).

**Erreur classique**

- Rendre `conf.sh` exécutable et le lancer avec `./conf.sh` : c'est encore un fils, même résultat que `bash conf.sh`.

</details>

### Ex 43 · P5 · D'où vient ce réglage ?

**Dossier :** `~/entrainement/mix-3`

**Consigne :** La variable `HISTSIZE` (le nombre de commandes gardées dans l'historique) est définie quelque part au démarrage. Cherche dans quel fichier, et à quelle ligne, en interrogeant d'un coup `~/.bashrc`, `~/.profile`, `/etc/profile` et `/etc/bash.bashrc`, sans message d'erreur si l'un manque.

**Résultat attendu :** sur une installation d'Ubuntu non modifiée :

```text
/home/maxime/.bashrc:19:HISTSIZE=1000
```

Une ligne de commentaire peut s'y ajouter, par exemple `/home/maxime/.bashrc:18:# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)`.

<details><summary>Indice</summary>

La recherche de texte accepte plusieurs fichiers d'un coup, et préfixe alors chaque ligne par son nom. Quelle option ajoute le numéro de ligne ?

</details>

<details><summary>Solution</summary>

```bash
grep -n HISTSIZE ~/.bashrc ~/.profile /etc/profile /etc/bash.bashrc 2>/dev/null
```

**Décomposition**

- Plusieurs fichiers : `grep` écrit `fichier:` devant chaque ligne trouvée.
- `-n` : le numéro de ligne, pour aller directement à la bonne ligne dans `vi` (`19G`).
- `2>/dev/null` : au cas où un fichier n'existe pas.
- Usage réel : « pourquoi mon `PATH` contient ce dossier ? », « qui définit cet alias ? ».

**Erreur classique**

- Chercher seulement dans `~/.bashrc` : beaucoup de réglages viennent des fichiers **système** de `/etc`, lus avant les tiens.

</details>

### Ex 44 · P5 · Lire PATH un dossier par ligne

**Dossier :** `~/entrainement/mix-3`

**Consigne :** `PATH` est une seule ligne illisible. Affiche-le avec **un dossier par ligne**, et numérote les lignes.

**Résultat attendu :** une liste numérotée qui dépend de ta machine et de ce que tu as fait depuis l'ouverture du terminal, de cette forme :

```text
     1	/home/maxime/.local/bin
     2	/usr/local/sbin
     3	/usr/local/bin
```

<details><summary>Rappel</summary>

**Rappel · remplacer des caractères** (hors cours) — `tr 'a' 'b'` lit son entrée standard et remplace chaque caractère `a` par `b`. `'\n'` désigne le saut de ligne. `cat -n` (hors cours) numérote les lignes qu'il affiche.

Exemple d'une autre forme : `echo "a;b;c" | tr ';' '\n'` affiche `a`, `b` et `c` sur trois lignes.

</details>

<details><summary>Indice</summary>

Quel caractère sépare les dossiers ? Par quoi faut-il le remplacer pour passer à la ligne ?

</details>

<details><summary>Solution</summary>

```bash
echo "$PATH" | tr ':' '\n' | cat -n
```

**Décomposition**

- `tr ':' '\n'` : chaque `:` devient un saut de ligne.
- `cat -n` : numérote ; l'ordre est celui de la recherche (ex 30).
- Tu retrouves les dossiers ajoutés aux ex 15 et 30, et, sous WSL, les dossiers Windows en fin de liste.

**Erreur classique**

- `echo $PATH | tr : '\n'` marche aussi ici, mais sans guillemets autour de `$PATH`, un dossier Windows qui contient un espace (`Program Files`) serait découpé par le shell.

</details>

---

## Palier 5 — Dépassement · D. vi au quotidien (ex 45 à 56)

Sur un serveur, `vi` est souvent le seul éditeur disponible. Ces exercices reprennent les gestes qui reviennent tout le temps. Chacun commence par un bloc « Prépare » qui crée un petit fichier neuf : copie-colle-le, puis fais l'exercice dans `vi`.

### Ex 45 · P5 · Corriger la ligne signalée par un message d'erreur

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Prépare :

```bash
cat > erreur.conf << 'EOF'
# serveur web
nom=web01
port=443
utilisateur=www
groupe=www
dossier=/srv/web
tiemout=30
journal=/var/log/web.log
EOF
```

Un programme refuse de démarrer avec le message `erreur.conf, ligne 7 : parametre inconnu tiemout`. Ouvre le fichier dans `vi`, va **directement** à la ligne 7, corrige `tiemout` en `timeout` avec une substitution limitée à cette ligne, enregistre et quitte.

**Résultat attendu :**

- Contenu de `erreur.conf` :

```text
# serveur web
nom=web01
port=443
utilisateur=www
groupe=www
dossier=/srv/web
timeout=30
journal=/var/log/web.log
```

<details><summary>Indice</summary>

Quelle commande de déplacement prend un numéro de ligne devant elle ? Et sans plage, sur quelle ligne agit une substitution ?

</details>

<details><summary>Solution</summary>

```bash
vi erreur.conf
```

Touches, dans `vi` :

```text
7G
:s/tiemout/timeout/
Entrée
:wq
Entrée
```

**Décomposition**

- `7G` : ligne 7, celle du message.
- `:s/tiemout/timeout/` : sans plage, la substitution ne touche que la ligne courante.
- Usage réel : les messages d'erreur donnent presque toujours un numéro de ligne. `nG` y mène en deux touches, même dans un fichier de 3 000 lignes.

**Erreur classique**

- Taper `:7` puis `Entrée` marche aussi dans `vim` (aller à la ligne 7). Mais taper `7` puis `dd` supprime **7 lignes** : le nombre devant une commande la répète.

**Pour aller plus loin**

- `vim +7 erreur.conf` ouvre le fichier directement à la ligne 7.

</details>

### Ex 46 · P5 · Retirer la fin d'une ligne

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Prépare :

```bash
cat > debug.conf << 'EOF'
mode=production
debug=oui   # a retirer avant la mise en production
cache=actif
EOF
```

Dans `vi`, supprime sur la ligne 2 tout ce qui suit `debug=oui` : les espaces et le commentaire. Le curseur doit arriver au bon endroit par une **recherche**, et la suppression se faire en une commande. Enregistre et quitte.

**Résultat attendu :**

- Contenu de `debug.conf` :

```text
mode=production
debug=oui
cache=actif
```

<details><summary>Indice</summary>

Quelle recherche place le curseur sur le premier des espaces qui précèdent `#` ? Et quelle commande supprime « d'ici jusqu'à la fin de la ligne » ?

</details>

<details><summary>Solution</summary>

```bash
vi debug.conf
```

Touches, dans `vi` (il y a **trois espaces** avant le `#`) :

```text
/   #
Entrée
d$
:wq
Entrée
```

**Décomposition**

- `/   #` : le curseur se pose sur le premier des trois espaces, juste après `oui`.
- `d$` : supprime du curseur jusqu'à la fin de la ligne, espaces compris.

**Erreur classique**

- Chercher seulement `/#` puis `d$` : le commentaire disparaît, mais les trois espaces restent en fin de ligne. Invisibles à l'écran, ils peuvent faire lire la valeur `oui   ` à certains programmes.

</details>

### Ex 47 · P5 · Insérer le résultat d'une commande dans le fichier

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Prépare :

```bash
cat > contenu_bin.txt << 'EOF'
== contenu du dossier bin ==
EOF
```

Dans `vi`, insère sous le titre la liste des fichiers du dossier `bin`, **sans la retaper** : c'est `vi` qui doit lancer la commande et coller son résultat. Enregistre et quitte.

**Résultat attendu :**

- Contenu de `contenu_bin.txt` :

```text
== contenu du dossier bin ==
salut
```

<details><summary>Rappel</summary>

**Rappel · commandes externes dans `vi`** — `:! commande` lance une commande du shell et montre son résultat, sans toucher au fichier ; `Entrée` revient à l'édition. `:r! commande` lance la commande et **insère** sa sortie sous la ligne du curseur.

Exemple d'une autre forme : `:r! date` insère la date et l'heure du moment dans le texte.

</details>

<details><summary>Indice</summary>

Laquelle des deux commandes externes de l'éditeur insère le résultat dans le fichier ?

</details>

<details><summary>Solution</summary>

```bash
vi contenu_bin.txt
```

Touches, dans `vi` :

```text
:r! ls bin
Entrée
:wq
Entrée
```

**Décomposition**

- `:r!` : « read » le résultat d'une commande.
- `ls bin` : la commande, lancée dans le dossier où tu as ouvert `vi`.
- La sortie arrive **sous** la ligne du curseur, ici sous le titre.
- Usage réel : coller dans une note la sortie d'un `ls -l`, d'un `ip a` ou d'un `date` sans erreur de recopie.

**Erreur classique**

- `:! ls bin` : le résultat s'affiche, mais rien n'est inséré. Après `Entrée`, le fichier est inchangé.

</details>

### Ex 48 · P5 · Vérifier quelque chose sans quitter vi

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Ouvre `app.conf` dans `vi`. Sans quitter l'éditeur, affiche la liste des fichiers du dossier `bin2` pour vérifier un nom, reviens à l'édition, puis quitte sans rien modifier.

**Résultat attendu :** l'écran de `vi` laisse la place à la sortie de la commande, suivie d'une invite du type `Press ENTER or type command to continue` (ou `Appuyez sur ENTRÉE ou tapez une commande pour continuer`). Après `Entrée`, le fichier réapparaît, inchangé.

```text
salut
```

<details><summary>Indice</summary>

Quelle commande externe de l'éditeur (ex 47) **montre** un résultat sans l'insérer ?

</details>

<details><summary>Solution</summary>

```bash
vi app.conf
```

Touches, dans `vi` :

```text
:! ls bin2
Entrée
Entrée
:q
Entrée
```

**Décomposition**

- `:! ls bin2` : lance `ls bin2` et affiche `salut`.
- Premier `Entrée` : valide la commande ; second `Entrée` : revient à l'édition.
- `:q` : rien n'a changé, `vi` quitte sans discuter.

**Erreur classique**

- Quitter `vi` pour vérifier, puis le rouvrir : on perd sa position, et, si l'on avait des modifications non enregistrées, on se fait bloquer par `E37` (ex 50).

</details>

### Ex 49 · P5 · Enregistrer une variante sans toucher à l'original

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Ouvre `app.conf`. Ajoute `-test` à la **fin** de la ligne `nom=boutique`. Enregistre cette version sous le nom `app-test.conf`, puis quitte en **abandonnant** les modifications de `app.conf` lui-même.

**Résultat attendu :**

- Contenu de `app-test.conf` :

```text
# configuration de l'application
nom=boutique-test
hote=127.0.0.1
hote=127.0.0.1
port=9090
base_hote=127.0.0.1
base_port=5432
```

- Contenu de `app.conf`, inchangé :

```text
# configuration de l'application
nom=boutique
hote=127.0.0.1
hote=127.0.0.1
port=9090
base_hote=127.0.0.1
base_port=5432
```

<details><summary>Indice</summary>

Quelle touche passe en insertion **à la fin** de la ligne, où que soit le curseur (aide-mémoire du cours) ? Et quelle forme de `:w` prend un nom de fichier ?

</details>

<details><summary>Solution</summary>

```bash
vi app.conf
```

Touches, dans `vi` :

```text
/boutique
Entrée
A
-test
Échap
:w app-test.conf
Entrée
:q!
Entrée
```

**Décomposition**

- `/boutique` : la première ligne qui contient `boutique`, c'est-à-dire `nom=boutique`.
- `A` : insère en fin de ligne, sans avoir à y amener le curseur.
- `:w app-test.conf` : écrit le texte modifié dans un **autre** fichier. `app.conf` n'est pas touché.
- `:q!` : quitte en abandonnant les modifications non enregistrées dans `app.conf`.
- Usage réel : tester une configuration sans risquer l'originale.

**Erreur classique**

- `:wq` à la fin : `app.conf` est enregistré avec `-test`. La variante et l'original sont identiques, et l'original est perdu.

</details>

### Ex 50 · P5 · Le message qui bloque la sortie

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Prépare :

```bash
echo "premiere version" > brouillon.txt
```

Ouvre `brouillon.txt`, ajoute une ligne `deuxieme version` sous la première, puis essaie de quitter **sans** enregistrer avec la commande de sortie simple. Lis le message, puis quitte en abandonnant la modification.

**Résultat attendu :** au premier essai, `vi` refuse et affiche en bas de l'écran :

```text
E37: No write since last change (add ! to override)
```

En français : `E37: Modifications non enregistrées (ajoutez ! pour passer outre)`

Après la bonne commande, l'invite revient, et le fichier n'a pas changé :

- Contenu de `brouillon.txt` :

```text
premiere version
```

<details><summary>Indice</summary>

Que dit le message, entre parenthèses, sur le caractère à ajouter à la commande pour passer outre ?

</details>

<details><summary>Solution</summary>

```bash
vi brouillon.txt
```

Touches, dans `vi` :

```text
o
deuxieme version
Échap
:q
Entrée
:q!
Entrée
```

**Décomposition**

- `:q` : refusé, parce que le texte a changé depuis le dernier enregistrement.
- `:q!` : le `!` force la sortie, et la modification est perdue.
- Les trois sorties à retenir : `:wq` garde, `:q!` jette, `:q` ne marche que si rien n'a changé.

**Erreur classique**

- Fermer la fenêtre du terminal pour « sortir » : `vim` laisse un fichier de secours `.brouillon.txt.swp`. À la prochaine ouverture, il affiche un long avertissement `ATTENTION`. Tape `D` pour supprimer ce fichier de secours si tu n'en as pas besoin.

</details>

### Ex 51 · P5 · Répéter le dernier geste

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Prépare :

```bash
cat > commentaires.txt << 'EOF'
# ligne de test 1
# ligne de test 2
# ligne de test 3
valeur=1
valeur=2
EOF
```

Dans `vi`, supprime les **trois** lignes de commentaire en ne tapant la commande de suppression qu'**une seule fois** : répète-la ensuite avec la touche prévue pour ça. Enregistre et quitte.

**Résultat attendu :**

- Contenu de `commentaires.txt` :

```text
valeur=1
valeur=2
```

<details><summary>Rappel</summary>

**Rappel · répéter** — En mode commande, `.` (le point) répète la dernière modification, telle quelle, à la position du curseur.

Exemple d'une autre forme : après `x` sur un caractère, `.` efface le suivant.

</details>

<details><summary>Indice</summary>

Après la première suppression de ligne, sur quelle ligne se trouve le curseur ? Quelle touche refait le même geste ?

</details>

<details><summary>Solution</summary>

```bash
vi commentaires.txt
```

Touches, dans `vi` :

```text
1G
dd
.
.
:wq
Entrée
```

**Décomposition**

- `dd` : supprime la ligne 1 ; la suivante remonte sous le curseur.
- `.` deux fois : rejoue `dd` deux fois.
- Usage réel : `.` vaut pour **toute** modification, y compris une insertion. Corriger dix lignes identiques, c'est un geste puis neuf `.`.

**Erreur classique**

- Taper `u` entre deux `.` : `u` annule, et le `.` suivant répète le dernier **changement**, pas l'annulation.

</details>

### Ex 52 · P5 · Remonter vers la dernière erreur

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Prépare :

```bash
cat > suivi.log << 'EOF'
info demarrage
erreur disque lent
info reprise
info sauvegarde
erreur reseau coupe
info arret
EOF
```

Dans `vi`, va à la **fin** du fichier, puis **remonte** par une recherche jusqu'à la dernière ligne qui contient `erreur`, et supprime-la. Enregistre et quitte.

**Résultat attendu :**

- Contenu de `suivi.log` :

```text
info demarrage
erreur disque lent
info reprise
info sauvegarde
info arret
```

<details><summary>Indice</summary>

Laquelle des deux touches de recherche cherche vers le **haut** du fichier ?

</details>

<details><summary>Solution</summary>

```bash
vi suivi.log
```

Touches, dans `vi` :

```text
G
?erreur
Entrée
dd
:wq
Entrée
```

**Décomposition**

- `G` : dernière ligne.
- `?erreur` : cherche vers le haut, et trouve d'abord `erreur reseau coupe`.
- `dd` : la supprime.
- Usage réel : dans un journal, la dernière erreur est souvent la plus intéressante.

**Exactitude**

- Le cours inverse les deux recherches (« / cherchera à partir de la fin »). En réalité `?` remonte et `/` descend, comme l'indique son aide-mémoire.

**Erreur classique**

- `/erreur` depuis la dernière ligne : `vim` repart du début du fichier (« search hit BOTTOM, continuing at TOP ») et trouve la **première** erreur.

</details>

### Ex 53 · P5 · Remettre des étapes dans l'ordre

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Prépare :

```bash
cat > etapes.txt << 'EOF'
2. compiler
1. telecharger
3. installer
EOF
```

Dans `vi`, remets les étapes dans l'ordre en **déplaçant** une seule ligne, avec deux commandes. Enregistre et quitte.

**Résultat attendu :**

- Contenu de `etapes.txt` :

```text
1. telecharger
2. compiler
3. installer
```

<details><summary>Indice</summary>

Supprimer une ligne la garde en mémoire. Après avoir supprimé la ligne 1, où est le curseur, et où se colle la ligne ?

</details>

<details><summary>Solution</summary>

```bash
vi etapes.txt
```

Touches, dans `vi` :

```text
1G
dd
p
:wq
Entrée
```

**Décomposition**

- `dd` sur `2. compiler` : la ligne est coupée ; `1. telecharger` remonte en ligne 1, sous le curseur.
- `p` : colle `2. compiler` **sous** la ligne courante, donc en ligne 2.
- En `vi`, couper-coller = `dd` puis `p`.

**Erreur classique**

- `P` majuscule : colle **au-dessus** de la ligne courante, et l'ordre revient comme au départ.

</details>

### Ex 54 · P5 · Remplacer sur quelques lignes seulement

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Prépare :

```bash
cat > hotes.txt << 'EOF'
web1 actif
web2 actif
web3 actif
base1 actif
base2 actif
EOF
```

Les serveurs `web` passent en maintenance. Dans `vi`, remplace `actif` par `inactif` sur les lignes 1 à 3 **seulement**, en une commande. Enregistre et quitte.

**Résultat attendu :**

- Contenu de `hotes.txt` :

```text
web1 inactif
web2 inactif
web3 inactif
base1 actif
base2 actif
```

<details><summary>Indice</summary>

La substitution de l'ex 21 portait sur une plage `1,$`. Comment écrire « lignes 1 à 3 » ?

</details>

<details><summary>Solution</summary>

```bash
vi hotes.txt
```

Touches, dans `vi` :

```text
:1,3s/actif/inactif/
Entrée
:wq
Entrée
```

**Décomposition**

- `1,3` : la plage de lignes.
- Pas de `g` : une seule occurrence par ligne suffit ici.

**Erreur classique**

- Relancer la même commande par erreur : `inactif` contient `actif`, il devient `ininactif`. Une substitution n'est pas « idempotente » : `u` annule.

</details>

### Ex 55 · P5 · Supprimer un bloc de lignes d'un coup

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Prépare :

```bash
cat > ancien.txt << 'EOF'
garder 1
supprimer A
supprimer B
supprimer C
garder 2
EOF
```

Dans `vi`, supprime les trois lignes `supprimer` avec **une seule** commande de suppression (pas de répétition). Enregistre et quitte.

**Résultat attendu :**

- Contenu de `ancien.txt` :

```text
garder 1
garder 2
```

<details><summary>Rappel</summary>

**Rappel · répéter avec un nombre** — Dans `vi`, un nombre tapé avant une commande la répète : `3x` efface trois caractères, `2dd` deux lignes, `5j` descend de cinq lignes. C'est le même principe que `7G`.

Exemple d'une autre forme : `3yy` copie trois lignes, que `p` recolle d'un coup.

</details>

<details><summary>Indice</summary>

Sur quelle ligne placer le curseur, et quel nombre mettre devant la commande de suppression de ligne ?

</details>

<details><summary>Solution</summary>

```bash
vi ancien.txt
```

Touches, dans `vi` :

```text
2G
3dd
:wq
Entrée
```

**Décomposition**

- `2G` : la première ligne à supprimer.
- `3dd` : supprime cette ligne et les deux suivantes.

**Erreur classique**

- `d3d` marche aussi, mais `3d` seul attend la suite de la commande : rien ne se passe tant qu'on n'a pas tapé le second `d`.

</details>

### Ex 56 · P5 · Le tutoriel intégré

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Lance le tutoriel intégré à `vim` et fais **la leçon 1** en entier (déplacements, sortie, suppression de caractères, insertion, enregistrement). Il est en français si ton système l'est, en anglais sinon.

**Résultat attendu :** un fichier d'exercice s'ouvre dans `vim`, qui commence par un cadre de bienvenue, puis la leçon 1.1 sur les déplacements. Tes modifications portent sur une **copie** temporaire : tu ne peux rien abîmer. À la fin, `:q!` te ramène à l'invite.

<details><summary>Indice</summary>

Quel nom le cours donne-t-il au didacticiel, dans sa dernière partie ?

</details>

<details><summary>Solution</summary>

```bash
vimtutor
```

Pour l'avoir en français même si ton système est en anglais :

```bash
vimtutor fr
```

**Décomposition**

- `vimtutor` : copie le texte du tutoriel dans un fichier temporaire et l'ouvre dans `vim`.
- Chaque leçon dure de 5 à 10 minutes. Les leçons 1 à 3 couvrent tout ce que cette fiche utilise.

**Erreur classique**

- `vimtutor: command not found` : le paquet `vim` complet n'est pas installé (bloc 2).

</details>

---

## Palier 5 — Dépassement · E. Situations complètes (ex 57 à 60)

Tout assembler : écrire un outil avec `vi`, l'installer dans `PATH`, régler ton shell durablement, diagnostiquer, puis tout remettre en ordre.

### Ex 57 · P5 · Ton premier outil maison, de bout en bout

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Avec `vi`, écris le script `bin/compte`, qui contient exactement ces deux lignes :

```text
#!/bin/bash
echo "fichiers ici : $(ls | wc -l)"
```

Rends-le exécutable pour toi, ajoute le dossier `bin` à `PATH` s'il n'y est pas encore dans ce terminal, puis lance `compte` **par son nom** depuis `mix-3`.

**Résultat attendu :** le nombre compte les noms présents dans `mix-3` ; il vaut 18 si tu as fait tous les exercices dans l'ordre.

- À l'écran :

```text
fichiers ici : 18
```

- Contenu de `bin/compte` :

```text
#!/bin/bash
echo "fichiers ici : $(ls | wc -l)"
```

<details><summary>Indice</summary>

Trois étapes : écrire (mode insertion, puis enregistrement), donner le droit d'exécution (fiche mix-1), rendre le dossier visible pour le shell (ex 15). Laquelle oublie-t-on le plus souvent ?

</details>

<details><summary>Solution</summary>

```bash
vi bin/compte
```

Touches, dans `vi` :

```text
i
#!/bin/bash
Entrée
echo "fichiers ici : $(ls | wc -l)"
Échap
:wq
Entrée
```

Puis :

```bash
chmod u+x bin/compte
PATH="$PATH:$HOME/entrainement/mix-3/bin"
compte
```

**Décomposition**

- La 1re ligne, `#!/bin/bash`, dit au système quel programme exécute le script (cours de programmation Bash).
- `$(ls | wc -l)` : compte les entrées du dossier **où tu lances** `compte`, pas celui du script.
- `chmod u+x` : sans lui, `Permission denied`.
- `PATH` : sans lui, `command not found`. Pour que ce soit permanent, copie le script dans `~/.local/bin` (ex 32).

**Erreur classique**

- Ajouter le dossier à `PATH` **avant** de créer le script, dans un terminal où une commande `compte` a déjà été cherchée en vain : Bash peut garder en mémoire l'échec. `hash -r` (hors cours) vide cette mémoire.

</details>

### Ex 58 · P5 · Toujours demander avant d'écraser

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Ajoute à ton `~/.bashrc` deux alias qui font **toujours** demander confirmation à `cp` et à `mv` avant d'écraser un fichier. Relis ta configuration, puis essaie de copier `notes.txt` sur `courses.txt` (créé à l'ex 4) : refuse.

**Résultat attendu :** la question s'affiche, tu réponds `n`, puis Entrée :

```text
cp: overwrite 'courses.txt'? n
```

En français : `cp : voulez-vous écraser 'courses.txt' ? n`

- Contenu de `courses.txt`, inchangé :

```text
pain
lait
```

<details><summary>Indice</summary>

Quelle option rend la copie et le déplacement interactifs (fiche mix-1, ex 22) ? Et comment écrire un alias qui porte le **même nom** que la commande ?

</details>

<details><summary>Solution</summary>

```bash
echo "alias cp='cp -i'" >> ~/.bashrc
echo "alias mv='mv -i'" >> ~/.bashrc
source ~/.bashrc
cp notes.txt courses.txt
```

Tape ensuite `n`, puis Entrée.

**Décomposition**

- `alias cp='cp -i'` : quand tu tapes `cp`, c'est `cp -i` qui est lancé. À l'intérieur d'un alias, le `cp` n'est pas relu comme un alias : pas de boucle.
- Ces alias ne valent que dans **tes** terminaux. Un script appelle toujours le vrai `cp` (ex 41).

**Erreur classique**

- Ajouter aussi `alias rm='rm -i'` puis prendre l'habitude de `rm -f` pour éviter les questions : `-f` annule `-i`, et la protection ne sert plus à rien.

**Pour aller plus loin**

- `\cp notes.txt courses.txt` (avec une barre oblique inverse devant) ignore l'alias pour une fois.

</details>

### Ex 59 · P5 · Enquête : la commande existe, mais le shell ne la trouve pas

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Prépare la panne :

```bash
mkdir -p outils
printf '#!/bin/bash\necho "rapport genere"\n' > outils/rapport
PATH="$PATH:$HOME/entrainement/mix-3/outil"
```

La commande `rapport` répond `command not found`. Il y a **deux** causes. Trouve-les avec deux vérifications (ce que contient `PATH` à propos de `outil`, et les droits du script), répare-les, puis relance `rapport`.

**Résultat attendu :**

```text
-bash: rapport: command not found
/home/maxime/entrainement/mix-3/outil
-rw-r--r--
rapport genere
```

En français : @@FR@@

<details><summary>Indice</summary>

Le dossier ajouté à `PATH` existe-t-il vraiment ? Et le fichier a-t-il le droit d'être exécuté ?

</details>

<details><summary>Solution</summary>

```bash
rapport
echo "$PATH" | tr ':' '\n' | grep outil
ls -l outils/rapport | cut -c1-10
PATH="$PATH:$HOME/entrainement/mix-3/outils"
chmod u+x outils/rapport
rapport
```

**Décomposition**

- `grep outil` sur `PATH` : le dossier ajouté s'appelle `outil`, sans `s`. Il n'existe pas.
- `-rw-r--r--` : le script n'a pas le droit `x`.
- On ajoute le bon dossier, on donne le droit, et `rapport` répond.
- La méthode vaut pour toute panne de ce genre : **où** le shell cherche-t-il, et **peut**-il lancer ce qu'il trouve ?

**Erreur classique**

- Ne corriger qu'une des deux causes. Avec le bon `PATH` mais sans `x`, le message change : le shell **trouve** le fichier mais refuse de le lancer, `-bash: /home/maxime/entrainement/mix-3/outils/rapport: Permission denied`. Avec le droit `x` mais le mauvais `PATH`, c'est toujours `command not found`. Le message dit donc laquelle des deux causes il reste.

</details>

### Ex 60 · P5 · Remettre ta configuration d'origine

**Dossier :** `~/entrainement/mix-3`

**Consigne :** Remets ton `~/.bashrc` exactement dans l'état sauvegardé à l'ex 37, en gardant la date de la sauvegarde. Vérifie que plus aucune ligne n'y mentionne `mix3`, `EDITOR` ou `cp -i`, et que le fichier est identique à la sauvegarde. Ferme ensuite le terminal et ouvre-en un nouveau.

**Résultat attendu :**

```text
0
identiques
```

Dans le nouveau terminal, `mix3` répond `mix3: command not found` : les alias et `EDITOR` ont disparu.

<details><summary>Indice</summary>

Quelle copie fidèle a servi à l'ex 37 ? Pour vérifier, comment chercher plusieurs mots à la fois, et compter au lieu d'afficher ?

</details>

<details><summary>Solution</summary>

```bash
cp -p ~/.bashrc.avant-mix3 ~/.bashrc
grep -c -e mix3 -e EDITOR -e 'cp -i' ~/.bashrc
cmp ~/.bashrc ~/.bashrc.avant-mix3 && echo "identiques"
```

**Décomposition**

- `cp -p` : la sauvegarde reprend sa place, avec sa date d'origine.
- `grep -c -e mix3 -e EDITOR -e 'cp -i'` : `-e` (hors cours) donne plusieurs motifs ; `0` ligne correspond.
- `cmp ~/.bashrc ~/.bashrc.avant-mix3 && echo "identiques"` : les deux fichiers sont identiques.
- Le terminal courant garde les alias en mémoire jusqu'à sa fermeture : `source` relit un fichier, il ne « dé-définit » rien.

**Erreur classique**

- Croire que `source ~/.bashrc` suffit à annuler : les alias déjà créés restent jusqu'à la fermeture du terminal, ou jusqu'à `unalias mix3 cp mv`.

**Pour aller plus loin**

- Garde `~/.local/bin/salut` si tu veux, ou supprime-le avec `rm ~/.local/bin/salut`.

</details>

---

## Mémo de la fiche

```text
var="valeur" ; echo "${var}"       → créer et lire une variable (sans espace autour du =)
export VAR / export -n VAR         → transmettre aux programmes lancés, ou plus
VAR=valeur commande                → modifier une variable pour une seule commande
PATH="$PATH:/dossier" ; command -v → ajouter un dossier ; savoir ce qui sera lancé
source fichier                     → exécuter dans le shell courant (pas dans un fils)
~/.bashrc / ~/.profile             → terminal ordinaire / connexion (bash_profile masque profile)
vi : i a o A, Échap, :wq :q!       → insérer, revenir en commande, garder ou jeter
vi : nG G / ? n N                  → aller à la ligne n, à la fin, chercher, suivant
vi : x dd 3dd dw d$ yy p P u .     → supprimer, copier, coller, annuler, répéter
vi : :1,$s/a/b/g :r! cmd :! cmd    → remplacer, insérer une sortie, lancer une commande
```

## Je sais faire

- [ ] créer, lire, supprimer et exporter une variable, en choisissant les bons guillemets ;
- [ ] expliquer pourquoi un fils ne modifie jamais les variables de son parent ;
- [ ] diagnostiquer un `command not found` : `PATH`, droit `x`, commande interne ;
- [ ] rendre un réglage permanent dans le bon fichier, après une sauvegarde ;
- [ ] savoir quel fichier lit un shell de connexion, un shell ordinaire, un script ;
- [ ] ouvrir, modifier, enregistrer et quitter un fichier dans `vi`, sans paniquer ;
- [ ] me déplacer, chercher, supprimer, copier et remplacer dans `vi` ;
- [ ] écrire un petit script avec `vi` et l'installer dans `PATH`.

*Après la fiche, réponds : « suite », « encore », « plus facile », « plus dur », ou « bloqué ex N : ma commande → ce que j'obtiens ».*
