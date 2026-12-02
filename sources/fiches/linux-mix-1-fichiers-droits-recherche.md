# Linux · Fichiers, droits et recherche — Fiche mix-1

**Notions couvertes :** se déplacer et nommer un chemin (`cd`, `..`, chemins absolus et relatifs), lister (`ls -a`, `ls -l`, `ls -ld`), créer, copier, déplacer, supprimer (`mkdir -p`, `cp`, `cp -p`, `cp -i`, `mv`, `rm`), liens symboliques (`ln -s`), droits (`chmod` en symbolique et en octal, `umask`), recherche avec `find` (`-name`, `-iname`, `-type`, `-empty`, `-mtime`, `-mmin`, `-size`, `-readable`, `-executable`, `-maxdepth`, `-path`, `!`, `-o`, parenthèses, `-print`, `-exec`, `-ok`, `-delete`) et avec `locate` (`-b`, `-i`, `-c`, `updatedb`). En liant : redirections, tubes, `sort`, `wc`, `head`, `tail`, `tee`, `grep`. Hors cours, expliqués quand ils apparaissent : `cp -i`, `-perm`, `-newer`, `{} +`, `grep -l`.

**Paliers :** P1 Rappels ×5 · P2 Progression ×8 · P3 Niveau cours ×8 · P5 Dépassement ×39. Le dépassement représente 65 % de la fiche, comme demandé (« un dépassement à 60-70 % »). Chaque exercice de dépassement répond à une situation réelle : ranger, sauvegarder, protéger, diagnostiquer, nettoyer.

**Durée estimée :** préparation 15 min, exercices 4 h à 5 h, à découper en 3 ou 4 séances.

**Vérifié sur :** Ubuntu 24.04 (GNU coreutils 9.4, GNU findutils 4.9.0, bash 5.2, plocate 1.1.19), avec un compte non-root `maxime` qui a le droit `sudo` et un masque `022`, en anglais (`C.UTF-8` et `en_US.UTF-8`) puis en français (`fr_FR.UTF-8`). La fiche a été exécutée en entier, dans l'ordre : chaque résultat attendu, chaque sortie citée dans une erreur classique et chaque message français vient de cette exécution réelle. Pas testé sur un vrai WSL : les ex 5, 13 et 53 dépendent de ta machine et donnent une forme, et l'ex 31 dépend d'une réponse au clavier.

**Plan :** Mode d'emploi · 0. Préparation · Palier 1 (ex 1 à 5) · Palier 2 (ex 6 à 13) · Palier 3 (ex 14 à 21) · Palier 5 : A. Copier, déplacer, lier (ex 22 à 28) · B. Les droits (ex 29 à 38) · C. Chercher avec find (ex 39 à 50) · D. Chercher avec locate (ex 51 à 55) · E. Situations complètes (ex 56 à 60) · Mémo · Je sais faire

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
- **Les exercices s'enchaînent :** certains réutilisent ce qu'un exercice précédent a créé ou modifié. Fais-les **dans l'ordre**. Si ton dossier part dans tous les sens, recolle les blocs 3 et 4 : tu repars de zéro.
- **Copie-colle autorisé :** quand une consigne contient un bloc gris « Prépare : », c'est une mise en place, pas la réponse. Copie-colle-le tel quel, puis cherche la suite.
- **Exercices de prédiction (14, 19, 24, 30, 32, 40, 41, 44, 45, 52, 55) :** la consigne donne les commandes. Écris d'abord ta prédiction, lance, puis ouvre le résultat attendu replié.
- **Messages d'erreur :** ils sont donnés en anglais dans le bloc gris, avec la version française juste en dessous. Ton système affiche l'une ou l'autre selon sa langue (bloc 2).
- **Dates :** dans les `ls -l`, la date et l'heure seront les tiennes. Tout le reste doit être identique.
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
mkdir -p ~/entrainement/mix-1 && cd ~/entrainement/mix-1
pwd
```

Tu dois voir :

```text
/home/maxime/entrainement/mix-1
```

⚠️ Chaque nouveau terminal démarre dans ton dossier personnel `~`. Refais `cd ~/entrainement/mix-1` à chaque fois. Si une commande répond `No such file or directory` à propos d'un fichier de données, c'est presque toujours ça.

### 0.4 Bloc 2 — vérifier les outils et le système

Copie-colle ce bloc, puis Entrée :

```bash
for o in find ls ln chmod locate updatedb; do command -v $o >/dev/null && echo "$o OK" || echo "$o MANQUANT"; done
echo "LANG=$LANG"
ls --version | head -n 1
```

Tu dois voir ceci (seule la ligne `LANG=` peut différer) :

```text
@@PREP:2@@
```

- **Si `locate` ou `updatedb` est `MANQUANT`** (cas fréquent sous WSL) : tape `sudo apt update && sudo apt install -y plocate`. Ton mot de passe Linux est demandé, et rien ne s'affiche pendant que tu le tapes : c'est normal. Le paquet `plocate` fournit les commandes `locate` et `updatedb`. **Il est indispensable** aux ex 51 à 55 ; le reste de la fiche fonctionne sans lui.
- **Langue :** `LANG=C.UTF-8`, ou une valeur qui commence par `en_`, donne des messages en anglais (cas habituel sous WSL) ; `LANG=fr_FR.UTF-8` donne des messages en français.
- **Version, d'après la ligne de `ls --version` :**
  - `GNU coreutils 9.4` : Ubuntu 24.04, tout est identique à cette fiche ;
  - `GNU coreutils 8.32` : Ubuntu 22.04, identique, sauf qu'en français certains messages disent « de ce **type** » au lieu de « de ce **nom** » ;
  - `uutils coreutils` : Ubuntu 26.04 (outils réécrits en Rust ; `find` reste celui de GNU). Mêmes commandes, mais les messages peuvent différer. Je n'ai pas pu tester cette version.

### 0.5 Bloc 3 — créer les fichiers de données

Ce bloc est long : vérifie que ta sélection va jusqu'au **dernier** `EOF`. Copie-colle-le, puis Entrée.

```bash
cd ~/entrainement/mix-1 && chmod -R u+rwx . 2>/dev/null; rm -rf ./* ./.[!.]*
mkdir -p projet/src projet/docs projet/logs projet/build outils
cat > projet/src/main.py << 'EOF'
import utils

def main():
    print("demarrage")
    utils.saluer("equipe")

main()
EOF
cat > projet/src/utils.py << 'EOF'
def saluer(nom):
    print("bonjour " + nom)
EOF
cat > projet/src/config.ini << 'EOF'
[base]
hote=localhost
utilisateur=admin
password=azerty123
EOF
cat > projet/docs/guide.md << 'EOF'
# guide du projet
installer python 3
lancer main.py
EOF
cat > projet/docs/notes.txt << 'EOF'
reunion du lundi : revoir la sauvegarde
reunion du jeudi : nettoyer les journaux
EOF
cat > projet/docs/.brouillon.md << 'EOF'
idee : ajouter des tests
EOF
cat > "projet/docs/compte rendu.txt" << 'EOF'
compte rendu de la reunion de lundi
EOF
cat > projet/logs/app.log << 'EOF'
info demarrage
info connexion utilisateur
info arret
EOF
cat > projet/logs/app.log.1 << 'EOF'
info demarrage
alerte memoire
EOF
cat > projet/logs/app.log.2 << 'EOF'
info demarrage
EOF
cat > projet/logs/erreurs.log << 'EOF'
erreur : disque presque plein
erreur : connexion refusee
EOF
touch projet/logs/vide.log
cat > "projet/rapport final.txt" << 'EOF'
rapport final du projet
EOF
cat > projet/vacances.JPG << 'EOF'
photo de vacances
EOF
cat > projet/plage.jpg << 'EOF'
photo de plage
EOF
head -c 150000 /dev/zero > projet/data.bin
ln -s logs/erreurs.log projet/dernier.log
ln -s logs/app.log.9 projet/ancien.lnk
cat > outils/sauve.sh << 'EOF'
#!/bin/bash
echo "sauvegarde OK"
EOF
cat > outils/nettoie.sh << 'EOF'
#!/bin/bash
echo "nettoyage OK"
EOF
cat > -oups.txt << 'EOF'
fichier cree par erreur
EOF
chmod -R u=rwX,go=rX projet outils
touch -d '3 days ago' projet/logs/app.log
touch -d '15 days ago' projet/logs/app.log.1
touch -d '40 days ago' projet/logs/app.log.2
```

Tu dois voir : le terminal réaffiche les lignes collées (parfois avec `> ` devant), puis l'invite revient, **sans aucun message**. C'est normal : ce bloc crée des fichiers, il n'affiche rien.

Ce que fait ce bloc :

- Sa première ligne **vide le dossier `mix-1`** : tu peux recoller ce bloc à tout moment pour repartir de zéro.
- `projet/` imite un petit projet :
  - `src/` : deux fichiers Python et un `config.ini` qui contient un mot de passe ;
  - `docs/` : un guide, des notes, un fichier caché `.brouillon.md` et un fichier dont le nom contient un **espace**, `compte rendu.txt` ;
  - `logs/` : des journaux d'âges différents (`app.log` a 3 jours, `app.log.1` 15 jours, `app.log.2` 40 jours), `erreurs.log` et un journal **vide**, `vide.log` ;
  - `build/` : un dossier **vide** ;
  - `rapport final.txt` (avec un espace), deux « photos » dont l'une a une extension en majuscules (`vacances.JPG`), et `data.bin`, un gros fichier de 150 000 octets ;
  - deux **liens symboliques** : `dernier.log`, qui pointe vers `logs/erreurs.log`, et `ancien.lnk`, qui pointe vers un fichier qui n'existe pas.
- `outils/` : deux scripts, **pas encore exécutables**.
- `-oups.txt` : un fichier dont le nom commence par un tiret, créé « par erreur ».
- Hors cours, dans ce bloc seulement : `touch -d '3 days ago'` antidate un fichier, `head -c 150000 /dev/zero` fabrique 150 000 octets nuls, et `chmod -R u=rwX,go=rX` donne les mêmes droits de départ à tout le monde, quel que soit ton `umask`.

Ne crée jamais ces fichiers avec un éditeur Windows (Bloc-notes, VS Code côté Windows) : il ajoute des fins de ligne Windows (CRLF) qui faussent les tailles et `grep`.

Ces noms ne doivent **pas** exister, ils servent à provoquer des erreurs : `projet/logs/app.log.9`.

### 0.6 Bloc 4 — vérifier que tout est en place

Copie-colle ce bloc, puis Entrée :

```bash
ls
find projet outils | sort
wc -c projet/src/config.ini projet/data.bin outils/sauve.sh
```

Tu dois voir :

```text
-oups.txt  outils  projet
outils
outils/nettoie.sh
outils/sauve.sh
projet
projet/ancien.lnk
projet/build
projet/data.bin
projet/dernier.log
projet/docs
projet/docs/.brouillon.md
projet/docs/compte rendu.txt
projet/docs/guide.md
projet/docs/notes.txt
projet/logs
projet/logs/app.log
projet/logs/app.log.1
projet/logs/app.log.2
projet/logs/erreurs.log
projet/logs/vide.log
projet/plage.jpg
projet/rapport final.txt
projet/src
projet/src/config.ini
projet/src/main.py
projet/src/utils.py
projet/vacances.JPG
    59 projet/src/config.ini
150000 projet/data.bin
    33 outils/sauve.sh
150092 total
```

- Ce qui compte : la liste complète (26 lignes pour `find`) et les **tailles** `59`, `150000` et `33`.
- Une taille différente veut dire que le collage a été abîmé ou fait depuis Windows : recolle le bloc 3, il réécrit tout.

---

## Palier 1 — Rappels (ex 1 à 5)

Une commande à retrouver par exercice, sur les bases du cours. La syntaxe est dans le **Rappel** replié : ne l'ouvre que si tu en as besoin.

### Ex 1 · P1 · Remonter de deux étages

**Dossier :** `~/entrainement/mix-1/projet/logs`

**Consigne :** Tu es dans `projet/logs`. Remonte de **deux** niveaux en une seule commande, puis affiche le chemin du dossier où tu te trouves.

**Résultat attendu :**

```text
/home/maxime/entrainement/mix-1
```

<details><summary>Rappel</summary>

**Rappel · chemins** — Un chemin **absolu** part de la racine `/` (`/home/maxime/entrainement`). Un chemin **relatif** part du dossier courant : `.` est le dossier courant, `..` son parent, `~` ton dossier personnel. `cd chemin` change de dossier, `pwd` affiche le dossier courant.

Exemple d'une autre forme : depuis `~/entrainement`, `cd mix-1/projet` descend de deux niveaux d'un coup.

</details>

<details><summary>Indice</summary>

Comment écrit-on « le parent du parent » en une seule fois, avec un séparateur `/` ?

</details>

<details><summary>Solution</summary>

```bash
cd ../..
pwd
```

**Décomposition**

- `..` : le dossier parent, ici `projet`.
- `../..` : le parent du parent, ici `mix-1`.
- `pwd` : affiche le chemin absolu du dossier courant.

**Erreur classique**

- Écrire `cd ...` (trois points) : ce n'est pas un raccourci, c'est un nom de dossier qui n'existe pas. Bash répond `-bash: cd: ...: No such file or directory`.

**Pour aller plus loin**

- `cd -` ramène au dossier précédent, et l'affiche. Pratique pour faire des allers-retours entre deux dossiers éloignés.

</details>

### Ex 2 · P1 · Ce que l'affichage normal cache

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Affiche **tout** le contenu du dossier `projet/docs`, y compris les fichiers cachés.

**Résultat attendu :**

```text
 .   ..   .brouillon.md  'compte rendu.txt'   guide.md   notes.txt
```

<details><summary>Rappel</summary>

**Rappel · lister** — `ls dossier` liste un dossier. Un nom qui commence par un point est **caché** : `ls` ne le montre pas. Options utiles : `-a` montre aussi les fichiers cachés, `-l` affiche le format long (droits, propriétaire, taille, date), `-d` montre le dossier lui-même au lieu de son contenu.

Exemple d'une autre forme : `ls -l ~` affiche ton dossier personnel en format long.

</details>

<details><summary>Indice</summary>

Quelle option du listage signifie « all », tout ?

</details>

<details><summary>Solution</summary>

```bash
ls -a projet/docs
```

**Décomposition**

- `-a` : affiche tous les noms, y compris ceux qui commencent par un point.
- `.` et `..` apparaissent aussi : ce sont le dossier lui-même et son parent.
- `'compte rendu.txt'` : `ls` ajoute les apostrophes à l'affichage parce que le nom contient un espace. Elles ne font **pas** partie du nom. Pour garder l'alignement, `ls` décale aussi les autres noms d'un espace.

**Erreur classique**

- Taper `ls projet/docs` sans option : `.brouillon.md` n'apparaît pas, et on croit qu'il n'existe pas.

</details>

### Ex 3 · P1 · Qui peut lire la configuration ?

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Affiche en format long les informations du fichier `projet/src/config.ini`. Puis réponds : le **groupe** peut-il le lire ? Les **autres** utilisateurs peuvent-ils le lire ?

**Résultat attendu :** la date et l'heure seront les tiennes.

```text
-rw-r--r-- 1 maxime maxime 59 Dec  2 13:24 projet/src/config.ini
```

<details><summary>Rappel</summary>

**Rappel · lire des droits** — Les 10 premiers caractères de `ls -l` se lisent ainsi : le type (`-` fichier, `d` dossier, `l` lien), puis trois triplets `rwx` pour le **propriétaire** (u), le **groupe** (g) et les **autres** (o). `r` = lire, `w` = écrire, `x` = exécuter (ou traverser, pour un dossier), `-` = droit absent.

Exemple : `drwxr-x---` est un dossier que le propriétaire peut tout faire, que le groupe peut lister et traverser, et que les autres ne peuvent pas ouvrir.

</details>

<details><summary>Indice</summary>

Dans quelle commande de listage voit-on une colonne de dix caractères qui commence par `-` ?

</details>

<details><summary>Solution</summary>

```bash
ls -l projet/src/config.ini
```

**Décomposition**

- `-rw-r--r--` : fichier ordinaire ; le propriétaire lit et écrit (`rw-`), le groupe lit (`r--`), les autres lisent (`r--`).
- Réponse : **oui** et **oui**. N'importe quel compte de la machine peut lire le mot de passe qu'il contient. L'ex 29 corrige ça.
- `maxime maxime` : le propriétaire, puis le groupe propriétaire.

**Erreur classique**

- Lire les trois premières lettres `-rw` comme « lecture, écriture » du propriétaire : le premier caractère est le **type**, pas un droit. Le triplet du propriétaire commence au 2e caractère.

</details>

### Ex 4 · P1 · Où est rangé le journal des erreurs ?

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Sans savoir dans quel sous-dossier il se trouve, retrouve le chemin du fichier nommé `erreurs.log`, en cherchant à partir du dossier courant.

**Résultat attendu :**

```text
./projet/logs/erreurs.log
```

<details><summary>Rappel</summary>

**Rappel · `find`** — `find chemin critères` parcourt `chemin` et **tous ses sous-dossiers**, et affiche ce qui correspond aux critères. `-name 'motif'` filtre sur le nom ; le motif peut contenir `*` et se met entre apostrophes pour que le shell ne le touche pas.

Exemple d'une autre forme : `find ~/Documents ~/Bureau -name 'cv*'` cherche dans deux dossiers à la fois les noms qui commencent par `cv`.

</details>

<details><summary>Indice</summary>

Par quoi désigne-t-on le dossier courant comme point de départ ?

</details>

<details><summary>Solution</summary>

```bash
find . -name erreurs.log
```

**Décomposition**

- `.` : point de départ, le dossier courant. Les chemins affichés commencent donc par `./`.
- `-name erreurs.log` : nom exact. Pas d'apostrophes nécessaires ici, il n'y a ni `*` ni espace.
- Le lien `projet/dernier.log` n'apparaît pas : `-name` compare le **nom du lien**, pas celui de sa cible.

**Erreur classique**

- Écrire `find erreurs.log` : `find` prend `erreurs.log` pour le point de départ et répond `find: ‘erreurs.log’: No such file or directory`.

</details>

### Ex 5 · P1 · Le masque de tes futurs fichiers

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Affiche ton masque de création de fichiers en version **symbolique** (avec des lettres `rwx`, pas des chiffres).

**Résultat attendu :** l'une de ces deux lignes, selon la configuration de ton Ubuntu :

```text
u=rwx,g=rx,o=rx
```

ou

```text
u=rwx,g=rwx,o=rx
```

<details><summary>Rappel</summary>

**Rappel · `umask`** — Le masque retire des droits à tout ce que tu crées. Un fichier part de `rw-rw-rw-`, un dossier de `rwxrwxrwx`, et le masque enlève ses droits. `umask` seul affiche le masque en chiffres, par exemple `0022`, et `umask 077` le change pour le terminal en cours uniquement. Une option permet aussi de l'afficher en lettres.

Exemple d'une autre forme : `umask 077` puis `touch secret.txt` crée un fichier que toi seul peux lire.

</details>

<details><summary>Indice</summary>

Quelle option de la commande du masque affiche le résultat de façon **S**ymbolique ?

</details>

<details><summary>Solution</summary>

```bash
umask -S
```

**Décomposition**

- `umask -S` n'affiche pas ce qui est retiré, mais ce qui **reste permis** : `u=rwx,g=rx,o=rx` veut dire que le groupe et les autres perdent l'écriture.
- Avec `u=rwx,g=rx,o=rx` (`umask` = `0022`), un nouveau fichier naît en `rw-r--r--`. Avec `u=rwx,g=rwx,o=rx` (`0002`), il naît en `rw-rw-r--`.

**Exactitude**

- Le corrigé du cours montre `u=rwx,g=rwx,o=rx`. Sous WSL, c'est souvent `u=rwx,g=rx,o=rx` : la valeur dépend de la configuration, aucune n'est « la bonne ».

**Erreur classique**

- Lire `0022` comme des droits : ce sont des droits **retirés**. `0022` donne `rw-r--r--`, pas `----w--w-`.

</details>

---

## Palier 2 — Progression (ex 6 à 13)

Deux notions à combiner, en montant vers trois commandes.

### Ex 6 · P2 · Un classement par année et par mois

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Crée en **une seule commande** le chemin de dossiers `archives/2026/11`, puis affiche, triée, la liste de tout ce que contient `archives`, dossiers compris.

**Résultat attendu :**

```text
archives
archives/2026
archives/2026/11
```

<details><summary>Rappel</summary>

**Rappel · `mkdir -p`** — `mkdir d` crée un dossier, mais échoue si son parent n'existe pas. `mkdir -p a/b/c` crée tous les dossiers manquants du chemin, et ne dit rien s'ils existent déjà.

Exemple d'une autre forme : `mkdir -p ~/tmp/photos ~/tmp/videos` crée `tmp` puis ses deux sous-dossiers.

</details>

<details><summary>Indice</summary>

Quelle option crée les dossiers « parents » manquants, et quel filtre des flux met une liste dans l'ordre ?

</details>

<details><summary>Solution</summary>

```bash
mkdir -p archives/2026/11
find archives | sort
```

**Décomposition**

- `mkdir -p` : crée `archives`, puis `2026`, puis `11`.
- `find archives` sans critère : affiche le point de départ et tout ce qu'il contient.
- `| sort` : `find` affiche dans l'ordre où le disque range les noms, qui change d'une machine à l'autre. Trier rend le résultat stable.

**Erreur classique**

- `mkdir archives/2026/11` sans `-p` : `mkdir: cannot create directory ‘archives/2026/11’: No such file or directory`. Le message parle du dossier à créer, mais c'est le **parent** qui manque.

</details>

### Ex 7 · P2 · Un espace qui gêne

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Renomme `projet/rapport final.txt` en `projet/rapport_final.txt`, puis affiche les noms de `projet` qui commencent par `rapport`.

**Résultat attendu :**

```text
projet/rapport_final.txt
```

<details><summary>Rappel</summary>

**Rappel · `mv` et les espaces** — `mv ancien nouveau` renomme ; `mv f dossier/` déplace. Le shell coupe les arguments aux espaces : un nom qui contient un espace s'écrit entre guillemets, `"mon fichier.txt"`, ou avec une barre oblique inverse, `mon\ fichier.txt`.

Exemple d'une autre forme : `cp rapport\ 2025.pdf ~/Bureau/` copie un fichier au nom avec espace, protégé par une barre oblique inverse.

</details>

<details><summary>Indice</summary>

Comment dire au shell que `rapport final.txt` est **un seul** argument ?

</details>

<details><summary>Solution</summary>

```bash
mv "projet/rapport final.txt" projet/rapport_final.txt
ls projet/rapport*
```

**Décomposition**

- `"projet/rapport final.txt"` : les guillemets font de ce chemin un seul argument.
- `projet/rapport_final.txt` : le nouveau nom, sans espace : plus besoin de guillemets ensuite.
- `ls projet/rapport*` : le shell remplace le motif par les noms qui correspondent.

**Erreur classique**

- Sans guillemets, `mv` reçoit trois arguments, `projet/rapport`, `final.txt` et le nouveau nom. Il croit qu'on veut déplacer deux fichiers dans un dossier nommé `projet/rapport_final.txt`, qui n'existe pas : `mv: target 'projet/rapport_final.txt': No such file or directory`.

</details>

### Ex 8 · P2 · Un raccourci vers les journaux

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Dans `mix-1`, crée un lien symbolique nommé `journaux` qui pointe vers le dossier `projet/logs`. Puis liste le contenu du dossier **en passant par** ce lien.

**Résultat attendu :**

```text
app.log  app.log.1  app.log.2  erreurs.log  vide.log
```

<details><summary>Rappel</summary>

**Rappel · `ln -s`** — `ln -s cible nom_du_lien` crée un lien symbolique : un petit fichier qui contient le chemin de la cible. Ouvrir le lien, c'est ouvrir la cible. L'ordre est le même que `cp` : d'abord ce qui existe, puis ce qu'on crée.

Exemple d'une autre forme : `ln -s /var/log logs-systeme` crée dans le dossier courant un raccourci vers les journaux du système.

</details>

<details><summary>Indice</summary>

Dans la commande de création de lien, qu'écrit-on en premier : ce qui existe déjà, ou le nouveau nom ?

</details>

<details><summary>Solution</summary>

```bash
ln -s projet/logs journaux
ls journaux/
```

**Décomposition**

- `ln -s projet/logs journaux` : `journaux` contient le texte `projet/logs`, un chemin **relatif** à l'endroit où se trouve le lien.
- `ls journaux/` : le `/` final force `ls` à entrer dans la cible. Sans lui, `ls journaux` donne le même résultat ici, mais `ls -l journaux` montrerait le lien lui-même.

**Erreur classique**

- Inverser les arguments, `ln -s journaux projet/logs` : `projet/logs` existe déjà et c'est un dossier, donc `ln` crée **dans** `projet/logs` un lien nommé `journaux` qui pointe vers `journaux` lui-même : un lien cassé. Supprime-le avec `rm projet/logs/journaux`.

</details>

### Ex 9 · P2 · Vers quoi pointe ce lien ?

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Affiche vers quoi pointe le lien `projet/dernier.log`, puis affiche le contenu du fichier qu'il désigne, **en passant par le lien**.

**Résultat attendu :** la date et l'heure seront les tiennes.

```text
lrwxrwxrwx 1 maxime maxime 16 Dec  2 13:24 projet/dernier.log -> logs/erreurs.log
erreur : disque presque plein
erreur : connexion refusee
```

<details><summary>Indice</summary>

Quel format de listage détaillé montre une flèche `->` pour les liens ?

</details>

<details><summary>Solution</summary>

```bash
ls -l projet/dernier.log
cat projet/dernier.log
```

**Décomposition**

- `l` en tête de `lrwxrwxrwx` : c'est un lien. Ses droits sont toujours `rwxrwxrwx` et ne servent à rien : ce sont les droits de la **cible** qui comptent.
- `16` : la taille du lien, c'est-à-dire le nombre de caractères de `logs/erreurs.log`.
- `cat projet/dernier.log` : `cat` suit le lien et affiche le contenu de `logs/erreurs.log`.

**Erreur classique**

- Croire que `logs/erreurs.log` est relatif au dossier courant : il est relatif au dossier **du lien**, `projet`. Le vrai fichier est donc `projet/logs/erreurs.log`.

</details>

### Ex 10 · P2 · Un script qui refuse de démarrer

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Lance le script `outils/sauve.sh` en l'appelant par son chemin, et observe le refus. Puis donne-toi, **à toi seul**, le droit de l'exécuter, et relance-le.

**Résultat attendu :**

```text
-bash: ./outils/sauve.sh: Permission denied
sauvegarde OK
```

En français : @@FR@@

<details><summary>Rappel</summary>

**Rappel · `chmod` symbolique** — `chmod qui±droit f`. Qui : `u` (propriétaire), `g` (groupe), `o` (autres), `a` (tous). Opérateur : `+` ajoute, `-` retire, `=` fixe exactement. Droits : `r`, `w`, `x`.

Exemple d'une autre forme : `chmod go-w f` retire l'écriture au groupe et aux autres.

</details>

<details><summary>Indice</summary>

Quelle lettre désigne le propriétaire, et quelle lettre le droit d'exécuter ?

</details>

<details><summary>Solution</summary>

```bash
./outils/sauve.sh
chmod u+x outils/sauve.sh
./outils/sauve.sh
```

**Décomposition**

- `./outils/sauve.sh` : un chemin qui contient un `/` dit à Bash « lance ce fichier-là ». Sans droit `x`, Bash refuse : `Permission denied`.
- `chmod u+x` : ajoute `x` au propriétaire seulement ; le groupe et les autres restent en `r--`.
- Deuxième lancement : le script s'exécute et affiche sa ligne.

**Erreur classique**

- Taper `sauve.sh` ou `outils/sauve.sh` depuis un autre dossier : sans chemin correct, Bash cherche une commande de ce nom dans le `PATH` et répond `sauve.sh: command not found`.

</details>

### Ex 11 · P2 · Des dossiers qui ne servent à rien

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Liste les **dossiers** de `projet` qui sont vides. Les fichiers vides ne doivent pas apparaître.

**Résultat attendu :**

```text
projet/build
```

<details><summary>Rappel</summary>

**Rappel · type et vide** — `-type d` ne garde que les dossiers, `-type f` les fichiers ordinaires, `-type l` les liens. `-empty` ne garde que ce qui est vide : un fichier de 0 octet, ou un dossier sans contenu. Plusieurs critères à la suite doivent **tous** être vrais.

Exemple d'une autre forme : `find /tmp -type l` liste les liens symboliques de `/tmp`.

</details>

<details><summary>Indice</summary>

Il te faut deux critères à la suite : lequel pour la nature de l'objet, lequel pour son contenu ?

</details>

<details><summary>Solution</summary>

```bash
find projet -type d -empty
```

**Décomposition**

- `-type d` : seulement les dossiers.
- `-empty` : seulement ce qui est vide.
- Les deux critères à la suite forment un ET : `projet/logs/vide.log` est vide, mais ce n'est pas un dossier.

**Erreur classique**

- `find projet -empty` sans `-type d` : on obtient aussi `projet/logs/vide.log`, un fichier vide.

</details>

### Ex 12 · P2 · Toutes les photos, quelle que soit l'extension

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Liste, triés, tous les fichiers de `projet` qui se terminent par `.jpg`, que l'extension soit écrite en minuscules ou en majuscules.

**Résultat attendu :**

```text
projet/plage.jpg
projet/vacances.JPG
```

<details><summary>Rappel</summary>

**Rappel · ignorer la casse** — `-iname 'motif'` fonctionne comme `-name`, mais sans distinguer majuscules et minuscules.

Exemple d'une autre forme : `find ~ -type f -iname 'readme*'` trouve les fichiers `README.md`, `Readme.txt` et `readme`.

</details>

<details><summary>Indice</summary>

Quelle variante du critère de nom ignore la casse, et quel motif veut dire « se termine par » ?

</details>

<details><summary>Solution</summary>

```bash
find projet -iname '*.jpg' | sort
```

**Décomposition**

- `-iname '*.jpg'` : `*` remplace n'importe quel début de nom ; `i` ignore la casse.
- `| sort` : deux résultats, triés pour un ordre stable.

**Erreur classique**

- `-name '*.jpg'` : `vacances.JPG` manque, car `.JPG` n'est pas `.jpg` pour Linux.
- Oublier les apostrophes : si le dossier courant contient un `.jpg`, le shell remplace `*.jpg` avant que `find` le voie, et la recherche porte sur ce seul nom.

</details>

### Ex 13 · P2 · Les fichiers système qui parlent de l'hôte

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Liste, triés, les fichiers et dossiers de `/etc`, sous-dossiers compris, dont le nom commence par `host`. Aucun message d'erreur ne doit s'afficher.

**Résultat attendu :** la liste dépend de ta machine. Sous Ubuntu WSL, tu dois voir au moins ces trois lignes, sans aucune ligne `Permission denied` :

```text
/etc/host.conf
/etc/hostname
/etc/hosts
```

Pour comparer, `ls -d /etc/host*` affiche les mêmes noms quand il n'y en a pas dans les sous-dossiers.

<details><summary>Indice</summary>

Par quel flux sortent les messages « Permission denied », et où peut-on jeter ce flux ?

</details>

<details><summary>Solution</summary>

```bash
find /etc -name 'host*' 2>/dev/null | sort
```

**Décomposition**

- `-name 'host*'` : les noms qui commencent par `host`.
- `2>/dev/null` : certains dossiers de `/etc` te sont interdits, et `find` le signale sur la sortie d'erreur. On jette ce flux.
- `| sort` : seule la sortie standard passe dans le tube, triée.

**Erreur classique**

- Mettre `2>/dev/null` après `| sort` : il s'applique alors à `sort`, et les erreurs de `find` s'affichent quand même, par exemple `find: ‘/etc/ssl/private’: Permission denied`.

</details>

---

## Palier 3 — Niveau cours (ex 14 à 21)

Le niveau des exercices corrigés du cours : copies, liens, droits, `find` avec plusieurs critères.

### Ex 14 · P3 · Copier un lien : que copie-t-on vraiment ?

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Lance ces commandes, mais **avant**, écris ta prédiction : `conf2` sera-t-il un lien, comme `conf_lien`, ou un vrai fichier ? Quelle sera sa taille ?

```bash
mkdir -p labo && cd labo
cp ../projet/src/config.ini conf1
ln -s conf1 conf_lien
cp conf_lien conf2
ls -l conf1 conf_lien conf2
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

La date et l'heure seront les tiennes.

```text
-rw-r--r-- 1 maxime maxime 59 Dec  2 13:24 conf1
-rw-r--r-- 1 maxime maxime 59 Dec  2 13:24 conf2
lrwxrwxrwx 1 maxime maxime  5 Dec  2 13:24 conf_lien -> conf1
```

</details>

<details><summary>Indice</summary>

Quand on affiche un lien, on voit le contenu de sa cible. Pourquoi une copie ferait-elle autrement ?

</details>

<details><summary>Solution</summary>

Pour vérifier la nature de chaque nom, regarde le premier caractère des droits :

```bash
ls -l conf_lien conf2
```

**Décomposition**

- `conf_lien` commence par `l` : c'est un lien de 5 octets, le nombre de caractères de `conf1`. `ls` affiche les noms triés, donc dans un autre ordre que celui de la commande.
- `conf2` commence par `-` : c'est un **vrai fichier** de 59 octets. `cp` a suivi le lien et copié le **contenu** de la cible.
- Conséquence pratique : sauvegarder un dossier plein de liens avec `cp` duplique les fichiers pointés.

**Erreur classique**

- Croire que `conf2` est un second lien, puis supprimer `conf1` en pensant que `conf2` cassera aussi : il ne cassera pas, c'est une copie indépendante.

**Pour aller plus loin**

- `cp -P conf_lien conf3` copie le lien lui-même, sans le suivre.

</details>

### Ex 15 · P3 · Un lien qui survit au déménagement, puis qui casse

**Dossier :** `~/entrainement/mix-1/labo`

**Consigne :** Crée un dossier `rep1`, et déplaces-y en **une seule commande** `conf1`, `conf2` et `conf_lien`. Vérifie que le lien fonctionne toujours en affichant la première ligne du fichier qu'il désigne. Supprime ensuite `rep1/conf1`, puis refais exactement le même affichage.

**Résultat attendu :**

```text
[base]
head: cannot open 'rep1/conf_lien' for reading: No such file or directory
```

En français : @@FR@@

<details><summary>Indice</summary>

Quel motif désigne d'un coup les trois noms qui commencent par `conf` ? Et vers quel chemin pointe `conf_lien` après le déménagement ?

</details>

<details><summary>Solution</summary>

```bash
mkdir rep1
mv conf* rep1/
head -n 1 rep1/conf_lien
rm rep1/conf1
head -n 1 rep1/conf_lien
```

**Décomposition**

- `mv conf* rep1/` : le shell remplace `conf*` par les trois noms ; `mv` les range dans `rep1`.
- Premier `head` : le lien contient `conf1`, chemin relatif au dossier du lien. `conf1` a déménagé avec lui dans `rep1`, donc le lien marche encore.
- `rm rep1/conf1` : la cible disparaît. Le lien, lui, existe toujours.
- Second `head` : le lien est **cassé**. Le message parle du lien, alors que c'est sa cible qui manque.

**Erreur classique**

- Croire que `rm` sur la cible supprime aussi le lien : `ls -l rep1` montre toujours `conf_lien -> conf1`.

</details>

### Ex 16 · P3 · Des droits sur mesure

**Dossier :** `~/entrainement/mix-1/labo`

**Consigne :** Sur `rep1/conf2`, positionne **exactement** les droits `rwxr-x--x` en notation symbolique, en une seule commande. Puis retire au groupe le droit de lecture, et affiche les droits obtenus.

**Résultat attendu :** la date et l'heure seront les tiennes.

```text
-rwx--x--x 1 maxime maxime 59 Dec  2 13:24 rep1/conf2
```

<details><summary>Rappel</summary>

**Rappel · fixer plusieurs droits** — `=` remplace les droits au lieu d'en ajouter ou d'en retirer. On peut enchaîner plusieurs réglages avec des virgules, sans espace : `qui=droits,qui=droits`. `qui=` sans lettre retire tout.

Exemple d'une autre forme : `chmod a=r,u+w f` met tout le monde en lecture, puis ajoute l'écriture au propriétaire.

</details>

<details><summary>Indice</summary>

Comment écrire trois réglages `=` à la suite, un pour chaque catégorie, dans un seul argument ?

</details>

<details><summary>Solution</summary>

```bash
chmod u=rwx,g=rx,o=x rep1/conf2
chmod g-r rep1/conf2
ls -l rep1/conf2
```

**Décomposition**

- `u=rwx,g=rx,o=x` : trois réglages exacts séparés par des virgules. Le résultat ne dépend pas des droits d'avant.
- `g-r` : retire seulement la lecture au groupe, qui garde `x`.
- `-rwx--x--x` : le groupe et les autres peuvent exécuter le fichier sans pouvoir le lire.

**Exactitude**

- Le corrigé du cours propose `chmod a=x,gu+r,u+w test`. C'est juste aussi : tout le monde en `x`, puis `r` pour le propriétaire et le groupe, puis `w` pour le propriétaire. La forme avec trois `=` se relit plus facilement.

**Erreur classique**

- Mettre un espace après une virgule : `chmod u=rwx, g=rx rep1/conf2`. `chmod` reçoit le mode incomplet `u=rwx,` et répond `chmod: invalid mode: ‘u=rwx,’`, sans rien changer.

</details>

### Ex 17 · P3 · Ouvrir un dossier à tout le monde

**Dossier :** `~/entrainement/mix-1/labo`

**Consigne :** Donne à **tout le monde** le droit d'écrire dans le dossier `rep1`. Puis affiche les droits du dossier **lui-même**, pas ceux de son contenu.

**Résultat attendu :** la date et l'heure seront les tiennes.

```text
drwxrwxrwx 2 maxime maxime 4096 Dec  2 13:24 rep1
```

<details><summary>Indice</summary>

Quelle lettre désigne « tous » dans la notation symbolique ? Et quelle option du listage montre un dossier au lieu de son contenu ?

</details>

<details><summary>Solution</summary>

```bash
chmod a+w rep1
ls -ld rep1
```

**Décomposition**

- `a+w` : ajoute l'écriture au propriétaire, au groupe et aux autres. Sur un dossier, `w` permet de créer, renommer et supprimer **dedans**.
- `ls -ld` : `-d` affiche la ligne du dossier, `-l` la met en format long.

**Exactitude**

- Le corrigé du cours écrit `chmod a+w .`, avec un point : ça ne vise `rep2` que si l'on est **dans** `rep2`. Nommer le dossier évite de modifier le mauvais.

**Erreur classique**

- `ls -l rep1` : affiche le contenu de `rep1` (`conf_lien` et `conf2`) et pas la ligne du dossier, donc on ne voit pas le changement.

</details>

### Ex 18 · P3 · Des fichiers que toi seul peux lire

**Dossier :** `~/entrainement/mix-1/labo`

**Consigne :** Règle ton masque pour que tes **nouveaux** fichiers ne soient accessibles qu'à toi : aucun droit pour le groupe ni pour les autres. Copie `../projet/docs/guide.md` dans le dossier courant, affiche ses droits, puis remets ton masque à `022`.

**Résultat attendu :** la date et l'heure seront les tiennes.

```text
-rw------- 1 maxime maxime 52 Dec  2 13:24 guide.md
```

<details><summary>Indice</summary>

Quels droits faut-il **retirer** au groupe et aux autres, et quel chiffre retire tout ?

</details>

<details><summary>Solution</summary>

```bash
umask 077
cp ../projet/docs/guide.md .
ls -l guide.md
umask 022
```

**Décomposition**

- `umask 077` : 0 pour le propriétaire (rien retiré), 7 pour le groupe et 7 pour les autres (tout retiré).
- `cp` crée un **nouveau** fichier, donc le masque s'applique : `rw-r--r--` devient `rw-------`.
- `umask 022` : le masque ne vaut que pour ce terminal, mais on le remet pour la suite de la fiche.

**Exactitude**

- Le corrigé du cours écrit `umask u=rws,go=`. Le `s` n'est pas accepté par `umask` : la bonne forme symbolique est `umask u=rwx,go=`.

**Erreur classique**

- Taper la forme du corrigé, `umask u=rws,go=` : ``-bash: umask: `s': invalid symbolic mode character``, et le masque ne change pas.
  En français : `-bash: umask: « s » : caractère de mode symbolique non valable`

</details>

### Ex 19 · P3 · Lire sans traverser, traverser sans lire

**Dossier :** `~/entrainement/mix-1/labo`

**Consigne :** Lance ces commandes, mais **avant**, écris ta prédiction pour chacune des quatre dernières lignes avant le `chmod` final : affichage normal, ou erreur ?

```bash
mkdir rep3 rep4
touch rep3/test rep4/test
chmod a-x rep3
chmod a-r rep4
ls rep3
cat rep3/test
ls rep4
cat rep4/test && echo "lecture de rep4/test : OK"
chmod u+rwx rep3 rep4
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
test
cat: rep3/test: Permission denied
ls: cannot open directory 'rep4': Permission denied
lecture de rep4/test : OK
```

En français : @@FR@@

</details>

<details><summary>Indice</summary>

Sur un dossier, `r` sert à lire la **liste des noms**, `x` à passer **à travers** pour atteindre un fichier. Laquelle de ces deux actions fait chaque commande ?

</details>

<details><summary>Solution</summary>

Le dernier `chmod` a rendu les droits. Pour le vérifier :

```bash
ls -ld rep3 rep4
```

**Décomposition**

- `rep3` sans `x` : `ls rep3` lit la liste des noms grâce à `r`, et affiche `test`. Mais on ne peut pas **traverser** `rep3` : `cat rep3/test` est refusé.
- `rep4` sans `r` : impossible de lister son contenu. Mais `x` permet de le traverser : si l'on **connaît** le nom `test`, on peut le lire.
- `&& echo` : ne s'affiche que si `cat` a réussi.

**Exactitude**

- Le corrigé du cours dit que « rep4 interdit toute lecture des informations ». En réalité, `rep4` cache seulement la **liste** : un fichier dont on connaît le nom reste lisible et modifiable.
- Il dit aussi que « rep3 affiche le nom des fichiers contenus ». C'est vrai pour `ls rep3`, mais `ls -l rep3` affiche des `?` à la place des droits, parce qu'il doit traverser le dossier pour les lire.

**Erreur classique**

- Oublier le `chmod u+rwx` final : plus tard, `rm -r labo` échoue avec `Permission denied` sur `rep3`.

</details>

### Ex 20 · P3 · Les vieux journaux

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Prépare d'abord les âges des journaux, au cas où tu fais cet exercice plusieurs jours après le bloc 3 :

```bash
touch -d '3 days ago' projet/logs/app.log
touch -d '15 days ago' projet/logs/app.log.1
touch -d '40 days ago' projet/logs/app.log.2
```

Puis liste, triés, les fichiers de `projet` dont le nom contient `.log` et qui ont été modifiés il y a **plus de 7 jours**.

**Résultat attendu :**

```text
projet/logs/app.log.1
projet/logs/app.log.2
```

<details><summary>Rappel</summary>

**Rappel · âge en jours** — `-mtime n` compare la date de dernière modification, comptée en jours entiers : `-mtime +n` = plus de n jours, `-mtime -n` = moins de n jours, `-mtime n` = exactement n jours. `-atime` (dernier accès) et `-ctime` (dernier changement de droits ou de nom) s'utilisent pareil, et `-mmin` compte en minutes.

Exemple d'une autre forme : `find ~/Téléchargements -mtime -2` liste ce qui a bougé ces deux derniers jours.

</details>

<details><summary>Indice</summary>

Quel signe placé devant le nombre de jours veut dire « plus de » ? Et quel motif de nom accepte `app.log` comme `app.log.1` ?

</details>

<details><summary>Solution</summary>

```bash
find projet -name '*.log*' -mtime +7 | sort
```

**Décomposition**

- `-name '*.log*'` : le nom contient `.log`, suivi ou non d'autre chose (`.1`, `.2`).
- `-mtime +7` : modifié il y a plus de 7 jours ; `app.log`, qui a 3 jours, est écarté.
- `projet/dernier.log` est un lien créé aujourd'hui : il a le bon nom mais il est trop récent.

**Erreur classique**

- `-name '*.log'` sans la seconde étoile : `app.log.1` et `app.log.2` ne se terminent pas par `.log`, et le résultat est vide.

</details>

### Ex 21 · P3 · La documentation, et rien d'autre

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Liste, triés, les **fichiers ordinaires** de `projet` dont le nom se termine par `.md` ou par `.txt`.

**Résultat attendu :**

```text
projet/docs/.brouillon.md
projet/docs/compte rendu.txt
projet/docs/guide.md
projet/docs/notes.txt
projet/rapport_final.txt
```

<details><summary>Rappel</summary>

**Rappel · OU et parenthèses** — Deux critères à la suite forment un ET. `-o` forme un OU. Le ET passe avant le OU : pour grouper un OU, on l'entoure de parenthèses, écrites `\(` et `\)`, avec un espace de chaque côté.

Exemple d'une autre forme : `find . -name '*.bak' -o -name '*.old'` liste les noms qui finissent par `.bak` ou par `.old`.

</details>

<details><summary>Indice</summary>

Comment faire porter `-type f` sur les **deux** noms à la fois, et non sur le premier seulement ?

</details>

<details><summary>Solution</summary>

```bash
find projet -type f \( -name '*.md' -o -name '*.txt' \) | sort
```

**Décomposition**

- `-type f` : seulement les fichiers ordinaires.
- `\( -name '*.md' -o -name '*.txt' \)` : un seul bloc, vrai si l'un des deux noms correspond. Les `\` empêchent Bash d'interpréter les parenthèses.
- `.brouillon.md` apparaît : `find`, contrairement à `ls`, voit les fichiers cachés.

**Erreur classique**

- Oublier un espace : `\(-name` fait un seul mot, et `find` répond ``find: paths must precede expression: `(-name'``.
- Oublier les `\` : Bash répond ``-bash: syntax error near unexpected token `('``.

</details>

---

## Palier 5 — Dépassement · A. Copier, déplacer, lier sans casse (ex 22 à 28)

Des gestes de tous les jours, avec leurs pièges : écraser par accident, perdre une date, casser un lien, buter sur un nom bizarre.

### Ex 22 · P5 · Copier sans risquer d'écraser

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Copie `projet/docs/notes.txt` dans `archives`. Puis relance la même copie, mais de façon que `cp` te **demande confirmation** avant d'écraser ce qui existe. Réponds non.

**Résultat attendu :** la question s'affiche, et ta réponse `n` apparaît au bout de la ligne :

```text
cp: overwrite 'archives/notes.txt'?
```

<details><summary>Rappel</summary>

**Rappel · copie prudente** (hors cours) — `cp -i` (« interactive ») pose une question avant d'écraser un fichier existant. `y` puis Entrée accepte, `n` ou Entrée seule refuse. `mv -i` fait la même chose pour les déplacements.

Exemple d'une autre forme : `mv -i brouillon.txt final.txt` demande avant de remplacer `final.txt`.

</details>

<details><summary>Indice</summary>

Quelle option rend la copie « interactive » ?

</details>

<details><summary>Solution</summary>

```bash
cp projet/docs/notes.txt archives/
cp -i projet/docs/notes.txt archives/
```

Tape ensuite : `n`, puis Entrée.

**Décomposition**

- Première copie : `archives/notes.txt` n'existe pas, `cp` la crée sans rien dire.
- `cp -i` : le fichier existe, `cp` demande avant d'écraser.
- `n` : la copie est annulée, l'ancienne version est intacte.

**Erreur classique**

- Faire la seconde copie sans `-i` : `cp` écrase en silence. Il n'y a pas de corbeille sous Linux, l'ancienne version est perdue.

**Pour aller plus loin**

- Pour que `cp` demande toujours, ajoute `alias cp='cp -i'` à ton `~/.bashrc` (fiche mix-3).

</details>

### Ex 23 · P5 · Une copie qui garde sa date

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Fais deux copies de `projet/logs/app.log.2`, le journal de 40 jours, dans `archives` : `copie_simple.log` avec une copie normale, et `copie_p.log` en conservant la date et les droits d'origine. Puis affiche, triés, les fichiers d'`archives` modifiés il y a plus de 30 jours.

**Résultat attendu :**

```text
archives/copie_p.log
```

<details><summary>Rappel</summary>

**Rappel · copie fidèle** — `cp -p` (« preserve ») recopie aussi la date de modification et les droits de l'original. Sans `-p`, la copie est datée du moment de la copie, et ses droits passent par ton `umask`.

Exemple d'une autre forme : `cp -p ~/.bashrc ~/.bashrc.orig` garde la date de ta configuration d'origine.

</details>

<details><summary>Indice</summary>

Laquelle des deux copies a « 40 jours » aux yeux d'une recherche par âge, et quelle option de copie le permet ?

</details>

<details><summary>Solution</summary>

```bash
cp projet/logs/app.log.2 archives/copie_simple.log
cp -p projet/logs/app.log.2 archives/copie_p.log
find archives -mtime +30 | sort
```

**Décomposition**

- `copie_simple.log` est datée d'aujourd'hui : pour `find`, elle a 0 jour.
- `copie_p.log` garde la date d'origine : 40 jours.
- `find archives -mtime +30` : seule la copie fidèle sort.

**Erreur classique**

- Sauvegarder sans `-p`, puis nettoyer les « vieux » fichiers avec `-mtime` : les copies semblent toutes récentes et le nettoyage ne trouve rien.

</details>

### Ex 24 · P5 · Un raccourci qui se perd en voyage

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Lance ces commandes, mais **avant**, écris ta prédiction pour le second `cat`.

```bash
ln -s projet/docs/guide.md raccourci.md
cat raccourci.md
mv raccourci.md archives/
cat archives/raccourci.md
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
# guide du projet
installer python 3
lancer main.py
cat: archives/raccourci.md: No such file or directory
```

En français : @@FR@@

</details>

<details><summary>Indice</summary>

Un lien relatif contient un chemin. Ce chemin part de quel dossier : celui où tu étais en le créant, ou celui où se trouve le lien ?

</details>

<details><summary>Solution</summary>

Le lien a gardé son texte, `projet/docs/guide.md`, qui n'a plus de sens depuis `archives` :

```bash
ls -l archives/raccourci.md
```

**Décomposition**

- Premier `cat` : depuis `mix-1`, `projet/docs/guide.md` existe.
- `mv` déplace le lien, pas sa cible, et ne réécrit pas son contenu.
- Second `cat` : depuis `archives`, le lien désigne `archives/projet/docs/guide.md`, qui n'existe pas.

**Erreur classique**

- Créer des liens relatifs « au hasard » puis réorganiser les dossiers : les liens cassent sans prévenir. L'ex 25 apprend à les retrouver.

**Pour aller plus loin**

- Un lien **absolu** survit à son propre déplacement : `ln -s ~/entrainement/mix-1/projet/docs/guide.md lien_absolu.md`. Le shell remplace `~` par `/home/maxime` avant de créer le lien.

</details>

### Ex 25 · P5 · Les liens morts

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Liste, triés, **tous** les liens symboliques cassés qui traînent dans `mix-1`, quel que soit le sous-dossier.

**Résultat attendu :**

```text
./archives/raccourci.md
./labo/rep1/conf_lien
./projet/ancien.lnk
```

<details><summary>Rappel</summary>

**Rappel · négation et accès** — `!` placé devant un critère l'inverse : `! -name '*.log'` = « dont le nom ne finit pas par `.log` ». `-readable` est vrai si **tu** peux lire l'objet ; pour un lien, `find` teste la cible. `-writable` et `-executable` fonctionnent pareil.

Exemple d'une autre forme : `find ~ -type f ! -writable` liste les fichiers de ton dossier que tu ne peux pas modifier.

</details>

<details><summary>Indice</summary>

Un lien dont la cible n'existe pas : peux-tu le lire ? Combine ça avec le type « lien ».

</details>

<details><summary>Solution</summary>

```bash
find . -type l ! -readable | sort
```

**Décomposition**

- `-type l` : seulement les liens symboliques.
- `! -readable` : dont la cible n'est pas lisible. Pour un lien, c'est le cas quand la cible n'existe plus.
- On retrouve les trois liens cassés des ex 15 et 24, et `ancien.lnk` du bloc 3. `journaux` et `projet/dernier.log` fonctionnent, ils n'apparaissent pas.

**Erreur classique**

- `find . -type l` seul : il liste aussi les liens qui marchent, et il faut les tester un par un.

**Pour aller plus loin**

- `find . -xtype l` (hors cours) donne le même résultat : il teste le type de la cible, et une cible absente laisse le type « lien ».

</details>

### Ex 26 · P5 · Les noms qui contiennent un espace

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Dans tout `mix-1`, trouve les fichiers dont le nom contient un **espace**, et affiche pour chacun ses informations en format long, avec **une seule** commande `find`.

**Résultat attendu :** la date et l'heure seront les tiennes.

```text
-rw-r--r-- 1 maxime maxime 36 Dec  2 13:24 './projet/docs/compte rendu.txt'
```

<details><summary>Rappel</summary>

**Rappel · agir sur chaque résultat** — `-exec commande {} \;` lance `commande` une fois par résultat, en remplaçant `{}` par le chemin trouvé. Le `\;` marque la fin de la commande ; l'antislash empêche le shell de le prendre pour lui. `find` passe le nom tel quel, même s'il contient des espaces.

Exemple d'une autre forme : `find . -name '*.tmp' -exec rm {} \;` supprime chaque `.tmp` trouvé.

</details>

<details><summary>Indice</summary>

Comment écrire un motif « n'importe quoi, un espace, n'importe quoi » ? Et quelle action de recherche lance une commande sur chaque résultat ?

</details>

<details><summary>Solution</summary>

```bash
find . -name '* *' -exec ls -l {} \;
```

**Décomposition**

- `-name '* *'` : une étoile, un espace, une étoile. Les apostrophes gardent l'espace dans le motif.
- `-exec ls -l {} \;` : `ls -l` reçoit le chemin complet comme **un seul** argument, espace compris. Les apostrophes autour du nom sont ajoutées par `ls` à l'affichage.
- `rapport final.txt` n'apparaît plus : tu l'as renommé à l'ex 7.

**Erreur classique**

- Passer la liste par une substitution, `ls -l $(find . -name '* *')` : le shell recoupe le résultat aux espaces, et `ls` cherche deux fichiers, `./projet/docs/compte` et `rendu.txt`. Deux erreurs `No such file or directory`.

</details>

### Ex 27 · P5 · Le fichier qui commence par un tiret

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Supprime le fichier `-oups.txt` du dossier `mix-1`.

**Résultat attendu :** rien à l'écran. Ensuite, `ls` n'affiche plus que :

```text
archives  journaux  labo  outils  projet
```

<details><summary>Indice</summary>

La commande de suppression prend tout mot qui commence par `-` pour une option. Comment écrire le même fichier avec un chemin qui commence par autre chose qu'un tiret ?

</details>

<details><summary>Solution</summary>

```bash
rm ./-oups.txt
ls
```

**Décomposition**

- `./-oups.txt` : le même fichier, mais le mot commence par `.` : `rm` ne peut plus le prendre pour une option.
- Autre forme : `rm -- -oups.txt`. Le `--` dit « fin des options, tout ce qui suit est un nom ».

**Erreur classique**

- `rm -oups.txt` : `rm` lit les options `-o`, `-u`, `-p`, `-s` et répond :

```text
rm: invalid option -- 'o'
Try 'rm ./-oups.txt' to remove the file '-oups.txt'.
Try 'rm --help' for more information.
```

En français : `rm : option invalide -- 'o'`

</details>

### Ex 28 · P5 · Ranger les vieux journaux

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Déplace dans `archives`, avec **une seule** commande `find`, tous les journaux de `projet` (nom contenant `.log`) modifiés il y a plus de 30 jours. Puis affiche le contenu d'`archives`.

**Résultat attendu :**

```text
2026  app.log.2  copie_p.log  copie_simple.log  notes.txt  raccourci.md
```

<details><summary>Indice</summary>

Tu sais déjà trier par âge et lancer une commande sur chaque résultat. Que met-on à la place de la commande, et où va `{}` ?

</details>

<details><summary>Solution</summary>

```bash
find projet -name '*.log*' -mtime +30 -exec mv {} archives/ \;
ls archives
```

**Décomposition**

- `-name '*.log*' -mtime +30` : seul `app.log.2` (40 jours) correspond.
- `-exec mv {} archives/ \;` : `{}` est remplacé par `projet/logs/app.log.2`, ce qui donne `mv projet/logs/app.log.2 archives/`.
- `ls archives` : le journal est arrivé à côté des copies des ex 22 et 23.

**Erreur classique**

- Lancer d'abord la commande sans vérifier : avant un `-exec mv` ou `-exec rm`, lance le même `find` **sans** `-exec` pour voir ce qui sera touché.

</details>

---

## Palier 5 — Dépassement · B. Les droits, pour de vrai (ex 29 à 38)

Protéger un secret, partager sans tout ouvrir, comprendre pourquoi une suppression passe ou casse, réparer des droits abîmés.

### Ex 29 · P5 · Un mot de passe à l'abri des regards

**Dossier :** `~/entrainement/mix-1`

**Consigne :** `projet/src/config.ini` contient un mot de passe, et tout le monde peut le lire (ex 3). Fixe ses droits en notation **octale** pour que toi seul puisses le lire et le modifier, puis vérifie.

**Résultat attendu :** la date et l'heure seront les tiennes.

```text
-rw------- 1 maxime maxime 59 Dec  2 13:24 projet/src/config.ini
```

<details><summary>Rappel</summary>

**Rappel · notation octale** — Chaque triplet `rwx` devient un chiffre : `r` vaut 4, `w` vaut 2, `x` vaut 1, et on additionne. Trois chiffres, dans l'ordre propriétaire, groupe, autres. `chmod` en octal **fixe** tous les droits d'un coup.

Exemple d'une autre forme : `chmod 755 script.sh` donne `rwxr-xr-x` (7 = 4+2+1, 5 = 4+1).

</details>

<details><summary>Indice</summary>

Combien vaut `rw-` en chiffre ? Et un triplet sans aucun droit ?

</details>

<details><summary>Solution</summary>

```bash
chmod 600 projet/src/config.ini
ls -l projet/src/config.ini
```

**Décomposition**

- `6` = 4 + 2 = `rw-` pour toi ; `0` = `---` pour le groupe ; `0` = `---` pour les autres.
- `-rw-------` : c'est le réglage attendu par beaucoup d'outils pour les fichiers secrets. Le client SSH, par exemple, refuse une clé privée lisible par d'autres.

**Erreur classique**

- `chmod 060` ou `chmod 006` : l'ordre des chiffres est propriétaire, groupe, autres. Avec `006`, tu te retires toi-même le droit de lire ton fichier : `cat: projet/src/config.ini: Permission denied`.

</details>

### Ex 30 · P5 · Prévoir les droits d'après le masque

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Lance ces commandes, mais **avant**, calcule les droits qu'auront `nouveau.txt` et `nouveau.d`.

```bash
umask 027
touch nouveau.txt
mkdir nouveau.d
ls -ld nouveau.txt nouveau.d
umask 022
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

La date et l'heure seront les tiennes.

```text
drwxr-x--- 2 maxime maxime 4096 Dec  2 13:24 nouveau.d
-rw-r----- 1 maxime maxime    0 Dec  2 13:24 nouveau.txt
```

</details>

<details><summary>Indice</summary>

Un fichier part de `rw-rw-rw-` (666) et un dossier de `rwxrwxrwx` (777). Que retire `027` à chaque triplet ?

</details>

<details><summary>Solution</summary>

Le calcul, triplet par triplet :

```bash
ls -ld nouveau.*
```

**Décomposition**

- Masque `027` : `0` ne retire rien au propriétaire, `2` retire `w` au groupe, `7` retire tout aux autres.
- Fichier : `rw-` / `rw-` sans `w` = `r--` / plus rien = `-rw-r-----`.
- Dossier : `rwx` / `rwx` sans `w` = `r-x` / plus rien = `drwxr-x---`.
- Un fichier n'a **jamais** `x` à sa création : le masque retire des droits, il n'en ajoute pas.

**Erreur classique**

- Soustraire les chiffres : `666 - 027` donne `639`, ce qui ne veut rien dire. Le masque **retire des lettres**, il ne se soustrait pas comme un nombre.

</details>

### Ex 31 · P5 · Supprimer un fichier protégé en écriture

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Crée le fichier `protege.txt` contenant le mot `important`, retire-lui **tous** les droits d'écriture, puis supprime-le. `rm` te pose une question : réponds oui. Pourquoi la suppression est-elle possible alors que le fichier est protégé ?

**Résultat attendu :** la question s'affiche, tu tapes `y`, puis Entrée :

```text
rm: remove write-protected regular file 'protege.txt'? y
```

En français : `rm : supprimer 'protege.txt' qui est protégé en écriture et est du type « fichier » ? y`

Ensuite, `ls protege.txt` répond `ls: cannot access 'protege.txt': No such file or directory`.

<details><summary>Indice</summary>

Supprimer un fichier, est-ce modifier le fichier lui-même, ou modifier la liste des noms du dossier qui le contient ?

</details>

<details><summary>Solution</summary>

```bash
echo important > protege.txt
chmod a-w protege.txt
rm protege.txt
```

Tape ensuite `y`, puis Entrée.

**Décomposition**

- `chmod a-w` : plus personne ne peut **modifier le contenu** du fichier.
- `rm` voit la protection et demande confirmation, par politesse.
- La suppression est permise parce qu'elle modifie le **dossier** `mix-1` (on retire un nom de sa liste), et que tu as `w` sur ce dossier. Les droits du fichier ne comptent pas.

**Erreur classique**

- Croire qu'un fichier en lecture seule est protégé contre l'effacement : `rm -f protege.txt` le supprime sans même poser la question. Pour protéger un fichier, il faut retirer `w` au **dossier** (ex 32).

</details>

### Ex 32 · P5 · Un dossier en lecture seule

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Lance ces commandes, mais **avant**, écris ta prédiction pour `touch`, `echo >>`, `rm` et `cat` : réussite ou refus ?

```bash
mkdir coffre
echo secret > coffre/a.txt
chmod a-w coffre
touch coffre/b.txt
echo modif >> coffre/a.txt
rm coffre/a.txt
cat coffre/a.txt
chmod u+w coffre
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
touch: cannot touch 'coffre/b.txt': Permission denied
rm: cannot remove 'coffre/a.txt': Permission denied
secret
modif
```

En français : @@FR@@

</details>

<details><summary>Indice</summary>

Parmi ces quatre actions, lesquelles changent la **liste des noms** du dossier, et lesquelles changent seulement le **contenu** d'un fichier ?

</details>

<details><summary>Solution</summary>

Le `chmod u+w` final a rendu le dossier modifiable. Pour le vérifier :

```bash
ls -ld coffre
```

**Décomposition**

- `touch coffre/b.txt` : créer un nom dans le dossier, refusé.
- `echo modif >> coffre/a.txt` : modifier le contenu d'un fichier existant, dont tu as `w`. Accepté, sans message.
- `rm coffre/a.txt` : retirer un nom du dossier, refusé.
- `cat` : `a.txt` est toujours là, avec la ligne ajoutée.

**Erreur classique**

- Penser que `chmod a-w` sur un dossier protège les fichiers qu'il contient : leur **contenu** reste modifiable. Seuls les créations, renommages et suppressions sont bloqués.

</details>

### Ex 33 · P5 · Une boîte aux lettres

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Crée un dossier `depot`. Les autres utilisateurs doivent pouvoir y **entrer** et ouvrir un fichier dont ils connaissent le nom, mais **ni lister** son contenu, **ni** y écrire. Toi, tu gardes tous les droits. Utilise l'octal, puis affiche les droits du dossier.

**Résultat attendu :** la date et l'heure seront les tiennes.

```text
drwx--x--x 2 maxime maxime 4096 Dec  2 13:24 depot
```

<details><summary>Indice</summary>

Sur un dossier, quelle lettre permet d'entrer sans pouvoir lister ? Combien vaut-elle seule ?

</details>

<details><summary>Solution</summary>

```bash
mkdir depot
chmod 711 depot
ls -ld depot
```

**Décomposition**

- `7` = `rwx` pour toi : lister, créer, traverser.
- `1` = `--x` pour le groupe et les autres : traverser seulement. C'est le comportement de `rep4` à l'ex 19, voulu cette fois.
- Usage réel : un dossier personnel dont on veut partager un seul sous-dossier, sans montrer le reste.

**Erreur classique**

- `chmod 744 depot` : `r` sans `x` permet de voir les noms, mais pas d'ouvrir les fichiers. C'est l'inverse de ce qu'on veut.

</details>

### Ex 34 · P5 · Tous les scripts prêts à tourner

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Rends exécutables, pour toi, **tous** les fichiers `.sh` du dossier `outils`, avec une seule commande `find`. Puis liste, triés, les fichiers d'`outils` que tu peux exécuter.

**Résultat attendu :**

```text
outils/nettoie.sh
outils/sauve.sh
```

<details><summary>Indice</summary>

Comment lancer le changement de droits sur chaque résultat de la recherche ? Et quel critère teste ensuite « je peux exécuter » ?

</details>

<details><summary>Solution</summary>

```bash
find outils -name '*.sh' -exec chmod u+x {} \;
find outils -type f -executable | sort
```

**Décomposition**

- Première ligne : `chmod u+x` sur chaque `.sh` trouvé. `sauve.sh` l'avait déjà depuis l'ex 10, ça ne change rien pour lui.
- `-executable` : vrai si **toi** tu peux exécuter le fichier.
- `-type f` : sans lui, le dossier `outils` lui-même apparaîtrait, puisque `x` sur un dossier veut dire « traversable ».

**Erreur classique**

- Oublier `\;` : ``find: missing argument to `-exec'``. Le point-virgule doit être protégé et séparé de `{}` par un espace.

</details>

### Ex 35 · P5 · Ce que tu ne peux plus lire

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Prépare un fichier illisible :

```bash
echo "ne pas lire" > verrou.txt
chmod 000 verrou.txt
```

Puis retrouve, dans tout `mix-1`, les **fichiers ordinaires** que tu ne peux pas lire.

**Résultat attendu :**

```text
./verrou.txt
```

<details><summary>Indice</summary>

Tu as déjà inversé un test d'accès à l'ex 25. Que faut-il ajouter pour écarter les liens cassés ?

</details>

<details><summary>Solution</summary>

```bash
find . -type f ! -readable
```

**Décomposition**

- `! -readable` : ce que **toi** tu ne peux pas lire.
- `-type f` : écarte les liens cassés, qui sont aussi « illisibles » (ex 25).
- Usage réel : après une copie ou une restauration, trouver les fichiers qu'un programme ne pourra pas ouvrir.

**Erreur classique**

- Lancer la même recherche avec `sudo` : `root` peut tout lire, et le résultat est vide. `-readable` dépend de **qui** lance `find`.

</details>

### Ex 36 · P5 · Réparer les droits d'un dossier importé

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Prépare un dossier abîmé, comme après une copie depuis une clé USB, où tout est en `777` :

```bash
cp -r projet/docs importe
chmod -R 777 importe
```

Remets des droits raisonnables avec **deux** commandes `find` : les dossiers en `755`, les fichiers en `644`. Puis affiche les droits du dossier `importe` et de `importe/guide.md`.

**Résultat attendu :** la date et l'heure seront les tiennes.

```text
drwxr-xr-x 2 maxime maxime 4096 Dec  2 13:24 importe
-rw-r--r-- 1 maxime maxime   52 Dec  2 13:24 importe/guide.md
```

<details><summary>Indice</summary>

Pourquoi faut-il traiter les dossiers et les fichiers séparément ? Quel critère sépare les deux ?

</details>

<details><summary>Solution</summary>

```bash
find importe -type d -exec chmod 755 {} \;
find importe -type f -exec chmod 644 {} \;
ls -ld importe importe/guide.md
```

**Décomposition**

- `-type d` puis `755` : les dossiers restent traversables et listables par tous, modifiables par toi seul.
- `-type f` puis `644` : les fichiers sont lisibles par tous, modifiables par toi seul, et **pas exécutables**.
- C'est la recette classique pour assainir une arborescence.

**Erreur classique**

- `chmod -R 644 importe` : les dossiers perdent `x`, plus personne ne peut les traverser, et `chmod` lui-même ne peut plus descendre :

```text
chmod: cannot access 'importe/guide.md': Permission denied
```

En français : `chmod: impossible d'accéder à 'importe/guide.md': Permission non accordée`. Répare avec `chmod -R u+rwx importe`, puis refais l'exercice.

</details>

### Ex 37 · P5 · Copie et masque : la règle exacte

**Dossier :** `~/entrainement/mix-1/labo`

**Consigne :** Avec un masque `077`, fais deux copies de `/etc/passwd` dans `labo` : `passwd_simple` avec une copie normale, `passwd_p` en conservant les droits. Affiche seulement les **10 premiers caractères** du format long des deux copies, puis remets ton masque à `022`.

**Résultat attendu :** la 1re ligne correspond à `passwd_p`, la 2e à `passwd_simple` (`ls` trie les noms).

```text
-rw-r--r--
-rw-------
```

<details><summary>Indice</summary>

Quel filtre découpe une ligne par **caractères** ? Et quelle option de copie conserve les droits ?

</details>

<details><summary>Solution</summary>

```bash
umask 077
cp /etc/passwd passwd_simple
cp -p /etc/passwd passwd_p
ls -l passwd_p passwd_simple | cut -c1-10
umask 022
```

**Décomposition**

- `/etc/passwd` est en `rw-r--r--`.
- Copie normale : les droits de l'original, **moins** ce que retire le masque. `077` retire tout au groupe et aux autres : `rw-------`.
- `cp -p` : recopie les droits tels quels, le masque n'intervient pas : `rw-r--r--`.
- `cut -c1-10` : garde les droits et masque la taille et la date, qui varient d'une machine à l'autre.

**Exactitude**

- Le corrigé du cours dit qu'« on applique les droits de l'umask sur le fichier nouvellement créé ». Plus précisément : la copie part des droits de l'**original**, et le masque en retire. Une copie d'un fichier en `600` reste en `600`, même avec un masque `022`.

**Erreur classique**

- Oublier `umask 022` à la fin : tous les fichiers que tu crées ensuite dans ce terminal sont en `rw-------`, et les résultats des exercices suivants changent.

</details>

### Ex 38 · P5 · Qui peut écrire chez toi ?

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Audit de sécurité : liste, triés, tous les fichiers et dossiers de `mix-1` que **les autres** utilisateurs peuvent modifier, sans compter les liens symboliques.

**Résultat attendu :**

```text
./labo/rep1
```

<details><summary>Rappel</summary>

**Rappel · tester des droits précis** (hors cours) — `-perm -o=w` est vrai si le droit `w` des autres est présent, quels que soient les autres droits. Le `-` devant veut dire « au moins ces droits-là ». `-perm 644` sans tiret exige les droits **exacts**.

Exemple d'une autre forme : `find ~ -type f -perm -u=x` liste tes fichiers exécutables par leur propriétaire.

</details>

<details><summary>Indice</summary>

Les liens symboliques ont toujours `rwxrwxrwx` : comment les écarter du résultat ?

</details>

<details><summary>Solution</summary>

```bash
find . -perm -o=w ! -type l | sort
```

**Décomposition**

- `-perm -o=w` : le droit d'écriture des autres est présent.
- `! -type l` : écarte les liens, dont les droits affichés ne servent à rien.
- Il reste `labo/rep1`, ouvert à tous à l'ex 17. À corriger avec `chmod o-w labo/rep1` si ce n'était pas voulu.

**Erreur classique**

- Oublier `! -type l` : chaque lien symbolique apparaît dans la liste, et l'audit est noyé de fausses alertes.

</details>

---

## Palier 5 — Dépassement · C. Chercher avec find comme un pro (ex 39 à 50)

Les critères qui servent vraiment (taille, âge, profondeur, exclusion, contenu) et les pièges qui font perdre une heure : arrondis, ordre des critères, `-o` mal groupé, suppression trop large.

### Ex 39 · P5 · Le fichier qui prend toute la place

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Trouve, dans tout `mix-1`, les fichiers ordinaires de **plus de 100 Ko**.

**Résultat attendu :**

```text
./projet/data.bin
```

<details><summary>Rappel</summary>

**Rappel · taille** — `-size n` compare la taille, avec une unité collée au nombre : `c` = octets, `k` = Kio (1 024 octets), `M` = Mio, `G` = Gio. Sans unité, `find` compte en blocs de 512 octets. `+n` = plus de, `-n` = moins de.

Exemple d'une autre forme : `find /var/log -size +10M` repère les journaux de plus de 10 Mio.

</details>

<details><summary>Indice</summary>

Quelle unité colle-t-on au nombre pour parler en Ko, et quel signe veut dire « plus de » ?

</details>

<details><summary>Solution</summary>

```bash
find . -type f -size +100k
```

**Décomposition**

- `-size +100k` : plus de 100 Kio. `data.bin` fait 150 000 octets, soit environ 147 Kio.
- `-type f` : la taille d'un dossier ne reflète pas ce qu'il contient, autant l'écarter.

**Erreur classique**

- Écrire `-size +100` sans unité : `find` compte alors en blocs de 512 octets, donc « plus de 51 200 octets ». Ici le résultat est le même par chance, mais avec `+10` on attraperait tous les fichiers de plus de 5 Ko.

</details>

### Ex 40 · P5 · Le piège des arrondis

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Lance ces commandes, mais **avant**, écris ta prédiction pour chacune. Indice de départ : tous les fichiers de `projet` font moins de 1 000 octets, sauf `data.bin`.

```bash
find projet -type f -size -1k
find projet -type f -size -2k | wc -l
find projet -type f -size -1024c | wc -l
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
projet/logs/vide.log
14
14
```

</details>

<details><summary>Indice</summary>

La recherche arrondit chaque taille **vers le haut** dans l'unité demandée. Un fichier de 59 octets, combien fait-il de Kio une fois arrondi ?

</details>

<details><summary>Solution</summary>

Pour le voir sur un fichier précis :

```bash
find projet/src -name config.ini -size 1k
```

**Décomposition**

- `-size -1k` : la taille arrondie au Kio supérieur doit être **inférieure à 1**, donc 0. Seul le fichier **vide** passe.
- `-size -2k` : arrondi inférieur à 2, donc au plus 1 Kio. Tous les petits fichiers passent.
- `-size -1024c` : en octets, il n'y a pas d'arrondi. Même résultat que la ligne précédente, mais sans surprise.
- `config.ini` (59 octets) compte pour exactement 1 Kio : la commande de la solution l'affiche.

**Exactitude**

- Le cours présente `-size -100k` comme « moins de 100k ». En réalité, c'est « au plus 99 Kio », à cause de l'arrondi. La différence devient énorme avec `-size -1M`, qui ne trouve **que les fichiers vides**.

**Erreur classique**

- Chercher les petits fichiers avec `-size -1M` et conclure qu'il n'y en a pas. Pour une limite exacte, compte en octets : `-size -1048576c`.

</details>

### Ex 41 · P5 · Plus de 3 jours, exactement 3 jours, moins de 3 jours

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Lance ces commandes, mais **avant**, écris ta prédiction pour les trois `find`. `j1`, `j3` et `j5` ont été modifiés il y a 30, 80 et 130 heures, soit environ 1 jour un quart, 3 jours un tiers et 5 jours et demi.

```bash
mkdir -p chrono
touch -d '30 hours ago' chrono/j1
touch -d '80 hours ago' chrono/j3
touch -d '130 hours ago' chrono/j5
find chrono -type f -mtime 3
find chrono -type f -mtime +3
find chrono -type f -mtime -3
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
chrono/j3
chrono/j5
chrono/j1
```

</details>

<details><summary>Indice</summary>

La recherche compte l'âge en jours **entiers**, en jetant ce qui dépasse. Un fichier de 3 jours un tiers a quel âge pour lui ?

</details>

<details><summary>Solution</summary>

Pour voir les trois d'un coup, triés par âge :

```bash
ls -lt chrono
```

**Décomposition**

- `-mtime 3` : âge entier égal à 3, donc entre 3 et 4 jours : `j3`.
- `-mtime +3` : âge entier **strictement** supérieur à 3, donc 4 jours ou plus : `j5`.
- `-mtime -3` : âge entier strictement inférieur à 3, donc moins de 3 jours pleins : `j1`.

**Exactitude**

- Le cours dit que `-mtime +n` veut dire « strictement supérieur à n jours ». C'est vrai sur l'âge **arrondi** : `-mtime +1` ne trouve que les fichiers de **2 jours ou plus**, pas ceux de 36 heures.

**Erreur classique**

- Nettoyer « ce qui a plus d'un jour » avec `-mtime +1` : un fichier vieux de 47 heures est épargné. Pour « plus de 24 heures », écris `-mtime +0`, ou `-mmin +1440`.

</details>

### Ex 42 · P5 · Ce qui a bougé dans la dernière heure

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Prépare trois fichiers d'âges différents :

```bash
mkdir -p chrono
touch -d '2 hours ago' chrono/matin.txt
touch -d '20 minutes ago' chrono/midi.txt
touch chrono/maintenant.txt
```

Puis liste, triés, les fichiers de `chrono` modifiés il y a **moins d'une heure**.

**Résultat attendu :**

```text
chrono/maintenant.txt
chrono/midi.txt
```

<details><summary>Indice</summary>

Le critère en jours est trop grossier ici. Quelle variante compte en minutes ?

</details>

<details><summary>Solution</summary>

```bash
find chrono -type f -mmin -60 | sort
```

**Décomposition**

- `-mmin -60` : modifié il y a moins de 60 minutes.
- `matin.txt` (2 heures) et les fichiers `j1`, `j3`, `j5` de l'ex 41 sont écartés.
- Usage réel : « qu'est-ce que je viens de casser ? » après une installation ou une modification de configuration.

**Erreur classique**

- `-mmin 60` sans signe : seulement les fichiers modifiés il y a **exactement** 60 minutes (à la minute près). Résultat presque toujours vide.

</details>

### Ex 43 · P5 · Seulement ce qui est à la racine

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Liste, triés, les fichiers ordinaires situés **directement** dans `mix-1`, sans descendre dans les sous-dossiers.

**Résultat attendu :**

```text
./nouveau.txt
./verrou.txt
```

<details><summary>Rappel</summary>

**Rappel · profondeur** — Le point de départ est au niveau 0, ce qu'il contient au niveau 1, et ainsi de suite. `-maxdepth n` interdit de descendre plus bas que `n` ; `-mindepth n` ignore ce qui est au-dessus de `n`. Ces deux options s'écrivent **juste après le chemin**, avant les autres critères.

Exemple d'une autre forme : `find /etc -mindepth 2 -maxdepth 2 -name '*.conf'` ne regarde que les sous-dossiers directs de `/etc`.

</details>

<details><summary>Indice</summary>

Quel niveau correspond à « dans `mix-1` mais pas plus bas » ? Et où place-t-on l'option de profondeur ?

</details>

<details><summary>Solution</summary>

```bash
find . -maxdepth 1 -type f | sort
```

**Décomposition**

- `-maxdepth 1` : le dossier courant (niveau 0) et son contenu direct (niveau 1).
- `-type f` : seulement les fichiers ; les dossiers comme `projet` ou `archives` sont au niveau 1 mais écartés.
- Il reste `nouveau.txt` (ex 30) et `verrou.txt` (ex 35).

**Erreur classique**

- Placer `-maxdepth` après `-type f` : le résultat est le même, mais `find` affiche d'abord un long avertissement :

```text
find: warning: you have specified the global option -maxdepth after the argument -type, but global options are not positional, i.e., -maxdepth affects tests specified before it as well as those specified after it.  Please specify global options before other arguments.
```

En français : `find: attention : vous avez spécifié l'option globale -maxdepth après l'argument -type mais la position des options globales n'est pas interchangeable, c-à-d que -maxdepth affecte les tests spécifiés avant lui ainsi que ceux spécifiés après lui. Veuillez spécifier les options globales avant les autres arguments.`

</details>

### Ex 44 · P5 · L'ordre des critères compte

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Lance ces commandes, mais **avant**, écris ta prédiction : les deux `find` affichent-ils la même chose ?

```bash
find projet/src -print -name '*.py' | sort
echo "---"
find projet/src -name '*.py' -print | sort
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
projet/src
projet/src/config.ini
projet/src/main.py
projet/src/utils.py
---
projet/src/main.py
projet/src/utils.py
```

</details>

<details><summary>Indice</summary>

Pour chaque fichier, les éléments sont évalués de gauche à droite. Si l'affichage vient en premier, qu'est-ce qui l'empêcherait de s'exécuter ?

</details>

<details><summary>Solution</summary>

Seule la seconde forme filtre avant d'afficher :

```bash
find projet/src -name '*.py' -print | sort
```

**Décomposition**

- Première forme : pour chaque objet, `-print` s'exécute **d'abord**, puis `-name` est testé trop tard. Tout s'affiche, y compris `projet/src` et `config.ini`.
- Seconde forme : `-name` filtre, et `-print` ne s'exécute que pour ce qui a passé le filtre.
- Sans action écrite, `find` ajoute `-print` à la fin : c'est pour ça qu'on l'omet d'habitude.

**Erreur classique**

- Le même piège avec une action dangereuse : `find projet -delete -name '*.tmp'` supprime **tout** `projet`, parce que `-delete` passe avant le filtre. Ne lance jamais cette ligne.

</details>

### Ex 45 · P5 · Le OU qui oublie la moitié

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Lance ces commandes, mais **avant**, écris ta prédiction : combien de lignes avant et après `---` ?

```bash
find projet/docs -name '*.md' -o -name '*.txt' -print | sort
echo "---"
find projet/docs \( -name '*.md' -o -name '*.txt' \) -print | sort
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
projet/docs/compte rendu.txt
projet/docs/notes.txt
---
projet/docs/.brouillon.md
projet/docs/compte rendu.txt
projet/docs/guide.md
projet/docs/notes.txt
```

</details>

<details><summary>Indice</summary>

Le ET (critères à la suite, ou une action) est plus prioritaire que le OU. À quel côté du `-o` s'attache `-print` dans la première commande ?

</details>

<details><summary>Solution</summary>

La première commande se lit comme `-name '*.md' -o ( -name '*.txt' -print )` :

```bash
find projet/docs \( -name '*.md' -o -name '*.txt' \) -print | sort
```

**Décomposition**

- Première commande : `-print` est collé au second critère. Les `.md` correspondent au premier critère, mais rien ne les affiche.
- Seconde commande : les parenthèses font du OU un bloc, et `-print` s'applique au bloc entier.
- Ce piège vient du cours lui-même : ses « faux positifs avec find » montrent le même mécanisme avec `-type`.

**Erreur classique**

- Le même oubli avec `-exec rm {} \;` ou `-delete` : seule une partie des fichiers est supprimée, et on croit le ménage fait.

</details>

### Ex 46 · P5 · Tout, sauf les copies

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Liste, triés, tous les fichiers `.md` de `mix-1`, **sauf** ceux qui se trouvent sous `archives` ou sous `importe`.

**Résultat attendu :**

```text
./labo/guide.md
./projet/docs/.brouillon.md
./projet/docs/guide.md
```

<details><summary>Rappel</summary>

**Rappel · filtrer sur le chemin** — `-path 'motif'` compare le **chemin complet** tel que `find` l'affiche, pas seulement le nom. Le motif doit donc commencer comme les chemins affichés, par exemple `./` si l'on part de `.`.

Exemple d'une autre forme : `find . -path '*/test/*'` liste tout ce qui se trouve dans un dossier nommé `test`, à n'importe quelle profondeur.

</details>

<details><summary>Indice</summary>

Comment s'écrit un chemin qui commence par `./archives/` suivi de n'importe quoi ? Et comment inverser ce critère, deux fois ?

</details>

<details><summary>Solution</summary>

```bash
find . -name '*.md' ! -path './archives/*' ! -path './importe/*' | sort
```

**Décomposition**

- `-name '*.md'` : les fichiers Markdown, cachés compris.
- `! -path './archives/*'` : tout ce qui n'est pas sous `archives`. Le lien cassé `raccourci.md` disparaît.
- `! -path './importe/*'` : idem pour la copie de l'ex 36.
- Usage réel : exclure `node_modules`, `.git` ou un dossier de sauvegarde d'une recherche dans un projet.

**Erreur classique**

- Écrire `! -path 'archives/*'` sans le `./` : aucun chemin affiché ne commence par `archives/`, l'exclusion ne retire rien.

</details>

### Ex 47 · P5 · Où traîne un mot de passe ?

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Liste les fichiers de `projet` qui contiennent le mot `password`, en n'affichant que leur **nom**, pas les lignes trouvées.

**Résultat attendu :**

```text
projet/src/config.ini
```

<details><summary>Rappel</summary>

**Rappel · lister les fichiers qui contiennent** (hors cours) — `grep -l motif f1 f2` affiche seulement le **nom** des fichiers qui contiennent le motif, une fois chacun, au lieu des lignes trouvées.

Exemple d'une autre forme : `grep -l TODO *.py` liste les scripts Python qui contiennent encore un `TODO`.

</details>

<details><summary>Indice</summary>

Une commande sait trouver les fichiers, une autre sait lire leur contenu. Quelle action de la première lance la seconde ?

</details>

<details><summary>Solution</summary>

```bash
find projet -type f -exec grep -l password {} \;
```

**Décomposition**

- `-type f` : `grep` ne lit pas les dossiers.
- `-exec grep -l password {} \;` : `grep` est lancé sur chaque fichier et n'affiche le nom que s'il trouve le mot.
- Usage réel : vérifier qu'aucun mot de passe n'est resté en clair avant de partager un projet.

**Erreur classique**

- Oublier `-l` : `grep` reçoit un seul fichier à la fois, il affiche donc la ligne trouvée **sans** le nom du fichier, `password=azerty123`, et on ne sait pas d'où elle vient.

**Pour aller plus loin**

- `grep -rl password projet` (hors cours) fait la même chose seul : `-r` parcourt les sous-dossiers.

</details>

### Ex 48 · P5 · Compter les lignes de code en une fois

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Affiche le nombre de lignes de chaque fichier `.py` de `projet` **et le total**, en lançant `wc` une seule fois pour tous les fichiers. Trie le résultat du plus petit au plus grand.

**Résultat attendu :**

```text
  2 projet/src/utils.py
  7 projet/src/main.py
  9 total
```

<details><summary>Rappel</summary>

**Rappel · une seule commande pour tous les résultats** (hors cours) — `-exec commande {} +` (un `+` au lieu de `\;`) lance la commande **une fois**, avec tous les chemins trouvés à la suite, au lieu d'une fois par chemin.

Exemple d'une autre forme : `find . -name '*.log' -exec ls -l {} +` affiche tous les journaux dans un seul `ls`.

</details>

<details><summary>Indice</summary>

Pour qu'un compteur affiche un total, combien de fichiers doit-il recevoir en même temps ?

</details>

<details><summary>Solution</summary>

```bash
find projet -name '*.py' -exec wc -l {} + | sort -n
```

**Décomposition**

- `-exec wc -l {} +` : `wc` reçoit les deux fichiers d'un coup, donc il ajoute une ligne `total`.
- `| sort -n` : tri numérique ; le total, le plus grand, finit en bas.

**Erreur classique**

- `-exec wc -l {} \;` : un `wc` par fichier, donc pas de ligne `total`.

</details>

### Ex 49 · P5 · Supprimer, mais avec confirmation

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Supprime `archives/copie_simple.log` à l'aide de `find`, en faisant **demander confirmation** avant la suppression. Réponds oui.

**Résultat attendu :** la question s'affiche, tu tapes `y`, puis Entrée :

```text
< rm ... archives/copie_simple.log > ?
```

<details><summary>Rappel</summary>

**Rappel · agir avec confirmation** — `-ok commande {} \;` s'écrit comme `-exec`, mais pose la question `< commande ... chemin > ?` avant chaque exécution. On répond `y` (oui) ou `n` (non), puis Entrée. La question passe par la sortie d'erreur : si tu la rediriges vers `/dev/null`, tu ne la vois plus.

Exemple d'une autre forme : `find . -name '*.bak' -ok rm {} \;` propose chaque `.bak` à la suppression.

</details>

<details><summary>Indice</summary>

Quelle action ressemble à `-exec` mais demande la permission ?

</details>

<details><summary>Solution</summary>

```bash
find archives -name copie_simple.log -ok rm {} \;
```

Tape ensuite : `y`, puis Entrée.

**Décomposition**

- `-name copie_simple.log` : un seul fichier ciblé.
- `-ok rm {} \;` : affiche la commande qui va être lancée et attend ta réponse.
- `y` : la suppression a lieu. Toute autre réponse l'annule.

**Exactitude**

- Le cours dit que la réponse se fait par « Y pour oui ou N pour non ». En réalité, `find` accepte toute réponse qui **commence** par `y` ou `Y` (et `o` en français), et tout le reste vaut non.

**Erreur classique**

- Ajouter `2>/dev/null` pour « faire propre » : la question disparaît, mais `find` attend toujours ta réponse. Le terminal semble bloqué. `Ctrl+C` pour sortir.

</details>

### Ex 50 · P5 · Faire le ménage sans se tromper

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Supprime les fichiers `.log` **vides** de `projet`, en deux temps : affiche d'abord ce qui sera supprimé, puis supprime avec `find` lui-même, sans `rm`. Termine en listant `projet/logs`.

**Résultat attendu :**

```text
projet/logs/vide.log
app.log  app.log.1  erreurs.log
```

<details><summary>Rappel</summary>

**Rappel · supprimer avec find** — `-delete` supprime chaque résultat, sans confirmation. Il ne supprime un dossier que s'il est vide. Comme toute action, il s'applique à ce qui a passé les critères placés **avant** lui.

Exemple d'une autre forme : `find /tmp/essai -type d -empty -delete` supprime les dossiers vides d'un dossier de test.

</details>

<details><summary>Indice</summary>

Quelle est la même commande, une fois sans action (pour voir), une fois avec l'action de suppression placée en dernier ?

</details>

<details><summary>Solution</summary>

```bash
find projet -type f -name '*.log' -empty
find projet -type f -name '*.log' -empty -delete
ls projet/logs
```

**Décomposition**

- Première ligne : la **répétition générale**. Elle affiche ce que la seconde va supprimer.
- Seconde ligne : exactement les mêmes critères, plus `-delete` **à la fin**.
- `ls` : `vide.log` a disparu.

**Exactitude**

- Le cours dit que `-delete` « fonctionne de manière récursive ». Plus précisément : comme tout `find`, il parcourt les sous-dossiers, mais il ne supprime **que** ce qui correspond aux critères, et jamais un dossier non vide.

**Erreur classique**

- Mettre `-delete` avant les critères, `find projet -delete -name '*.log'` : tout `projet` est supprimé (ex 44). Ne lance jamais cette ligne. La seule protection, c'est d'écrire `-delete` en dernier, après avoir vérifié la liste.

</details>

---

## Palier 5 — Dépassement · D. Chercher avec locate (ex 51 à 55)

`locate` répond instantanément parce qu'il interroge une base au lieu de parcourir le disque. Tout l'enjeu : savoir ce que cette base voit, et ce qu'elle ne voit pas.

### Ex 51 · P5 · Tous les fichiers d'un nom exact, instantanément

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Mets à jour la base de `locate`, puis affiche les chemins complets de tous les fichiers nommés **exactement** `guide.md`, et pas `mon_guide.md` ni `guide.md.bak`.

**Résultat attendu :** la mise à jour demande ton mot de passe, et peut prendre une minute la première fois. Puis ces trois lignes (si d'autres lignes apparaissent hors de `mix-1`, ce sont des fichiers du système qui portent le même nom) :

```text
@@OUT@@
```

<details><summary>Rappel</summary>

**Rappel · `locate`** — `locate motif` cherche dans une **base de données** de tous les chemins du système, mise à jour une fois par jour, ou à la main par la commande `updatedb`, à lancer en administrateur. Sans métacaractère, le motif est cherché **n'importe où** dans le chemin complet. `-b` limite la recherche au dernier élément du chemin (le nom). Dès que le motif contient un métacaractère (`*`, `?`, `[ ]`), `locate` ne rajoute plus rien autour : le motif doit alors correspondre au nom entier.

Exemple d'une autre forme : `locate -b 'rapport*'` trouve les fichiers dont le nom **commence** par `rapport`.

</details>

<details><summary>Indice</summary>

Le cours donne une astuce pour forcer un nom exact : mettre un métacaractère qui ne change rien. Lequel, autour de la première lettre ?

</details>

<details><summary>Solution</summary>

```bash
sudo updatedb
locate -b '[g]uide.md'
```

**Décomposition**

- `sudo updatedb` : reconstruit la base. Sans ça, les fichiers créés aujourd'hui sont invisibles (ex 52).
- `-b` : on compare seulement le nom, pas les dossiers du chemin.
- `'[g]uide.md'` : `[g]` veut dire « un caractère parmi `g` », donc juste `g`. Mais c'est un métacaractère : `locate` n'ajoute plus d'étoiles, et le nom doit être exactement `guide.md`.
- Les trois copies apparaissent : l'originale, celle de l'ex 18 et celle de l'ex 36.

**Erreur classique**

- `locate guide.md` : sans métacaractère, `locate` cherche `*guide.md*` dans tout le chemin. Il trouve aussi `mon_guide.md`, `guide.md.bak` et tout fichier rangé dans un dossier `guide.md`.
- `locate: command not found` : le paquet `plocate` n'est pas installé (bloc 2).

</details>

### Ex 52 · P5 · La base ne voit pas les nouveaux fichiers

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Lance ces commandes, mais **avant**, écris ta prédiction pour les deux `locate`. `$?` contient le code de retour de la commande précédente : 0 si elle a trouvé quelque chose.

```bash
touch tout_neuf.md
locate -b '[t]out_neuf.md'
echo "code de retour : $?"
sudo updatedb
locate -b '[t]out_neuf.md'
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
@@OUT@@
```

</details>

<details><summary>Indice</summary>

Quand la base a-t-elle été construite pour la dernière fois, et le fichier existait-il à ce moment-là ?

</details>

<details><summary>Solution</summary>

`find` ne dépend d'aucune base : il voit le fichier tout de suite.

```bash
find . -name tout_neuf.md
```

**Décomposition**

- Premier `locate` : la base date de l'ex 51, le fichier n'y est pas. Rien ne s'affiche, et le code de retour vaut 1.
- `sudo updatedb` : la base est reconstruite.
- Second `locate` : le fichier apparaît.

**Exactitude**

- Le cours dit que la base est actualisée quotidiennement. Sous WSL, la tâche quotidienne ne tourne que si Ubuntu est allumé au bon moment, ce qui arrive rarement : fais `sudo updatedb` toi-même avant de compter sur `locate`.

**Erreur classique**

- Conclure qu'un fichier n'existe pas parce que `locate` ne le trouve pas. Vérifie avec `find` avant de le recréer ou de chercher ailleurs.

</details>

### Ex 53 · P5 · Combien de fichiers passwd sur le système ?

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Sans afficher la liste, compte avec `locate` les fichiers de tout le système dont le nom est **exactement** `passwd`.

**Résultat attendu :** un seul nombre, qui dépend de ta machine (souvent entre 3 et 6 sous Ubuntu WSL). Pour comparer, `locate -b '[p]asswd'` affiche la liste correspondante.

```text
4
```

<details><summary>Rappel</summary>

**Rappel · compter** — `locate -c` affiche le **nombre** de résultats au lieu de la liste.

Exemple d'une autre forme : `locate -c .pdf` compte tous les chemins qui contiennent `.pdf`.

</details>

<details><summary>Indice</summary>

Tu as déjà l'astuce du nom exact (ex 51). Quelle option remplace la liste par un compte ?

</details>

<details><summary>Solution</summary>

```bash
locate -c -b '[p]asswd'
```

**Décomposition**

- `-c` : compte au lieu d'afficher.
- `-b '[p]asswd'` : seulement les noms exactement égaux à `passwd`. On trouve en général `/etc/passwd`, la commande `/usr/bin/passwd`, et des fichiers de configuration ou de documentation du même nom.

**Erreur classique**

- `locate -c passwd` : compte tout chemin qui contient `passwd`, y compris `/etc/passwd-`, `chpasswd`, `gpasswd`. Le nombre est bien plus grand.

</details>

### Ex 54 · P5 · Quelle que soit la casse

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Avec `locate`, retrouve tous les fichiers dont le chemin contient `vacances`, écrit en minuscules ou en majuscules.

**Résultat attendu :**

```text
@@OUT@@
```

<details><summary>Rappel</summary>

**Rappel · casse** — `locate -i motif` ignore la différence entre majuscules et minuscules, comme `-iname` pour `find`.

Exemple d'une autre forme : `locate -i -c readme` compte les chemins qui contiennent `README`, `Readme` ou `readme`.

</details>

<details><summary>Indice</summary>

Le nom réel s'écrit `vacances.JPG`. Quelle option rend la recherche insensible à la casse ?

</details>

<details><summary>Solution</summary>

```bash
locate -i vacances
```

**Décomposition**

- `-i` : `vacances`, `Vacances` et `VACANCES` sont équivalents.
- Sans métacaractère, `locate` cherche le motif n'importe où dans le chemin : un dossier nommé `Vacances` sortirait aussi, avec tout son contenu.

**Erreur classique**

- Chercher `.jpg` pour trouver les photos : `vacances.JPG` n'apparaît pas sans `-i`.

</details>

### Ex 55 · P5 · Le dossier que la base ignore

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Lance ces commandes, mais **avant**, écris ta prédiction pour `locate` et pour `find`.

```bash
echo test > /tmp/maxime_test.txt
sudo updatedb
locate maxime_test.txt
echo "code de retour : $?"
find /tmp -name maxime_test.txt 2>/dev/null
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
@@OUT@@
```

</details>

<details><summary>Indice</summary>

La base vient d'être reconstruite, et pourtant la recherche instantanée ne trouve rien. La reconstruction parcourt-elle vraiment **tous** les dossiers ?

</details>

<details><summary>Solution</summary>

La liste des chemins exclus de la base est dans un fichier de configuration :

```bash
grep PRUNEPATHS /etc/updatedb.conf
```

**Décomposition**

- `/tmp` fait partie des chemins **exclus** (`PRUNEPATHS`) : son contenu change sans arrêt et n'a pas sa place dans la base.
- `locate` ne trouve donc rien, code de retour 1, même juste après `updatedb`.
- `find` parcourt le disque pour de vrai et trouve le fichier.

**Exactitude**

- Le cours présente `updatedb` comme une mise à jour de « la base » sans préciser qu'elle exclut des dossiers. En réalité, `/tmp`, `/media` (les clés USB) et quelques autres sont ignorés, comme les dossiers que tu n'as pas le droit de lire.

**Erreur classique**

- Chercher avec `locate` un fichier téléchargé ou extrait dans `/tmp` : il ne sera jamais trouvé. Pour `/tmp`, utilise `find`.

</details>

---

## Palier 5 — Dépassement · E. Situations complètes (ex 56 à 60)

Des besoins réels, qui demandent de choisir et de combiner les bons outils.

### Ex 56 · P5 · Qu'ai-je modifié depuis ma dernière sauvegarde ?

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Prépare la situation : un fichier repère posé au moment d'une « sauvegarde », puis deux modifications après.

```bash
touch repere
sleep 1
echo "nouvelle idee" >> projet/docs/notes.txt
echo "print('fin')" >> projet/src/main.py
```

Liste, triés, les fichiers de `projet` modifiés **après** le fichier `repere`.

**Résultat attendu :**

```text
projet/docs/notes.txt
projet/src/main.py
```

<details><summary>Rappel</summary>

**Rappel · plus récent que** (hors cours) — `-newer ref` est vrai si l'objet a été modifié **après** le fichier `ref`. On pose un fichier repère avec `touch` au moment qui compte, et `-newer` s'en sert comme d'une horloge.

Exemple d'une autre forme : `find /etc -newer /etc/hostname` liste ce qui a changé dans `/etc` depuis la dernière modification de `/etc/hostname`.

</details>

<details><summary>Indice</summary>

Les critères en jours ou en minutes dépendent de l'heure qu'il est. Quel critère compare plutôt à la date d'un **autre fichier** ?

</details>

<details><summary>Solution</summary>

```bash
find projet -type f -newer repere | sort
```

**Décomposition**

- `-newer repere` : modifié après `repere`, c'est-à-dire après la « sauvegarde ».
- `-type f` : seulement les fichiers.
- Usage réel : préparer une sauvegarde **incrémentale**, qui ne copie que ce qui a changé (fiche mix-4, avec `tar`).

**Erreur classique**

- Oublier le `touch repere` **avant** de travailler : le repère est plus récent que tes modifications, et le résultat est vide.

</details>

### Ex 57 · P5 · Les trois plus gros fichiers

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Affiche les **trois plus gros** fichiers de `projet`, du plus gros au plus petit, avec leur taille en octets.

**Résultat attendu :**

```text
150000 projet/data.bin
    97 projet/src/main.py
    95 projet/docs/notes.txt
```

<details><summary>Indice</summary>

Le compteur sait compter les octets de plusieurs fichiers d'un coup, avec un total. Une fois trié en décroissant, à quelle ligne se trouve ce total, et comment le sauter ?

</details>

<details><summary>Solution</summary>

```bash
find projet -type f -exec wc -c {} + | sort -rn | head -n 4 | tail -n 3
```

**Décomposition**

- `-exec wc -c {} +` : la taille en octets de chaque fichier, plus une ligne `total`.
- `sort -rn` : du plus grand au plus petit. Le total, plus grand que tout, arrive en premier.
- `head -n 4 | tail -n 3` : garde les lignes 2 à 4, donc saute le total.

**Erreur classique**

- `| head -n 3` seul : la première ligne est le **total**, pas un fichier, et le troisième plus gros fichier manque.

</details>

### Ex 58 · P5 · Un état des lieux dans un fichier

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Crée le fichier `inventaire.txt` contenant exactement trois lignes, avec les nombres de fichiers ordinaires, de dossiers et de liens symboliques de `projet` (le dossier `projet` lui-même compte comme un dossier). Affiche-le ensuite.

**Résultat attendu :**

- À l'écran, puis dans `inventaire.txt` :

```text
fichiers : 14
dossiers : 5
liens : 2
```

<details><summary>Rappel</summary>

**Rappel · insérer le résultat d'une commande** — `$(commande)` est remplacé par ce que la commande affiche. On peut le placer dans un texte entre guillemets doubles. C'est la substitution de commande du cours de programmation Bash.

Exemple d'une autre forme : `echo "Nous sommes le $(date +%d/%m)"`.

</details>

<details><summary>Indice</summary>

Comment compter les lignes d'une liste de résultats, et comment placer ce nombre au milieu d'un texte ? Quelle redirection crée le fichier, laquelle ajoute ?

</details>

<details><summary>Solution</summary>

```bash
echo "fichiers : $(find projet -type f | wc -l)" > inventaire.txt
echo "dossiers : $(find projet -type d | wc -l)" >> inventaire.txt
echo "liens : $(find projet -type l | wc -l)" >> inventaire.txt
cat inventaire.txt
```

**Décomposition**

- `find projet -type f | wc -l` : une ligne par fichier, donc le nombre de fichiers.
- `$( )` : le nombre est inséré dans le texte de `echo`.
- `>` pour la 1re ligne (crée ou vide le fichier), `>>` pour les suivantes (ajoutent).

**Erreur classique**

- Utiliser `>` sur les trois lignes : chaque `echo` écrase le précédent, et le fichier ne contient que la ligne `liens`.

</details>

### Ex 59 · P5 · Retrouver un fichier d'après des souvenirs vagues

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Prépare les âges :

```bash
touch -d '5 days ago' "projet/docs/compte rendu.txt"
```

Tu cherches un fichier texte (`.txt` ou `.md`) de `projet`, modifié il y a **moins de 2 jours**, qui contient le mot `reunion`. Affiche seulement son nom, avec une seule commande `find`.

**Résultat attendu :**

```text
projet/docs/notes.txt
```

<details><summary>Indice</summary>

Trois filtres (nom, âge, contenu) : lesquels sont des critères de recherche, et lequel demande de lancer une autre commande sur chaque candidat ? Attention au OU des extensions.

</details>

<details><summary>Solution</summary>

```bash
find projet -type f \( -name '*.txt' -o -name '*.md' \) -mtime -2 -exec grep -l reunion {} \;
```

**Décomposition**

- `\( -name '*.txt' -o -name '*.md' \)` : le OU groupé (ex 21 et 45).
- `-mtime -2` : modifié il y a moins de 2 jours ; `compte rendu.txt`, qui contient aussi `reunion`, a 5 jours et sort de la course.
- `-exec grep -l reunion {} \;` : le dernier filtre, sur le contenu. Placé en dernier, `grep` ne lit que les fichiers qui ont déjà passé les autres critères : c'est plus rapide.

**Erreur classique**

- Oublier les parenthèses : `-mtime` et `-exec` ne s'appliquent plus qu'aux `.md`, et les `.txt` passent sans aucun filtre d'âge ni de contenu.

</details>

### Ex 60 · P5 · La rotation des journaux, version propre

**Dossier :** `~/entrainement/mix-1`

**Consigne :** Prépare les âges des journaux :

```bash
touch -d '3 days ago' projet/logs/app.log
touch -d '15 days ago' projet/logs/app.log.1
```

En **une seule ligne de commande**, écris dans `supprimes.txt` la liste triée des journaux (nom contenant `.log`) de `projet` et d'`archives` modifiés il y a plus de 10 jours, **tout en l'affichant** à l'écran. Puis supprime ces journaux avec `find`, et vérifie qu'il n'en reste aucun.

**Résultat attendu :**

- À l'écran :

```text
archives/app.log.2
archives/copie_p.log
projet/logs/app.log.1
0
```

- Contenu de `supprimes.txt` :

```text
archives/app.log.2
archives/copie_p.log
projet/logs/app.log.1
```

<details><summary>Indice</summary>

Quel outil des flux écrit dans un fichier tout en laissant passer la suite à l'écran ? Et une recherche accepte-t-elle plusieurs points de départ ?

</details>

<details><summary>Solution</summary>

```bash
find projet archives -name '*.log*' -mtime +10 | sort | tee supprimes.txt
find projet archives -name '*.log*' -mtime +10 -delete
find projet archives -name '*.log*' -mtime +10 | wc -l
```

**Décomposition**

- `find projet archives` : deux points de départ dans la même commande.
- `| sort | tee supprimes.txt` : la liste triée va à la fois dans le fichier et à l'écran. C'est la trace de ce qui va disparaître.
- Deuxième ligne : mêmes critères, `-delete` en dernier.
- Troisième ligne : la vérification, `0`.
- Usage réel : c'est ce que fait un outil de rotation des journaux, en gardant une trace de ses suppressions.

**Erreur classique**

- Écrire `tee` avant `sort` : le fichier contient la liste dans l'ordre de `find`, différent de celui de l'écran.

</details>

---

## Mémo de la fiche

```text
ls -la / ls -ld dossier          → tout voir / voir le dossier lui-même
cp -p / cp -i / mv -i            → copier en gardant date et droits / sans écraser
ln -s cible nom                  → lien symbolique, chemin relatif au dossier du lien
chmod u=rwx,g=rx,o= f / chmod 750 f → droits exacts, en symbolique ou en octal
umask 027                        → ce que perdent les fichiers et dossiers créés ensuite
find d -type f -iname 'motif'    → chercher par type et par nom, sans la casse
find d -mtime +7 -size +1M       → par âge (jours entiers) et par taille (arrondie)
find d \( A -o B \) ! -path 'x/*' → OU groupé, et exclusion d'un chemin
find d critères -exec cmd {} \;  → agir sur chaque résultat (-ok demande, -delete en dernier)
sudo updatedb ; locate -b '[n]om' → recherche instantanée, dans une base à mettre à jour
```

## Je sais faire

- [ ] lire une ligne de `ls -l` et dire qui peut lire, modifier, exécuter ;
- [ ] copier sans écraser et en gardant les dates, renommer un nom avec espace ou tiret ;
- [ ] créer un lien symbolique qui ne casse pas, et retrouver les liens cassés ;
- [ ] régler des droits en symbolique et en octal, et prévoir l'effet du masque ;
- [ ] expliquer la différence entre `r`, `w` et `x` sur un dossier ;
- [ ] chercher par nom, type, âge, taille, profondeur et contenu avec `find`, en évitant les pièges d'arrondi, d'ordre et de OU ;
- [ ] agir sur des résultats de `find` (`-exec`, `-ok`, `-delete`) après avoir vérifié la liste ;
- [ ] utiliser `locate` en sachant quand sa base ment.

*Après la fiche, réponds : « suite », « encore », « plus facile », « plus dur », ou « bloqué ex N : ma commande → ce que j'obtiens ».*
