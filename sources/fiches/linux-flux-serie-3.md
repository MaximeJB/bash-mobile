# Linux · Flux et filtres — Série 3 : Trier et extraire (difficulté +40 %)

**Notions couvertes :** `sort` (`-t`, `-k`, `-n`, `-r`, `-u`), `cut` (`-d`, `-f`, `-c`), `uniq`. En révision : les redirections (série 1), les tubes, `head`, `tail` et `tee` (série 2). Deux éléments hors cours, expliqués quand ils apparaissent : les options propres à une clé de tri (ex 20) et `uniq -c` (ex 26).

**Difficulté +40 % :** chaque palier compte pour son niveau (P1 = 1, P2 = 2, P3 = 3, P5 = 4). La répartition normale d'une série 1 à 4 (P1 ×10, P2 ×10, P3 ×8, P5 ×2) fait en moyenne 2,07 ; celle-ci fait 2,90, soit +40 %.

**Paliers :** P1 Échauffement ×8 · P3 Niveau cours ×9 · P5 Dépassement ×13. Les 8 P1 sont le minimum imposé par ta règle « une notion nouvelle apparaît d'abord seule » : une par notion. Il n'y a pas de P2 : on passe directement des notions seules aux enchaînements.

**Durée estimée :** 1 h 45 à 2 h (préparation 5 min). Les P5 peuvent demander 4 à 5 minutes chacun.

**Vérifié sur :** Ubuntu 24.04 (GNU coreutils 9.4, bash 5.2), utilisateur non-root, système en anglais (`C.UTF-8` et `en_US.UTF-8`) puis en français (`fr_FR.UTF-8`). Les tris donnent exactement le même ordre dans les trois cas ; seuls les messages d'erreur changent de langue.

**Plan :** Mode d'emploi · 0. Préparation · Palier 1 (ex 1 à 8) · Palier 3 (ex 9 à 17) · Palier 5 (ex 18 à 30) · Mémo · Je sais faire

---

## Mode d'emploi

- **Préparation (section 0) :** tu **copies-colles** 4 blocs gris, numérotés Bloc 1 à Bloc 4, dans l'ordre, sans rien modifier.
- **Exercices :** tu **tapes toi-même** tes commandes. Pour chaque exercice :
  1. lis la **Consigne** ;
  2. cherche la commande et lance-la ;
  3. compare avec le **Résultat attendu**. Il montre ce qui doit apparaître à l'écran ou dans les fichiers, jamais la commande ;
  4. si tu bloques, ouvre les aides repliées, dans l'ordre :
     - **Rappel** (seulement dans les exercices qui introduisent une notion nouvelle) : la syntaxe, si tu l'as oubliée ;
     - **Indice** : une piste, pas la réponse ;
     - **Solution** en dernier : la commande, son explication morceau par morceau, et l'erreur classique.
- **Exercices de prédiction (5, 18, 21, 22, 23, 25) :** écris d'abord ta prédiction. Le résultat attendu est replié pour ne pas te la souffler.
- **Messages d'erreur :** ils sont donnés en anglais, avec la version française juste à côté. Ton système affiche l'une ou l'autre selon sa langue (bloc 2).
- **Le point-virgule :** pour le shell, `;` sépare deux commandes. Quand il sert de séparateur de champs, écris-le **toujours entre guillemets simples** : `';'`. Même chose pour l'espace : `' '`. Le deux-points `:` n'a pas besoin de guillemets.
- **Commande qui ne rend pas la main :** `Ctrl+C`. C'est presque toujours une commande qui attend le clavier, parce qu'il lui manque un nom de fichier ou un tube devant.

---

## 0. Préparation (environ 5 min)

Même méthode que dans les séries précédentes : pour chaque bloc, sélectionne tout le texte gris, `Ctrl+C`, colle dans le terminal Ubuntu (clic droit, `Ctrl+Shift+V`, ou `Ctrl+V` dans VS Code), puis **appuie sur Entrée** : un bloc collé ne s'exécute pas tout seul.

### 0.1 Bloc 1 — se placer dans le dossier de travail

Copie-colle ce bloc, puis Entrée :

```bash
mkdir -p ~/entrainement/flux && cd ~/entrainement/flux
pwd
```

Tu dois voir :

```text
/home/maxime/entrainement/flux
```

C'est le même dossier que pour les séries 1 et 2. Leurs fichiers y restent sans gêner : les noms de la série 3 sont tous nouveaux.

⚠️ Chaque nouveau terminal démarre dans ton dossier personnel `~`. Refais `cd ~/entrainement/flux` à chaque fois.

### 0.2 Bloc 2 — vérifier les outils et le système

Copie-colle ce bloc, puis Entrée :

```bash
for o in sort cut uniq ip less; do command -v $o >/dev/null && echo "$o OK" || echo "$o MANQUANT"; done
echo "LANG=$LANG"
ls --version
```

Tu dois voir ceci, suivi de quelques lignes de copyright de `ls --version`, à ignorer :

```text
sort OK
cut OK
uniq OK
ip OK
less OK
LANG=C.UTF-8
ls (GNU coreutils) 9.4
```

- `sort`, `cut` et `uniq` font partie des outils de base d'Ubuntu (paquet `coreutils`) : ils sont toujours là.
- **Si `ip` ou `less` est `MANQUANT` :** tape `sudo apt update && sudo apt install -y iproute2 less`. Ton mot de passe Linux est demandé, et rien ne s'affiche pendant que tu le tapes : c'est normal. Ils ne servent pas dans cette série, mais `ip` sert en série 4.
- **Langue :** avec `LANG=C.UTF-8` (ou une valeur qui commence par `en_`), les messages sont en anglais ; avec `fr_FR.UTF-8`, en français. L'ordre des tris de cette fiche est le même dans tous les cas.
- **Version :** `GNU coreutils 9.4` (Ubuntu 24.04) : tout est identique à cette fiche. `uutils coreutils` (Ubuntu 26.04) : je n'ai pas pu tester cette version. Si un tri sort dans un autre ordre que le résultat attendu, tape `export LC_COLLATE=C`, puis relance la commande. Ça fixe l'ordre de tri, sans changer la langue des messages, jusqu'à la fermeture du terminal.

### 0.3 Bloc 3 — créer les fichiers de données

Ce bloc est long : vérifie que ta sélection va jusqu'au **dernier** `EOF`. Copie-colle-le, puis Entrée.

```bash
cd ~/entrainement/flux
cat > entrees.txt << 'EOF'
hugo
alice
alice
zoe
bruno
hugo
chloe
alice
bruno
EOF
cat > scores.txt << 'EOF'
42
9
100
7
25
10
EOF
cat > colis.txt << 'EOF'
c104:lyon:7
c087:brest:3
c215:dijon:100
c033:arras:9
c178:nice:10
c201:lyon:12
c092:caen:25
c150:metz:42
EOF
cat > adherents.txt << 'EOF'
nom;prenom;ville;sport;points
laval;julie;nantes;tennis;100
moreau;karim;laval;natation;9
garnier;lucie;rennes;tennis;45
petit;omar;nantes;judo;10
laval;marc;angers;natation;72
roux;emma;laval;judo;250
fabre;leo;rennes;tennis;8
blanc;nina;angers;judo;31
henry;yann;nantes;natation;63
EOF
cat > caisse.log << 'EOF'
08:02 cafe
08:15 cafe
08:31 the
08:50 chocolat
09:12 cafe
09:40 the
10:03 the
10:27 jus
10:45 chocolat
11:10 cafe
EOF
cat > serveurs.txt << 'EOF'
web01      12  paris
db01        9  lyon
web02     100  paris
cache01    45  lille
db02       10  lyon
backup01    7  nantes
EOF
```

Tu dois voir : le terminal réaffiche les lignes collées (parfois avec `> ` devant), puis l'invite revient, **sans aucun message**. La vérification se fait avec le bloc 4.

Si l'invite reste bloquée sur `> `, il manquait le dernier `EOF` dans ta sélection : tape `EOF` puis Entrée, et recolle le bloc 3 en entier.

Ce que contiennent ces fichiers :

- `entrees.txt` : les passages de badge à l'entrée d'un bâtiment, un prénom par ligne. 9 lignes, avec des doublons, côte à côte ou non.
- `scores.txt` : 6 nombres, un par ligne, de 1 à 3 chiffres.
- `colis.txt` : des colis, champs `numero:ville:poids` séparés par `:`. 8 lignes, pas d'en-tête.
- `adherents.txt` : un club de sport, une **ligne d'en-tête** puis 9 adhérents, champs `nom;prenom;ville;sport;points` séparés par `;`. Attention : `laval` est à la fois un nom et une ville.
- `caisse.log` : les ventes d'une cafétéria, « heure article » séparés par un espace, **dans l'ordre chronologique**. 10 lignes.
- `serveurs.txt` : 6 serveurs en colonnes alignées avec **plusieurs espaces**, comme la sortie de `ps -ef` : nom, charge (en %), ville.

### 0.4 Bloc 4 — vérifier que tout est en place

Copie-colle ce bloc, puis Entrée :

```bash
wc -c entrees.txt scores.txt colis.txt adherents.txt caisse.log serveurs.txt
```

Tu dois voir exactement :

```text
 50 entrees.txt
 17 scores.txt
105 colis.txt
284 adherents.txt
114 caisse.log
125 serveurs.txt
695 total
```

- `wc -c` donne la taille de chaque fichier en caractères. Une taille différente veut dire que le collage a été abîmé ou fait depuis Windows : recolle le bloc 3, il réécrit les fichiers.
- Si **seul** `serveurs.txt` n'a pas la bonne taille, les espaces d'alignement ont été modifiés pendant le copier-coller : recolle le bloc 3.
- Si un fichier de données est abîmé pendant la série, recolle simplement le bloc 3, puis Entrée.

---

## Palier 1 — Échauffement (ex 1 à 8)

Une notion nouvelle par exercice, une seule commande à trouver. Sa syntaxe est dans le **Rappel** replié de l'exercice : ne l'ouvre que si tu en as besoin.

### Ex 1 · P1 · sort

**Dossier :** `~/entrainement/flux`

**Consigne :** Affiche les passages de `entrees.txt` triés par ordre alphabétique.

**Résultat attendu :**

```text
alice
alice
alice
bruno
bruno
chloe
hugo
hugo
zoe
```

<details><summary>Rappel</summary>

**Rappel · `sort`** — `sort f` affiche les lignes du fichier `f` triées par ordre alphabétique. Le fichier lui-même n'est pas modifié. Comme `wc` ou `head`, `sort` sait aussi lire un tube.

Effet : les lignes `poire`, `abricot`, `kiwi` ressortent dans l'ordre `abricot`, `kiwi`, `poire`.

</details>

<details><summary>Indice</summary>

Le nom de la commande veut dire « trier » en anglais.

</details>

<details><summary>Solution</summary>

```bash
sort entrees.txt
```

**Décomposition**

- `sort` classe les 9 lignes par ordre alphabétique.
- Les doublons se retrouvent **côte à côte** (les trois `alice`, les deux `bruno`, les deux `hugo`). Ce détail compte pour `uniq` (ex 5).

**Erreur classique**

- Croire que `sort` a trié le fichier. Fais `cat entrees.txt` : l'ordre d'origine est intact. Pour garder un résultat trié, on l'envoie dans **un autre** fichier (série 1) ; jamais dans le même (ex 29).

</details>

### Ex 2 · P1 · sort -r

**Dossier :** `~/entrainement/flux`

**Consigne :** Affiche les passages de `entrees.txt` dans l'ordre alphabétique **inverse**, de z vers a.

**Résultat attendu :**

```text
zoe
hugo
hugo
chloe
bruno
bruno
alice
alice
alice
```

<details><summary>Rappel</summary>

**Rappel · `-r`** — `sort -r f` trie dans l'ordre inverse : de z vers a, ou du plus grand au plus petit pour des nombres triés numériquement.

</details>

<details><summary>Indice</summary>

Pars de la commande de l'ex 1 : il ne manque qu'une option.

</details>

<details><summary>Solution</summary>

```bash
sort -r entrees.txt
```

**Décomposition**

- `-r` (*reverse*) inverse l'ordre du tri.

**Erreur classique**

- `sort -R` (majuscule) : cette option **mélange les lignes au hasard**, et l'affichage change à chaque fois. Les options sont sensibles à la casse.

</details>

### Ex 3 · P1 · sort -n

**Dossier :** `~/entrainement/flux`

**Consigne :** Trie les nombres de `scores.txt` du plus petit au plus grand.

**Résultat attendu :**

```text
7
9
10
25
42
100
```

<details><summary>Rappel</summary>

**Rappel · `-n`** — `sort -n f` trie **numériquement**, en comparant les valeurs des nombres. Sans `-n`, `sort` compare caractère par caractère, comme dans un dictionnaire : `100` passe avant `25`, parce que `1` vient avant `2`.

</details>

<details><summary>Indice</summary>

Essaie d'abord le tri de l'ex 1 et regarde où tombe `100`. Quelle option fait comparer des valeurs plutôt que des caractères ?

</details>

<details><summary>Solution</summary>

```bash
sort -n scores.txt
```

**Décomposition**

- `-n` : chaque ligne est lue comme un nombre, et les nombres sont rangés par valeur.

**Erreur classique**

- Sans `-n`, `sort scores.txt` affiche `10`, `100`, `25`, `42`, `7`, `9` : c'est l'ordre alphabétique des caractères, pas celui des valeurs.

</details>

### Ex 4 · P1 · sort -u

**Dossier :** `~/entrainement/flux`

**Consigne :** Affiche la liste des personnes passées par l'entrée (`entrees.txt`), **chacune une seule fois**, par ordre alphabétique.

**Résultat attendu :**

```text
alice
bruno
chloe
hugo
zoe
```

<details><summary>Rappel</summary>

**Rappel · `-u`** — `sort -u f` trie et n'affiche qu'une seule fois chaque ligne identique (*unique*).

</details>

<details><summary>Indice</summary>

Une seule commande et une seule option : le tri peut éliminer les doublons en même temps qu'il classe.

</details>

<details><summary>Solution</summary>

```bash
sort -u entrees.txt
```

**Décomposition**

- `sort` classe les 9 lignes ; `-u` ne garde qu'un exemplaire de chaque ligne identique. Il reste 5 prénoms.

**Erreur classique**

- `sort entrees.txt` seul : les doublons restent (ex 1).

</details>

### Ex 5 · P1 · uniq (prédiction)

**Dossier :** `~/entrainement/flux`

**Consigne :** `uniq` sert à supprimer des doublons. Avant de lancer la commande ci-dessous, écris ta prédiction : combien de lignes affichera-t-elle, et lesquelles ? Pour mémoire, `entrees.txt` contient, dans l'ordre : `hugo`, `alice`, `alice`, `zoe`, `bruno`, `hugo`, `chloe`, `alice`, `bruno`.

```bash
uniq entrees.txt
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

8 lignes :

```text
hugo
alice
zoe
bruno
hugo
chloe
alice
bruno
```

</details>

<details><summary>Rappel</summary>

**Rappel · `uniq`** — `uniq f` n'affiche qu'une seule fois les lignes identiques **qui se suivent**. Comme `sort`, il sait aussi lire un tube.

</details>

<details><summary>Indice</summary>

Dans la liste des 9 lignes, quelles lignes identiques sont côte à côte ?

</details>

<details><summary>Solution</summary>

```bash
uniq entrees.txt
```

**Décomposition**

- Seuls les deux `alice` des lignes 2 et 3 sont voisins : `uniq` les fusionne en un seul.
- Les autres doublons (`hugo`, le 3e `alice`, `bruno`) sont séparés par d'autres lignes : `uniq` ne les voit pas. On passe de 9 à 8 lignes.
- Pour supprimer tous les doublons avec `uniq`, il faut d'abord rendre les lignes identiques voisines : c'est ce que fait un tri.

**Exactitude**

- Ce qu'on retient souvent : « `uniq` a besoin d'un fichier trié ». Ce qui se passe réellement : `uniq` a besoin que les lignes identiques soient **côte à côte**. Le tri est le moyen habituel d'y arriver, pas une obligation.

**Erreur classique**

- Croire que `uniq` fait la même chose que `sort -u` (ex 4) : ici, il reste des doublons.

</details>

### Ex 6 · P1 · sort -t -k

**Dossier :** `~/entrainement/flux`

**Consigne :** Trie les colis de `colis.txt` par ville de destination (2e champ).

**Résultat attendu :**

```text
c033:arras:9
c087:brest:3
c092:caen:25
c215:dijon:100
c104:lyon:7
c201:lyon:12
c150:metz:42
c178:nice:10
```

<details><summary>Rappel</summary>

**Rappel · trier sur un champ (`-t` et `-k`)** — `sort -t'sep' -kN,N f` trie selon le champ numéro N seulement, les champs étant séparés par le caractère `sep`. `-t` et `-k` vont ensemble : c'est une seule notion.

- `-kN,N` : le champ N seul. `-kN` (sans `,N`) : du champ N jusqu'à la fin de la ligne.
- Sans `-t`, les champs sont séparés par des blancs (un ou plusieurs espaces).
- Les options `-n`, `-r` et `-u` se combinent avec `-k`.

</details>

<details><summary>Indice</summary>

Quel caractère sépare les champs dans `colis.txt` ? Et quel est le numéro du champ « ville » ?

</details>

<details><summary>Solution</summary>

```bash
sort -t: -k2,2 colis.txt
```

**Décomposition**

- `-t:` : les champs sont séparés par `:`. Pas besoin de guillemets pour `:`.
- `-k2,2` : trier sur le champ 2 seul, la ville.
- Les deux colis pour `lyon` sont à égalité sur la ville. `sort` les départage en comparant les lignes entières : `c104…` passe avant `c201…`.

**Erreur classique**

- Oublier `-t:` : `sort -k2,2 colis.txt`. Sans `-t`, `sort` cherche des espaces. Il n'y en a aucun, donc toute la ligne forme le champ 1 et le champ 2 est vide. Les colis sortent triés par numéro (`c033`, `c087`, `c092`, `c104`…), pas par ville.

</details>

### Ex 7 · P1 · cut -d -f

**Dossier :** `~/entrainement/flux`

**Consigne :** Affiche seulement la ville de destination de chaque colis de `colis.txt`, dans l'ordre du fichier.

**Résultat attendu :**

```text
lyon
brest
dijon
arras
nice
lyon
caen
metz
```

<details><summary>Rappel</summary>

**Rappel · `cut` par champs (`-d` et `-f`)** — `cut -d'sep' -fN f` n'affiche que le champ numéro N de chaque ligne, les champs étant séparés par `sep`. `-d` et `-f` vont ensemble : c'est une seule notion.

- Plusieurs champs : `-f1,3`. Une plage : `-f2-4`.
- Le fichier lui-même n'est pas modifié.

</details>

<details><summary>Indice</summary>

Le séparateur et le numéro du champ sont les mêmes qu'à l'ex 6. Cette fois, on extrait au lieu de trier.

</details>

<details><summary>Solution</summary>

```bash
cut -d: -f2 colis.txt
```

**Décomposition**

- `-d:` : le séparateur est `:`.
- `-f2` : on garde le champ 2 de chaque ligne.

**Erreur classique**

- Oublier `-d` : `cut -f2 colis.txt` affiche les lignes **entières**. Sans `-d`, `cut` cherche une tabulation, n'en trouve pas, et recopie alors la ligne telle quelle, sans message d'erreur.

</details>

### Ex 8 · P1 · cut -c

**Dossier :** `~/entrainement/flux`

**Consigne :** Affiche seulement l'heure pleine de chaque vente de `caisse.log` (`08`, `09`…), en découpant **par position de caractères**, pas par champ.

**Résultat attendu :**

```text
08
08
08
08
09
09
10
10
10
11
```

<details><summary>Rappel</summary>

**Rappel · `cut` par caractères (`-c`)** — `cut -cD-F f` n'affiche que les caractères situés aux positions D à F de chaque ligne. La 1re position est 1.

- `-c3` : le 3e caractère seul. `-c5-` : du 5e caractère jusqu'à la fin de la ligne.

</details>

<details><summary>Indice</summary>

Sur la ligne `08:02 cafe`, à quelles positions se trouvent les deux chiffres de l'heure ?

</details>

<details><summary>Solution</summary>

```bash
cut -c1-2 caisse.log
```

**Décomposition**

- `-c1-2` : les caractères 1 et 2 de chaque ligne, c'est-à-dire l'heure.
- Ici, `cut -d: -f1 caisse.log` donne le même résultat. Mais `-c` ne dépend d'aucun séparateur : c'est lui qu'on utilise sur des colonnes alignées (ex 24).

**Erreurs classiques**

- `cut -c2` : seulement le 2e caractère (`8`, `8`, `8`…).
- `cut -c0-2` : les positions commencent à 1.
  `cut: byte/character positions are numbered from 1`
  (FR : `cut: les positions d'octets/caractères sont numérotées à partir de 1`)

</details>

---

## Palier 3 — Niveau cours (ex 9 à 17)

Trois ou quatre commandes à enchaîner, avec les notions des séries 1 à 3. Pas de rappel : si tu as oublié une syntaxe, rouvre le rappel de l'exercice du palier 1 qui l'a introduite, ou regarde le mémo en fin de fichier.

### Ex 9 · P3 · trier sans l'en-tête et enregistrer

**Dossier :** `~/entrainement/flux`

**Consigne :** En une seule ligne : enregistre dans `par_prenom.txt` tous les adhérents de `adherents.txt`, **sans l'en-tête**, triés par prénom. À l'écran, n'affiche que les 3 premiers de ce classement.

**Résultat attendu :**

- À l'écran :

```text
roux;emma;laval;judo;250
laval;julie;nantes;tennis;100
moreau;karim;laval;natation;9
```

- `par_prenom.txt` contient 9 lignes, de `roux;emma;laval;judo;250` à `henry;yann;nantes;natation;63`.

<details><summary>Indice</summary>

Retire l'en-tête **avant** de trier. Ensuite, une copie complète part dans le fichier en chemin, et seul le début arrive à l'écran.

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 adherents.txt | sort -t';' -k2,2 | tee par_prenom.txt | head -n 3
```

**Décomposition**

- `tail -n +2 adherents.txt` : les 9 adhérents, sans l'en-tête.
- `sort -t';' -k2,2` : tri sur le prénom (champ 2). Le `;` est entre guillemets.
- `tee par_prenom.txt` : copie des 9 lignes triées dans le fichier.
- `head -n 3` : seules les 3 premières arrivent à l'écran.

**Erreurs classiques**

- Retirer l'en-tête **après** le tri : `sort -t';' -k2,2 adherents.txt | tail -n +2 | …`. L'en-tête a été trié avec les autres : son champ 2 est `prenom`, rangé entre `omar` et `yann`. `tail -n +2` enlève alors la 1re ligne triée, celle d'**emma**, et l'en-tête reste au milieu.
- Écrire `-t;` sans guillemets : le shell coupe la commande au `;`. Tu obtiens `sort: option requires an argument -- 't'` (FR : `sort : l'option requiert un argument -- t`), puis un message qui se termine par `-k2,2: command not found` (FR : `-k2,2 : commande introuvable`).

</details>

### Ex 10 · P3 · les dernières villes, sans doublon

**Dossier :** `~/entrainement/flux`

**Consigne :** Affiche les 4 villes de destination de `colis.txt` qui viennent **en dernier** dans l'ordre alphabétique, de la dernière vers la première, chaque ville une seule fois.

**Résultat attendu :**

```text
nice
metz
lyon
dijon
```

<details><summary>Indice</summary>

Trois étapes : extraire la colonne, la trier dans le bon sens en éliminant les doublons, garder le début.

</details>

<details><summary>Solution</summary>

```bash
cut -d: -f2 colis.txt | sort -r -u | head -n 4
```

**Décomposition**

- `cut -d: -f2 colis.txt` : les 8 villes, dans l'ordre du fichier.
- `sort -r -u` : ordre inverse, sans doublon : `nice`, `metz`, `lyon`, `dijon`, `caen`, `brest`, `arras`.
- `head -n 4` : les 4 premières.

**Erreur classique**

- Oublier `-u` : `lyon` apparaît deux fois, et la liste s'arrête à `nice`, `metz`, `lyon`, `lyon`.

</details>

### Ex 11 · P3 · le meilleur adhérent

**Dossier :** `~/entrainement/flux`

**Consigne :** Affiche seulement le **prénom** de l'adhérent qui a le plus de points.

**Résultat attendu :**

```text
emma
```

<details><summary>Indice</summary>

Classe les adhérents par points, prends la ligne du bon bout, puis découpe-la.

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 adherents.txt | sort -t';' -k5,5 -n | tail -n 1 | cut -d';' -f2
```

**Décomposition**

- `tail -n +2 adherents.txt` : sans l'en-tête.
- `sort -t';' -k5,5 -n` : tri numérique sur les points (champ 5), du plus petit au plus grand.
- `tail -n 1` : la dernière ligne, donc le plus grand nombre de points (`roux;emma;laval;judo;250`).
- `cut -d';' -f2` : le prénom.
- Ici, oublier `tail -n +2` au début ne change pas le résultat. L'ex 18 montre pourquoi, et dans quel cas ça change tout.

**Erreur classique**

- Oublier `-n` : tu obtiens `karim`. Comparés caractère par caractère, `9` passe après `250` (parce que `9` vient après `2`), donc 9 points « gagnent ».

</details>

### Ex 12 · P3 · compter des valeurs différentes

**Dossier :** `~/entrainement/flux`

**Consigne :** Combien de villes différentes y a-t-il parmi les adhérents ? Seul le nombre doit s'afficher.

**Résultat attendu :**

```text
4
```

<details><summary>Indice</summary>

L'en-tête contient le mot `ville` : il ne doit pas être compté. Ensuite : extraire la colonne, éliminer les doublons, compter.

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 adherents.txt | cut -d';' -f3 | sort -u | wc -l
```

**Décomposition**

- `tail -n +2 adherents.txt` : sans l'en-tête.
- `cut -d';' -f3` : les 9 villes.
- `sort -u` : `angers`, `laval`, `nantes`, `rennes`, chacune une fois.
- `wc -l` : `4`.
- Autre solution correcte : `sort | uniq` à la place de `sort -u`.
- `laval` est aussi un nom (champ 1), mais `cut` ne garde que le champ 3 : il n'est compté qu'une fois, comme ville.

**Erreur classique**

- Sans `tail -n +2` : `5`, car le mot `ville` de l'en-tête est compté comme une ville.

</details>

### Ex 13 · P3 · un classement par points

**Dossier :** `~/entrainement/flux`

**Consigne :** Affiche le nom et le prénom de chaque adhérent, sans l'en-tête, **du plus de points au moins de points**.

**Résultat attendu :**

```text
roux;emma
laval;julie
laval;marc
henry;yann
garnier;lucie
blanc;nina
petit;omar
moreau;karim
fabre;leo
```

<details><summary>Indice</summary>

Le tri se fait sur les points, mais l'affichage ne garde que deux champs : dans quel ordre faire le tri et le découpage ?

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 adherents.txt | sort -t';' -k5,5 -n -r | cut -d';' -f1,2
```

**Décomposition**

- `tail -n +2 adherents.txt` : sans l'en-tête.
- `sort -t';' -k5,5 -n -r` : tri numérique sur les points, du plus grand au plus petit.
- `cut -d';' -f1,2` : seulement le nom et le prénom.

**Exactitude**

- Ce qu'attend le cours (corrigé du TP, question 4, solution 1) : retirer l'en-tête **à la fin** avec `head -n -1`, en comptant sur le fait qu'il est trié en dernier. Ce qui se passe réellement : c'est vrai ici avec `-n -r`, mais faux dès que l'ordre change (en tri croissant, l'en-tête passe en premier : ex 18). `tail -n +2` au début marche dans tous les cas.

**Erreurs classiques**

- Oublier `tail -n +2` : la dernière ligne affichée est `nom;prenom`.
- Découper avant de trier : après `cut -d';' -f1,2`, il n'y a plus de champ 5, et le tri sur les points n'a plus rien à lire.

</details>

### Ex 14 · P3 · deux fichiers en une seule ligne

**Dossier :** `~/entrainement/flux`

**Consigne :** En une seule ligne, **sans rien afficher** : enregistre dans `colis_tries.txt` les colis du plus lourd au plus léger, et dans `numeros.txt` seulement leurs numéros, dans le même ordre. Affiche ensuite le contenu de `numeros.txt`.

**Résultat attendu :**

- Pendant la ligne de commande : rien à l'écran.
- Contenu de `numeros.txt` :

```text
c215
c150
c092
c201
c178
c033
c104
c087
```

- `colis_tries.txt` contient les 8 colis complets, de `c215:dijon:100` à `c087:brest:3`.

<details><summary>Indice</summary>

Le fichier complet est une copie prise au milieu du tube ; le fichier des numéros reçoit le bout du tube.

</details>

<details><summary>Solution</summary>

```bash
sort -t: -k3,3 -n -r colis.txt | tee colis_tries.txt | cut -d: -f1 > numeros.txt
cat numeros.txt
```

**Décomposition**

- `sort -t: -k3,3 -n -r colis.txt` : tri numérique sur le poids (champ 3), du plus lourd au plus léger.
- `tee colis_tries.txt` : copie des lignes complètes triées.
- `cut -d: -f1` : les numéros seuls.
- `> numeros.txt` : le bout du tube va dans le fichier, donc rien ne s'affiche.

**Erreur classique**

- Oublier `-n` : le tri compare les caractères, et c'est `c033` (9 kg) qui arrive en tête, parce que `9` vient après `1` dans `100`.

</details>

### Ex 15 · P3 · les articles du début de matinée

**Dossier :** `~/entrainement/flux`

**Consigne :** Affiche les articles vendus **avant 9 h**, chacun une seule fois, par ordre alphabétique. `caisse.log` est dans l'ordre chronologique.

**Résultat attendu :**

```text
cafe
chocolat
the
```

<details><summary>Indice</summary>

Combien de ventes ont eu lieu avant 9 h ? Elles sont toutes en haut du fichier. Dans chaque ligne, l'article est séparé de l'heure par un espace.

</details>

<details><summary>Solution</summary>

```bash
head -n 4 caisse.log | cut -d' ' -f2 | sort -u
```

**Décomposition**

- `head -n 4 caisse.log` : les 4 ventes de 08:02 à 08:50.
- `cut -d' ' -f2` : l'article (champ 2, séparateur espace, entre guillemets).
- `sort -u` : par ordre alphabétique, chacun une fois.

**Erreurs classiques**

- `uniq` au lieu de `sort -u` : `cafe`, `the`, `chocolat`. Ici il ne reste pas de doublon (les deux `cafe` étaient voisins), mais l'ordre n'est pas alphabétique.
- L'espace sans guillemets : `cut -d -f2` prend `-f2` pour le séparateur.
  `cut: the delimiter must be a single character`
  (FR : `cut: le délimiteur doit être un seul caractère`)

</details>

### Ex 16 · P3 · le plus grand numéro de compte

**Dossier :** `~/entrainement/flux` (le fichier est ailleurs, mais n'importe quel dossier convient)

**Consigne :** `/etc/passwd` liste les comptes du système, une ligne par compte, champs séparés par `:`. Le 1er champ est le login, le 3e l'UID (le numéro du compte). Affiche seulement le **login** du compte qui a le **plus grand** UID.

**Résultat attendu :**

```text
nobody
```

Le contenu de `/etc/passwd` varie d'une machine à l'autre, mais sur Ubuntu le plus grand UID est toujours celui de `nobody` (65534), un compte spécial sans droits. Tout le monde peut lire ce fichier : pas besoin de `sudo`.

<details><summary>Indice</summary>

Même démarche qu'à l'ex 11, avec un autre fichier et un autre séparateur. Il n'y a pas d'en-tête ici.

</details>

<details><summary>Solution</summary>

```bash
sort -t: -k3,3 -n /etc/passwd | tail -n 1 | cut -d: -f1
```

**Décomposition**

- `sort -t: -k3,3 -n /etc/passwd` : tri numérique sur l'UID.
- `tail -n 1` : la ligne au plus grand UID.
- `cut -d: -f1` : le login.

**Erreur classique**

- Oublier `-n` : c'est un autre compte qui sort, souvent un compte système dont l'UID commence par `9` (comme `998`). Comparés caractère par caractère, `998` passe après `65534`, parce que `9` vient après `6`.

</details>

### Ex 17 · P3 · les trois premiers comptes

**Dossier :** `~/entrainement/flux`

**Consigne :** En une ligne : affiche le login et l'UID des 3 comptes de `/etc/passwd` qui ont les **plus petits** UID, sous la forme `login:uid`, et enregistre-les en même temps dans `petits_uid.txt`.

**Résultat attendu :**

- À l'écran :

```text
root:0
daemon:1
bin:2
```

- `petits_uid.txt` contient les mêmes 3 lignes. Ces trois comptes existent avec ces numéros sur tous les Ubuntu.

<details><summary>Indice</summary>

Le même tri qu'à l'ex 16, mais on garde l'autre bout. `cut` sait extraire plusieurs champs à la fois.

</details>

<details><summary>Solution</summary>

```bash
sort -t: -k3,3 -n /etc/passwd | head -n 3 | cut -d: -f1,3 | tee petits_uid.txt
```

**Décomposition**

- `sort -t: -k3,3 -n /etc/passwd` : tri numérique sur l'UID, du plus petit au plus grand.
- `head -n 3` : les 3 plus petits.
- `cut -d: -f1,3` : le login et l'UID, séparés par `:` comme dans le fichier.
- `tee petits_uid.txt` : enregistre et affiche.

**Erreur classique**

- Une plage au lieu d'une liste : `-f1-3` garde aussi le champ 2, qui vaut `x` dans `/etc/passwd`. Tu obtiens `root:x:0`.

</details>

---

## Palier 5 — Dépassement (ex 18 à 30)

Un peu au-dessus du cours : les cas où les outils ne font pas ce qu'on croit, et deux éléments hors cours.

### Ex 18 · P5 · l'en-tête et le tri numérique (prédiction)

**Dossier :** `~/entrainement/flux`

**Consigne :** Cette commande veut afficher l'adhérent qui a le **moins** de points. Écris ta prédiction : qu'affiche-t-elle vraiment ? Lance-la, puis corrige-la pour obtenir le bon adhérent.

```bash
sort -t';' -k5,5 -n adherents.txt | head -n 1
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

La commande donnée affiche l'en-tête :

```text
nom;prenom;ville;sport;points
```

La commande corrigée affiche :

```text
fabre;leo;rennes;tennis;8
```

</details>

<details><summary>Indice</summary>

Pour un tri numérique, quelle valeur a le mot `points` ?

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 adherents.txt | sort -t';' -k5,5 -n | head -n 1
```

**Décomposition**

- Pour `sort -n`, un champ qui ne commence pas par un chiffre vaut **0**. Le mot `points` vaut donc 0, moins que 8 : l'en-tête passe en tête du tri croissant.
- À l'ex 11, on prenait le **plus grand** (`tail -n 1`) : l'en-tête, à l'autre bout, ne gênait pas. Ici, on prend le plus petit, et il gêne.
- La correction retire l'en-tête avant le tri.

**Exactitude**

- Ce qu'on croit : « l'en-tête n'est pas un nombre, `sort -n` va le laisser de côté ». Ce qui se passe réellement : il vaut 0, et passe en premier en tri croissant, en dernier en tri décroissant.

**Erreur classique**

- Contourner avec `head -n 2 | tail -n 1` : ça marche ici, mais ça casse dès que l'en-tête n'est plus en premier. C'est la même fragilité que `head -n -1` (ex 13).

</details>

### Ex 19 · P5 · garder l'en-tête en haut du classement

**Dossier :** `~/entrainement/flux`

**Consigne :** Crée `classement_complet.txt` : la ligne d'en-tête d'abord, puis tous les adhérents du plus de points au moins de points. Affiche-le.

**Résultat attendu :** contenu de `classement_complet.txt` :

```text
nom;prenom;ville;sport;points
roux;emma;laval;judo;250
laval;julie;nantes;tennis;100
laval;marc;angers;natation;72
henry;yann;nantes;natation;63
garnier;lucie;rennes;tennis;45
blanc;nina;angers;judo;31
petit;omar;nantes;judo;10
moreau;karim;laval;natation;9
fabre;leo;rennes;tennis;8
```

<details><summary>Indice</summary>

Deux commandes : la 1re crée le fichier avec l'en-tête seul ; la 2e y ajoute les données triées.

</details>

<details><summary>Solution</summary>

```bash
head -n 1 adherents.txt > classement_complet.txt
tail -n +2 adherents.txt | sort -t';' -k5,5 -n -r >> classement_complet.txt
cat classement_complet.txt
```

**Décomposition**

- `head -n 1 adherents.txt > classement_complet.txt` : crée le fichier avec la seule ligne d'en-tête.
- `tail -n +2 … | sort … -n -r` : les données triées, sans l'en-tête.
- `>> classement_complet.txt` : ajoutées sous l'en-tête.

**Erreurs classiques**

- `>` dans la 2e commande : l'en-tête est écrasé.
- Trier le fichier entier : `sort … -n -r adherents.txt` met l'en-tête (qui vaut 0) **en dernier**.

</details>

### Ex 20 · P5 · trier sur deux clés

**Dossier :** `~/entrainement/flux`

**Consigne :** Affiche les adhérents (sans l'en-tête) **regroupés par sport**, sports dans l'ordre alphabétique, et, dans chaque sport, du plus de points au moins de points.

**Résultat attendu :**

```text
roux;emma;laval;judo;250
blanc;nina;angers;judo;31
petit;omar;nantes;judo;10
laval;marc;angers;natation;72
henry;yann;nantes;natation;63
moreau;karim;laval;natation;9
laval;julie;nantes;tennis;100
garnier;lucie;rennes;tennis;45
fabre;leo;rennes;tennis;8
```

<details><summary>Rappel</summary>

**Rappel · options propres à une clé (hors cours)** — on peut donner plusieurs clés : `sort` trie sur la 1re, et ne regarde la 2e qu'en cas d'égalité sur la 1re. Une lettre **collée** à une clé ne s'applique qu'à elle :

- `-kN,Nn` : cette clé est numérique ; `-kN,Nr` : cette clé est en ordre inverse ; `-kN,Nnr` : les deux.
- Les options écrites à part (`-n`, `-r`) s'appliquent à **toutes** les clés qui n'ont pas leurs propres lettres.

</details>

<details><summary>Indice</summary>

La 1re clé regroupe, la 2e classe à l'intérieur de chaque groupe. Seule la 2e est numérique et inversée.

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 adherents.txt | sort -t';' -k4,4 -k5,5nr
```

**Décomposition**

- `-k4,4` : 1re clé, le sport, en ordre alphabétique normal.
- `-k5,5nr` : 2e clé, les points, numérique (`n`) et inversée (`r`), utilisée seulement entre adhérents du même sport.

**Erreur classique**

- Écrire `-n -r` à part : `sort -t';' -k4,4 -k5,5 -n -r`. Les deux options s'appliquent alors aussi au sport : lu comme un nombre, `judo` vaut 0, comme `natation` et `tennis`. La 1re clé ne départage plus rien, et tu obtiens un classement par points seuls, sports mélangés (`roux` 250, `laval;julie` 100, `laval;marc` 72…).

</details>

### Ex 21 · P5 · `-k2` ou `-k2,2` ? (prédiction)

**Dossier :** `~/entrainement/flux`

**Consigne :** Ces deux commandes ne diffèrent que par `,2`. Écris ta prédiction : les deux affichages sont-ils identiques ? Si non, quelles lignes changent, et pourquoi ? Lance-les ensuite.

```bash
sort -t: -k2,2 colis.txt
sort -t: -k2 colis.txt
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

Avec `-k2,2` :

```text
c033:arras:9
c087:brest:3
c092:caen:25
c215:dijon:100
c104:lyon:7
c201:lyon:12
c150:metz:42
c178:nice:10
```

Avec `-k2` :

```text
c033:arras:9
c087:brest:3
c092:caen:25
c215:dijon:100
c201:lyon:12
c104:lyon:7
c150:metz:42
c178:nice:10
```

Seuls les deux colis pour `lyon` échangent leur place.

</details>

<details><summary>Indice</summary>

Les deux colis pour `lyon` sont à égalité sur la ville. Avec `-k2`, la clé s'arrête-t-elle à la ville ?

</details>

<details><summary>Solution</summary>

```bash
sort -t: -k2,2 colis.txt
sort -t: -k2 colis.txt
```

**Décomposition**

- `-k2,2` : la clé est `lyon` pour les deux colis, à égalité. `sort` départage avec la ligne entière : `c104…` avant `c201…`.
- `-k2` : la clé va du champ 2 jusqu'à la fin de la ligne : `lyon:7` contre `lyon:12`. Comparés caractère par caractère, `1` vient avant `7`, donc `lyon:12` passe en premier.
- Ce n'est **pas** un tri par poids : sans `-n`, 12 passe avant 7 seulement parce que le caractère `1` vient avant `7`.

**Erreur classique**

- Écrire `-k2` en pensant « le champ 2 ». La plupart du temps, ça donne le même résultat, et l'erreur passe inaperçue jusqu'à la première égalité. Règle : toujours `-kN,N`.

</details>

### Ex 22 · P5 · `sort -u` avec une clé (prédiction)

**Dossier :** `~/entrainement/flux`

**Consigne :** Écris ta prédiction : combien de lignes affiche cette commande, et lesquelles ? Lance-la ensuite.

```bash
tail -n +2 adherents.txt | sort -t';' -k4,4 -u
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

3 lignes, une par sport :

```text
petit;omar;nantes;judo;10
moreau;karim;laval;natation;9
laval;julie;nantes;tennis;100
```

</details>

<details><summary>Indice</summary>

Avec `-k`, `sort` ne compare que la clé. Pour `-u`, deux adhérents qui font le même sport sont-ils des « doublons » ?

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 adherents.txt | sort -t';' -k4,4 -u
```

**Décomposition**

- `-u` supprime les lignes « identiques » ; avec `-k4,4`, identique veut dire **même sport**, même si tout le reste de la ligne diffère.
- Pour chaque sport, `sort` garde la **première ligne rencontrée** dans le fichier : `laval;julie` (1er tennis, ligne 2), `moreau;karim` (1re natation, ligne 3), `petit;omar` (1er judo, ligne 5).
- Les 6 autres adhérents disparaissent.

**Exactitude**

- Ce qu'on croit : « `sort -u` supprime les lignes en double ». Ce qui se passe réellement : avec `-k`, il dédoublonne **sur la clé seulement**, pas sur la ligne entière.

**Erreur classique**

- Utiliser `sort -u -k…` pour « nettoyer » un fichier : des lignes différentes disparaissent sans prévenir. Pour la liste des sports sans doublon, on extrait d'abord la colonne, puis on dédoublonne.

</details>

### Ex 23 · P5 · `cut` et l'ordre des champs (prédiction)

**Dossier :** `~/entrainement/flux`

**Consigne :** On veut les points **avant** le prénom. Écris ta prédiction : qu'affiche cette commande ? Lance-la ensuite.

```bash
cut -d';' -f5,2 adherents.txt | head -n 3
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
prenom;points
julie;100
karim;9
```

Le prénom reste devant.

</details>

<details><summary>Indice</summary>

`cut` parcourt chaque ligne de gauche à droite. Tient-il compte de l'ordre dans lequel tu écris les numéros ?

</details>

<details><summary>Solution</summary>

```bash
cut -d';' -f5,2 adherents.txt | head -n 3
```

**Décomposition**

- `-f5,2` désigne un **ensemble** de champs, {2, 5}. `cut` les recopie toujours dans l'ordre où ils sont dans la ligne : `-f5,2` donne exactement la même chose que `-f2,5`.
- Pour vraiment inverser deux colonnes, `cut` ne suffit pas : il faut un autre outil (comme `awk`), hors de ce module.

**Erreur classique**

- Croire que `-f5,2` met le champ 5 en premier. Aucun message ne prévient.

</details>

### Ex 24 · P5 · colonnes alignées par des espaces

**Dossier :** `~/entrainement/flux`

**Consigne :** `serveurs.txt` a des colonnes alignées avec plusieurs espaces, comme la sortie de `ps -ef`. Affiche **seulement la charge** (2e colonne) de chaque serveur, triée de la plus faible à la plus forte.

**Résultat attendu :** les nombres sont alignés à droite, avec des espaces devant :

```text
  7
  9
 10
 12
 45
100
```

<details><summary>Indice</summary>

Essaie d'abord de découper par champ avec l'espace comme séparateur : que se passe-t-il ? Les colonnes sont alignées : la charge occupe toujours les caractères 11 à 13.

</details>

<details><summary>Solution</summary>

```bash
cut -c11-13 serveurs.txt | sort -n
```

**Décomposition**

- `cut -c11-13` : les caractères 11 à 13 de chaque ligne, là où se trouve la charge.
- `sort -n` : tri numérique. Il ignore les espaces devant les nombres.
- Autre solution correcte : `sort -k2,2 -n serveurs.txt | cut -c11-13`. Sans `-t`, `sort` sépare les champs sur les blancs et regroupe les espaces consécutifs : `-k2,2` désigne bien la 2e colonne.

**Exactitude**

- `cut` ne sait pas regrouper plusieurs espaces consécutifs. Avec `-d' '`, **chaque** espace termine un champ, et entre deux espaces voisins il y a un champ vide. `sort`, lui, les regroupe.

**Erreur classique**

- `cut -d' ' -f2 serveurs.txt` : 6 lignes **vides**. Sur `web01      12  paris`, le champ 1 est `web01`, et le champ 2 est le « rien » entre le 1er et le 2e espace.

</details>

### Ex 25 · P5 · `uniq` sans tri (prédiction)

**Dossier :** `~/entrainement/flux`

**Consigne :** Écris ta prédiction : combien de lignes affiche chacune de ces deux commandes ? Rappel : `caisse.log` est dans l'ordre chronologique. Lance-les ensuite.

```bash
cut -c1-2 caisse.log | uniq
cut -d' ' -f2 caisse.log | uniq
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

1re commande, 4 lignes, chaque heure une seule fois :

```text
08
09
10
11
```

2e commande, 8 lignes, avec des doublons :

```text
cafe
the
chocolat
cafe
the
jus
chocolat
cafe
```

</details>

<details><summary>Indice</summary>

`uniq` ne fusionne que des lignes identiques voisines. Dans un journal chronologique, les ventes d'une même heure sont-elles voisines ? Et les ventes d'un même article ?

</details>

<details><summary>Solution</summary>

```bash
cut -c1-2 caisse.log | uniq
cut -d' ' -f2 caisse.log | uniq
```

**Décomposition**

- Les heures d'un journal chronologique sont déjà **regroupées** : les quatre `08` se suivent, puis les deux `09`… `uniq` suffit, sans tri.
- Les articles, eux, sont dispersés : `cafe` revient à 08:02, 09:12 et 11:10. `uniq` ne fusionne que les deux premiers `cafe`, voisins, et les `the` de 09:40 et 10:03.

**Exactitude**

- Ce qu'on retient souvent : « `uniq` a besoin d'un fichier trié ». Ce qui se passe réellement : il faut que les lignes identiques soient **voisines**. Un journal chronologique l'est déjà pour l'heure, pas pour le reste.

**Erreur classique**

- Conclure « `uniq` marche sans tri » à partir de la 1re commande : ce n'est vrai que si les valeurs sont déjà groupées.

</details>

### Ex 26 · P5 · compter chaque valeur

**Dossier :** `~/entrainement/flux`

**Consigne :** Affiche, pour chaque article de `caisse.log`, le nombre de fois où il a été vendu, articles par ordre alphabétique.

**Résultat attendu :** chaque nombre est précédé d'espaces d'alignement :

```text
      4 cafe
      2 chocolat
      1 jus
      3 the
```

<details><summary>Rappel</summary>

**Rappel · l'option `-c` de uniq (hors cours)** — `uniq -c f` fait comme `uniq`, mais écrit devant chaque ligne gardée le nombre de lignes identiques voisines qu'elle remplace (*count*).

Effet : les lignes `a`, `a`, `b` donnent `      2 a` puis `      1 b`.

</details>

<details><summary>Indice</summary>

Les ventes d'un même article ne sont pas voisines (ex 25) : il faut les regrouper avant de compter.

</details>

<details><summary>Solution</summary>

```bash
cut -d' ' -f2 caisse.log | sort | uniq -c
```

**Décomposition**

- `cut -d' ' -f2 caisse.log` : les 10 articles vendus.
- `sort` : regroupe les articles identiques, par ordre alphabétique.
- `uniq -c` : une ligne par article, précédée de son nombre de ventes.

**Erreur classique**

- Oublier `sort` : `uniq -c` compte des morceaux. Tu obtiens 8 lignes, dont trois pour `cafe` (`2`, `1` et `1`) au lieu d'une seule ligne `4 cafe`.

</details>

### Ex 27 · P5 · l'heure la plus chargée

**Dossier :** `~/entrainement/flux`

**Consigne :** Affiche l'heure pleine où il y a eu **le plus** de ventes, avec son nombre de ventes.

**Résultat attendu :**

```text
      4 08
```

<details><summary>Indice</summary>

Compte les ventes par heure comme à l'ex 26 (un tri préalable est-il nécessaire ici ? Revois l'ex 25), puis classe ces compteurs.

</details>

<details><summary>Solution</summary>

```bash
cut -c1-2 caisse.log | uniq -c | sort -n -r | head -n 1
```

**Décomposition**

- `cut -c1-2 caisse.log` : les heures.
- `uniq -c` : le nombre de ventes par heure (`4 08`, `2 09`, `3 10`, `1 11`). Pas besoin de trier avant : les heures sont déjà groupées (ex 25).
- `sort -n -r` : du plus grand compteur au plus petit. `-n` ignore les espaces devant les nombres.
- `head -n 1` : le premier.
- Ajouter un `sort` avant `uniq -c` ne change rien ici, et protège le jour où le journal ne serait plus dans l'ordre.

**Erreur classique**

- Oublier `-n` : ça marche ici par chance, car tous les compteurs n'ont qu'un chiffre. Dès qu'un compteur atteint 10, il passerait derrière 9.

</details>

### Ex 28 · P5 · deux `tee` dans le même tube

**Dossier :** `~/entrainement/flux`

**Consigne :** En une seule ligne, à partir de `adherents.txt` (sans l'en-tête) :

- enregistre la liste triée des sports, **avec** ses doublons, dans `sports_tries.txt` ;
- enregistre la même liste **sans** doublon dans `sports_uniques.txt` ;
- affiche seulement le nombre de sports différents.

**Résultat attendu :**

- À l'écran :

```text
3
```

- `sports_tries.txt` contient 9 lignes (trois `judo`, trois `natation`, trois `tennis`).
- `sports_uniques.txt` contient 3 lignes : `judo`, `natation`, `tennis`.

<details><summary>Indice</summary>

`tee` peut apparaître deux fois dans le même tube : une copie avant la suppression des doublons, une après. Pour pouvoir copier la liste triée avec ses doublons, le tri et la suppression des doublons doivent être deux étapes séparées.

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 adherents.txt | cut -d';' -f4 | sort | tee sports_tries.txt | uniq | tee sports_uniques.txt | wc -l
```

**Décomposition**

- `tail -n +2 … | cut -d';' -f4` : les 9 sports, sans l'en-tête.
- `sort` : regroupés, doublons compris.
- `tee sports_tries.txt` : 1re copie, avec les doublons.
- `uniq` : un exemplaire de chaque sport (ils sont voisins après le tri).
- `tee sports_uniques.txt` : 2e copie, sans doublon.
- `wc -l` : `3`.

**Erreur classique**

- `sort -u` à la place de `sort` : les doublons disparaissent dès le tri, et `sports_tries.txt` ne contient que 3 lignes.

</details>

### Ex 29 · P5 · trier un fichier sur lui-même

**Dossier :** `~/entrainement/flux`

**Consigne :** Crée `scores_copie.txt`, une copie de `scores.txt`. Puis trie cette copie numériquement de façon que le résultat se retrouve **dans `scores_copie.txt` lui-même**, sans le vider. Affiche-le.

**Résultat attendu :** contenu final de `scores_copie.txt` :

```text
7
9
10
25
42
100
```

<details><summary>Indice</summary>

Une commande ne peut pas lire et écrire le même fichier par redirection (série 1, ex 30) : passe par un fichier intermédiaire.

</details>

<details><summary>Solution</summary>

```bash
cat scores.txt > scores_copie.txt
sort -n scores_copie.txt > scores_tmp.txt
cat scores_tmp.txt > scores_copie.txt
cat scores_copie.txt
```

**Décomposition**

- `cat scores.txt > scores_copie.txt` : la copie de travail.
- `sort -n … > scores_tmp.txt` : le résultat trié va dans un fichier intermédiaire.
- `cat scores_tmp.txt > scores_copie.txt` : on le recopie dans la copie, qui n'est plus en cours de lecture.

**Erreur classique**

- `sort -n scores_copie.txt > scores_copie.txt` : le fichier est **vide** (`wc -l` affiche `0`), sans aucun message. Le shell vide le fichier en préparant `>`, avant même que `sort` ne commence à le lire.

**Pour aller plus loin**

- `sort` a une option pour ça, hors cours : `-o fichier` écrit le résultat dans le fichier une fois **toute** la lecture terminée. `sort -n -o scores_copie.txt scores_copie.txt` est donc sans danger.

</details>

### Ex 30 · P5 · le shell le plus répandu

**Dossier :** `~/entrainement/flux`

**Consigne :** Dans `/etc/passwd`, le 7e champ est le programme lancé à la connexion du compte, son « shell ». Affiche le shell **le plus utilisé**, avec le nombre de comptes qui l'utilisent.

**Résultat attendu :** une seule ligne, de la forme :

```text
     21 /usr/sbin/nologin
```

Le nombre varie selon la machine (une vingtaine sur un Ubuntu sous WSL). Sur Ubuntu, le shell est `/usr/sbin/nologin` (d'autres systèmes l'écrivent `/sbin/nologin`) : c'est celui des comptes système, qui ne doivent pas pouvoir ouvrir de session.

<details><summary>Indice</summary>

Même méthode qu'à l'ex 27, mais dans `/etc/passwd`, les comptes au même shell ne sont pas voisins.

</details>

<details><summary>Solution</summary>

```bash
cut -d: -f7 /etc/passwd | sort | uniq -c | sort -n -r | head -n 1
```

**Décomposition**

- `cut -d: -f7 /etc/passwd` : le shell de chaque compte.
- `sort` : regroupe les shells identiques.
- `uniq -c` : le nombre de comptes par shell.
- `sort -n -r | head -n 1` : le plus grand compteur.
- Pour vérifier, retire les deux dernières étapes : `cut -d: -f7 /etc/passwd | sort | uniq -c` affiche tous les shells avec leur nombre. Le plus grand doit être celui de ta réponse.

**Erreur classique**

- Oublier le 1er `sort` : `/usr/sbin/nologin` est compté en plusieurs morceaux, et son compteur affiché est trop petit. Selon la machine, un autre shell peut même passer devant.

</details>

---

## Mémo de la série 3

```text
sort f / sort -r f          → trier les lignes / dans l'ordre inverse
sort -n f                   → tri numérique (sans -n, 100 passe avant 25)
sort -t';' -kN,N f          → trier sur le champ N (toujours -kN,N, ; entre guillemets)
sort -u f                   → trier en gardant chaque ligne une fois (avec -k : la clé seule)
sort -kA,A -kB,Bnr          → deux clés, options propres à une clé (hors cours)
uniq f / uniq -c            → fusionner les lignes identiques VOISINES / et les compter
cut -d';' -fN,M f           → extraire des champs (dans l'ordre du fichier ; un espace = un champ)
cut -cD-F f                 → extraire des caractères par position (colonnes alignées)
tail -n +2 f | sort …       → retirer l'en-tête AVANT de trier
sort f > tmp; cat tmp > f   → trier un fichier sur lui-même (jamais sort f > f)
```

## Je sais faire

- [ ] Trier par ordre alphabétique, inverse ou numérique, et expliquer pourquoi 100 passe avant 25 sans `-n`
- [ ] Trier sur un champ avec `-t` et `-kN,N`, et protéger `;` avec des guillemets
- [ ] Extraire des champs avec `cut -d -f`, ou des caractères avec `cut -c`
- [ ] Retirer l'en-tête avant de trier, ou le garder en haut du résultat
- [ ] Supprimer des doublons avec `sort -u` ou `sort | uniq`, et savoir quand `uniq` seul suffit
- [ ] Compter des valeurs différentes, et compter chaque valeur avec `uniq -c`
- [ ] Trier sur deux clés, dont une numérique inverse
- [ ] Repérer les pièges : `-k2` contre `-k2,2`, `sort -u -k`, `cut -f5,2`, `cut` sur des espaces multiples
- [ ] Trier un fichier sur lui-même sans le vider

---

*Après la série, réponds : « suite », « encore », « plus facile », « plus dur », ou « bloqué ex N : ma commande → ce que j'obtiens ».*
