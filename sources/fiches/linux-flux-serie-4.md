# Linux · Flux et filtres — Série 4 (+40 %) : Rechercher avec grep

**Notions couvertes :** `grep` et ses options `-i`, `-v`, `-n`, `-c`, sur des fichiers et sur les sorties de `ps -ef`, `ip a`, `ip r` et le fichier `/etc/passwd`. En révision : redirections, tubes, `head`, `tail`, `tee`, `cut`, `sort`. Hors cours, expliqués quand ils apparaissent : `-w` (ex 22), `-o` (ex 23), les crochets `[ ]` dans un motif (ex 25), `-A` (ex 30).

**Difficulté +40 % :** chaque palier compte pour son niveau (P1 = 1, P2 = 2, P3 = 3, P5 = 4). La répartition normale d'une série 1 à 4 (P1 ×10, P2 ×10, P3 ×8, P5 ×2) fait en moyenne 2,07 ; celle-ci fait 2,90, soit +40 %.

**Paliers :** P1 Échauffement ×5 · P2 Assemblage ×2 · P3 Niveau cours ×14 · P5 Dépassement ×9. Un P1 par notion nouvelle (`grep`, puis ses quatre options).

**Durée estimée :** préparation 10 min, exercices 1 h 30 à 1 h 45.

**Vérifié sur :** Ubuntu 24.04 (GNU grep 3.11, GNU coreutils 9.4, bash 5.2), compte non-root `maxime`, système en anglais (`C.UTF-8` et `en_US.UTF-8`) puis en français (`fr_FR.UTF-8`), pour tous les exercices sur `serveur.log` et `contacts.txt`. Les sources système (`ps -ef`, `ip a`, `ip r`, `/etc/passwd`) ont été testées sur une machine qui n'est pas un Ubuntu sous WSL : pour elles, la fiche donne la forme attendue sous WSL, pas une sortie exacte.

**Plan :** Mode d'emploi · 0. Préparation · Palier 1 (ex 1 à 5) · Palier 2 (ex 6 et 7) · Palier 3 (ex 8 à 21) · Palier 5 (ex 22 à 30) · Mémo · Je sais faire

---

## Mode d'emploi

- **Préparation (section 0) :** tu **copies-colles** 4 blocs gris, numérotés Bloc 1 à Bloc 4, dans l'ordre, sans rien modifier.
- **Exercices :** tu **tapes toi-même** tes commandes. Pour chaque exercice :
  1. lis la **Consigne** ;
  2. cherche la commande et lance-la ;
  3. compare avec le **Résultat attendu**. Il montre ce qui doit apparaître à l'écran et dans les fichiers, jamais la commande.
- **Si tu bloques,** ouvre les aides repliées, dans l'ordre :
  1. **Rappel**, quand il existe : la syntaxe d'une notion nouvelle ;
  2. **Indice** : une question qui oriente ;
  3. **Solution** : la commande, son explication morceau par morceau, et l'erreur classique.
- **Exercice de prédiction (27) :** écris d'abord ta prédiction. Le résultat attendu est replié pour ne pas te la souffler.
- **Messages d'erreur :** ils sont donnés en anglais dans le bloc gris, avec la version française juste en dessous. Ton système affiche l'une ou l'autre selon sa langue (bloc 2).
- **Sources système :** `ps -ef`, `ip a`, `ip r` et `/etc/passwd` décrivent **ta** machine. Leur résultat attendu donne une forme (le nombre de lignes, les mots qu'on doit y voir), et une commande de contrôle qui affiche la sortie complète pour comparer.
- **Couleurs :** dans ton terminal, `grep` colore en rouge le motif trouvé. C'est normal, et le texte est le même que dans la fiche.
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
mkdir -p ~/entrainement/flux/serie-4 && cd ~/entrainement/flux/serie-4
pwd
```

Tu dois voir :

```text
/home/maxime/entrainement/flux/serie-4
```

⚠️ Chaque nouveau terminal démarre dans ton dossier personnel `~`. Refais `cd ~/entrainement/flux/serie-4` à chaque fois. Si une commande répond `No such file or directory` à propos d'un fichier de données, c'est presque toujours ça.

### 0.4 Bloc 2 — vérifier les outils et le système

Copie-colle ce bloc, puis Entrée :

```bash
for o in grep cut sort ip less; do command -v $o >/dev/null && echo "$o OK" || echo "$o MANQUANT"; done
echo "LANG=$LANG"
ls --version
```

Tu dois voir ceci, suivi de quelques lignes de copyright de `ls --version`, à ignorer :

```text
grep OK
cut OK
sort OK
ip OK
less OK
LANG=C.UTF-8
ls (GNU coreutils) 9.4
```

- **Si `ip` ou `less` est `MANQUANT` :** tape `sudo apt update && sudo apt install -y iproute2 less`. Ton mot de passe Linux est demandé, et rien ne s'affiche pendant que tu le tapes : c'est normal. `ip` fait partie du paquet `iproute2` ; **il est indispensable** aux ex 6, 19, 20 et 26. `grep`, `cut` et `sort` sont toujours présents.
- **Langue :** `LANG=C.UTF-8`, ou une valeur qui commence par `en_`, donne des messages en anglais (cas habituel sous WSL) ; `LANG=fr_FR.UTF-8` donne des messages en français.
- **Version, d'après la 1re ligne de `ls --version` :**
  - `GNU coreutils 9.4` : Ubuntu 24.04, tout est identique à cette fiche ;
  - `GNU coreutils 8.32` : Ubuntu 22.04, identique, sauf qu'en français les messages disent « de ce **type** » au lieu de « de ce **nom** » ;
  - `uutils coreutils` : Ubuntu 26.04 (outils réécrits en Rust ; `grep` reste celui de GNU). Mêmes commandes et mêmes contenus de fichiers, mais les messages et les alignements peuvent différer. Je n'ai pas pu tester cette version.

### 0.5 Bloc 3 — créer les fichiers de données

Ce bloc est long : vérifie que ta sélection va jusqu'au **dernier** `EOF`. Copie-colle-le, puis Entrée.

```bash
cd ~/entrainement/flux/serie-4
cat > serveur.log << 'EOF'
08:00 info demarrage du serveur web
08:02 info ecoute sur le port 80
08:05 alerte port 8080 deja utilise
08:10 info transport des journaux vers la sauvegarde
08:15 erreur connexion base refusee
08:20 info rapport quotidien genere
08:25 erreur disque plein sur /var
08:30 info export des donnees termine
08:35 alerte memoire a 90
08:40 erreur port 443 et port 444 fermes
08:45 info redemarrage planifie
08:50 info arret du serveur web
EOF
cat > contacts.txt << 'EOF'
nom;prenom;ville;service
Durand;Nancy;Metz;compta
Petit;Paul;Nancy;rh
Leroy;Anne;NANCY;compta
Moreau;Luc;Reims;informatique
Garnier;Julie;Lyon;rh
Roux;Eva;nancy;informatique
Ferhat;Lina;Paris;compta
Fabre;Lea;Nancy;direction
Simon;Marc;Nancy;rh
EOF
```

Tu dois voir : le terminal réaffiche les lignes collées (parfois avec `> ` devant), puis l'invite revient, **sans aucun message**. C'est normal : ce bloc crée des fichiers, il n'affiche rien.

Ce que contiennent ces fichiers :

- `serveur.log` : le journal d'un serveur web, **12 lignes**, « heure type message » séparés par des espaces. Les types sont `info`, `alerte` et `erreur`. Attention : le mot `port` se cache aussi dans `transport`, `rapport` et `export`.
- `contacts.txt` : un annuaire, une **ligne d'en-tête** puis 9 contacts, champs `nom;prenom;ville;service` séparés par `;`. Il mélange volontairement majuscules et minuscules (`Nancy`, `NANCY`, `nancy`). Attention : `Nancy` est à la fois une ville **et** un prénom, et `rh` se cache dans le nom `Ferhat`.

Ne crée jamais ces fichiers avec un éditeur Windows (Bloc-notes, VS Code côté Windows) : il ajoute des fins de ligne Windows (CRLF) qui faussent `grep`.

Ces noms ne doivent **pas** exister, ils servent à provoquer des erreurs : `fantome.txt` et `fantome.log`.

### 0.6 Bloc 4 — vérifier que tout est en place

Copie-colle ce bloc, puis Entrée :

```bash
ls -l
head -n 3 contacts.txt
```

Tu dois voir ceci. La date et l'heure seront différentes chez toi, et les droits peuvent s'afficher `-rw-rw-r--` au lieu de `-rw-r--r--` :

```text
total 8
-rw-r--r-- 1 maxime maxime 245 Nov  4 16:31 contacts.txt
-rw-r--r-- 1 maxime maxime 434 Nov  4 16:31 serveur.log
nom;prenom;ville;service
Durand;Nancy;Metz;compta
Petit;Paul;Nancy;rh
```

- Ce qui compte, ce sont les **tailles** : `245` pour `contacts.txt` et `434` pour `serveur.log`.
- Une taille différente veut dire que le collage a été abîmé ou fait depuis Windows : recolle le bloc 3, il réécrit les fichiers.
- Si un fichier de données est abîmé pendant la série, recolle simplement le bloc 3, puis Entrée.

---

## Palier 1 — Échauffement (ex 1 à 5)

Une notion nouvelle par exercice, une seule commande à trouver. Sa syntaxe est dans le **Rappel** replié de l'exercice : ne l'ouvre que si tu en as besoin.

### Ex 1 · P1 · grep

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** Affiche les lignes de `serveur.log` qui contiennent le mot `erreur`.

**Résultat attendu :**

```text
08:15 erreur connexion base refusee
08:25 erreur disque plein sur /var
08:40 erreur port 443 et port 444 fermes
```

<details><summary>Rappel</summary>

**Rappel · `grep`** — `grep motif f` affiche les lignes de `f` qui contiennent `motif`. Il travaille ligne par ligne, il est **sensible à la casse** (`a` n'est pas `A`), et il trouve le motif même à l'intérieur d'un mot plus long. Un motif qui contient des espaces s'écrit entre guillemets. Sans nom de fichier, `grep` lit son entrée standard, donc un tube.

Exemple d'une autre forme : `ls | grep txt` ne garde que les noms qui contiennent `txt`.

</details>

<details><summary>Indice</summary>

Dans quel ordre écrit-on le motif cherché et le nom du fichier ?

</details>

<details><summary>Solution</summary>

```bash
grep erreur serveur.log
```

**Décomposition**

- `grep` : cherche ligne par ligne.
- `erreur` : le motif.
- `serveur.log` : le fichier où chercher. Les lignes trouvées s'affichent en entier, dans l'ordre du fichier.

**Erreur classique**

- Inverser : `grep serveur.log erreur`. `grep` cherche alors le motif `serveur.log` dans un fichier nommé `erreur`, qui n'existe pas : `grep: erreur: No such file or directory`.
  En français : `grep: erreur: Aucun fichier ou dossier de ce nom`

</details>

### Ex 2 · P1 · grep -i

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** Affiche les lignes de `contacts.txt` qui contiennent `nancy`, **quelle que soit la casse** (`Nancy`, `NANCY`, `nancy`).

**Résultat attendu :**

```text
Durand;Nancy;Metz;compta
Petit;Paul;Nancy;rh
Leroy;Anne;NANCY;compta
Roux;Eva;nancy;informatique
Fabre;Lea;Nancy;direction
Simon;Marc;Nancy;rh
```

<details><summary>Rappel</summary>

**Rappel · `-i`** — `grep -i motif f` ignore la casse : majuscules et minuscules sont traitées pareil (*ignore case*).

</details>

<details><summary>Indice</summary>

Sans option, combien de ces 6 lignes une recherche de `nancy` en minuscules trouve-t-elle ? Quelle option change ça ?

</details>

<details><summary>Solution</summary>

```bash
grep -i nancy contacts.txt
```

**Décomposition**

- `-i` : `nancy` trouve aussi `Nancy` et `NANCY`.
- 6 lignes : 5 contacts **habitent** à Nancy, et `Durand` s'appelle **Nancy** (son prénom). `grep` cherche dans toute la ligne, il ne sait pas ce qu'est une colonne (ex 12).

**Erreur classique**

- Sans `-i` : `grep nancy contacts.txt` ne trouve qu'une ligne, `Roux;Eva;nancy;informatique`.

</details>

### Ex 3 · P1 · grep -v

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** Affiche les lignes de `serveur.log` qui **ne** contiennent **pas** `info`.

**Résultat attendu :**

```text
08:05 alerte port 8080 deja utilise
08:15 erreur connexion base refusee
08:25 erreur disque plein sur /var
08:35 alerte memoire a 90
08:40 erreur port 443 et port 444 fermes
```

<details><summary>Rappel</summary>

**Rappel · `-v`** — `grep -v motif f` inverse la recherche : il affiche les lignes qui **ne** contiennent **pas** le motif.

</details>

<details><summary>Indice</summary>

Chercher `info` donnerait l'inverse de ce qu'on veut. Quelle option inverse la recherche ?

</details>

<details><summary>Solution</summary>

```bash
grep -v info serveur.log
```

**Décomposition**

- `-v` : garde les lignes **sans** `info`, ici les alertes et les erreurs.

**Erreur classique**

- Oublier le nom du fichier : `grep -v info` attend le clavier, comme `cat` seul. Sors avec `Ctrl+C`.

</details>

### Ex 4 · P1 · grep -n

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** Affiche les lignes de `serveur.log` qui contiennent `alerte`, **précédées de leur numéro de ligne** dans le fichier.

**Résultat attendu :**

```text
3:08:05 alerte port 8080 deja utilise
9:08:35 alerte memoire a 90
```

<details><summary>Rappel</summary>

**Rappel · `-n`** — `grep -n motif f` écrit devant chaque ligne trouvée son numéro de ligne dans le fichier, suivi de `:`.

</details>

<details><summary>Indice</summary>

Quelle option ajoute le numéro de ligne ?

</details>

<details><summary>Solution</summary>

```bash
grep -n alerte serveur.log
```

**Décomposition**

- `-n` : `3:` et `9:` sont les numéros des lignes dans `serveur.log`.
- Le `:` ajouté par `-n` se colle à l'heure, qui contient déjà un `:`. C'est un piège pour découper ensuite (ex 15).

**Erreur classique**

- Confondre `-n` et `-c` : `grep -c alerte serveur.log` affiche seulement `2`.

</details>

### Ex 5 · P1 · grep -c

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** Affiche **seulement le nombre** de lignes de `serveur.log` qui contiennent `info`, avec `grep` seul (sans `wc`).

**Résultat attendu :**

```text
7
```

<details><summary>Rappel</summary>

**Rappel · `-c`** — `grep -c motif f` affiche seulement le **nombre de lignes** qui contiennent le motif (*count*), au lieu des lignes elles-mêmes.

</details>

<details><summary>Indice</summary>

Quelle option de `grep` remplace un `| wc -l` ?

</details>

<details><summary>Solution</summary>

```bash
grep -c info serveur.log
```

**Décomposition**

- `-c` : le nombre de lignes trouvées, ici 7.
- C'est le même nombre que `grep info serveur.log | wc -l`, en une seule commande.

**Exactitude**

- Le cours dit : `-c` compte. En réalité : il compte des **lignes**, pas des occurrences. Une ligne qui contient deux fois le motif compte pour 1 (ex 23).

**Erreur classique**

- `grep -c info` sans nom de fichier : `grep` attend le clavier. Sors avec `Ctrl+C`.

</details>

---

## Palier 2 — Assemblage (ex 6 et 7)

Deux notions combinées.

### Ex 6 · P2 · grep -n sur une sortie de commande

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** `ip a` décrit tes interfaces réseau. Chaque interface commence par une ligne qui contient le mot `mtu`. Affiche seulement ces lignes, avec leur numéro de ligne dans la sortie de `ip a`.

**Résultat attendu :** en général 2 lignes, de cette forme (les détails après `mtu` peuvent varier) :

```text
1:1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
7:2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc mq state UP group default qlen 1000
```

Pour comparer : `ip a` seul affiche la sortie complète. S'il y a plus de 2 interfaces chez toi (par exemple `loopback0` ou `bond0`), tu as plus de lignes : c'est la configuration réseau de ton WSL, pas une erreur.

<details><summary>Indice</summary>

`grep` sait lire un tube. Que faut-il placer entre `ip a` et `grep` ?

</details>

<details><summary>Solution</summary>

```bash
ip a | grep -n mtu
```

**Décomposition**

- `ip a` : la description complète des interfaces, sur le flux 1.
- `| grep -n mtu` : seulement les lignes qui contiennent `mtu`, avec leur numéro dans cette sortie.
- Le 1er nombre (`1:`, `7:`) vient de `-n` ; le 2e (`1:`, `2:`) est le numéro de l'interface donné par `ip`.

**Erreur classique**

- `ip: command not found` : le paquet `iproute2` manque. Installe-le (bloc 2), puis recommence.

</details>

### Ex 7 · P2 · un motif avec un espace

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** Compte avec `grep` seul les lignes de `serveur.log` qui contiennent l'expression `du serveur` (avec l'espace).

**Résultat attendu :**

```text
2
```

<details><summary>Indice</summary>

Pour le shell, un espace sépare deux arguments. Comment faire de `du serveur` un seul motif ?

</details>

<details><summary>Solution</summary>

```bash
grep -c "du serveur" serveur.log
```

**Décomposition**

- `"du serveur"` : les guillemets font de l'expression un seul motif, espace compris.
- `-c` : 2 lignes (`demarrage du serveur web` et `arret du serveur web`).

**Erreur classique**

- Sans guillemets : `grep -c du serveur serveur.log`. `grep` cherche `du` dans **deux** fichiers, `serveur` et `serveur.log`. Il affiche `grep: serveur: No such file or directory`, puis `serveur.log:2`, le compte des lignes qui contiennent seulement `du`.
  En français : `grep: serveur: Aucun fichier ou dossier de ce nom`

</details>

---

## Palier 3 — Niveau cours (ex 8 à 21)

Trois ou quatre commandes à enchaîner, avec `grep`, les tubes et les outils des séries 1 à 3, sur les fichiers de la série puis sur les sources système. Pas de rappel : si tu as oublié une syntaxe, rouvre le rappel de l'exercice qui l'a introduite, ou regarde le mémo en fin de fiche.

### Ex 8 · P3 · les heures des erreurs

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** Affiche **seulement l'heure** (comme `08:15`) de chaque erreur de `serveur.log`.

**Résultat attendu :**

```text
08:15
08:25
08:40
```

<details><summary>Indice</summary>

D'abord garder les lignes d'erreur, puis découper : l'heure occupe toujours les mêmes positions de caractères. Lesquelles ?

</details>

<details><summary>Solution</summary>

```bash
grep erreur serveur.log | cut -c1-5
```

**Décomposition**

- `grep erreur serveur.log` : les 3 lignes d'erreur.
- `| cut -c1-5` : les caractères 1 à 5 de chaque ligne, c'est-à-dire l'heure.

**Erreur classique**

- `cut -d: -f1` : donne seulement `08`, parce que l'heure contient elle-même un `:`.

</details>

### Ex 9 · P3 · ni info ni alerte

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** Combien de lignes de `serveur.log` ne contiennent **ni** `info` **ni** `alerte` ? Seul le nombre doit s'afficher. N'utilise pas le mot `erreur`.

**Résultat attendu :**

```text
3
```

<details><summary>Indice</summary>

Un `grep -v` exclut un seul motif. Que se passe-t-il si tu en enchaînes deux ?

</details>

<details><summary>Solution</summary>

```bash
grep -v info serveur.log | grep -v alerte | wc -l
```

**Décomposition**

- `grep -v info serveur.log` : les 5 lignes sans `info`.
- `| grep -v alerte` : parmi elles, celles sans `alerte`, donc les 3 erreurs.
- `| wc -l` : `3`. Le dernier `grep` pourrait aussi compter lui-même avec `-v -c`.

**Erreur classique**

- `grep -v info -v alerte serveur.log` : `grep` prend `info` pour le motif, puis `alerte` pour un nom de fichier. Il affiche `grep: alerte: No such file or directory`, puis les 5 lignes sans `info` de `serveur.log`, précédées de `serveur.log:` : les alertes sont toujours là.
  En français : `grep: alerte: Aucun fichier ou dossier de ce nom`

</details>

### Ex 10 · P3 · les erreurs qui ne parlent pas de port

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** Affiche les messages d'erreur de `serveur.log` qui **ne** mentionnent **pas** de port, **sans l'heure** : chaque ligne doit commencer par le mot `erreur`.

**Résultat attendu :**

```text
erreur connexion base refusee
erreur disque plein sur /var
```

<details><summary>Indice</summary>

Trois étapes : garder les erreurs, retirer celles qui parlent de port, couper l'heure. À partir de quel caractère commence le mot `erreur` ?

</details>

<details><summary>Solution</summary>

```bash
grep erreur serveur.log | grep -v port | cut -c7-
```

**Décomposition**

- `grep erreur serveur.log` : les 3 erreurs.
- `| grep -v port` : sans celle des ports 443 et 444.
- `| cut -c7-` : du 7e caractère à la fin de la ligne (`08:15 ` occupe les 6 premiers).

**Erreur classique**

- `cut -c6-` : chaque ligne commence par un espace, invisible mais présent.

</details>

### Ex 11 · P3 · hors compta, sans l'en-tête

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** Combien de contacts ne sont **pas** au service `compta` ? L'en-tête ne doit pas être compté. Seul le nombre doit s'afficher.

**Résultat attendu :**

```text
6
```

<details><summary>Indice</summary>

L'en-tête ne contient pas `compta` : si tu ne le retires pas, est-il compté par `grep -v` ?

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 contacts.txt | grep -v -c compta
```

**Décomposition**

- `tail -n +2 contacts.txt` : les 9 contacts, sans l'en-tête.
- `| grep -v -c compta` : le nombre de lignes **sans** `compta`. 9 contacts, dont 3 en compta : `6`.

**Erreur classique**

- Sans `tail -n +2` : `7`. L'en-tête `nom;prenom;ville;service` ne contient pas `compta`, donc `-v` le garde et `-c` le compte.

</details>

### Ex 12 · P3 · une valeur cherchée dans la bonne colonne

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** Combien de contacts **habitent** à Nancy, quelle que soit la façon dont la ville est écrite ? Attention, un contact a pour **prénom** Nancy. Seul le nombre doit s'afficher.

**Résultat attendu :**

```text
5
```

<details><summary>Indice</summary>

`grep` cherche dans toute la ligne. Comment ne lui donner que la colonne des villes ?

</details>

<details><summary>Solution</summary>

```bash
cut -d';' -f3 contacts.txt | grep -i -c nancy
```

**Décomposition**

- `cut -d';' -f3 contacts.txt` : seulement la colonne `ville` (et le mot `ville` de l'en-tête, qui ne gêne pas ici).
- `| grep -i -c nancy` : les villes écrites `Nancy`, `NANCY` ou `nancy` : `5`.
- On découpe **avant** de chercher, pour que le prénom `Nancy` de `Durand` ne soit pas compté.

**Erreurs classiques**

- `grep -i -c nancy contacts.txt` : `6`, le prénom de `Durand` est compté.
- `cut -d';' -f3 contacts.txt | grep -c nancy` (sans `-i`) : `1`, seule la ville écrite en minuscules est trouvée.

</details>

### Ex 13 · P3 · le service rh, sans faux positif

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** Affiche le **nom** (1re colonne) des contacts du service `rh`, et enregistre-les en même temps dans `equipe_rh.txt`. Attention : `rh` se cache aussi dans le nom `Ferhat`, qui est en compta.

**Résultat attendu :**

- À l'écran :

```text
Petit
Garnier
Simon
```

- Contenu de `equipe_rh.txt` : les mêmes 3 noms.

<details><summary>Indice</summary>

Dans le fichier, quel caractère est toujours collé **devant** le service ? Et peut-il se trouver devant le `rh` de `Ferhat` ?

</details>

<details><summary>Solution</summary>

```bash
grep ';rh' contacts.txt | cut -d';' -f1 | tee equipe_rh.txt
```

**Décomposition**

- `grep ';rh'` : le motif inclut le séparateur. Seul le service s'écrit `;rh` ; dans `Ferhat`, `rh` est précédé d'un `e`.
- Les guillemets simples sont obligatoires : sans eux, le shell prendrait `;` pour la fin de la commande.
- `| cut -d';' -f1` : le nom ; `| tee equipe_rh.txt` : l'affiche et l'enregistre.

**Erreur classique**

- `grep rh contacts.txt | cut -d';' -f1` : `Ferhat` s'ajoute à la liste, entre `Garnier` et `Simon`. `grep` trouve le motif à l'intérieur d'un mot.

</details>

### Ex 14 · P3 · les incidents numérotés

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** En une seule ligne : enregistre dans `incidents.txt` toutes les lignes de `serveur.log` qui ne sont pas des `info`, **avec leur numéro de ligne**, et n'affiche que leur nombre.

**Résultat attendu :**

- À l'écran :

```text
5
```

- Contenu de `incidents.txt` :

```text
3:08:05 alerte port 8080 deja utilise
5:08:15 erreur connexion base refusee
7:08:25 erreur disque plein sur /var
9:08:35 alerte memoire a 90
10:08:40 erreur port 443 et port 444 fermes
```

<details><summary>Indice</summary>

Quelles deux options de `grep` faut-il dans la même commande ? Et où placer la copie vers le fichier : au milieu du tube, ou au bout ?

</details>

<details><summary>Solution</summary>

```bash
grep -n -v info serveur.log | tee incidents.txt | wc -l
```

**Décomposition**

- `grep -n -v info serveur.log` : les lignes sans `info`, numérotées. Les numéros restent ceux du fichier d'origine.
- `| tee incidents.txt` : copie dans le fichier, et laisse passer vers la suite.
- `| wc -l` : `5`.

**Erreur classique**

- `grep -c -n -v info serveur.log | tee incidents.txt` : avec `-c`, `grep` n'écrit plus les lignes, seulement `5`. Le fichier ne contient que ce nombre.

</details>

### Ex 15 · P3 · les numéros des derniers incidents

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** Affiche **seulement les numéros de ligne** des 2 derniers incidents de `serveur.log` (lignes qui ne sont pas des `info`).

**Résultat attendu :**

```text
9
10
```

<details><summary>Indice</summary>

Numérote les incidents, garde les 2 derniers, puis découpe. Après `-n`, quel est le séparateur entre le numéro et le reste ? Et quel champ contient le numéro ?

</details>

<details><summary>Solution</summary>

```bash
grep -n -v info serveur.log | tail -n 2 | cut -d: -f1
```

**Décomposition**

- `grep -n -v info serveur.log` : les incidents, numérotés (`9:08:35 alerte memoire a 90`).
- `| tail -n 2` : les 2 derniers.
- `| cut -d: -f1` : le champ 1, avant le premier `:`, donc le numéro.

**Erreur classique**

- `cut -d: -f2` : affiche `08` deux fois. L'heure contient elle-même un `:`, donc le champ 2 n'est que l'heure (`08`), pas la ligne.

</details>

### Ex 16 · P3 · les comptes qui utilisent bash

**Dossier :** `~/entrainement/flux/serie-4` (le fichier est ailleurs, mais n'importe quel dossier convient)

**Consigne :** `/etc/passwd` liste les comptes du système, champs séparés par `:` (le 1er est le login, le 7e le shell). Affiche **seulement le login** des comptes dont la ligne contient `bash`.

**Résultat attendu :** sous WSL, en général 2 lignes, dans cet ordre :

```text
root
maxime
```

Si d'autres comptes utilisent `bash` sur ta machine, ils apparaissent aussi. Pour comparer : `cat /etc/passwd` affiche le fichier complet. Tout le monde peut le lire : pas besoin de `sudo`.

<details><summary>Indice</summary>

Deux étapes : garder les bonnes lignes, puis ne garder que le 1er champ. Quel est le séparateur ?

</details>

<details><summary>Solution</summary>

```bash
grep bash /etc/passwd | cut -d: -f1
```

**Décomposition**

- `grep bash /etc/passwd` : les lignes des comptes dont le shell est `/bin/bash`.
- `| cut -d: -f1` : le login.

**Erreur classique**

- Découper d'abord : `cut -d: -f1 /etc/passwd | grep bash` n'affiche rien. Après le découpage, il ne reste que les logins, et aucun ne contient `bash`.

</details>

### Ex 17 · P3 · les comptes qui peuvent ouvrir une session

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** Dans `/etc/passwd`, les comptes système ont pour shell `/usr/sbin/nologin` : ils ne peuvent pas ouvrir de session. Compte les comptes dont le shell (7e champ) **ne** contient **pas** `nologin`. Seul le nombre doit s'afficher.

**Résultat attendu :** un petit nombre, en général entre 3 et 5 sous WSL : `root` et `maxime` (`/bin/bash`), `sync` (`/bin/sync`), et parfois des comptes en `/bin/false`.

Pour comparer : `cut -d: -f7 /etc/passwd` affiche le shell de chaque compte ; compte ceux qui ne sont pas `/usr/sbin/nologin`.

<details><summary>Indice</summary>

Isole la colonne des shells, puis compte les lignes qui ne contiennent pas le motif. Une seule option de `grep` suffit-elle pour exclure et compter ?

</details>

<details><summary>Solution</summary>

```bash
cut -d: -f7 /etc/passwd | grep -v -c nologin
```

**Décomposition**

- `cut -d: -f7 /etc/passwd` : le shell de chaque compte.
- `| grep -v -c nologin` : le nombre de shells qui ne contiennent pas `nologin`.
- Découper d'abord évite de compter un compte dont **un autre champ** contiendrait `nologin`.

**Erreur classique**

- `grep -c nologin /etc/passwd` : sans `-v`, c'est le nombre de comptes **qui ne peuvent pas** se connecter, une vingtaine.

</details>

### Ex 18 · P3 · ta ligne dans /etc/passwd

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** Affiche, sous la forme `numero:uid`, le **numéro de la ligne** de ton compte `maxime` dans `/etc/passwd` et ton **UID** (le 3e champ du fichier).

**Résultat attendu :** une ligne de la forme :

```text
31:1000
```

Le 1er nombre (le numéro de ligne) varie selon la machine ; l'UID du premier compte créé sous Ubuntu est `1000`. Pour comparer : `grep maxime /etc/passwd` affiche ta ligne complète.

<details><summary>Indice</summary>

`-n` ajoute un champ devant la ligne. Après cet ajout, quel est le numéro du champ qui contient l'UID ?

</details>

<details><summary>Solution</summary>

```bash
grep -n maxime /etc/passwd | cut -d: -f1,4
```

**Décomposition**

- `grep -n maxime /etc/passwd` : ta ligne, précédée de son numéro et d'un `:` (par exemple `31:maxime:x:1000:1000:`, puis la suite).
- Le numéro devient le champ 1 : le login passe en champ 2, le `x` en champ 3, l'UID en champ **4**.
- `| cut -d: -f1,4` : le numéro et l'UID, séparés par `:`.

**Erreur classique**

- `cut -d: -f1,3` : affiche le numéro suivi de `x`. Sans le champ ajouté par `-n`, l'UID serait bien le 3e champ ; avec lui, tout est décalé d'un cran.

</details>

### Ex 19 · P3 · les adresses IPv4

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** Dans la sortie de `ip a`, affiche les lignes qui contiennent `inet`, **mais pas** les adresses IPv6 (lignes `inet6`).

**Résultat attendu :** en général 2 lignes, de cette forme (le `X` varie) :

```text
    inet 127.0.0.1/8 scope host lo
    inet 172.X.X.X/20 brd 172.X.X.255 scope global eth0
```

Pour comparer : `ip a` seul affiche la sortie complète.

<details><summary>Indice</summary>

Le motif `inet` est-il contenu dans le mot `inet6` ? Si oui, quelles lignes faut-il retirer ensuite, et avec quelle option ?

</details>

<details><summary>Solution</summary>

```bash
ip a | grep inet | grep -v inet6
```

**Décomposition**

- `ip a | grep inet` : les lignes qui contiennent `inet`, donc aussi celles qui contiennent `inet6`.
- `| grep -v inet6` : retire les lignes IPv6.
- La 1re ligne est l'adresse locale de la machine (`lo`), la 2e ton adresse sur le réseau de WSL (`eth0`).

**Exactitude**

- Le cours dit : `grep` trouve le motif même à l'intérieur d'un mot. En réalité, c'est exactement le piège ici : `inet` est contenu dans `inet6`, et `grep inet` seul attrape les deux.

**Erreur classique**

- `ip a | grep inet` seul : 4 lignes, dont 2 `inet6`.

</details>

### Ex 20 · P3 · les routes autres que la route par défaut

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** `ip r` affiche la table de routage. Compte, avec `grep` seul après le tube, les routes **autres** que la route par défaut (la ligne qui contient `default`).

**Résultat attendu :** en général sous WSL :

```text
1
```

Pour comparer : `ip r` seul affiche toutes les routes. Sous WSL, il y en a en général deux : `default via 172.X.X.1 dev eth0` et la route du réseau local, de la forme `172.X.X.0/20 dev eth0 proto kernel scope link src 172.X.X.X`.

<details><summary>Indice</summary>

Il faut à la fois exclure et compter : quelles deux options ?

</details>

<details><summary>Solution</summary>

```bash
ip r | grep -v -c default
```

**Décomposition**

- `ip r` : les routes, une par ligne.
- `| grep -v -c default` : le nombre de lignes **sans** `default`.

**Erreur classique**

- `ip r | grep -c default` : `1` aussi, mais c'est le nombre de routes par défaut, pas des autres. Sous WSL, les deux nombres sont égaux : vérifie toujours la question posée.

</details>

### Ex 21 · P3 · tes shells ouverts

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** Dans `ps -ef`, compte les processus `bash` qui t'appartiennent (colonne `UID` = `maxime`). La ligne du `grep` lui-même ne doit pas être comptée. Seul le nombre doit s'afficher.

**Résultat attendu :** un nombre, en général `1` par terminal Ubuntu ouvert (par exemple `1`, ou `2` si un terminal VS Code est aussi ouvert). Pour vérifier, ouvre un terminal de plus et relance la commande : le nombre augmente de 1.

Pour comparer : `ps -ef` seul affiche tous les processus.

<details><summary>Indice</summary>

Combien de filtres faut-il : un pour ton nom, un pour le shell, et un troisième pour quoi ? Pourquoi la ligne du processus `grep` contient-elle elle-même le mot cherché ?

</details>

<details><summary>Solution</summary>

```bash
ps -ef | grep maxime | grep bash | grep -v grep | wc -l
```

**Décomposition**

- `ps -ef` : tous les processus, une ligne chacun.
- `| grep maxime | grep bash` : tes processus dont la ligne contient `bash` (un shell s'affiche `-bash` ou `/bin/bash`).
- `| grep -v grep` : les commandes `grep` en cours font elles-mêmes partie des processus, et la ligne de `grep bash` contient `bash`. On les retire.
- `| wc -l` : le nombre de shells.
- Selon le moment où `ps` prend sa photo, la ligne du `grep` apparaît ou non : `grep -v grep` la retire dans tous les cas.

**Erreur classique**

- Oublier `grep -v grep` : le nombre est trop grand de 1 en général (la ligne de `grep bash`), parfois non. Le résultat change d'un lancement à l'autre.

</details>

---

## Palier 5 — Dépassement (ex 22 à 30)

Un peu au-dessus du cours : chercher des mots entiers, compter des occurrences, et quatre options ou astuces hors cours.

### Ex 22 · P5 · un mot entier, pas un morceau de mot

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** `grep port serveur.log` trouve 6 lignes, dont `transport`, `rapport` et `export`. Affiche seulement les lignes où `port` est un **mot entier**.

**Résultat attendu :**

```text
08:02 info ecoute sur le port 80
08:05 alerte port 8080 deja utilise
08:40 erreur port 443 et port 444 fermes
```

<details><summary>Rappel</summary>

**Rappel · `-w` (hors cours)** — `grep -w motif f` ne trouve le motif que s'il forme un **mot entier** : encadré par des espaces, de la ponctuation ou les bords de la ligne (*word*).

</details>

<details><summary>Indice</summary>

Quelle option demande à `grep` de ne plus trouver le motif à l'intérieur d'un mot plus long ?

</details>

<details><summary>Solution</summary>

```bash
grep -w port serveur.log
```

**Décomposition**

- `-w` : `port` doit être un mot à lui seul. `transport`, `rapport` et `export` ne sont plus trouvés.

**Exactitude**

- Le cours dit : `grep` trouve le motif même à l'intérieur d'un mot. En réalité : c'est le comportement par défaut, et `-w` le désactive.

**Erreur classique**

- Chercher `" port "` avec des espaces autour : ça rate un mot placé en fin de ligne, et ça dépend des espaces exacts. `-w` gère tous les cas.

</details>

### Ex 23 · P5 · compter des occurrences, pas des lignes

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** Combien de fois le **mot entier** `port` apparaît-il dans `serveur.log` ? Une ligne en contient deux. Seul le nombre doit s'afficher.

**Résultat attendu :**

```text
4
```

<details><summary>Rappel</summary>

**Rappel · `-o` (hors cours)** — `grep -o motif f` affiche **chaque occurrence trouvée**, seule sur sa ligne, au lieu des lignes entières (*only matching*). Une ligne qui contient deux fois le motif donne deux lignes.

</details>

<details><summary>Indice</summary>

`-c` compte des lignes. Comment obtenir une ligne par occurrence, puis compter ces lignes ?

</details>

<details><summary>Solution</summary>

```bash
grep -o -w port serveur.log | wc -l
```

**Décomposition**

- `grep -o -w port serveur.log` : une ligne `port` par occurrence du mot entier, soit 4 (1 + 1 + 2).
- `| wc -l` : `4`.

**Erreur classique**

- `grep -c -w port serveur.log` : `3`, le nombre de **lignes**. La ligne `port 443 et port 444` ne compte qu'une fois.

**Pour aller plus loin**

- Sans `-w`, `grep -o port serveur.log | wc -l` affiche `7` : les morceaux de `transport`, `rapport` et `export` sont comptés aussi.

</details>

### Ex 24 · P5 · chercher dans les messages d'erreur

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** `ls serveur.log fantome.txt fantome.log` produit un nom trouvé et deux messages d'erreur. Compte avec `grep -c` les lignes qui contiennent `fantome`, **messages d'erreur compris**. Seul le nombre doit s'afficher.

**Résultat attendu :**

```text
2
```

<details><summary>Indice</summary>

Les messages d'erreur ne passent pas dans le tube. Comment les y faire entrer, et où placer cette redirection ?

</details>

<details><summary>Solution</summary>

```bash
ls serveur.log fantome.txt fantome.log 2>&1 | grep -c fantome
```

**Décomposition**

- `2>&1` avant le `|` : les erreurs de `ls` entrent dans le tube avec la sortie.
- `| grep -c fantome` : les 2 messages qui nomment `fantome.txt` et `fantome.log`.
- Le mot `fantome` apparaît dans les messages anglais comme français : la commande marche quelle que soit la langue du système.

**Erreur classique**

- Oublier `2>&1` : les deux messages s'affichent à l'écran sans passer par `grep`, qui affiche `0`.

</details>

### Ex 25 · P5 · se débarrasser de la ligne du grep, autrement

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** Affiche les lignes de `ps -ef` qui concernent `bash`, sans la ligne du `grep` lui-même, avec **un seul** `grep` et sans `-v`.

**Résultat attendu :** une ligne par shell `bash` ouvert, de la forme ci-dessous (les numéros, l'heure, le terminal et l'espacement des colonnes varient), et **aucune** ligne qui contient `grep` :

```text
maxime       421     420  0 16:20 pts/0    00:00:00 -bash
```

Pour comparer : `ps -ef | grep bash` affiche en général une ligne de plus, celle de `grep bash`.

<details><summary>Rappel</summary>

**Rappel · les crochets `[ ]` dans un motif (hors cours)** — `[abc]` désigne **un seul caractère** parmi `a`, `b` ou `c`. Un motif qui contient des crochets s'écrit entre guillemets simples, pour que le shell ne les interprète pas.

</details>

<details><summary>Indice</summary>

Le motif `[b]ash` trouve bien le texte `bash`. Mais la ligne de commande du `grep`, qui contient `[b]ash`, contient-elle le texte `bash` ?

</details>

<details><summary>Solution</summary>

```bash
ps -ef | grep '[b]ash'
```

**Décomposition**

- `'[b]ash'` : un `b` (seul caractère possible entre les crochets), puis `ash`. Ce motif trouve donc `bash`.
- La ligne du processus `grep` affiche sa commande, `grep [b]ash`. Le texte `[b]ash` ne contient pas `bash` (il y a un `]` entre le `b` et le `a`) : `grep` ne se trouve pas lui-même.

**Erreur classique**

- Oublier les guillemets : si un fichier nommé `bash` existait dans le dossier, le shell remplacerait `[b]ash` par ce nom avant de lancer `grep`. Avec les guillemets, le motif arrive intact.

</details>

### Ex 26 · P5 · un seul grep pour les adresses IPv4

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** Refais l'ex 19 (les lignes `inet` de `ip a`, sans les `inet6`) avec **un seul** `grep` et sans `-v`.

**Résultat attendu :** les mêmes 2 lignes qu'à l'ex 19, en général :

```text
    inet 127.0.0.1/8 scope host lo
    inet 172.X.X.X/20 brd 172.X.X.255 scope global eth0
```

<details><summary>Indice</summary>

Dans une ligne `inet6`, quel caractère suit `inet` ? Et dans une ligne `inet` ? Comment mettre ce caractère dans le motif ?

</details>

<details><summary>Solution</summary>

```bash
ip a | grep 'inet '
```

**Décomposition**

- `'inet '` : `inet` **suivi d'un espace**. Dans `inet6`, `inet` est suivi d'un `6` : ces lignes ne correspondent plus.
- Les guillemets sont obligatoires : sans eux, le shell supprimerait l'espace final.

**Erreur classique**

- `ip a | grep inet ` (espace sans guillemets) : le shell ignore l'espace, et les lignes `inet6` reviennent.

</details>

### Ex 27 · P5 · grep sur plusieurs fichiers (prédiction)

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** `grep` reçoit ici deux noms de fichiers. Écris ta prédiction : qu'affiche chacune de ces commandes ? Lance-les.

```bash
grep -c port serveur.log contacts.txt
grep port serveur.log contacts.txt | head -n 2
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

1re commande :

```text
serveur.log:6
contacts.txt:0
```

2e commande :

```text
serveur.log:08:02 info ecoute sur le port 80
serveur.log:08:05 alerte port 8080 deja utilise
```

</details>

<details><summary>Indice</summary>

Avec deux fichiers, comment `grep` peut-il indiquer d'où vient chaque résultat ?

</details>

<details><summary>Solution</summary>

```bash
grep -c port serveur.log contacts.txt
grep port serveur.log contacts.txt | head -n 2
```

**Décomposition**

- Avec plusieurs fichiers, `grep` écrit le **nom du fichier** et un `:` devant chaque résultat.
- Avec `-c`, il donne un compte **par fichier**, même quand il vaut `0`.
- Ce préfixe ajoute un champ devant la ligne : pour un `cut -d:` après, les numéros de champs sont décalés (comme avec `-n`, ex 18).

**Erreur classique**

- Additionner de tête les comptes de `-c` en croyant n'avoir qu'un nombre : il y a une ligne par fichier. Pour un total, il faut `cat serveur.log contacts.txt | grep -c port`.

</details>

### Ex 28 · P5 · garder la ligne de titres de ps -ef

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** Crée `mes_shells.txt` contenant la **ligne de titres** de `ps -ef` (celle qui commence par `UID`), puis les lignes de tes processus `bash`, sans les lignes de `grep`. Affiche le fichier.

**Résultat attendu :** contenu de `mes_shells.txt`, de cette forme (les nombres, les heures et l'espacement des colonnes varient) :

```text
UID          PID    PPID  C STIME TTY          TIME CMD
maxime       421     420  0 16:20 pts/0    00:00:00 -bash
```

Une ligne par shell `bash` ouvert, sous la ligne de titres.

<details><summary>Indice</summary>

Deux commandes : la 1re crée le fichier avec la 1re ligne de `ps -ef` ; la 2e y ajoute les lignes filtrées. Quel chevron pour chacune ?

</details>

<details><summary>Solution</summary>

```bash
ps -ef | head -n 1 > mes_shells.txt
ps -ef | grep bash | grep -v grep >> mes_shells.txt
cat mes_shells.txt
```

**Décomposition**

- `ps -ef | head -n 1 > mes_shells.txt` : la ligne de titres, seule, dans un nouveau fichier.
- `ps -ef | grep bash | grep -v grep >> mes_shells.txt` : les lignes de `bash`, sans `grep`, ajoutées dessous.
- C'est la méthode de la série 3 pour garder l'en-tête en haut d'un résultat, appliquée à une sortie de commande.

**Erreur classique**

- `ps -ef | grep bash | grep -v grep` seul : la ligne de titres disparaît, parce qu'elle ne contient pas `bash`.

</details>

### Ex 29 · P5 · retrouver les numéros de ligne après un découpage

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** Affiche **seulement les numéros de ligne** (dans `contacts.txt`) des contacts qui **habitent** à Nancy, quelle que soit la casse. Le prénom `Nancy` de `Durand` ne doit pas compter.

**Résultat attendu :**

```text
3
4
7
9
10
```

<details><summary>Indice</summary>

`cut` garde une ligne de sortie pour chaque ligne d'entrée, dans le même ordre. Les numéros de ligne de la colonne découpée sont-ils donc les mêmes que ceux du fichier ?

</details>

<details><summary>Solution</summary>

```bash
cut -d';' -f3 contacts.txt | grep -n -i nancy | cut -d: -f1
```

**Décomposition**

- `cut -d';' -f3 contacts.txt` : la colonne des villes. La ligne 1 est `ville` (l'en-tête), la ligne 2 `Metz`, et ainsi de suite : les numéros restent ceux du fichier.
- `| grep -n -i nancy` : les villes Nancy, numérotées (`3:Nancy`, `4:NANCY`, `7:nancy`, `9:Nancy`, `10:Nancy`).
- `| cut -d: -f1` : les numéros seuls.

**Erreur classique**

- `grep -n -i nancy contacts.txt | cut -d: -f1` : affiche aussi `2`, la ligne du prénom `Nancy` de `Durand`.

</details>

### Ex 30 · P5 · voir ce qui suit chaque erreur

**Dossier :** `~/entrainement/flux/serie-4`

**Consigne :** Affiche chaque ligne d'erreur de `serveur.log` **suivie de la ligne qui vient juste après** dans le journal, avec un seul `grep`.

**Résultat attendu :**

```text
08:15 erreur connexion base refusee
08:20 info rapport quotidien genere
08:25 erreur disque plein sur /var
08:30 info export des donnees termine
--
08:40 erreur port 443 et port 444 fermes
08:45 info redemarrage planifie
```

<details><summary>Rappel</summary>

**Rappel · `-A` (hors cours)** — `grep -A N motif f` affiche chaque ligne trouvée **et les N lignes qui la suivent** (*after*). Les groupes séparés dans le fichier sont séparés à l'affichage par une ligne `--`. Il existe aussi `-B N` (*before*), pour les lignes qui précèdent.

</details>

<details><summary>Indice</summary>

Combien de lignes faut-il afficher après chaque ligne trouvée ? Et quelle option le permet ?

</details>

<details><summary>Solution</summary>

```bash
grep -A 1 erreur serveur.log
```

**Décomposition**

- `-A 1` : chaque erreur, plus la ligne suivante.
- Les deux premiers groupes (08:15 + 08:20, puis 08:25 + 08:30) se **touchent** dans le fichier : `grep` les affiche d'un bloc, sans `--` entre eux.
- Le `--` sépare le 3e groupe, qui commence plus loin dans le fichier.
- Usage réel : dans un journal, voir ce que le serveur a fait juste après une erreur.

**Erreur classique**

- `grep -A 1 -c erreur serveur.log` : `-c` l'emporte, et seul `3` s'affiche.

</details>

---

## Mémo de la série 4

```text
grep motif f           → les lignes de f qui contiennent motif (sensible à la casse)
grep -i / -v           → ignorer la casse / les lignes qui ne contiennent PAS le motif
grep -n / -c           → numéroter les lignes trouvées / compter les LIGNES trouvées
grep "deux mots" f     → un motif avec espace ou ; s'écrit entre guillemets
cmd | grep motif       → filtrer la sortie d'une commande (ps -ef, ip a, ip r)
cut -d';' -fN | grep   → chercher dans une seule colonne (découper AVANT)
ps -ef | grep x | grep -v grep → retirer la ligne du grep lui-même
cmd 2>&1 | grep motif  → chercher aussi dans les messages d'erreur
grep -w / -o           → mot entier / chaque occurrence sur sa ligne (hors cours)
grep -A N              → afficher aussi les N lignes qui suivent (hors cours)
```

## Je sais faire

- [ ] Chercher un motif dans un fichier ou dans la sortie d'une commande
- [ ] Ignorer la casse, exclure un motif, numéroter, compter
- [ ] Chercher une valeur dans une seule colonne, en découpant avant de chercher
- [ ] Éviter les faux positifs : un motif caché dans un mot plus long, ou dans une autre colonne
- [ ] Écrire un motif qui contient un espace ou un `;`
- [ ] Filtrer `ps -ef`, `ip a`, `ip r` et `/etc/passwd`, et retirer la ligne du `grep`
- [ ] Séparer les lignes `inet` des lignes `inet6`
- [ ] Recaler les numéros de champs après `-n` ou un préfixe de nom de fichier
- [ ] Compter des occurrences plutôt que des lignes, et chercher dans les messages d'erreur

---

*Après la série, réponds : « suite », « encore », « plus facile », « plus dur », ou « bloqué ex N : ma commande → ce que j'obtiens ».*
