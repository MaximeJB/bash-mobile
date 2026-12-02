# Linux · Scripts Bash : boucles, calculs et fonctions — Fiche mix-6

**Notions couvertes :** les boucles `for` (liste, motif de fichiers, `{1..5}`, `seq`, forme `(( ; ; ))`), `while` (condition, compteur, lecture de fichier ligne par ligne avec `IFS=` et `read -r`, `< <( )`), `continue`, `break`, `true`, `false` et `:`, l'arithmétique (`(( ))`, `$(( ))`, opérateurs `+ - * / % **`, `++`, `+=`, comparaisons), les redirections `<<<` et `<<` (étiquette protégée ou non, `<<-`), les fonctions (définition, paramètres, `local`, `return`, résultat par `echo` et `$( )`, redéfinition), `source`, et les variables utiles (`$RANDOM`, `$SECONDS`, `$LINENO`, `$$`). En liant tout ce qui précède : `find`, `tar`, `grep`, `cut`, `sort`, `uniq`, `date`, `cron`, les tests `[[ ]]` et les manipulations `${ }` de la fiche mix-5. Hors cours, expliqués quand ils apparaissent : `IFS=` vide, `shopt -s nullglob`, `10#`, `printf` avec largeurs, `declare -f`, `until`, `trap`, `flock`.

**Paliers :** P1 Rappels ×5 · P2 Progression ×8 · P3 Niveau cours ×8 · P5 Dépassement ×39. Le dépassement représente 65 % de la fiche. Il traite des données comme on en traite dans un service informatique : des lots de fichiers, des montants, des journaux d'accès, des fichiers de configuration, et des outils complets qu'on peut planifier.

**Durée estimée :** préparation 10 min, exercices 6 h, à découper en 4 ou 5 séances.

**Vérifié sur :** Ubuntu 24.04 (bash 5.2, GNU coreutils 9.4, util-linux 2.39, ShellCheck 0.9.0), avec un compte non-root `maxime`, un `PATH` standard d'Ubuntu, en anglais (`C.UTF-8` et `en_US.UTF-8`) puis en français (`fr_FR.UTF-8`). La fiche a été exécutée en entier, dans l'ordre : chaque script des solutions a été créé et lancé, les saisies au clavier ont été rejouées, les commandes en arrière-plan, le verrou et les attentes ont réellement tourné, et chaque résultat attendu vient de cette exécution ; chaque « Erreur classique » qui cite un message ou un résultat a été provoquée pour de vrai. Pas testé sur un vrai WSL : l'ex 36 tire au hasard et donne une forme.

**Plan :** Mode d'emploi · 0. Préparation · Palier 1 (ex 1 à 5) · Palier 2 (ex 6 à 13) · Palier 3 (ex 14 à 21) · Palier 5 : A. Des lots de fichiers (ex 22 à 29) · B. Compter juste (ex 30 à 36) · C. Lire un journal d'accès (ex 37 à 44) · D. Fonctions et bibliothèque (ex 45 à 52) · E. Des outils de production (ex 53 à 60) · Mémo · Je sais faire

---

## Mode d'emploi

- **Préparation (section 0) :** tu **copies-colles** 4 blocs gris, numérotés Bloc 1 à Bloc 4, dans l'ordre, sans rien modifier.
- **Exercices :** tu **tapes toi-même** tes commandes et tes scripts. Pour chaque exercice :
  1. lis la **Consigne** ;
  2. écris le script ou la commande, et lance-le ;
  3. compare avec le **Résultat attendu**. Il montre ce qui doit apparaître à l'écran et dans les fichiers, jamais le script.
- **Écrire un script :** avec `vi`, avec `code nom.sh`, ou avec un bloc qui commence par `cat > nom.sh << 'EOF'` et finit par une ligne `EOF`, comme dans la fiche mix-5. Les solutions utilisent ce bloc : il crée le fichier exactement, d'un coup.
- **Boucles dans le terminal :** une boucle se tape aussi directement à l'invite. Après `do`, l'invite devient `> ` tant que `done` n'est pas tapé : c'est normal.
- **Si tu bloques,** ouvre les aides repliées, dans l'ordre :
  1. **Rappel**, quand il existe : la syntaxe d'une notion qui apparaît pour la première fois ;
  2. **Indice** : une question qui oriente ;
  3. **Solution** : le script, son explication morceau par morceau, et l'erreur classique.
- **Saisies au clavier :** quand un script attend une réponse, la consigne indique quoi taper, puis `Entrée`.
- **Copie-colle autorisé :** quand une consigne contient un bloc gris « Prépare : », c'est une mise en place, pas la réponse.
- **Exercices de prédiction (14, 31, 47) :** la consigne donne les commandes. Écris d'abord ta prédiction, lance, puis ouvre le résultat attendu replié.
- **Messages d'erreur :** ils sont donnés en anglais dans le bloc gris, avec la version française juste en dessous. Ton système affiche l'une ou l'autre selon sa langue (bloc 2).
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
mkdir -p ~/entrainement/mix-6 && cd ~/entrainement/mix-6
pwd
```

Tu dois voir :

```text
/home/maxime/entrainement/mix-6
```

⚠️ Chaque nouveau terminal démarre dans ton dossier personnel `~`. Refais `cd ~/entrainement/mix-6` à chaque fois : les scripts de la fiche sont lancés depuis ce dossier.

### 0.4 Bloc 2 — vérifier les outils

Copie-colle ce bloc, puis Entrée :

```bash
for o in bash shellcheck flock tar; do command -v $o >/dev/null && echo "$o OK" || echo "$o MANQUANT"; done
echo "LANG=$LANG"
bash --version | head -n 1 | cut -d' ' -f1-4
```

Tu dois voir ceci (seule la ligne `LANG=` peut différer, et la version de Bash peut être `5.1` ou `5.2`) :

```text
@@PREP:2@@
```

- **Si `shellcheck` est `MANQUANT`** : tape `sudo apt update && sudo apt install -y shellcheck`. Ton mot de passe Linux est demandé, et rien ne s'affiche pendant que tu le tapes : c'est normal. `flock` vient du paquet `util-linux`, toujours installé sur Ubuntu.
- **Langue :** `LANG=C.UTF-8`, ou une valeur qui commence par `en_`, donne des messages en anglais (cas habituel sous WSL) ; `LANG=fr_FR.UTF-8` donne des messages en français.

### 0.5 Bloc 3 — créer les fichiers de données

Vérifie que ta sélection va jusqu'au **dernier** `EOF`. Copie-colle le bloc, puis Entrée.

```bash
cd ~/entrainement/mix-6 && rm -rf ./* ./.[!.]* && mkdir -p donnees logs conf photos notes
cat > donnees/comptes.txt << 'EOF'
root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
www-data:x:33:33:www-data:/var/www:/usr/sbin/nologin
alice:x:1000:1000:Alice Martin:/home/alice:/bin/bash
bob:x:1001:1001:Bob Durand:/home/bob:/bin/sh
carole:x:1002:1002:Carole Petit:/home/carole:/usr/sbin/nologin
EOF
cat > donnees/clients.csv << 'EOF'
nom;ville;montant
Dupont;Toulouse;1200
Martin;Lyon;850
Bernard;Toulouse;430
Petit;Paris;2100
Durand;Lyon;95
Leroy;Toulouse;640
Moreau;Paris;315
Simon;Lille;780
EOF
cat > logs/acces.log << 'EOF'
192.168.1.10 [07/Nov/2026:08:01:12] "GET /index.html" 200 5120
192.168.1.11 [07/Nov/2026:08:03:45] "GET /tarifs.html" 200 3072
10.0.0.5 [07/Nov/2026:08:15:02] "GET /admin" 403 512
192.168.1.10 [07/Nov/2026:09:02:33] "POST /contact" 200 1024
10.0.0.5 [07/Nov/2026:09:05:10] "GET /admin" 403 512
10.0.0.5 [07/Nov/2026:09:05:11] "GET /admin" 403 512
192.168.1.12 [07/Nov/2026:09:30:00] "GET /vieux.html" 404 256
192.168.1.11 [07/Nov/2026:10:12:44] "GET /api/stock" 500 128
192.168.1.10 [07/Nov/2026:10:40:21] "GET /index.html" 200 5120
192.168.1.13 [07/Nov/2026:11:00:05] "GET /api/stock" 500 128
192.168.1.11 [07/Nov/2026:11:20:00] "GET /tarifs.html" 200 3072
10.0.0.5 [07/Nov/2026:11:45:59] "GET /admin" 403 512
EOF
cat > conf/app.conf << 'EOF'
# configuration de l'application
nom=boutique
port=8080
  hote = localhost
journal=/var/log/boutique.log

max_connexions=50
EOF
cat > serveurs.txt << 'EOF'
web01
web02
# bdd01 est en maintenance
bdd01

cache01
EOF
echo "photo 1" > photos/IMG_0001.JPG
echo "photo 2" > photos/IMG_0002.JPG
echo "photo 3" > "photos/Vacances Ete.jpg"
echo "photo 4" > photos/plage.jpeg
echo "pas une photo" > photos/liste.txt
printf 'acheter du cafe\nappeler le support\n' > notes/lundi.txt
printf 'reunion budget\n' > notes/mardi.txt
printf 'ligne 1\nligne 2 sans retour final' > notes/sans_fin.txt
```

Tu dois voir : le terminal réaffiche les lignes collées (parfois avec `> ` devant), puis l'invite revient, **sans aucun message**.

Ce que contiennent ces fichiers (la première ligne du bloc vide le dossier `mix-6` : tu peux le recoller à tout moment pour repartir de zéro) :

- `donnees/comptes.txt` : 6 comptes au format de `/etc/passwd`, comme dans la fiche mix-5.
- `donnees/clients.csv` : un en-tête et 8 clients avec un **montant**, pour les calculs.
- `logs/acces.log` : 12 lignes d'un journal d'accès web : adresse IP, date et heure, requête, code de réponse (200, 403, 404, 500) et taille en octets.
- `conf/app.conf` : un fichier de configuration avec un commentaire, une ligne vide et une ligne aux espaces irréguliers.
- `serveurs.txt` : une liste de serveurs, avec un commentaire et une ligne vide.
- `photos/` : quatre photos aux noms et extensions variés, dont un nom avec espace, et un fichier texte.
- `notes/` : trois petits fichiers ; `sans_fin.txt` n'a **pas** de retour à la ligne final.

### 0.6 Bloc 4 — vérifier que tout est en place

Copie-colle ce bloc, puis Entrée :

```bash
find . -type f | sort
wc -l donnees/clients.csv logs/acces.log conf/app.conf serveurs.txt
wc -c notes/sans_fin.txt
```

Tu dois voir :

```text
./conf/app.conf
./donnees/clients.csv
./donnees/comptes.txt
./logs/acces.log
./notes/lundi.txt
./notes/mardi.txt
./notes/sans_fin.txt
./photos/IMG_0001.JPG
./photos/IMG_0002.JPG
./photos/Vacances Ete.jpg
./photos/liste.txt
./photos/plage.jpeg
./serveurs.txt
   9 donnees/clients.csv
  12 logs/acces.log
   7 conf/app.conf
   6 serveurs.txt
  34 total
33 notes/sans_fin.txt
```

- Ce qui compte : la liste des 13 fichiers, les nombres de lignes et la **taille** de `sans_fin.txt`.
- `sans_fin.txt` contient 2 lignes, mais `wc -l` n'en compterait qu'une : il compte les retours à la ligne. L'ex 26 s'en occupe.
- Une valeur différente veut dire que le collage a été abîmé ou fait depuis Windows : recolle le bloc 3.

---

## Palier 1 — Rappels (ex 1 à 5)

Les cinq outils de cette fiche, chacun dans sa forme la plus simple : répéter sur une liste, lire un fichier ligne par ligne, calculer, regrouper des commandes sous un nom, écrire un bloc de texte.

### Ex 1 · P1 · Répéter une action sur une liste

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Dans le terminal, avec une seule boucle, affiche `Sauvegarde de <serveur>` pour chacun des trois serveurs `web01`, `web02` et `cache01`, dans cet ordre.

**Résultat attendu :**

```text
Sauvegarde de web01
Sauvegarde de web02
Sauvegarde de cache01
```

<details><summary>Rappel</summary>

**Rappel · la boucle `for`** — `for variable in mot1 mot2 mot3; do commandes; done` exécute `commandes` une fois par mot, avec `variable` qui vaut successivement chaque mot. La liste peut venir d'un motif de fichiers (`*.txt`), d'une plage (`{1..5}`) ou d'une commande (`$(seq 1 5)`).

Exemple d'une autre forme :

```text
for f in *.log
do
  echo "Journal : $f"
done
```

</details>

<details><summary>Indice</summary>

Quel nom donner à la variable de boucle ? Où écrire la liste, et quels mots encadrent le corps de la boucle ?

</details>

<details><summary>Solution</summary>

```bash
for serveur in web01 web02 cache01; do echo "Sauvegarde de ${serveur}"; done
```

**Décomposition**

- `for serveur in web01 web02 cache01` : trois tours, `serveur` change à chaque tour.
- `do` et `done` encadrent le corps ; sur une seule ligne, `;` sépare la liste de `do`, et le corps de `done`.

**Erreur classique**

- `for $serveur in web01 web02` : le `$` donne la **valeur** de la variable (vide), et Bash répond `` `$serveur': not a valid identifier ``. Après `for`, on écrit le **nom**.

</details>

### Ex 2 · P1 · Lire un fichier ligne par ligne

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Avec une boucle `while`, affiche chaque ligne de `notes/lundi.txt` précédée de `> `.

**Résultat attendu :**

```text
> acheter du cafe
> appeler le support
```

<details><summary>Rappel</summary>

**Rappel · lire un fichier dans une boucle** — `while read -r ligne; do commandes; done < fichier` : la redirection placée **après** `done` donne le fichier à toute la boucle ; chaque tour, `read` lit la ligne suivante, et la boucle s'arrête quand il n'y en a plus (`read` échoue).

Exemple d'une autre forme : `while read -r nom; do echo "Bonjour $nom"; done < invites.txt`.

</details>

<details><summary>Indice</summary>

Où placer la redirection du fichier pour qu'elle serve à **toute** la boucle, et non à un seul tour ?

</details>

<details><summary>Solution</summary>

```bash
while read -r ligne; do echo "> ${ligne}"; done < notes/lundi.txt
```

**Décomposition**

- `< notes/lundi.txt` après `done` : le fichier est ouvert **une fois**, et chaque `read` avance d'une ligne.
- `read -r` : les `\` restent intacts (fiche mix-5).

**Erreur classique**

- `while read -r ligne < notes/lundi.txt; do` : le fichier est rouvert à **chaque** tour, `read` relit toujours la première ligne, et la boucle ne s'arrête jamais. `Ctrl+C` pour l'interrompre.

</details>

### Ex 3 · P1 · Calculer dans le shell

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Dans le terminal, affiche la somme des montants des trois premiers clients de `donnees/clients.csv` (1200, 850 et 430), puis leur moyenne.

**Résultat attendu :**

```text
2480
826
```

<details><summary>Rappel</summary>

**Rappel · l'arithmétique** — `$(( expression ))` est remplacé par le résultat du calcul, sur des **entiers** : `+`, `-`, `*`, `/` (division entière), `%` (reste), `**` (puissance). Dans les `(( ))`, les variables s'écrivent sans `$`. `(( expression ))` seul calcule sans rien afficher, et réussit si le résultat n'est pas 0.

Exemple d'une autre forme : `n=4; (( n = n * 3 )); echo "$n"` affiche `12`.

</details>

<details><summary>Indice</summary>

Le calcul se met entre `$((` et `))`. Que fait la division sur des entiers ?

</details>

<details><summary>Solution</summary>

```bash
echo $(( 1200 + 850 + 430 ))
echo $(( (1200 + 850 + 430) / 3 ))
```

**Décomposition**

- `2480` : la somme.
- `826` : la moyenne exacte est 826,66 ; la division entière **coupe** la partie décimale, sans arrondir.

**Erreur classique**

- `echo 1200 + 850 + 430` : sans `$(( ))`, Bash ne calcule rien et affiche le texte tel quel.

</details>

### Ex 4 · P1 · Donner un nom à des commandes

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Dans le terminal, définis une fonction `bonjour` qui affiche `Bonjour <prenom>`, avec le prénom donné en argument. Appelle-la avec `Nas`, puis avec `Maia`.

**Résultat attendu :**

```text
Bonjour Nas
Bonjour Maia
```

<details><summary>Rappel</summary>

**Rappel · la fonction** — `nom() { commandes; }` définit une fonction ; on l'appelle ensuite comme une commande : `nom arg1 arg2`. Dans la fonction, `$1`, `$2`, `$#` et `"$@"` sont **ses** arguments, pas ceux du script. Il faut un espace après `{`, et un `;` ou un retour à la ligne avant `}`.

Exemple d'une autre forme :

```text
separateur() {
  echo "----------"
}
```

</details>

<details><summary>Indice</summary>

Comment écrire la définition sur une seule ligne, avec l'espace et le `;` obligatoires ? Quelle variable contient le premier argument **de la fonction** ?

</details>

<details><summary>Solution</summary>

```bash
bonjour() { echo "Bonjour $1"; }
bonjour Nas
bonjour Maia
```

**Décomposition**

- La définition ne fait rien d'elle-même ; elle enregistre le nom `bonjour`.
- À chaque appel, `$1` prend la valeur de l'argument.
- Une fonction définie dans le terminal disparaît à sa fermeture ; dans `~/.bashrc` (fiche mix-3), elle serait disponible dans chaque terminal.

**Erreur classique**

- `bonjour() {echo "Bonjour $1"}` : sans espace après `{` ni `;` avant `}`, Bash ne reconnaît pas le bloc, et la définition échoue avec une erreur de syntaxe.

</details>

### Ex 5 · P1 · Un bloc de texte avec des variables

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Crée `message.txt` en une seule commande, avec deux lignes : `Bonjour <ton login>` et `Ton dossier est <ton dossier personnel>`, où les valeurs viennent des variables d'environnement, remplacées **au moment de l'écriture**. Affiche ensuite le fichier.

**Résultat attendu :**

- Contenu de `message.txt` :

```text
Bonjour maxime
Ton dossier est /home/maxime
```

<details><summary>Rappel</summary>

**Rappel · le document en ligne** — `commande << ETIQUETTE`, puis des lignes, puis une ligne `ETIQUETTE` seule, envoie ces lignes sur l'entrée standard de `commande`. Si l'étiquette est entre apostrophes (`<< 'EOF'`), le texte est pris **tel quel** ; sinon, Bash y remplace les `$variables` et les `$( )`.

Exemple d'une autre forme :

```text
tee rapport.txt << FIN
Le serveur $HOSTNAME a fini sa sauvegarde.
FIN
```

</details>

<details><summary>Indice</summary>

Tu as déjà utilisé `<< 'EOF'` pour écrire des scripts tels quels. Que change le fait d'écrire l'étiquette **sans** apostrophes ? Quelles variables contiennent ton login et ton dossier personnel ?

</details>

<details><summary>Solution</summary>

```bash
cat > message.txt << EOF
Bonjour $USER
Ton dossier est $HOME
EOF
cat message.txt
```

**Décomposition**

- `<< EOF` sans apostrophes : `$USER` et `$HOME` sont remplacés par leurs valeurs pendant l'écriture.
- Le fichier contient donc `maxime` et `/home/maxime`, plus aucun `$`.

**Erreur classique**

- `<< 'EOF'` ici : le fichier contient littéralement `Bonjour $USER`. C'est voulu pour écrire un script, pas pour écrire un message.

</details>

---

## Palier 2 — Progression (ex 6 à 13)

Les boucles au travail : sur des fichiers, sur des plages de nombres, avec un compteur, sur les champs d'un fichier ; puis sauter, s'arrêter, choisir, et donner une ligne de texte à `read`.

### Ex 6 · P2 · Une boucle sur des fichiers, espaces compris

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Avec une boucle, affiche entre crochets le chemin de chaque photo de `photos` dont le nom finit par `.JPG`, puis de chaque photo dont le nom finit par `.jpg`, en minuscules. Une des photos a un espace dans son nom : elle doit apparaître sur **une** seule ligne.

**Résultat attendu :**

```text
[photos/IMG_0001.JPG]
[photos/IMG_0002.JPG]
[photos/Vacances Ete.jpg]
```

<details><summary>Indice</summary>

Une boucle `for` accepte plusieurs motifs de fichiers dans sa liste. Que faut-il mettre autour de la variable, dans le corps, pour garder l'espace ?

</details>

<details><summary>Solution</summary>

```bash
for f in photos/*.JPG photos/*.jpg; do echo "[$f]"; done
```

**Décomposition**

- `photos/*.JPG photos/*.jpg` : deux motifs, développés l'un après l'autre, chacun trié.
- Le motif de fichiers garde chaque nom **entier**, espace compris : `photos/Vacances Ete.jpg` est un seul tour de boucle.
- `"[$f]"` : les guillemets protègent la valeur à l'affichage.

**Erreur classique**

- `for f in $(ls photos)` : la sortie de `ls` est découpée aux espaces, et `Vacances` et `Ete.jpg` deviennent deux tours. Pour boucler sur des fichiers, on utilise un **motif**, jamais `ls`.

</details>

### Ex 7 · P2 · Douze dossiers en une ligne

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Crée en une seule commande les douze dossiers mensuels `archives/2026-01` à `archives/2026-12`, avec des mois sur deux chiffres. Affiche ensuite le nombre de dossiers créés, puis le premier et le dernier.

**Résultat attendu :**

```text
12
2026-01
2026-12
```

<details><summary>Rappel</summary>

**Rappel · les plages entre accolades** — `{1..5}` est remplacé par `1 2 3 4 5` ; `{01..12}` par `01 02` jusqu'à `12`, avec des zéros, car les bornes en ont ; `{a..e}` par des lettres. Le remplacement se fait **avant** l'exécution de la commande, qui reçoit tous les mots.

Exemple d'une autre forme : `touch rapport_{lundi,mardi,mercredi}.txt` crée trois fichiers.

</details>

<details><summary>Indice</summary>

Quelle plage donne les mois sur deux chiffres ? Quelle option de création de dossier crée aussi le parent `archives` ? Pour le premier et le dernier, quels filtres de début et de fin (fiche mix-2) ?

</details>

<details><summary>Solution</summary>

```bash
mkdir -p archives/2026-{01..12}
ls archives | wc -l
ls archives | head -n 1
ls archives | tail -n 1
```

**Décomposition**

- `archives/2026-{01..12}` : Bash fabrique 12 chemins, et `mkdir` les reçoit tous.
- `-p` : crée `archives` au passage.
- Les mois sur deux chiffres se trient dans l'ordre du calendrier (fiche mix-4, ex 27).

**Erreur classique**

- `mkdir archives/2026-{1..12}` : on obtient `2026-1`, `2026-10`, `2026-11`, `2026-12`, `2026-2`, dans cet ordre une fois triés.

</details>

### Ex 8 · P2 · Trois tentatives

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `essais.sh`, qui affiche `Tentative <n> sur 3` pour `n` allant de 1 à 3, avec une boucle `while` et un compteur.

**Résultat attendu :**

```text
Tentative 1 sur 3
Tentative 2 sur 3
Tentative 3 sur 3
```

<details><summary>Rappel</summary>

**Rappel · la boucle `while`** — `while commande; do corps; done` répète le corps **tant que** `commande` réussit. Avec un compteur : `(( n <= 3 ))` comme condition, et `(( n++ ))` dans le corps, qui ajoute 1 à `n`.

Exemple d'une autre forme : `while [[ ! -f pret.flag ]]; do sleep 1; done` attend qu'un fichier apparaisse.

</details>

<details><summary>Indice</summary>

Trois choses : la valeur de départ du compteur avant la boucle, la condition, et l'augmentation à la fin de chaque tour. Que se passe-t-il si on oublie la dernière ?

</details>

<details><summary>Solution</summary>

```bash
cat > essais.sh << 'EOF'
#!/usr/bin/env bash
n=1
while (( n <= 3 )); do
  echo "Tentative ${n} sur 3"
  (( n++ ))
done
EOF
chmod u+x essais.sh
./essais.sh
```

**Décomposition**

- `n=1` : le départ.
- `(( n <= 3 ))` : réussit tant que `n` vaut au plus 3.
- `(( n++ ))` : `n` augmente de 1 à chaque tour.

**Erreur classique**

- Oublier `(( n++ ))` : `n` reste à 1, la condition est toujours vraie, et la boucle affiche `Tentative 1 sur 3` sans fin. `Ctrl+C` l'arrête.

</details>

### Ex 9 · P2 · Les champs de chaque ligne

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Avec une boucle, affiche pour chaque compte de `donnees/comptes.txt` une ligne `<login> (uid <uid>) : <shell>`.

**Résultat attendu :**

```text
root (uid 0) : /bin/bash
daemon (uid 1) : /usr/sbin/nologin
www-data (uid 33) : /usr/sbin/nologin
alice (uid 1000) : /bin/bash
bob (uid 1001) : /bin/sh
carole (uid 1002) : /usr/sbin/nologin
```

<details><summary>Indice</summary>

La lecture de la fiche mix-5 (ex 18) découpait **une** ligne sur `:`. Comment la placer en condition de `while`, avec le fichier donné à toute la boucle ?

</details>

<details><summary>Solution</summary>

```bash
while IFS=: read -r login _ uid _ _ _ shell; do echo "${login} (uid ${uid}) : ${shell}"; done < donnees/comptes.txt
```

**Décomposition**

- `IFS=: read -r login _ uid _ _ _ shell` : chaque tour découpe la ligne suivante en 7 champs.
- `< donnees/comptes.txt` après `done` : tout le fichier, une ligne par tour.

**Erreur classique**

- `IFS=:` sur une ligne à part, avant la boucle : le séparateur du shell change pour **toute** la suite de la session, et d'autres commandes se mettent à découper sur les `:`. Devant `read`, il ne vaut que pour `read`.

</details>

### Ex 10 · P2 · Sauter certaines lignes, s'arrêter à une autre

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `serveurs.sh`, qui lit `serveurs.txt` et affiche `A traiter : <serveur>` pour chaque serveur, en **sautant** les lignes vides et les commentaires (`#`). Mais dès qu'il rencontre un serveur dont le nom commence par `bdd`, il affiche `Arret avant <serveur> (base de donnees)` et **sort** de la boucle. Après la boucle, il affiche `Fin de la liste`.

**Résultat attendu :**

```text
A traiter : web01
A traiter : web02
Arret avant bdd01 (base de donnees)
Fin de la liste
```

<details><summary>Rappel</summary>

**Rappel · `continue` et `break`** — Dans une boucle, `continue` abandonne le tour en cours et passe au **suivant** ; `break` sort de la boucle **tout de suite**. Le script continue après `done`.

Exemple d'une autre forme : `for f in *; do [[ -d "$f" ]] && continue; echo "$f"; done` n'affiche que ce qui n'est pas un dossier.

</details>

<details><summary>Indice</summary>

Quel test reconnaît une ligne vide (fiche mix-5, ex 56), et quel motif une ligne qui commence par `#` ? Dans quel ordre placer le saut, l'arrêt et l'affichage ?

</details>

<details><summary>Solution</summary>

```bash
cat > serveurs.sh << 'EOF'
#!/usr/bin/env bash
while read -r serveur; do
  if [[ -z "$serveur" || "$serveur" == \#* ]]; then
    continue
  fi
  if [[ "$serveur" == bdd* ]]; then
    echo "Arret avant ${serveur} (base de donnees)"
    break
  fi
  echo "A traiter : ${serveur}"
done < serveurs.txt
echo "Fin de la liste"
EOF
chmod u+x serveurs.sh
./serveurs.sh
```

**Décomposition**

- `-z "$serveur"` : ligne vide ; `== \#*` : commence par `#`. L'antislash empêche `#` d'être lu comme un début de commentaire.
- La ligne `# bdd01 est en maintenance` est sautée **avant** le test `bdd*`.
- `break` : `cache01` n'est jamais lu ; le script reprend après `done`.

**Erreur classique**

- Tester `bdd*` avant les commentaires : la ligne commentée ne commence pas par `bdd`, donc rien ne change ici ; mais avec un commentaire `#bdd`, l'ordre déciderait de l'arrêt. On élimine toujours d'abord ce qui n'est pas une donnée.

</details>

### Ex 11 · P2 · Trier en comptant

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `compte_photos.sh`, qui parcourt tous les fichiers de `photos` et compte séparément les photos (extension `.jpg` ou `.jpeg`, en majuscules ou en minuscules) et les autres fichiers. À la fin, il affiche `<n> photo(s), <m> autre(s)`.

**Résultat attendu :**

```text
4 photo(s), 1 autre(s)
```

<details><summary>Indice</summary>

Deux compteurs à zéro avant la boucle. Dans la boucle, un choix multiple sur le nom mis en minuscules (fiche mix-5, ex 42) : quels motifs pour une photo ? Comment augmenter un compteur de 1 ?

</details>

<details><summary>Solution</summary>

```bash
cat > compte_photos.sh << 'EOF'
#!/usr/bin/env bash
photos=0
autres=0
for f in photos/*; do
  case "${f,,}" in
    *.jpg|*.jpeg) (( photos++ )) ;;
    *) (( autres++ )) ;;
  esac
done
echo "${photos} photo(s), ${autres} autre(s)"
EOF
chmod u+x compte_photos.sh
./compte_photos.sh
```

**Décomposition**

- `${f,,}` : `IMG_0001.JPG` devient `img_0001.jpg` pour la comparaison.
- `(( photos++ ))` : le compteur augmente ; les variables gardent leur valeur d'un tour à l'autre.

**Erreur classique**

- `photos=$photos+1` : sans `(( ))`, c'est du **texte** : `photos` vaut `0+1`, puis `0+1+1`, et l'affichage final est faux.

</details>

### Ex 12 · P2 · Une fonction comme condition

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `qui_existe.sh` : il définit une fonction `existe_compte`, qui **réussit** si une ligne de `donnees/comptes.txt` commence par `<login>:` et échoue sinon, sans rien afficher. Une boucle sur `alice`, `zoe` et `bob` affiche ensuite `<login> : present` ou `<login> : absent`, en utilisant la fonction comme condition d'un `if`.

**Résultat attendu :**

```text
alice : present
zoe : absent
bob : present
```

<details><summary>Indice</summary>

Une fonction réussit ou échoue comme sa **dernière** commande. Quelle recherche silencieuse peut être cette dernière commande ? Comment l'appeler derrière `if` ?

</details>

<details><summary>Solution</summary>

```bash
cat > qui_existe.sh << 'EOF'
#!/usr/bin/env bash
existe_compte() {
  grep -q "^${1}:" donnees/comptes.txt
}
for login in alice zoe bob; do
  if existe_compte "$login"; then
    echo "${login} : present"
  else
    echo "${login} : absent"
  fi
done
EOF
chmod u+x qui_existe.sh
./qui_existe.sh
```

**Décomposition**

- La fonction n'a pas de `return` : son code est celui de `grep -q`.
- `if existe_compte "$login"` : comme `if cp` dans le cours, toute commande, fonction comprise, sert de condition.
- Un nom de fonction qui se lit comme une question rend le `if` lisible.

**Erreur classique**

- `if [[ existe_compte "$login" ]]` : `[[ ]]` attend un test, pas une commande ; Bash refuse la ligne (fiche mix-5, ex 20).

</details>

### Ex 13 · P2 · Donner une ligne de texte à la lecture, sans tube

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Dans la fiche mix-5 (ex 18), une recherche suivie d'un tube vers `read` perdait ses variables. Range dans la variable `fiche` la ligne du compte `alice`, puis découpe-la avec `read` en lui donnant **directement** le contenu de la variable, sans tube. Affiche `alice 1000 /home/alice`.

**Résultat attendu :**

```text
alice 1000 /home/alice
```

<details><summary>Rappel</summary>

**Rappel · la chaîne en entrée** — `commande <<< "texte"` envoie `texte`, suivi d'un retour à la ligne, sur l'entrée standard de `commande`. Pas de tube, donc pas de sous-shell : les variables créées par `read` restent disponibles.

Exemple d'une autre forme : `wc -w <<< "trois mots ici"` affiche `3`.

</details>

<details><summary>Indice</summary>

Quel opérateur de redirection donne une chaîne, et non un fichier, à l'entrée standard ? Combien de champs, et lesquels garder ?

</details>

<details><summary>Solution</summary>

```bash
fiche=$(grep '^alice:' donnees/comptes.txt)
IFS=: read -r login _ uid _ _ dossier _ <<< "$fiche"
echo "$login $uid $dossier"
```

**Décomposition**

- `<<< "$fiche"` : `read` lit la variable comme une ligne de fichier.
- Aucun tube : `read` s'exécute dans le shell courant, et ses variables existent après.
- `_` : les champs inutiles, comme dans le cours.

**Erreur classique**

- `<<< $fiche` sans guillemets : ici sans conséquence, mais si la ligne contenait des espaces multiples ou un `*`, Bash pourrait la modifier avant de la transmettre. Les guillemets gardent la valeur intacte.

</details>

---

## Palier 3 — Niveau cours (ex 14 à 21)

Les exemples des séances 2 et 3 du cours : boucles de lecture, décalage des arguments, boucle à la C, arithmétique, documents en ligne, portée des variables, valeur de retour et `source`. Deux d'entre eux ont un défaut, à trouver.

### Ex 14 · P3 · La boucle de lecture du cours

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Le cours donne une boucle qui lit `/etc/passwd` champ par champ. La voici, appliquée à `donnees/comptes.txt`, avec un affichage un peu plus bavard. Lance-la, mais **avant**, écris ta prédiction : que vaudront `$ligne` et `$login` à chaque tour ?

```bash
while read -r login pass uid gid comment home shell
do
  echo "[$ligne] login=[$login]"
done < donnees/comptes.txt
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
[] login=[root:x:0:0:root:/root:/bin/bash]
[] login=[daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin]
[] login=[www-data:x:33:33:www-data:/var/www:/usr/sbin/nologin]
[] login=[alice:x:1000:1000:Alice]
[] login=[bob:x:1001:1001:Bob]
[] login=[carole:x:1002:1002:Carole]
```

</details>

<details><summary>Indice</summary>

Quelle commande, dans cette boucle, donne une valeur à `ligne` ? Et sur quels caractères la lecture découpe-t-elle, sans réglage particulier ?

</details>

<details><summary>Solution</summary>

Deux défauts : `ligne` n'est jamais remplie, et le découpage se fait sur les espaces, pas sur les `:`. La boucle corrigée :

```bash
while IFS=: read -r login pass uid gid comment home shell
do
  echo "${login} : uid ${uid}, shell ${shell}"
done < donnees/comptes.txt
```

**Décomposition**

- `[]` : aucune ligne de la boucle ne remplit `ligne`. Si une variable `ligne` existait déjà dans ton terminal, c'est son **ancienne** valeur qui s'affiche à chaque tour, ce qui rend le défaut encore plus trompeur.
- Sans `IFS=:`, `read` coupe aux espaces : le premier « mot » va dans `login`. Pour `alice`, le commentaire `Alice Martin` contient un espace, d'où `alice:x:1000:1000:Alice`.
- Avec `IFS=:`, chaque champ va dans sa variable.

**Exactitude**

- L'exemple du cours affiche `"$ligne"` sans jamais la remplir, et n'indique pas de séparateur : tel quel, il affiche des lignes vides. Pour lire `/etc/passwd`, il faut `IFS=:` devant `read`.

**Erreur classique**

- Corriger seulement l'affichage en `echo "$login"` : sans `IFS=:`, la boucle semble marcher sur les comptes sans espace dans le commentaire, et se trompe sur les autres.

</details>

### Ex 15 · P3 · Parcourir tous les arguments

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Prépare le script du cours qui parcourt ses arguments avec `shift`, et lance-le avec trois arguments, dont un **vide** au milieu :

```bash
cat > args.sh << 'EOF'
#!/usr/bin/env bash
while [[ "$1" ]]; do
  echo "argument : $1"
  shift
done
EOF
chmod u+x args.sh
./args.sh un "" trois
```

Il s'arrête au deuxième argument. Réécris-le pour que la boucle continue **tant qu'il reste des arguments**, quelle que soit leur valeur, puis relance-le de la même façon.

**Résultat attendu :**

```text
argument : un
argument :
argument : trois
```

<details><summary>Indice</summary>

Sur quoi la condition du cours porte-t-elle : la valeur de `$1`, ou le nombre d'arguments ? Quelle variable donne ce nombre, et quel test numérique écrire ?

</details>

<details><summary>Solution</summary>

```bash
cat > args.sh << 'EOF'
#!/usr/bin/env bash
while (( $# > 0 )); do
  echo "argument : $1"
  shift
done
EOF
./args.sh un "" trois
```

**Décomposition**

- `(( $# > 0 ))` : tant qu'il reste au moins un argument.
- L'argument vide est traité comme les autres, et `trois` est atteint.

**Exactitude**

- La boucle du cours, `while [[ "$1" ]]`, teste si `$1` est **non vide**. Elle s'arrête donc au premier argument vide, en ignorant tous les suivants.

**Erreur classique**

- Oublier `shift` : `$1` ne change jamais, et la boucle affiche `argument : un` sans fin.

</details>

### Ex 16 · P3 · La boucle à la manière du C

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Avec la forme de boucle `for` du cours qui ressemble au langage C, affiche `port <n>` pour les ports de 8080 à 8090, de 5 en 5.

**Résultat attendu :**

```text
port 8080
port 8085
port 8090
```

<details><summary>Rappel</summary>

**Rappel · la boucle `for` à la C** — `for (( départ; condition; pas )); do corps; done` : `départ` est exécuté une fois, puis, tant que `condition` est vraie, le corps puis `pas`. Les variables s'écrivent sans `$` entre les doubles parenthèses.

Exemple d'une autre forme : `for (( i = 3; i > 0; i-- )); do echo "$i"; done` compte à rebours.

</details>

<details><summary>Indice</summary>

Quelle valeur de départ, quelle condition pour s'arrêter **à** 8090 compris, et quelle opération pour avancer de 5 ?

</details>

<details><summary>Solution</summary>

```bash
for (( p = 8080; p <= 8090; p += 5 )); do echo "port $p"; done
```

**Décomposition**

- `p = 8080` : le départ ; `p <= 8090` : 8090 est inclus ; `p += 5` : le pas.
- Utile quand la liste se **calcule** : un pas, une borne variable, deux compteurs.

**Erreur classique**

- `for (( p = 8080; p < 8090; p += 5 ))` : `<` exclut la borne, et `port 8090` n'apparaît pas.

</details>

### Ex 17 · P3 · Des secondes en heures, minutes, secondes

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Une sauvegarde a duré 3725 secondes. Dans le terminal, avec les opérateurs du cours, range cette durée dans une variable, calcule les heures, les minutes restantes et les secondes restantes, et affiche `1 h 2 min 5 s`.

**Résultat attendu :**

```text
1 h 2 min 5 s
```

<details><summary>Indice</summary>

Combien de secondes dans une heure ? Quel opérateur donne ce qui reste après avoir retiré les heures entières, et lequel donne le nombre entier de minutes dans ce reste ?

</details>

<details><summary>Solution</summary>

```bash
duree=3725
h=$(( duree / 3600 ))
m=$(( duree % 3600 / 60 ))
s=$(( duree % 60 ))
echo "${h} h ${m} min ${s} s"
```

**Décomposition**

- `duree / 3600` : 1 heure entière.
- `duree % 3600` : 125 secondes restent ; `/ 60` : 2 minutes.
- `duree % 60` : 5 secondes.
- `%` et `/` ont la même priorité, et se calculent de gauche à droite.

**Erreur classique**

- `m=$(( duree / 60 ))` : 62, le nombre **total** de minutes, heures comprises.

</details>

### Ex 18 · P3 · Un fichier de configuration fabriqué

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Dans le terminal, crée les variables `nom` (qui vaut `boutique`) et `port` (`8080`). Puis, en une commande, écris `conf/site.conf` avec quatre lignes : `# genere automatiquement`, `[<nom>]`, `port=<port>`, et `racine=$HOME/www/<nom>`, où `$HOME` doit rester **écrit tel quel**, pour être remplacé plus tard par le programme qui lira ce fichier. Affiche le fichier.

**Résultat attendu :**

- Contenu de `conf/site.conf` :

```text
# genere automatiquement
[boutique]
port=8080
racine=$HOME/www/boutique
```

<details><summary>Indice</summary>

L'étiquette sans apostrophes remplace les variables (ex 5). Comment empêcher le remplacement d'**une seule** d'entre elles ?

</details>

<details><summary>Solution</summary>

```bash
nom=boutique
port=8080
cat > conf/site.conf << EOF
# genere automatiquement
[${nom}]
port=${port}
racine=\$HOME/www/${nom}
EOF
cat conf/site.conf
```

**Décomposition**

- `${nom}` et `${port}` : remplacés à l'écriture.
- `\$HOME` : l'antislash protège ce `$`, qui arrive tel quel dans le fichier.
- Usage réel : fabriquer les fichiers de configuration de dix sites à partir d'un seul modèle.

**Erreur classique**

- `<< 'EOF'` pour protéger `$HOME` : **tout** est protégé, et le fichier contient `[${nom}]` au lieu de `[boutique]`.

</details>

### Ex 19 · P3 · Une variable locale, une variable globale

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `portee.sh`. Il crée `compteur=10`, puis définit deux fonctions qui augmentent chacune un compteur de 1 et affichent sa valeur : `avec_local` utilise une variable `compteur` **locale** qui part de 0 ; `sans_local` augmente directement `compteur`. Le script appelle `avec_local`, affiche `apres : <compteur>`, puis appelle `sans_local` et affiche à nouveau `apres : <compteur>`.

**Résultat attendu :**

```text
avec local : 1
apres : 10
sans local : 11
apres : 11
```

<details><summary>Rappel</summary>

**Rappel · la portée des variables** — Par défaut, une variable créée ou modifiée dans une fonction est **globale** : elle existe et change pour tout le script. `local nom=valeur`, dans une fonction, crée une variable qui n'existe que pendant l'appel, et cache celle du même nom à l'extérieur.

Exemple d'une autre forme : `local i` au début d'une fonction qui contient une boucle `for i`.

</details>

<details><summary>Indice</summary>

Quel mot, devant l'affectation, rend la variable propre à la fonction ? Que vaut `compteur` après chaque appel ?

</details>

<details><summary>Solution</summary>

```bash
cat > portee.sh << 'EOF'
#!/usr/bin/env bash
compteur=10
avec_local() {
  local compteur=0
  (( compteur++ ))
  echo "avec local : ${compteur}"
}
sans_local() {
  (( compteur++ ))
  echo "sans local : ${compteur}"
}
avec_local
echo "apres : ${compteur}"
sans_local
echo "apres : ${compteur}"
EOF
chmod u+x portee.sh
./portee.sh
```

**Décomposition**

- `avec_local` travaille sur **sa** variable : 0 devient 1, et le `compteur` du script reste à 10.
- `sans_local` modifie la variable du script : 11, et elle le reste après l'appel.

**Erreur classique**

- Écrire toutes les fonctions sans `local` : une fonction qui utilise `i` ou `f` écrase en silence les variables du même nom du code qui l'appelle (ex 47).

</details>

### Ex 20 · P3 · Une valeur, et un verdict

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Le cours rappelle que `return` renvoie un **code**, pas une valeur. Écris `ttc.sh`, avec une fonction `prix_ttc` qui reçoit un montant hors taxes : si ce n'est pas un nombre entier, elle s'arrête avec `return 1` sans rien afficher ; sinon, elle **affiche** le montant avec 20 % de TVA (calcul entier). Le script range dans `ttc` le résultat de `prix_ttc 250` et affiche `TTC : <ttc>`, puis appelle `prix_ttc abc` et affiche `montant invalide` si elle échoue.

**Résultat attendu :**

```text
TTC : 300
montant invalide
```

<details><summary>Indice</summary>

Pour **récupérer** ce qu'affiche une fonction, quelle forme de la fiche mix-5 (ex 3) ? Pour le cas d'erreur, quel test d'entier (fiche mix-5, ex 31), et quel enchaînement sur échec ?

</details>

<details><summary>Solution</summary>

```bash
cat > ttc.sh << 'EOF'
#!/usr/bin/env bash
prix_ttc() {
  [[ "$1" =~ ^[0-9]+$ ]] || return 1
  echo $(( $1 * 120 / 100 ))
}
ttc=$(prix_ttc 250)
echo "TTC : ${ttc}"
prix_ttc abc || echo "montant invalide"
EOF
chmod u+x ttc.sh
./ttc.sh
```

**Décomposition**

- Le **résultat** passe par l'affichage, capté par `$( )`.
- Le **verdict** passe par le code de retour : `return 1` en cas d'erreur, et le code de `echo` (0) sinon.
- `* 120 / 100` : on multiplie d'abord, pour ne pas perdre de précision dans la division entière.

**Erreur classique**

- `return $(( $1 * 120 / 100 ))` : le code de retour est limité à 0 à 255. Pour 250, `$?` vaudrait 300 moins 256, soit 44, sans aucun message (ex 48).

</details>

### Ex 21 · P3 · Charger un fichier de réglages

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Prépare un fichier de réglages :

```bash
cat > conf/reglages.sh << 'EOF'
DOSSIER_SAUVE="archives"
RETENTION=7
EOF
```

Dans le terminal, **exécute** d'abord ce fichier avec `bash`, puis affiche `[<RETENTION>]` (avec une valeur par défaut vide). Ensuite, **charge**-le dans ton shell avec la commande du cours, et affiche de nouveau `[<RETENTION>]`, puis `Sauvegardes dans <DOSSIER_SAUVE>, gardees <RETENTION> jours`.

**Résultat attendu :**

```text
[]
[7]
Sauvegardes dans archives, gardees 7 jours
```

<details><summary>Rappel</summary>

**Rappel · `source`** — `source fichier`, ou `. fichier`, exécute les lignes de `fichier` **dans le shell courant**, au lieu de lancer un nouveau shell. Les variables et les fonctions qu'il définit restent disponibles après. C'est ainsi que `~/.bashrc` est lu (fiche mix-3).

Exemple d'une autre forme : `. ~/.bashrc` recharge sa configuration sans ouvrir de nouveau terminal.

</details>

<details><summary>Indice</summary>

Lancer le fichier avec l'interpréteur crée un shell **fils** : que deviennent ses variables quand il se termine (fiche mix-3) ? Quelle commande lit le fichier dans **ton** shell ?

</details>

<details><summary>Solution</summary>

```bash
bash conf/reglages.sh
echo "[${RETENTION:-}]"
source conf/reglages.sh
echo "[${RETENTION}]"
echo "Sauvegardes dans ${DOSSIER_SAUVE}, gardees ${RETENTION} jours"
```

**Décomposition**

- `bash conf/reglages.sh` : les variables sont créées dans un shell fils, qui disparaît aussitôt : `[]`.
- `source` : les lignes s'exécutent dans ton shell ; `RETENTION` vaut 7 ensuite.
- Usage réel : plusieurs scripts partagent un seul fichier de réglages (ex 49).

**Erreur classique**

- `source` d'un fichier qu'on ne contrôle pas : **toute** ligne y est exécutée, `rm` compris. Un fichier de configuration modifiable par d'autres se lit sans l'exécuter (ex 50).

</details>

---

## Palier 5 — Dépassement · A. Des lots de fichiers (ex 22 à 29)

Traiter cent fichiers comme un seul : sans se tromper sur les noms à espaces, sans rien faire quand il n'y a rien à faire, sans perdre la dernière ligne ni ses variables en route.

### Ex 22 · P5 · Renommer un lot, avec mode essai

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `normalise_lot.sh [-n] dossier`, qui parcourt les fichiers du dossier et met chaque nom en minuscules, avec des `_` à la place des espaces, sans jamais écraser. Les fichiers dont le nom est déjà correct sont ignorés **sans message**. Avec `-n`, rien n'est renommé : le script affiche `serait renomme : <ancien> -> <nouveau>`. Sinon, il renomme et affiche `<ancien> -> <nouveau>`. Teste `-n photos`, puis `photos`, puis affiche le contenu de `photos`.

**Résultat attendu :**

```text
serait renomme : IMG_0001.JPG -> img_0001.jpg
serait renomme : IMG_0002.JPG -> img_0002.jpg
serait renomme : Vacances Ete.jpg -> vacances_ete.jpg
IMG_0001.JPG -> img_0001.jpg
IMG_0002.JPG -> img_0002.jpg
Vacances Ete.jpg -> vacances_ete.jpg
img_0001.jpg  img_0002.jpg  liste.txt  plage.jpeg  vacances_ete.jpg
```

<details><summary>Indice</summary>

La fiche mix-5 a fait ce travail pour **un** fichier (ex 50), et traité une option `-n` (ex 58). Où placer la boucle ? Quel mot passe directement au fichier suivant quand il n'y a rien à faire ?

</details>

<details><summary>Solution</summary>

```bash
cat > normalise_lot.sh << 'EOF'
#!/usr/bin/env bash
essai=non
if [[ "${1:-}" == "-n" ]]; then
  essai=oui
  shift
fi
dossier="${1:?Usage : normalise_lot.sh [-n] dossier}"
for f in "$dossier"/*; do
  [[ -f "$f" ]] || continue
  nom="${f##*/}"
  nouveau="${nom,,}"
  nouveau="${nouveau// /_}"
  [[ "$nom" == "$nouveau" ]] && continue
  if [[ "$essai" == "oui" ]]; then
    echo "serait renomme : ${nom} -> ${nouveau}"
  else
    mv -n -- "$f" "${dossier}/${nouveau}"
    echo "${nom} -> ${nouveau}"
  fi
done
EOF
chmod u+x normalise_lot.sh
./normalise_lot.sh -n photos
./normalise_lot.sh photos
ls photos
```

**Décomposition**

- `"$dossier"/*` : les guillemets protègent le nom du dossier, l'étoile reste hors guillemets pour être développée.
- `[[ -f "$f" ]] || continue` : on ignore les sous-dossiers.
- `[[ "$nom" == "$nouveau" ]] && continue` : rien à faire, rien à dire.
- Le mode essai d'abord, toujours, sur un lot : une erreur se répète sur **chaque** fichier.

**Erreur classique**

- `for f in $dossier/*` sans guillemets : avec un dossier nommé `mes photos`, le motif est coupé en deux, et la boucle parcourt des chemins qui n'existent pas.

</details>

### Ex 23 · P5 · Quand aucun fichier ne correspond

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Prépare un script qui traite les notes au format Markdown, et lance-le :

```bash
cat > traite_md.sh << 'EOF'
#!/usr/bin/env bash
for f in notes/*.md; do
  echo "traitement de $f"
done
EOF
chmod u+x traite_md.sh
./traite_md.sh
```

Il n'existe **aucun** fichier `.md`, et pourtant la boucle a tourné une fois. Réécris le script pour qu'il ne fasse aucun tour dans ce cas, avec l'option de Bash prévue pour ça, et qu'il affiche alors `aucun fichier .md`. Relance-le.

**Résultat attendu :**

```text
aucun fichier .md
```

<details><summary>Rappel</summary>

**Rappel · un motif qui ne trouve rien** (hors cours) — Quand un motif comme `*.md` ne correspond à aucun fichier, Bash le laisse **tel quel**, étoile comprise. `shopt -s nullglob` change ce comportement : le motif disparaît, et une boucle `for` sur une liste vide ne fait aucun tour.

Exemple d'une autre forme : `shopt -s nullglob; fichiers=(*.log); echo "${#fichiers[@]} journaux"` compte les fichiers trouvés.

</details>

<details><summary>Indice</summary>

Quelle commande active une option du shell comme `nullglob` ? Pour savoir s'il y a eu au moins un tour, quel compteur ajouter ?

</details>

<details><summary>Solution</summary>

```bash
cat > traite_md.sh << 'EOF'
#!/usr/bin/env bash
shopt -s nullglob
n=0
for f in notes/*.md; do
  echo "traitement de $f"
  (( n++ ))
done
(( n == 0 )) && echo "aucun fichier .md"
EOF
./traite_md.sh
```

**Décomposition**

- Sans `nullglob`, `f` valait `notes/*.md`, un fichier qui n'existe pas : le traitement aurait échoué, ou pire, créé un fichier de ce nom.
- Avec `nullglob`, la liste est vide, et le compteur reste à 0.

**Erreur classique**

- Mettre `shopt -s nullglob` dans `~/.bashrc` : dans le terminal, `ls *.md` sans aucun fichier `.md` devient `ls` tout court, et liste **tout** le dossier. On l'active dans le script, là où on en a besoin.

</details>

### Ex 24 · P5 · Un petit tableau de comptage

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `tableau_notes.sh`, qui affiche pour chaque fichier `.txt` de `notes` son nom (aligné à gauche sur 14 caractères) et son nombre de lignes selon `wc -l` (aligné à droite sur 3 caractères), puis une dernière ligne `TOTAL` avec la somme, au même format.

**Résultat attendu :**

```text
lundi.txt        2
mardi.txt        1
sans_fin.txt     1
TOTAL            4
```

<details><summary>Rappel</summary>

**Rappel · `printf` en colonnes** (hors cours) — Dans un format de `printf`, un nombre entre `%` et la lettre donne une **largeur** : `%3d` aligne un entier à droite sur 3 caractères, `%-14s` aligne un texte à gauche sur 14. Les colonnes restent alignées quelle que soit la longueur des valeurs.

Exemple d'une autre forme : `printf '%-10s|%5s\n' nom ville` affiche `nom       |ville`.

</details>

<details><summary>Indice</summary>

Dans la boucle : le nom sans le dossier (fiche mix-5, ex 9), le nombre seul (ex 3 de la même fiche), et l'ajout au total avec `+=` dans des doubles parenthèses. Quel format d'affichage pour une ligne ?

</details>

<details><summary>Solution</summary>

```bash
cat > tableau_notes.sh << 'EOF'
#!/usr/bin/env bash
total=0
for f in notes/*.txt; do
  n=$(wc -l < "$f")
  (( total += n ))
  printf '%-14s %3d\n' "${f##*/}" "$n"
done
printf '%-14s %3d\n' "TOTAL" "$total"
EOF
chmod u+x tableau_notes.sh
./tableau_notes.sh
```

**Décomposition**

- `(( total += n ))` : la somme s'accumule d'un tour à l'autre.
- Le même format pour les lignes et le total : les colonnes s'alignent.
- `sans_fin.txt` compte **1** ligne : `wc -l` compte les retours à la ligne, et sa dernière ligne n'en a pas. L'ex 26 montre que la boucle de lecture, elle aussi, peut la perdre.

**Erreur classique**

- `n=$(wc -l "$f")` : `n` contient aussi le nom du fichier, et `(( total += n ))` échoue avec une erreur de syntaxe arithmétique.

</details>

### Ex 25 · P5 · Garder les espaces de début de ligne

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `numerote.sh fichier`, qui affiche chaque ligne du fichier précédée de son numéro sur deux caractères et de `| `, **exactement** comme elle est écrite, espaces de début de ligne compris, lignes vides comprises. Teste-le avec `conf/app.conf`.

**Résultat attendu :**

```text
 1 | # configuration de l'application
 2 | nom=boutique
 3 | port=8080
 4 |   hote = localhost
 5 | journal=/var/log/boutique.log
 6 |
 7 | max_connexions=50
```

<details><summary>Rappel</summary>

**Rappel · lire une ligne intacte** (hors cours) — Pendant la lecture, `read` enlève les espaces et tabulations de début et de fin de ligne, parce qu'ils font partie de `IFS`. `IFS= read -r ligne`, avec un `IFS` **vide** pour cette commande, garde la ligne telle quelle.

Exemple d'une autre forme : `while IFS= read -r l; do printf '%s\n' "$l"; done < f` recopie un fichier à l'identique.

</details>

<details><summary>Indice</summary>

Quel réglage, placé devant la lecture, l'empêche de retirer les espaces ? Quel format d'affichage pour un numéro sur deux caractères, suivi du texte ?

</details>

<details><summary>Solution</summary>

```bash
cat > numerote.sh << 'EOF'
#!/usr/bin/env bash
n=0
while IFS= read -r ligne; do
  (( n++ ))
  printf '%2d | %s\n' "$n" "$ligne"
done < "$1"
EOF
chmod u+x numerote.sh
./numerote.sh conf/app.conf
```

**Décomposition**

- `IFS=` : vide, donc aucun caractère à retirer ; la ligne 4 garde ses deux espaces.
- La ligne vide 6 est lue et numérotée comme les autres.
- Usage réel : dans un fichier YAML ou Python, l'indentation **est** le contenu ; un script qui la perd casse le fichier.

**Erreur classique**

- `while read -r ligne` sans `IFS=` : la ligne 4 devient `hote = localhost`, collée à gauche. Recopié ainsi, un fichier indenté n'est plus le même.

</details>

### Ex 26 · P5 · La dernière ligne oubliée

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Lis `notes/sans_fin.txt` avec une boucle qui affiche `lu : <ligne>` pour chaque ligne. Sa dernière ligne n'a pas de retour à la ligne final, et une boucle ordinaire l'oublie. Écris une boucle qui affiche les **deux** lignes.

**Résultat attendu :**

```text
lu : ligne 1
lu : ligne 2 sans retour final
```

<details><summary>Indice</summary>

Sur la dernière ligne, la lecture remplit bien sa variable, mais échoue, faute de retour à la ligne. Quelle condition ajouter à celle de `while`, avec « ou », pour continuer si la variable n'est pas vide ?

</details>

<details><summary>Solution</summary>

```bash
while IFS= read -r ligne || [[ -n "$ligne" ]]; do echo "lu : $ligne"; done < notes/sans_fin.txt
```

**Décomposition**

- `read` échoue sur la dernière ligne, mais `ligne` contient `ligne 2 sans retour final`.
- `|| [[ -n "$ligne" ]]` : on fait quand même ce tour. Au tour suivant, `read` échoue **et** la variable est vide : la boucle s'arrête.
- Usage réel : les fichiers créés sous Windows ou par certains éditeurs n'ont souvent pas de retour à la ligne final.

**Erreur classique**

- `while IFS= read -r ligne; do` seul : seule `lu : ligne 1` s'affiche, et la dernière donnée disparaît sans aucun message.

</details>

### Ex 27 · P5 · Un total qui reste à zéro

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Prépare un calcul qui additionne les montants des clients de Toulouse, et lance-le :

```bash
total=0
grep ';Toulouse;' donnees/clients.csv | while IFS=';' read -r _ _ montant; do (( total += montant )); done
echo "Total Toulouse : $total"
```

Le total affiché est 0. Réécris le calcul pour que la boucle lise la sortie de la recherche **sans** tube, et que le total soit juste.

**Résultat attendu :**

```text
Total Toulouse : 2270
```

<details><summary>Rappel</summary>

**Rappel · lire la sortie d'une commande sans tube** — `< <(commande)` donne la sortie de `commande` à l'entrée standard de la boucle, comme un fichier. La boucle tourne alors dans le shell courant, et ses variables existent après `done`.

Exemple d'une autre forme : `while read -r nb mot; do echo "$mot"; done < <(sort f | uniq -c)`.

</details>

<details><summary>Indice</summary>

Dans un tube, dans quel shell tourne la boucle (fiche mix-5, ex 18) ? Où placer la commande de recherche pour que la boucle reste dans **ton** shell ?

</details>

<details><summary>Solution</summary>

```bash
total=0
while IFS=';' read -r _ _ montant; do (( total += montant )); done < <(grep ';Toulouse;' donnees/clients.csv)
echo "Total Toulouse : $total"
```

**Décomposition**

- Avec le tube, la boucle tournait dans un **sous-shell** : elle calculait bien 2270, mais dans sa propre copie de `total`, détruite à la fin du tube.
- `< <(grep ';Toulouse;' donnees/clients.csv)` : la recherche alimente la boucle, qui reste dans le shell courant.
- 1200 + 430 + 640 = 2270.

**Erreur classique**

- Un espace entre `<` et `(`, `< (grep ';Toulouse;' donnees/clients.csv)` : `<(` doit être collé, sinon Bash répond par une erreur de syntaxe.

</details>

### Ex 28 · P5 · Des fichiers trouvés par une recherche, espaces compris

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Prépare des documents scannés, dont deux ont un espace dans le nom :

```bash
mkdir -p scans && touch "scans/facture 01.pdf" "scans/facture 02.pdf" scans/devis.pdf
```

Écris `envoi.sh`, qui affiche `a envoyer : <chemin>` pour chaque `.pdf` trouvé par `find` sous `scans`, dans l'ordre trié, puis `<n> fichier(s)`. Chaque nom doit rester entier.

**Résultat attendu :**

```text
a envoyer : scans/devis.pdf
a envoyer : scans/facture 01.pdf
a envoyer : scans/facture 02.pdf
3 fichier(s)
```

<details><summary>Indice</summary>

Une boucle `for` sur la sortie d'une recherche, placée dans `$( )`, découpe aux espaces. Quelle boucle lit une ligne entière à la fois, et comment lui donner la sortie de la recherche sans tube (ex 27) ?

</details>

<details><summary>Solution</summary>

```bash
cat > envoi.sh << 'EOF'
#!/usr/bin/env bash
n=0
while IFS= read -r f; do
  echo "a envoyer : $f"
  (( n++ ))
done < <(find scans -type f -name '*.pdf' | sort)
echo "${n} fichier(s)"
EOF
chmod u+x envoi.sh
./envoi.sh
```

**Décomposition**

- `find scans -type f -name '*.pdf' | sort` : un chemin par ligne, trié.
- `IFS= read -r f` : la ligne entière, espaces compris.
- `< <( )` : le compteur `n` survit à la boucle.

**Erreur classique**

- `for f in $(find scans -name '*.pdf')` : 5 tours au lieu de 3 (`scans/facture`, `01.pdf`, et ainsi de suite), et un traitement sur des fichiers qui n'existent pas.

</details>

### Ex 29 · P5 · Une rotation par nombre, fichier par fichier

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Prépare six sauvegardes, du 1er au 6 octobre :

```bash
mkdir -p rotation
for j in 1 2 3 4 5 6; do touch -d "2026-10-0$j 02:00" "rotation/sauve_2026-10-0$j.tar.gz"; done
```

Écris `rotation.sh dossier nombre`, qui parcourt les archives `sauve_*.tar.gz` du dossier de la **plus récente** à la plus ancienne, garde les `nombre` premières en affichant `garde : <nom>`, et supprime les autres en affichant `supprime : <nom>`. Lance-le sur `rotation` en gardant 3 archives, puis compte les fichiers restants.

**Résultat attendu :**

```text
garde : sauve_2026-10-06.tar.gz
garde : sauve_2026-10-05.tar.gz
garde : sauve_2026-10-04.tar.gz
supprime : sauve_2026-10-03.tar.gz
supprime : sauve_2026-10-02.tar.gz
supprime : sauve_2026-10-01.tar.gz
3
```

<details><summary>Indice</summary>

Quel classement de la liste des fichiers va du plus récent au plus ancien (fiche mix-4, ex 43) ? Avec un compteur qui augmente à chaque tour, quelle condition décide de garder ?

</details>

<details><summary>Solution</summary>

```bash
cat > rotation.sh << 'EOF'
#!/usr/bin/env bash
dossier="$1"
garder="$2"
n=0
while IFS= read -r f; do
  (( n++ ))
  if (( n <= garder )); then
    echo "garde : ${f##*/}"
    continue
  fi
  rm -f -- "$f"
  echo "supprime : ${f##*/}"
done < <(ls -t "$dossier"/sauve_*.tar.gz)
EOF
chmod u+x rotation.sh
./rotation.sh rotation 3
ls rotation | wc -l
```

**Décomposition**

- `ls -t` : du plus récent au plus ancien ; les noms de sauvegardes n'ont pas d'espace, la sortie de `ls` est ici sans danger.
- `(( n <= garder ))` : les 3 premières sont gardées.
- Par rapport à la fiche mix-4 (ex 43), chaque décision est **annoncée** : le journal dit ce qui a été supprimé, et pourquoi.

**Erreur classique**

- Lancer la rotation **avant** d'avoir vérifié la sauvegarde de la nuit : si elle est ratée, la rotation supprime quand même la plus ancienne des bonnes. On vérifie d'abord, on fait tourner ensuite (fiche mix-4, ex 58).

</details>

---

## Palier 5 — Dépassement · B. Compter juste (ex 30 à 36)

Bash ne calcule qu'en nombres entiers. Cette section apprend à en tirer des résultats justes : des moyennes avec décimales, des pourcentages arrondis, un contrôle d'IBAN, des durées et des écarts de dates, sans tomber dans les pièges des zéros de tête.

### Ex 30 · P5 · Total et moyenne, au centime près

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `stats_clients.sh`, qui lit `donnees/clients.csv` **sans son en-tête**, additionne les montants, compte les clients, puis affiche `Total : <total> EUR pour <n> clients` et `Moyenne : <euros>,<centimes> EUR`, avec les centimes sur deux chiffres. Bash ne connaît pas les nombres à virgule : calcule la moyenne **en centimes**.

**Résultat attendu :**

```text
Total : 6410 EUR pour 8 clients
Moyenne : 801,25 EUR
```

<details><summary>Indice</summary>

Quel filtre affiche un fichier à partir de sa 2e ligne (fiche mix-2) ? Si la moyenne est calculée en centimes (total multiplié par 100, divisé par le nombre de clients), quelles opérations donnent les euros et les centimes ? Quel format d'affichage montre un nombre sur deux chiffres, avec un zéro devant ?

</details>

<details><summary>Solution</summary>

```bash
cat > stats_clients.sh << 'EOF'
#!/usr/bin/env bash
total=0
nb=0
while IFS=';' read -r _ _ montant; do
  (( total += montant ))
  (( nb++ ))
done < <(tail -n +2 donnees/clients.csv)
centimes=$(( total * 100 / nb ))
printf 'Total : %d EUR pour %d clients\n' "$total" "$nb"
printf 'Moyenne : %d,%02d EUR\n' $(( centimes / 100 )) $(( centimes % 100 ))
EOF
chmod u+x stats_clients.sh
./stats_clients.sh
```

**Décomposition**

- `tail -n +2` : tout sauf l'en-tête.
- `total * 100 / nb` : 641000 / 8 = 80125 centimes. On multiplie **avant** de diviser.
- `centimes / 100` : 801 euros ; `centimes % 100` : 25 centimes ; `%02d` : `5` s'afficherait `05`.

**Erreur classique**

- Lire le fichier entier, en-tête compris : `montant` arrive dans `(( total += montant ))`. Bash y voit un **nom de variable**, dont la valeur est encore le mot `montant`, et affiche `expression recursion level exceeded`. Le script continue, mais compte 9 clients au lieu de 8 : la moyenne affichée est fausse.

</details>

### Ex 31 · P5 · Les pièges de l'arithmétique

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Lance ces lignes, mais **avant**, écris ta prédiction pour chacune :

```bash
echo $(( 7 / 2 ))
echo $(( 08 + 1 ))
echo $(( 10#08 + 1 ))
mois=09; echo $(( mois + 1 ))
echo $(( 2 ** 63 ))
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
3
-bash: 08: value too great for base (error token is "08")
9
-bash: 09: value too great for base (error token is "09")
-9223372036854775808
```

En français : @@FR@@

</details>

<details><summary>Indice</summary>

En informatique, un nombre écrit avec un `0` devant est souvent lu en **octal** (base 8), où seuls les chiffres 0 à 7 existent. Et les entiers de Bash ont une taille maximale : que se passe-t-il au-delà ?

</details>

<details><summary>Solution</summary>

Pour un mois ou un jour lu avec un zéro devant, on force la base 10 :

```bash
mois=09; echo $(( 10#$mois + 1 ))
```

**Décomposition**

- `7 / 2` : 3, division entière (ex 3).
- `08` : le `0` de tête annonce l'octal, où `8` n'existe pas. Le calcul est refusé, et la ligne n'affiche rien.
- `10#08` : `10#` impose la base 10.
- `mois=09` : même piège, caché dans une variable. C'est exactement ce que donne `date +%m` en septembre.
- `2 ** 63` : dépasse le plus grand entier (9 223 372 036 854 775 807) et « boucle » vers un nombre négatif, sans aucun message.

**Erreur classique**

- Un script de rapport mensuel qui calcule le mois suivant avec `$(( $(date +%m) + 1 ))` : il marche de janvier à juillet, puis échoue en août et en septembre, quand `date` renvoie `08` et `09`. Ce genre de panne n'apparaît jamais pendant les tests.

</details>

### Ex 32 · P5 · La part de chaque ville

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `parts_villes.sh`, qui affiche pour chaque ville de `donnees/clients.csv` (dans l'ordre alphabétique) une ligne : la ville alignée à gauche sur 10 caractères, son total sur 5 chiffres suivi de `EUR`, et sa part du total général en pourcentage **arrondi** à l'entier le plus proche, sur 3 caractères, suivi de `%`.

**Résultat attendu :**

```text
Lille        780 EUR  12 %
Lyon         945 EUR  15 %
Paris       2415 EUR  38 %
Toulouse    2270 EUR  35 %
```

<details><summary>Indice</summary>

Une première boucle pour le total général ; une boucle sur la liste des villes sans doublon (fiche mix-2) ; à l'intérieur, une boucle sur les clients de la ville. Pour arrondir sans virgule : calculer d'abord en dixièmes de pourcent, ajouter 5, puis diviser par 10. Dans un format d'affichage, comment écrire un `%` littéral ?

</details>

<details><summary>Solution</summary>

```bash
cat > parts_villes.sh << 'EOF'
#!/usr/bin/env bash
total=0
while IFS=';' read -r _ _ m; do
  (( total += m ))
done < <(tail -n +2 donnees/clients.csv)
while read -r ville; do
  somme=0
  while IFS=';' read -r _ _ m; do
    (( somme += m ))
  done < <(grep ";${ville};" donnees/clients.csv)
  pct=$(( (somme * 1000 / total + 5) / 10 ))
  printf '%-10s %5d EUR %3d %%\n' "$ville" "$somme" "$pct"
done < <(tail -n +2 donnees/clients.csv | cut -d';' -f2 | sort -u)
EOF
chmod u+x parts_villes.sh
./parts_villes.sh
```

**Décomposition**

- `cut -d';' -f2 | sort -u` : les villes, triées, chacune une fois.
- Les deux boucles imbriquées lisent chacune **sa** source, grâce à leurs redirections `< <( )` séparées.
- `somme * 1000 / total` : la part en dixièmes de pourcent (Paris : 376) ; `+ 5` puis `/ 10` : arrondi au plus proche (38).
- `%%` : un `%` littéral dans un format de `printf`.

**Erreur classique**

- `pct=$(( somme * 100 / total ))` : la division entière **tronque**, Lyon (14,74 %) devient 14 et Paris (37,68 %) 37. Le total des parts tombe à 98 %, et le rapport semble faux.

</details>

### Ex 33 · P5 · Contrôler la clé d'un IBAN

**Dossier :** `~/entrainement/mix-6`

**Consigne :** La fiche mix-5 (ex 54) vérifiait la longueur d'un IBAN, pas sa **clé**. La règle officielle : on déplace les 4 premiers caractères à la fin, on remplace chaque lettre par un nombre (`A` = 10, `B` = 11, jusqu'à `Z` = 35), et le très grand nombre obtenu doit donner un reste de **1** dans la division par 97. Ce nombre est trop grand pour Bash : on calcule le reste chiffre par chiffre, en gardant à chaque étape `reste = (reste × 10 + chiffre) % 97` (et `× 100` pour une lettre, qui vaut deux chiffres). Écris `controle_iban.sh`, qui affiche `<iban> : cle correcte`, ou `<iban> : cle FAUSSE (reste <r>)` sur la sortie d'erreur avec le code 1. L'IBAN reçu peut contenir des espaces. Teste avec `FR7630006000011234567890189`, puis `"FR76 3000 6000 0112 3456 7890 188"`, puis l'IBAN de la fiche mix-5, `FR7630001007941234567890185`.

**Résultat attendu :**

```text
FR7630006000011234567890189 : cle correcte
FR7630006000011234567890188 : cle FAUSSE (reste 71)
FR7630001007941234567890185 : cle correcte
```

<details><summary>Rappel</summary>

**Rappel · le code d'un caractère** (hors cours) — `printf '%d' "'A"` affiche `65`, le code du caractère `A` : l'apostrophe collée devant le caractère demande son code plutôt que sa valeur. `B` donne 66, `Z` donne 90. Pour obtenir 10 pour `A`, il suffit d'enlever 55.

Exemple d'une autre forme : `printf '%d\n' "'a"` affiche `97`.

</details>

<details><summary>Indice</summary>

Le nettoyage et le déplacement se font avec les `${ }` de la fiche mix-5. Puis une boucle `for` à la C sur chaque position (ex 16), avec `${ordre:i:1}` pour le caractère. Comment savoir si c'est un chiffre ?

</details>

<details><summary>Solution</summary>

```bash
cat > controle_iban.sh << 'EOF'
#!/usr/bin/env bash
iban="${1// /}"
iban="${iban^^}"
ordre="${iban:4}${iban:0:4}"
reste=0
for (( i = 0; i < ${#ordre}; i++ )); do
  c="${ordre:i:1}"
  if [[ "$c" == [0-9] ]]; then
    reste=$(( (reste * 10 + c) % 97 ))
  else
    valeur=$(( $(printf '%d' "'$c") - 55 ))
    reste=$(( (reste * 100 + valeur) % 97 ))
  fi
done
if (( reste == 1 )); then
  echo "${iban} : cle correcte"
else
  echo "${iban} : cle FAUSSE (reste ${reste})" >&2
  exit 1
fi
EOF
chmod u+x controle_iban.sh
./controle_iban.sh FR7630006000011234567890189
./controle_iban.sh "FR76 3000 6000 0112 3456 7890 188"
./controle_iban.sh FR7630001007941234567890185
```

**Décomposition**

- `${iban:4}${iban:0:4}` : `FR76` passe à la fin.
- `[[ "$c" == [0-9] ]]` : un seul caractère, chiffre.
- Garder seulement le reste à chaque étape donne le même résultat que diviser le nombre entier : c'est ainsi que les banques et les calculatrices font ce calcul.
- Une seule erreur de frappe (`9` remplacé par `8`) change le reste : la clé détecte les fautes de saisie.

**Erreur classique**

- Calculer `$(( 3000600001123456789018915271 % 97 ))` d'un coup : le nombre dépasse la taille maximale des entiers (ex 31), et le reste obtenu est faux, sans message.

</details>

### Ex 34 · P5 · Une durée lisible

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `duree.sh secondes`, qui affiche la durée au format `HH:MM:SS`, et, au-delà d'un jour, `<j> j HH:MM:SS`. Un argument qui n'est pas un entier positif donne `Erreur : '<valeur>' n'est pas un nombre de secondes` sur la sortie d'erreur et le code 80. Teste avec `3725`, `59`, `90061` et `1h`.

**Résultat attendu :**

```text
01:02:05
00:00:59
1 j 01:01:01
Erreur : '1h' n'est pas un nombre de secondes
```

<details><summary>Indice</summary>

L'ex 17 a fait le calcul pour les heures. Combien de secondes dans un jour, et quel reste garder pour les heures ? Quel format d'affichage montre un nombre sur deux chiffres avec un zéro devant (ex 30) ?

</details>

<details><summary>Solution</summary>

```bash
cat > duree.sh << 'EOF'
#!/usr/bin/env bash
if [[ ! "${1:-}" =~ ^[0-9]+$ ]]; then
  echo "Erreur : '${1:-}' n'est pas un nombre de secondes" >&2
  exit 80
fi
t=$(( 10#$1 ))
j=$(( t / 86400 ))
h=$(( t % 86400 / 3600 ))
m=$(( t % 3600 / 60 ))
s=$(( t % 60 ))
if (( j > 0 )); then
  printf '%d j %02d:%02d:%02d\n' "$j" "$h" "$m" "$s"
else
  printf '%02d:%02d:%02d\n' "$h" "$m" "$s"
fi
EOF
chmod u+x duree.sh
./duree.sh 3725
./duree.sh 59
./duree.sh 90061
./duree.sh 1h
```

**Décomposition**

- La vérification d'entier d'abord (fiche mix-5, ex 31).
- `10#$1` : `0090` serait sinon lu en octal (ex 31).
- 90061 secondes : 1 jour (86400), puis 1 h, 1 min, 1 s.

**Erreur classique**

- `printf '%d:%d:%d'` sans largeur : 3725 s s'affiche `1:2:5`, illisible et impossible à trier.

**Pour aller plus loin**

- Bash compte tout seul les secondes écoulées depuis le début d'un script dans `$SECONDS` : `./duree.sh "$SECONDS"` à la fin d'une sauvegarde indique sa durée dans le journal.

</details>

### Ex 35 · P5 · Combien de jours d'ici là ?

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `jours_entre.sh date1 date2`, qui affiche `<n> jour(s) entre <date1> et <date2>`. Les dates sont au format `AAAA-MM-JJ`. Convertis chaque date en secondes depuis le 1er janvier 1970, **en temps universel**, puis calcule l'écart. Une date invalide donne `Erreur : date invalide` sur la sortie d'erreur et le code 80. Teste avec `2026-11-07` et `2026-12-25`, puis `2026-03-01` et `2026-03-31`, puis `2026-13-01` et `2026-12-25`.

**Résultat attendu :**

```text
48 jour(s) entre 2026-11-07 et 2026-12-25
30 jour(s) entre 2026-03-01 et 2026-03-31
Erreur : date invalide
```

<details><summary>Rappel</summary>

**Rappel · une date en secondes** (hors cours) — `date -d "2026-11-07" +%s` affiche le nombre de secondes écoulées entre le 1er janvier 1970 et cette date. `-u` fait le calcul en temps universel, sans heure d'été. Une date impossible fait échouer la commande.

Exemple d'une autre forme : `date -d "@1800000000"` affiche la date qui correspond à ce nombre de secondes.

</details>

<details><summary>Indice</summary>

Combien de secondes dans une journée ? Comment savoir si la conversion d'une date a échoué, sans laisser passer de message (fiche mix-5, ex 20) ?

</details>

<details><summary>Solution</summary>

```bash
cat > jours_entre.sh << 'EOF'
#!/usr/bin/env bash
if ! s1=$(date -u -d "$1" +%s 2>/dev/null) || ! s2=$(date -u -d "$2" +%s 2>/dev/null); then
  echo "Erreur : date invalide" >&2
  exit 80
fi
echo "$(( (s2 - s1) / 86400 )) jour(s) entre $1 et $2"
EOF
chmod u+x jours_entre.sh
./jours_entre.sh 2026-11-07 2026-12-25
./jours_entre.sh 2026-03-01 2026-03-31
./jours_entre.sh 2026-13-01 2026-12-25
```

**Décomposition**

- `s1=$(date -u -d "$1" +%s 2>/dev/null)` dans la condition : l'affectation prend le code de retour de `date`, et `!` l'inverse.
- `-u` : en temps universel, chaque jour fait exactement 86400 secondes.
- Usage réel : jours restants avant l'expiration d'un certificat, d'un mot de passe, d'une échéance.

**Erreur classique**

- Sans `-u`, en France : la nuit du 29 mars 2026 ne dure que 23 heures (passage à l'heure d'été). Entre le 1er et le 31 mars, l'écart fait une heure de moins que 30 jours, et la division entière donne **29**.

</details>

### Ex 36 · P5 · Désigner un serveur au hasard

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Chaque mois, un serveur est tiré au sort pour un test de restauration. Écris `tirage.sh`, qui compte les serveurs de `serveurs.txt` (sans les commentaires ni les lignes vides), tire un numéro au hasard entre 1 et ce nombre, et affiche `Test de restauration ce mois-ci : <serveur>`. Lance-le trois fois.

**Résultat attendu :** le tirage change à chaque lancement. De cette forme :

```text
Test de restauration ce mois-ci : web02
Test de restauration ce mois-ci : cache01
Test de restauration ce mois-ci : web02
```

<details><summary>Rappel</summary>

**Rappel · le hasard** — `$RANDOM` vaut un nombre entier au hasard entre 0 et 32767, différent à chaque lecture. `$(( RANDOM % n + 1 ))` donne un nombre entre 1 et `n`.

Exemple d'une autre forme : `sleep $(( RANDOM % 60 ))` attend entre 0 et 59 secondes, pour que cent machines ne lancent pas leur tâche à la même seconde.

</details>

<details><summary>Indice</summary>

Le motif de l'ex 32 de la fiche mix-4 donne les lignes actives. Une fois le numéro tiré, comment afficher **la** ligne de ce numéro avec les filtres de début et de fin (fiche mix-2) ?

</details>

<details><summary>Solution</summary>

```bash
cat > tirage.sh << 'EOF'
#!/usr/bin/env bash
liste=$(grep '^[^#]' serveurs.txt)
nb=$(wc -l <<< "$liste")
n=$(( RANDOM % nb + 1 ))
serveur=$(head -n "$n" <<< "$liste" | tail -n 1)
echo "Test de restauration ce mois-ci : ${serveur}"
EOF
chmod u+x tirage.sh
./tirage.sh
./tirage.sh
./tirage.sh
```

**Décomposition**

- `grep '^[^#]'` : ni commentaire, ni ligne vide ; 4 serveurs.
- `<<< "$liste"` : la liste, déjà en mémoire, sert deux fois sans relire le fichier.
- `head -n "$n" | tail -n 1` : la ligne numéro `n`.

**Erreur classique**

- Utiliser `$RANDOM` pour un mot de passe : ce hasard est prévisible, et n'a que 32768 valeurs. Pour un secret, on lit `/dev/urandom`, par exemple `tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 16`.

</details>

---

## Palier 5 — Dépassement · C. Lire un journal d'accès (ex 37 à 44)

Un serveur web écrit une ligne par requête. Avec des boucles et les filtres des fiches précédentes, on en tire ce que demande un responsable : combien, quoi, qui, quand, et ce qui doit alerter.

### Ex 37 · P5 · Combien de requêtes par code de réponse

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `codes.sh`, qui affiche, pour chaque code de réponse présent dans `logs/acces.log` (dans l'ordre croissant), `code <code> : <n> requete(s)`. Le code est le 5e champ, les champs étant séparés par des espaces.

**Résultat attendu :**

```text
code 200 : 5 requete(s)
code 403 : 4 requete(s)
code 404 : 1 requete(s)
code 500 : 2 requete(s)
```

<details><summary>Indice</summary>

Quelle chaîne de filtres de la fiche mix-2 compte les occurrences de chaque valeur ? Sa sortie a deux colonnes : comment les lire dans deux variables, avec une boucle alimentée sans tube (ex 27) ?

</details>

<details><summary>Solution</summary>

```bash
cat > codes.sh << 'EOF'
#!/usr/bin/env bash
while read -r nb code; do
  echo "code ${code} : ${nb} requete(s)"
done < <(cut -d' ' -f5 logs/acces.log | sort | uniq -c)
EOF
chmod u+x codes.sh
./codes.sh
```

**Décomposition**

- `cut -d' ' -f5` : le code de chaque ligne ; `sort | uniq -c` : chaque code avec son nombre.
- `uniq -c` aligne ses nombres avec des espaces devant ; `read` les ignore.
- La boucle ne fait que **présenter** : le calcul est fait par les filtres, plus rapides qu'une boucle sur chaque ligne.

**Erreur classique**

- Oublier `sort` : `uniq -c` ne regroupe que les lignes **voisines**, et le code 200 apparaît plusieurs fois avec des comptes partiels.

</details>

### Ex 38 · P5 · Le volume transféré

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `volume.sh`, qui additionne la taille (6e champ) de toutes les requêtes de `logs/acces.log`, et affiche `<n> requetes, <total> octets, soit <k> Ko`, puis `taille moyenne : <m> octets`. Un Ko vaut 1024 octets ; les divisions sont entières.

**Résultat attendu :**

```text
12 requetes, 19968 octets, soit 19 Ko
taille moyenne : 1664 octets
```

<details><summary>Indice</summary>

Combien de variables donner à la lecture pour atteindre le 6e champ, en jetant les cinq premiers ? Un compteur et une somme, comme à l'ex 30.

</details>

<details><summary>Solution</summary>

```bash
cat > volume.sh << 'EOF'
#!/usr/bin/env bash
total=0
nb=0
while read -r _ _ _ _ _ taille; do
  (( total += taille ))
  (( nb++ ))
done < logs/acces.log
echo "${nb} requetes, ${total} octets, soit $(( total / 1024 )) Ko"
echo "taille moyenne : $(( total / nb )) octets"
EOF
chmod u+x volume.sh
./volume.sh
```

**Décomposition**

- `read -r _ _ _ _ _ taille` : `read` découpe aux espaces ; les cinq premiers champs partent dans `_`.
- La requête `"GET /index.html"` contient un espace : elle occupe **deux** champs, le 3e et le 4e. C'est pour ça que la taille est le 6e.
- 19968 / 1024 = 19,5 : la division entière donne 19.

**Erreur classique**

- `read -r ip date requete code taille` : `requete` reçoit seulement `"GET`, `code` reçoit le chemin, et `taille` reçoit `200 5120`. Le calcul échoue sur une erreur de syntaxe arithmétique. Il faut compter les champs **réels**, pas les colonnes imaginées.

</details>

### Ex 39 · P5 · Les adresses qui insistent

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Une adresse qui se fait refuser (code 403) plusieurs fois cherche peut-être à forcer l'accès. Écris `suspects.sh [seuil]`, qui affiche `<ip> : <n> refus, a bloquer` pour chaque adresse qui a au moins `seuil` refus (3 par défaut), ou `aucune adresse au-dessus du seuil de <seuil>` s'il n'y en a aucune. Teste sans argument, puis avec `5`.

**Résultat attendu :**

```text
10.0.0.5 : 4 refus, a bloquer
aucune adresse au-dessus du seuil de 5
```

<details><summary>Indice</summary>

Quel motif de recherche ne garde que les lignes dont le code est 403, sans confondre avec une taille ou une heure ? Puis la chaîne de l'ex 37 sur le 1er champ. Comment savoir, après la boucle, si une adresse a été signalée ?

</details>

<details><summary>Solution</summary>

```bash
cat > suspects.sh << 'EOF'
#!/usr/bin/env bash
seuil="${1:-3}"
trouve=0
while read -r nb ip; do
  if (( nb >= seuil )); then
    echo "${ip} : ${nb} refus, a bloquer"
    trouve=1
  fi
done < <(grep '" 403 ' logs/acces.log | cut -d' ' -f1 | sort | uniq -c)
if (( trouve == 0 )); then
  echo "aucune adresse au-dessus du seuil de ${seuil}"
fi
EOF
chmod u+x suspects.sh
./suspects.sh
./suspects.sh 5
```

**Décomposition**

- `'" 403 '` : le guillemet qui ferme la requête, puis ` 403 ` : seul le champ du code peut correspondre.
- `trouve` : un drapeau, mis à 1 dès qu'une adresse est signalée.
- Usage réel : c'est le principe de `fail2ban`, qui bloque automatiquement les adresses qui accumulent les échecs de connexion.

**Erreur classique**

- `grep 403` : une taille de `14030` octets, ou une heure `14:03`, correspondraient aussi. Un motif trop court compte des lignes qui n'ont rien à voir.

</details>

### Ex 40 · P5 · Un histogramme par heure

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `par_heure.sh`, qui affiche pour chaque heure présente dans le journal une ligne : l'heure suivie de `h`, une barre faite d'autant de `#` que de requêtes (alignée à gauche sur 5 caractères), puis le nombre. L'heure est faite des caractères 14 et 15 du 2e champ.

**Résultat attendu :**

```text
08h ###   3
09h ####  4
10h ##    2
11h ###   3
```

<details><summary>Indice</summary>

Quelle option du filtre de découpage garde des **caractères** plutôt que des champs ? Pour la barre, une boucle `for` à la C (ex 16) qui ajoute un `#` à une variable à chaque tour : avec quel opérateur ?

</details>

<details><summary>Solution</summary>

```bash
cat > par_heure.sh << 'EOF'
#!/usr/bin/env bash
while read -r nb heure; do
  barre=""
  for (( i = 0; i < nb; i++ )); do
    barre+="#"
  done
  printf '%sh %-5s %d\n' "$heure" "$barre" "$nb"
done < <(cut -d' ' -f2 logs/acces.log | cut -c14-15 | sort | uniq -c)
EOF
chmod u+x par_heure.sh
./par_heure.sh
```

**Décomposition**

- `cut -c14-15` sur `[07/Nov/2026:08:01:12]` : `08`.
- `barre+="#"` : `+=` sur une chaîne **ajoute** à la fin (hors des doubles parenthèses, ce n'est pas une addition).
- Une boucle dans une boucle : la boucle intérieure construit la barre, l'extérieure parcourt les heures.
- Usage réel : repérer d'un coup d'œil un pic d'activité, ou une heure sans aucune requête, signe de panne.

**Erreur classique**

- `barre=$barre+#` : sans `+=`, on obtient `+#+#+#`, puisque `+` est ici un caractère comme un autre.

</details>

### Ex 41 · P5 · Une alerte sur les erreurs serveur

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Les codes qui commencent par `5` signalent une panne du serveur. Écris `alerte_5xx.sh [seuil]` (1 par défaut), qui compte ces réponses ; au-dessus du seuil, il écrit `ALERTE : <n> erreur(s) serveur (5xx), seuil <s>` sur la sortie d'erreur et sort avec le code 2 ; sinon, il affiche `OK : <n> erreur(s) serveur (5xx), seuil <s>`. Teste sans argument, avec son code, puis avec `5`.

**Résultat attendu :**

```text
ALERTE : 2 erreur(s) serveur (5xx), seuil 1
2
OK : 2 erreur(s) serveur (5xx), seuil 5
```

<details><summary>Indice</summary>

Dans la boucle, quelle variable de la lecture reçoit le code ? Quel motif de `[[ ]]` reconnaît un code qui commence par `5` ?

</details>

<details><summary>Solution</summary>

```bash
cat > alerte_5xx.sh << 'EOF'
#!/usr/bin/env bash
seuil="${1:-1}"
nb=0
while read -r _ _ _ _ code _; do
  if [[ "$code" == 5* ]]; then
    nb=$(( nb + 1 ))
  fi
done < logs/acces.log
if (( nb > seuil )); then
  echo "ALERTE : ${nb} erreur(s) serveur (5xx), seuil ${seuil}" >&2
  exit 2
fi
echo "OK : ${nb} erreur(s) serveur (5xx), seuil ${seuil}"
EOF
chmod u+x alerte_5xx.sh
./alerte_5xx.sh
echo $?
./alerte_5xx.sh 5
```

**Décomposition**

- `read -r _ _ _ _ code _` : le dernier `_` reçoit la taille.
- `5*` : `500`, `502`, `503` à la fois.
- Planifié toutes les 5 minutes dans `cron`, avec sa sortie d'erreur dans un journal, ce script devient une supervision minimale.

**Erreur classique**

- `[[ "$code" == 5* ]] && (( nb++ ))` dans un script lancé avec `set -e` : `(( nb++ ))` vaut l'**ancienne** valeur, 0, donc « faux » au premier tour, et `set -e` arrête le script sans message. `nb=$(( nb + 1 ))` n'a pas ce défaut.

</details>

### Ex 42 · P5 · Le rapport du jour

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `rapport_acces.sh`, qui calcule le nombre de requêtes, le nombre d'adresses distinctes, le nombre d'erreurs (codes 4xx et 5xx), et la page la plus demandée avec son nombre de demandes, puis écrit le tout dans `rapport_acces.txt` avec **un seul** document en ligne, sous cette forme :

```text
Rapport d'acces du <jour>
Requetes : <n>
Adresses distinctes : <n>
Erreurs (4xx et 5xx) : <n>
Page la plus demandee : <page> (<n> fois)
```

Le jour est pris dans la 1re ligne du journal (caractères 2 à 12 du 2e champ). Lance le script, puis affiche le rapport.

**Résultat attendu :**

- Contenu de `rapport_acces.txt` :

```text
Rapport d'acces du 07/Nov/2026
Requetes : 12
Adresses distinctes : 5
Erreurs (4xx et 5xx) : 7
Page la plus demandee : /admin (4 fois)
```

<details><summary>Indice</summary>

Chaque valeur se calcule par une substitution de commande avec les filtres de la fiche mix-2. Pour la page, il faut retirer le `"` collé au chemin, puis trier les comptes du plus grand au plus petit. Quelle étiquette de document en ligne remplace les variables (ex 5) ?

</details>

<details><summary>Solution</summary>

```bash
cat > rapport_acces.sh << 'EOF'
#!/usr/bin/env bash
journal="logs/acces.log"
jour=$(head -n 1 "$journal" | cut -d' ' -f2 | cut -c2-12)
requetes=$(wc -l < "$journal")
adresses=$(cut -d' ' -f1 "$journal" | sort -u | wc -l)
erreurs=$(cut -d' ' -f5 "$journal" | grep -c '^[45]')
read -r nb_page page < <(cut -d' ' -f4 "$journal" | tr -d '"' | sort | uniq -c | sort -k1,1nr -k2,2 | head -n 1)
cat > rapport_acces.txt << FIN
Rapport d'acces du ${jour}
Requetes : ${requetes}
Adresses distinctes : ${adresses}
Erreurs (4xx et 5xx) : ${erreurs}
Page la plus demandee : ${page} (${nb_page} fois)
FIN
EOF
chmod u+x rapport_acces.sh
./rapport_acces.sh
cat rapport_acces.txt
```

**Décomposition**

- `tr -d '"'` : le 4e champ est `/admin"`, avec le guillemet de fin de requête.
- `sort -k1,1nr -k2,2` : par nombre décroissant, puis par nom en cas d'égalité ; le résultat ne dépend pas du hasard du tri.
- `read -r nb_page page < <( )` : deux valeurs d'un coup.
- `<< FIN` sans apostrophes : les variables sont remplacées ; l'étiquette `FIN` ne se confond pas avec le `EOF` du bloc qui crée le script.

**Erreur classique**

- Utiliser `EOF` aussi comme étiquette **intérieure** : le bloc `cat > rapport_acces.sh << 'EOF'` s'arrête à la première ligne `EOF`, au milieu du script, et la fin du script est exécutée dans le terminal.

</details>

### Ex 43 · P5 · Une plage horaire

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `entre.sh debut fin`, qui affiche `<heure> <ip> <code>` pour chaque requête dont l'heure (`HH:MM:SS`, caractères 14 à 21 du 2e champ, soit la position 13 sur 8 caractères en comptant depuis 0) est comprise entre `debut` et `fin`, bornes incluses. Teste avec `09:00:00` et `10:59:59`.

**Résultat attendu :**

```text
09:02:33 192.168.1.10 200
09:05:10 10.0.0.5 403
09:05:11 10.0.0.5 403
09:30:00 192.168.1.12 404
10:12:44 192.168.1.11 500
10:40:21 192.168.1.10 200
```

<details><summary>Indice</summary>

La fiche mix-5 (ex 44) mettait en garde contre `>` et `<` sur des nombres. Pourquoi deviennent-ils justes sur des heures écrites `HH:MM:SS`, toujours avec deux chiffres ? Comment écrire « supérieur ou égal » avec seulement `<` et `!` ?

</details>

<details><summary>Solution</summary>

```bash
cat > entre.sh << 'EOF'
#!/usr/bin/env bash
debut="$1"
fin="$2"
while read -r ip date _ _ code _; do
  heure="${date:13:8}"
  if [[ ! "$heure" < "$debut" && ! "$heure" > "$fin" ]]; then
    echo "${heure} ${ip} ${code}"
  fi
done < logs/acces.log
EOF
chmod u+x entre.sh
./entre.sh 09:00:00 10:59:59
```

**Décomposition**

- `${date:13:8}` : `09:02:33` dans `[07/Nov/2026:09:02:33]`.
- Des heures sur deux chiffres, de même longueur : l'ordre **alphabétique** est aussi l'ordre **chronologique**.
- `! "$heure" < "$debut"` : « pas avant le début », donc à partir du début inclus.

**Erreur classique**

- Comparer des heures sans zéro devant, comme `9:05` et `10:12` : `9:05` passe **après** `10:12`, parce que `9` vient après `1`. Le format fixe est ce qui rend la comparaison juste.

</details>

### Ex 44 · P5 · Le palmarès des pages

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `top_pages.sh [n]`, qui affiche les `n` pages les plus demandées (3 par défaut), avec leur rang : `<rang>. <page>` (la page alignée à gauche sur 12 caractères), puis le nombre de demandes. En cas d'égalité, l'ordre alphabétique des pages départage. Teste sans argument.

**Résultat attendu :**

```text
1. /admin       4
2. /api/stock   2
3. /index.html  2
```

<details><summary>Indice</summary>

La chaîne de calcul est celle de l'ex 42, avec un autre nombre de lignes gardées. Dans la boucle de présentation, quel compteur donne le rang ?

</details>

<details><summary>Solution</summary>

```bash
cat > top_pages.sh << 'EOF'
#!/usr/bin/env bash
n="${1:-3}"
rang=0
while read -r nb page; do
  (( rang++ ))
  printf '%d. %-12s %d\n' "$rang" "$page" "$nb"
done < <(cut -d' ' -f4 logs/acces.log | tr -d '"' | sort | uniq -c | sort -k1,1nr -k2,2 | head -n "$n")
EOF
chmod u+x top_pages.sh
./top_pages.sh
```

**Décomposition**

- `sort -k1,1nr -k2,2` : `/admin` (4) d'abord, puis, à égalité à 2, `/api/stock` avant `/index.html` et `/tarifs.html`.
- `head -n "$n"` : le nombre de lignes devient un réglage.

**Erreur classique**

- `sort -nr` seul : en cas d'égalité, `sort` compare les lignes entières **à l'envers**, et `/tarifs.html` passe avant `/api/stock`. Le palmarès change selon des détails invisibles.

</details>

---

## Palier 5 — Dépassement · D. Fonctions et bibliothèque (ex 45 à 52)

Une fonction donne un nom à un geste qu'on répète ; une bibliothèque partage ces gestes entre plusieurs scripts. Cette section apprend à les écrire sans effets de bord, à leur faire rendre un résultat et un verdict, et à lire une configuration sans danger.

### Ex 45 · P5 · Des messages uniformes

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `journal.sh`, qui définit trois fonctions : `info` affiche `[INFO] ` suivi de tous ses arguments ; `erreur` écrit `[ERREUR] ` suivi de ses arguments sur la sortie d'erreur ; `fatal` appelle `erreur` avec son 1er argument, puis arrête le script avec le code donné en 2e argument (1 par défaut). Le script annonce `debut du traitement`, vérifie que `donnees/clients.csv` est lisible (sinon `fatal` avec le code 81), annonce le nombre de clients (sans l'en-tête), puis vérifie `fantome.csv` de la même façon, et annonce enfin `jamais affiche`. Lance-le, puis affiche son code de retour.

**Résultat attendu :**

```text
[INFO] debut du traitement
[INFO] 8 clients a traiter
[ERREUR] fantome.csv illisible
81
```

<details><summary>Indice</summary>

Quelle variable spéciale réunit **tous** les arguments en une seule chaîne, pratique pour un message ? Comment une fonction peut-elle arrêter le script entier, et pas seulement elle-même ?

</details>

<details><summary>Solution</summary>

```bash
cat > journal.sh << 'EOF'
#!/usr/bin/env bash
info() { echo "[INFO] $*"; }
erreur() { echo "[ERREUR] $*" >&2; }
fatal() {
  erreur "$1"
  exit "${2:-1}"
}
info "debut du traitement"
[[ -r donnees/clients.csv ]] || fatal "donnees/clients.csv illisible" 81
info "$(( $(wc -l < donnees/clients.csv) - 1 )) clients a traiter"
[[ -r fantome.csv ]] || fatal "fantome.csv illisible" 81
info "jamais affiche"
EOF
chmod u+x journal.sh
./journal.sh
echo $?
```

**Décomposition**

- `$*` : tous les arguments réunis, séparés par un espace ; pour un message, c'est ce qu'on veut.
- `exit` dans une fonction arrête **tout le script**, pas seulement la fonction.
- `test || fatal "message" code` : une ligne par vérification, lisible comme une phrase.
- Usage réel : tous les messages ont le même format, et `grep '\[ERREUR\]' journal.log` les retrouve tous.

**Erreur classique**

- Écrire `fatal` avec `return` au lieu de `exit` : la fonction s'arrête, mais le script **continue**, et affiche `jamais affiche` après l'erreur.

</details>

### Ex 46 · P5 · Une fonction qui calcule

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `totaux.sh`, avec une fonction `total_ville` qui reçoit une ville, **affiche** la somme des montants de ses clients, et échoue (`return 1`, rien d'affiché) si la ville n'a aucun client. Toutes ses variables sont locales. Une boucle sur `Toulouse`, `Lyon` et `Nantes` range le résultat dans une variable et affiche `<ville> : <total> EUR`, ou `<ville> : aucun client` si la fonction a échoué.

**Résultat attendu :**

```text
Toulouse : 2270 EUR
Lyon : 945 EUR
Nantes : aucun client
```

<details><summary>Indice</summary>

Le total d'une ville, c'est la boucle intérieure de l'ex 32. Comment, en une seule ligne, ranger le résultat de la fonction **et** tester son code de retour (ex 35) ?

</details>

<details><summary>Solution</summary>

```bash
cat > totaux.sh << 'EOF'
#!/usr/bin/env bash
total_ville() {
  local somme=0 nb=0 m
  while IFS=';' read -r _ _ m; do
    (( somme += m ))
    (( nb++ ))
  done < <(grep ";${1};" donnees/clients.csv)
  (( nb > 0 )) || return 1
  echo "$somme"
}
for ville in Toulouse Lyon Nantes; do
  if total=$(total_ville "$ville"); then
    echo "${ville} : ${total} EUR"
  else
    echo "${ville} : aucun client"
  fi
done
EOF
chmod u+x totaux.sh
./totaux.sh
```

**Décomposition**

- `local somme=0 nb=0 m` : trois variables propres à la fonction, déclarées en une ligne.
- `if total=$(total_ville "$ville")` : l'affectation prend le code de retour de la fonction.
- La fonction ne connaît rien de l'affichage : elle calcule, le reste du script présente. Elle se réutilise telle quelle ailleurs.

**Erreur classique**

- `total_ville "$ville"; total=$?` : `$?` contient le **code** de retour, 0 ou 1, jamais la somme. Le résultat d'une fonction passe par son affichage et `$( )`.

</details>

### Ex 47 · P5 · Une variable de boucle partagée

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Lance ces lignes, mais **avant**, écris ta prédiction : qu'affiche chaque tour ?

```bash
compte() { for i in 1 2 3; do :; done; }
for i in a b c; do compte; echo "tour : $i"; done
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
tour : 3
tour : 3
tour : 3
```

</details>

<details><summary>Indice</summary>

La boucle de la fonction utilise `i`, sans `local`. Quelle variable modifie-t-elle (ex 19) ? Et que vaut cette variable quand la fonction se termine ?

</details>

<details><summary>Solution</summary>

La fonction corrigée, avec sa variable locale :

```bash
compte() { local i; for i in 1 2 3; do :; done; }
for i in a b c; do compte; echo "tour : $i"; done
```

**Décomposition**

- `:` est une commande qui ne fait rien et réussit toujours (comme `true`).
- Sans `local`, la boucle de `compte` écrase le `i` de l'appelant : à la sortie, il vaut 3.
- La boucle extérieure continue bien sur `b` puis `c`, car `for` garde sa propre liste ; mais chaque `echo` arrive **après** l'appel, et lit 3.
- Avec `local i`, la fonction a son propre `i`.

**Erreur classique**

- Croire que les noms courants (`i`, `f`, `ligne`) sont sans risque : ce sont justement eux que toutes les fonctions réutilisent. Toute variable d'une fonction devrait être `local`, sauf si on veut vraiment la partager.

</details>

### Ex 48 · P5 · Plusieurs verdicts possibles

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `ports.sh`, avec une fonction `valide_port` qui renvoie par `return` : 0 pour un port valide (entier de 1 à 65535), 1 pour une valeur qui n'est pas un entier, 2 pour un entier hors de la plage. Une boucle sur `8080`, `abc` et `70000` appelle la fonction, puis choisit avec `case` le message : `<valeur> : port valide`, `<valeur> : pas un nombre`, ou `<valeur> : hors de la plage 1-65535`.

**Résultat attendu :**

```text
8080 : port valide
abc : pas un nombre
70000 : hors de la plage 1-65535
```

<details><summary>Indice</summary>

Le code d'une fonction se lit dans `$?` juste après l'appel (fiche mix-5, ex 45). Dans quel ordre faire les deux vérifications, pour ne jamais comparer `abc` à un nombre ?

</details>

<details><summary>Solution</summary>

```bash
cat > ports.sh << 'EOF'
#!/usr/bin/env bash
valide_port() {
  [[ "$1" =~ ^[0-9]+$ ]] || return 1
  (( 10#$1 >= 1 && 10#$1 <= 65535 )) || return 2
  return 0
}
for p in 8080 abc 70000; do
  valide_port "$p"
  case $? in
    0) echo "${p} : port valide" ;;
    1) echo "${p} : pas un nombre" ;;
    2) echo "${p} : hors de la plage 1-65535" ;;
  esac
done
EOF
chmod u+x ports.sh
./ports.sh
```

**Décomposition**

- L'entier d'abord : `abc` n'atteint jamais la comparaison numérique.
- `10#$1` : un `08080` ne serait pas lu en octal (ex 31).
- `case $?` juste après l'appel : chaque code a son message.

**Erreur classique**

- `return 300` pour un nouveau cas : un code de retour va de 0 à 255, et `return 300` donne 44 (300 moins 256), qui ne correspond à aucune branche. Le cas disparaît sans message.

</details>

### Ex 49 · P5 · Une bibliothèque pour plusieurs scripts

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Crée `lib/outils.sh`, une bibliothèque qui contient les fonctions `info` et `fatal` de l'ex 45 (avec `erreur`), et une fonction `est_entier`, qui réussit si son argument est un entier positif. Puis écris deux scripts qui la **chargent** depuis leur propre dossier :

- `nb_lignes.sh fichier` affiche `[INFO] <n> lignes dans <fichier>`, ou appelle `fatal` avec le code 81 si le fichier est illisible ;
- `pause.sh secondes` appelle `fatal` avec le code 80 si l'argument n'est pas un entier, puis annonce `[INFO] pause de <n> s`, attend, et annonce `[INFO] reprise`.

Teste : `nb_lignes.sh` avec `donnees/clients.csv`, puis avec `fantome.txt` et son code ; `pause.sh` avec `1`, puis avec `deux` et son code.

**Résultat attendu :**

```text
[INFO] 9 lignes dans donnees/clients.csv
[ERREUR] fantome.txt illisible
81
[INFO] pause de 1 s
[INFO] reprise
[ERREUR] 'deux' n'est pas un nombre de secondes
80
```

<details><summary>Indice</summary>

Une bibliothèque n'a pas besoin d'être exécutable : elle est chargée par les scripts. Comment construire son chemin à partir de celui du script (fiche mix-5, ex 53) ?

</details>

<details><summary>Solution</summary>

```bash
mkdir -p lib
cat > lib/outils.sh << 'EOF'
# Bibliotheque de fonctions, a charger avec source
info() { echo "[INFO] $*"; }
erreur() { echo "[ERREUR] $*" >&2; }
fatal() {
  erreur "$1"
  exit "${2:-1}"
}
est_entier() { [[ "$1" =~ ^[0-9]+$ ]]; }
EOF
cat > nb_lignes.sh << 'EOF'
#!/usr/bin/env bash
# shellcheck source=lib/outils.sh
source "$(dirname "$0")/lib/outils.sh"
[[ -r "${1:-}" ]] || fatal "${1:-fichier} illisible" 81
info "$(wc -l < "$1") lignes dans $1"
EOF
cat > pause.sh << 'EOF'
#!/usr/bin/env bash
# shellcheck source=lib/outils.sh
source "$(dirname "$0")/lib/outils.sh"
est_entier "${1:-}" || fatal "'${1:-}' n'est pas un nombre de secondes" 80
info "pause de $1 s"
sleep "$1"
info "reprise"
EOF
chmod u+x nb_lignes.sh pause.sh
./nb_lignes.sh donnees/clients.csv
./nb_lignes.sh fantome.txt
echo $?
./pause.sh 1
./pause.sh deux
echo $?
```

**Décomposition**

- `source "$(dirname "$0")/lib/outils.sh"` : la bibliothèque est cherchée à côté du script, d'où qu'on le lance.
- `est_entier` : une fonction d'une ligne, dont le code est celui du test.
- Le commentaire `# shellcheck source=` indique à ShellCheck quel fichier lire (ex 60).
- Une correction dans `lib/outils.sh` profite à **tous** les scripts qui la chargent.

**Erreur classique**

- `source lib/outils.sh` sans `dirname` : le chemin est compris depuis le dossier **courant**. Lancé depuis `cron` ou un autre dossier, le script répond `lib/outils.sh: No such file or directory`, puis `fatal: command not found`.

</details>

### Ex 50 · P5 · Lire une configuration sans l'exécuter

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Prépare un fichier de configuration piégé :

```bash
printf 'nom=test\ntouch PIRATE\n' > conf/piege.conf
```

Un `source conf/piege.conf` créerait le fichier `PIRATE` : `source` **exécute** chaque ligne (ex 21). Écris `lit_conf.sh fichier`, qui lit une configuration `cle=valeur` **sans rien exécuter** : il ignore les lignes vides et les commentaires, retire les espaces autour de la clé et de la valeur, affiche `<cle> = <valeur>`, et écrit `ligne ignoree : <ligne>` sur la sortie d'erreur pour toute ligne sans `=`. Teste avec `conf/app.conf`, puis `conf/piege.conf`, puis vérifie que `PIRATE` n'existe pas.

**Résultat attendu :**

```text
nom = boutique
port = 8080
hote = localhost
journal = /var/log/boutique.log
max_connexions = 50
nom = test
ligne ignoree : touch PIRATE
ls: cannot access 'PIRATE': No such file or directory
```

En français : @@FR@@

<details><summary>Indice</summary>

Lire la ligne entière intacte (ex 25), puis couper avec `${ }` : la clé est tout ce qui précède le premier `=`, la valeur tout ce qui le suit. Pour retirer les espaces autour, la lecture le fait déjà : comment lui donner une variable (ex 13) ?

</details>

<details><summary>Solution</summary>

```bash
cat > lit_conf.sh << 'EOF'
#!/usr/bin/env bash
while IFS= read -r ligne || [[ -n "$ligne" ]]; do
  read -r test_vide <<< "$ligne"
  [[ -z "$test_vide" || "$test_vide" == \#* ]] && continue
  if [[ "$ligne" != *=* ]]; then
    echo "ligne ignoree : ${ligne}" >&2
    continue
  fi
  read -r cle <<< "${ligne%%=*}"
  read -r valeur <<< "${ligne#*=}"
  echo "${cle} = ${valeur}"
done < "$1"
EOF
chmod u+x lit_conf.sh
./lit_conf.sh conf/app.conf
./lit_conf.sh conf/piege.conf
ls PIRATE
```

**Décomposition**

- `${ligne%%=*}` : avant le premier `=` ; `${ligne#*=}` : après.
- `read -r cle <<< "  hote "` : `read` retire les espaces de début et de fin. C'est le comportement qu'on évitait à l'ex 25, utilisé ici exprès.
- `touch PIRATE` n'a pas de `=` : il est signalé, jamais exécuté.
- Usage réel : un fichier de configuration modifiable par d'autres utilisateurs ne doit **jamais** être chargé par `source` dans un script lancé par `root`.

**Erreur classique**

- Charger `conf/app.conf` avec `source` « pour aller plus vite » : la ligne `  hote = localhost` devient une commande `hote`, et Bash répond `hote: command not found` ; quant à `conf/piege.conf`, il crée `PIRATE`. Une configuration se **lit**, elle ne s'exécute pas.

</details>

### Ex 51 · P5 · Valider une configuration

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Prépare une configuration fautive :

```bash
printf 'port=80800\nmax_connexions=beaucoup\njournal=/var/log/boutique.log\n' > conf/mauvais.conf
```

Écris `config_ok.sh fichier`. Il définit une fonction `valeur_de cle fichier`, qui affiche la valeur de la clé en réutilisant `lit_conf.sh` (ex 50). Il vérifie ensuite que `port` est un entier de 1 à 65535 et que `max_connexions` est un entier d'au plus 100, en écrivant un message par problème (`port : <v> hors de 1-65535`, `max_connexions : '<v>' n'est pas un nombre`, ou `max_connexions : <v> depasse 100`). À la fin : `configuration valide`, ou `<n> probleme(s)` sur la sortie d'erreur et le code 1. Teste avec `conf/app.conf`, puis `conf/mauvais.conf` et son code.

**Résultat attendu :**

```text
configuration valide
port : 80800 hors de 1-65535
max_connexions : 'beaucoup' n'est pas un nombre
2 probleme(s)
1
```

<details><summary>Indice</summary>

`valeur_de` peut filtrer la sortie de `lit_conf.sh` sur la ligne qui commence par `<cle> = `, puis couper ce préfixe. Un compteur de problèmes, augmenté à chaque message : quelle valeur décide du verdict final ?

</details>

<details><summary>Solution</summary>

```bash
cat > config_ok.sh << 'EOF'
#!/usr/bin/env bash
valeur_de() {
  local ligne
  ligne=$("$(dirname "$0")/lit_conf.sh" "$2" 2>/dev/null | grep "^$1 = ")
  echo "${ligne#* = }"
}
fichier="$1"
problemes=0
port=$(valeur_de port "$fichier")
if [[ ! "$port" =~ ^[0-9]+$ ]] || (( 10#$port < 1 || 10#$port > 65535 )); then
  echo "port : ${port} hors de 1-65535"
  (( problemes++ ))
fi
max=$(valeur_de max_connexions "$fichier")
if [[ ! "$max" =~ ^[0-9]+$ ]]; then
  echo "max_connexions : '${max}' n'est pas un nombre"
  (( problemes++ ))
elif (( 10#$max > 100 )); then
  echo "max_connexions : ${max} depasse 100"
  (( problemes++ ))
fi
if (( problemes > 0 )); then
  echo "${problemes} probleme(s)" >&2
  exit 1
fi
echo "configuration valide"
EOF
chmod u+x config_ok.sh
./config_ok.sh conf/app.conf
./config_ok.sh conf/mauvais.conf
echo $?
```

**Décomposition**

- `valeur_de` réutilise `lit_conf.sh` : la règle de lecture n'est écrite qu'**une** fois.
- `local ligne` sur une ligne à part, puis l'affectation : sinon `local` masquerait le code de retour de la commande.
- `||` entre le test d'entier et la comparaison : la comparaison n'est faite que si la valeur est un entier.
- Usage réel : valider la configuration **avant** de redémarrer un service évite de le laisser à l'arrêt sur une faute de frappe.

**Erreur classique**

- S'arrêter au premier problème : l'utilisateur corrige, relance, découvre le suivant. Lister **tous** les problèmes d'un coup fait gagner autant d'allers-retours.

</details>

### Ex 52 · P5 · Une commande cachée par une fonction

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Le cours prévient qu'une fonction peut porter le nom d'une commande et la **remplacer**. Dans le terminal : définis une fonction `date` qui affiche `date remplacee`, puis lance `date -d 2026-01-01 +%Y`. Demande ensuite au shell ce qu'est `date` (première ligne de la réponse seulement), puis lance la **vraie** commande avec les mêmes options, sans supprimer la fonction. Enfin, supprime la fonction et redemande ce qu'est `date`.

**Résultat attendu :**

```text
date remplacee
date is a function
2026
date is hashed (/usr/bin/date)
```

En français : @@FR@@

<details><summary>Indice</summary>

Quelle commande de la fiche mix-3 dit si un nom est une commande interne, un programme, un alias ou une fonction ? Quel mot, placé devant un nom, ignore les fonctions et les alias ? Quelle option de la suppression de variables vise une fonction ?

</details>

<details><summary>Solution</summary>

```bash
date() { echo "date remplacee"; }
date -d 2026-01-01 +%Y
type date | head -n 1
command date -d 2026-01-01 +%Y
unset -f date
type date
```

**Décomposition**

- Une fonction passe **avant** les programmes du `PATH` : `date` n'appelle plus `/usr/bin/date`.
- `type date` : le diagnostic, en cas de comportement étrange.
- `command date` : saute les fonctions et les alias, et lance le programme.
- `unset -f date` : la fonction disparaît. `hashed` veut dire que Bash a **mémorisé** l'emplacement du programme, parce que `command date` vient de s'en servir ; sinon, la réponse serait `date is /usr/bin/date`.

**Erreur classique**

- Tenter la même chose avec `ls` dans un terminal Ubuntu : `ls` y est déjà un **alias** (`ls --color=auto`), et la définition `ls() { }` est transformée par l'alias avant d'être lue, d'où une erreur de syntaxe déroutante. `type ls` l'aurait montré d'avance.

</details>

---

## Palier 5 — Dépassement · E. Des outils de production (ex 53 à 60)

Un script de production attend ce dont il a besoin, réessaie ce qui peut échouer passagèrement, ne tourne jamais deux fois en même temps, nettoie derrière lui, et se teste dans les conditions de `cron`.

### Ex 53 · P5 · Attendre un fichier, mais pas éternellement

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Un autre service dépose un fichier `export.pret` quand son export est fini. Écris `attend.sh fichier [delai]`, qui attend, en vérifiant chaque seconde, que le fichier existe, au plus `delai` secondes (10 par défaut). S'il apparaît : `<fichier> present, traitement lance`. Sinon : `abandon : <fichier> toujours absent apres <delai> s` sur la sortie d'erreur, et le code 1. Teste en faisant apparaître `export.pret` au bout de 2 secondes, **en arrière-plan**, pendant que `attend.sh` l'attend 5 secondes au plus ; puis avec `absent.flag` et un délai de 2, suivi du code.

**Résultat attendu :** dans le terminal, Bash affiche aussi le numéro de la commande en arrière-plan, du genre `[1] 12345`, puis plus tard `[1]+ Done`.

```text
export.pret present, traitement lance
abandon : absent.flag toujours absent apres 2 s
1
```

<details><summary>Rappel</summary>

**Rappel · `until` et l'arrière-plan** — `until condition; do corps; done` répète le corps **jusqu'à ce que** la condition réussisse : c'est l'inverse de `while`. Une commande suivie de `&` s'exécute en **arrière-plan** : le terminal rend la main tout de suite, et la commande continue de son côté.

Exemple d'une autre forme : `( sleep 60; echo "une minute" ) &` affiche le message dans une minute, pendant que tu continues à travailler.

</details>

<details><summary>Indice</summary>

Dans la boucle, avant d'attendre une seconde de plus, que faut-il vérifier ? Pour le test, comment écrire « attendre 2 secondes puis créer le fichier » en arrière-plan, entre parenthèses ?

</details>

<details><summary>Solution</summary>

```bash
cat > attend.sh << 'EOF'
#!/usr/bin/env bash
fichier="$1"
delai="${2:-10}"
ecoule=0
until [[ -f "$fichier" ]]; do
  if (( ecoule >= delai )); then
    echo "abandon : ${fichier} toujours absent apres ${delai} s" >&2
    exit 1
  fi
  sleep 1
  ecoule=$(( ecoule + 1 ))
done
echo "${fichier} present, traitement lance"
EOF
chmod u+x attend.sh
( sleep 2; touch export.pret ) &
./attend.sh export.pret 5
./attend.sh absent.flag 2
echo $?
```

**Décomposition**

- `until [[ -f "$fichier" ]]` : tant que le fichier n'existe pas.
- Le délai maximal empêche le script d'attendre toute la nuit un fichier qui ne viendra jamais.
- `( sleep 2; touch export.pret ) &` : les parenthèses regroupent les deux commandes, `&` les lance en arrière-plan.

**Erreur classique**

- Traiter le fichier dès qu'il **apparaît** : s'il est encore en cours d'écriture, on lit un export incomplet. C'est pourquoi les services déposent un petit fichier « drapeau » (`export.pret`) **après** avoir fini le vrai fichier.

</details>

### Ex 54 · P5 · Réessayer avant d'abandonner

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Une copie réseau peut échouer une fois et réussir la suivante. Écris `reessaie.sh nombre commande [arguments]`, qui lance la commande jusqu'à `nombre` fois : dès qu'elle réussit, `reussi a la tentative <n>` et le code 0 ; à chaque échec, `tentative <n> echouee` sur la sortie d'erreur, puis une attente qui s'allonge (1 s, puis 2 s) ; après le dernier échec, `abandon apres <nombre> tentatives` et le code 1. Teste avec `3 test -f donnees/clients.csv`, puis `3 test -f fantome.txt` suivi du code.

**Résultat attendu :**

```text
reussi a la tentative 1
tentative 1 echouee
tentative 2 echouee
tentative 3 echouee
abandon apres 3 tentatives
1
```

<details><summary>Indice</summary>

Après avoir retiré le nombre par un décalage, que contient `"$@"` ? Comment **exécuter** ce contenu comme une commande, dans la condition d'un `if` ?

</details>

<details><summary>Solution</summary>

```bash
cat > reessaie.sh << 'EOF'
#!/usr/bin/env bash
max="$1"
shift
for (( essai = 1; essai <= max; essai++ )); do
  if "$@"; then
    echo "reussi a la tentative ${essai}"
    exit 0
  fi
  echo "tentative ${essai} echouee" >&2
  if (( essai < max )); then
    sleep "$essai"
  fi
done
echo "abandon apres ${max} tentatives" >&2
exit 1
EOF
chmod u+x reessaie.sh
./reessaie.sh 3 test -f donnees/clients.csv
./reessaie.sh 3 test -f fantome.txt
echo $?
```

**Décomposition**

- `"$@"` seul sur une ligne : la commande et ses arguments, exécutés tels quels.
- `sleep "$essai"` : 1 s, puis 2 s ; une attente qui grandit laisse au problème le temps de disparaître.
- Pas d'attente après la dernière tentative : elle ne servirait à rien.

**Erreur classique**

- `if $*; then` : une commande dont un argument contient un espace (`test -f "mon fichier"`) est recoupée, et le test porte sur de mauvais arguments (fiche mix-5, ex 37).

</details>

### Ex 55 · P5 · Un tableau des comptes

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `tableau_comptes.sh`, qui affiche un tableau des comptes de `donnees/comptes.txt` : une ligne de titres `LOGIN`, `UID`, `SHELL`, `TYPE`, puis une ligne par compte, avec le login aligné à gauche sur 10 caractères, l'uid aligné à droite sur 6, deux espaces, le shell aligné à gauche sur 22, puis `systeme` (uid inférieur à 1000) ou `humain`. Une dernière ligne donne `<n> systeme(s), <m> humain(s)`.

**Résultat attendu :**

```text
LOGIN         UID  SHELL                  TYPE
root            0  /bin/bash              systeme
daemon          1  /usr/sbin/nologin      systeme
www-data       33  /usr/sbin/nologin      systeme
alice        1000  /bin/bash              humain
bob          1001  /bin/sh                humain
carole       1002  /usr/sbin/nologin      humain
3 systeme(s), 3 humain(s)
```

<details><summary>Indice</summary>

Peut-on utiliser un seul format d'affichage pour la ligne de titres et pour les lignes de comptes, avec `%s` pour les titres et `%d` pour l'uid ? Combien de compteurs faut-il, comme à l'ex 11 ?

</details>

<details><summary>Solution</summary>

```bash
cat > tableau_comptes.sh << 'EOF'
#!/usr/bin/env bash
systeme=0
humain=0
printf '%-10s %6s  %-22s %s\n' LOGIN UID SHELL TYPE
while IFS=: read -r login _ uid _ _ _ shell; do
  if (( uid < 1000 )); then
    type=systeme
    (( systeme++ ))
  else
    type=humain
    (( humain++ ))
  fi
  printf '%-10s %6d  %-22s %s\n' "$login" "$uid" "$shell" "$type"
done < donnees/comptes.txt
echo "${systeme} systeme(s), ${humain} humain(s)"
EOF
chmod u+x tableau_comptes.sh
./tableau_comptes.sh
```

**Décomposition**

- Mêmes largeurs pour les titres et les lignes : les colonnes s'alignent.
- `%6s` pour le titre `UID`, `%6d` pour les nombres : tous deux alignés à droite.
- Usage réel : un rapport lisible d'un coup d'œil, à envoyer tel quel ou à joindre à un ticket.

**Erreur classique**

- Aligner avec des tabulations (`echo -e "$login\t$uid"`) : dès qu'un login dépasse 8 caractères, sa ligne se décale d'une colonne entière.

</details>

### Ex 56 · P5 · Un menu qui tourne en boucle

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `menu.sh`, qui affiche en boucle un menu de trois lignes, `1) nombre de comptes`, `2) total des clients`, `3) quitter`, puis `Choix ?`, et lit la réponse : `1` affiche `<n> comptes` ; `2` affiche la première ligne de `stats_clients.sh` (ex 30) ; `3` affiche `Au revoir` et sort de la boucle ; tout autre choix affiche `Choix inconnu : <choix>`. Si l'entrée se termine (`Ctrl+D`), le menu s'arrête aussi. Lance-le, et réponds `2`, puis `9`, puis `3`.

**Résultat attendu :** tes saisies apparaissent après chaque `Choix ?`.

```text
1) nombre de comptes
2) total des clients
3) quitter
Choix ?
Total : 6410 EUR pour 8 clients
1) nombre de comptes
2) total des clients
3) quitter
Choix ?
Choix inconnu : 9
1) nombre de comptes
2) total des clients
3) quitter
Choix ?
Au revoir
```

<details><summary>Rappel</summary>

**Rappel · la boucle sans fin** — `while true; do corps; done` tourne **sans fin** : `true` réussit toujours (`false` échoue toujours, `:` équivaut à `true`). On en sort avec `break`, ou avec `exit`.

Exemple d'une autre forme : `while :; do date; sleep 60; done` affiche l'heure chaque minute, jusqu'à `Ctrl+C`.

</details>

<details><summary>Indice</summary>

La boucle elle-même ne s'arrête jamais : qui la fait sortir ? Et quand il n'y a plus rien à lire, que renvoie la lecture, et comment en profiter pour sortir ?

</details>

<details><summary>Solution</summary>

```bash
cat > menu.sh << 'EOF'
#!/usr/bin/env bash
while true; do
  echo "1) nombre de comptes"
  echo "2) total des clients"
  echo "3) quitter"
  echo "Choix ?"
  read -r choix || break
  case "$choix" in
    1) echo "$(wc -l < donnees/comptes.txt) comptes" ;;
    2) ./stats_clients.sh | head -n 1 ;;
    3)
      echo "Au revoir"
      break
      ;;
    *) echo "Choix inconnu : ${choix}" ;;
  esac
done
EOF
chmod u+x menu.sh
./menu.sh
```

Tape ensuite : `2`, puis Entrée, puis `9`, puis Entrée, puis `3`, puis Entrée.

**Décomposition**

- `while true` : la sortie est décidée **dans** la boucle, par `break`.
- `read -r choix || break` : à la fin de l'entrée, `read` échoue, et le menu s'arrête.
- `break` dans un `case` sort de la boucle `while` qui l'entoure.

**Erreur classique**

- `read -r choix` sans `|| break` : si l'entrée se termine (un `Ctrl+D`, ou le script lancé depuis `cron`), `read` échoue à chaque tour, `choix` reste vide, et le script affiche `Choix inconnu :` sans fin, à toute vitesse.

</details>

### Ex 57 · P5 · Jamais deux fois en même temps

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Une sauvegarde planifiée toutes les 10 minutes peut parfois durer 15 minutes : la suivante démarre alors **pendant** la précédente. Écris `tache_unique.sh`, qui prend un verrou sur `/tmp/tache_unique.lock` sans attendre ; si le verrou est déjà pris, il écrit `deja en cours, abandon` sur la sortie d'erreur et sort avec le code 1 ; sinon, il affiche `debut du traitement`, attend 3 secondes (le traitement), puis affiche `fin du traitement`. Teste-le en le lançant une première fois en arrière-plan, puis une seconde fois une seconde plus tard, suivi de `code : <code>`, et attends la fin du premier.

**Résultat attendu :** dans le terminal s'ajoutent les lignes de l'arrière-plan, du genre `[1] 12345`.

```text
debut du traitement
deja en cours, abandon
code : 1
fin du traitement
```

<details><summary>Rappel</summary>

**Rappel · un verrou** (hors cours) — `exec 9> fichier` ouvre `fichier` sous le numéro 9, pour toute la durée du script. `flock -n 9` pose un verrou sur ce fichier : il réussit si personne d'autre ne le tient, et échoue **tout de suite** sinon (`-n` : sans attendre). Le verrou est rendu automatiquement à la fin du script, même en cas d'erreur. `wait` attend la fin des commandes lancées en arrière-plan.

Exemple d'une autre forme : `flock -n /tmp/sauve.lock ./sauvegarde.sh` pose le verrou autour d'une seule commande.

</details>

<details><summary>Indice</summary>

Le verrou se prend au tout début, avant le travail. Dans le test, quelle commande lance le premier exemplaire sans bloquer le terminal (ex 53), et laquelle attend sa fin ?

</details>

<details><summary>Solution</summary>

```bash
cat > tache_unique.sh << 'EOF'
#!/usr/bin/env bash
exec 9> /tmp/tache_unique.lock
if ! flock -n 9; then
  echo "deja en cours, abandon" >&2
  exit 1
fi
echo "debut du traitement"
sleep 3
echo "fin du traitement"
EOF
chmod u+x tache_unique.sh
./tache_unique.sh &
sleep 1
./tache_unique.sh
echo "code : $?"
wait
```

**Décomposition**

- Le premier exemplaire prend le verrou et travaille 3 secondes.
- Le second, lancé une seconde après, trouve le verrou pris et abandonne aussitôt.
- Le verrou disparaît avec le processus : pas de fichier « en cours » oublié après un plantage.

**Erreur classique**

- Un « verrou » fait maison, `[[ -f /tmp/en_cours ]] && exit` puis `touch /tmp/en_cours` : si le script plante avant d'effacer ce fichier, **toutes** les exécutions suivantes s'arrêtent, jusqu'à ce qu'un humain s'en aperçoive.

</details>

### Ex 58 · P5 · Nettoyer en partant, même en cas d'échec

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `temporaire.sh`, qui crée un fichier temporaire au nom unique, note son chemin dans `dernier_tmp.txt`, y met les clients de Toulouse, et affiche `<n> ligne(s) en cours de traitement`. Avec l'argument `--echec`, il simule une panne : `erreur simulee` sur la sortie d'erreur, et le code 3. Sinon : `traitement termine`. Dans **tous** les cas, le fichier temporaire doit être supprimé à la sortie du script. Lance-le normalement, puis vérifie que le temporaire a disparu en affichant `temporaire supprime` ou `temporaire present` ; recommence avec `--echec` (et `code : <code>`).

**Résultat attendu :**

```text
3 ligne(s) en cours de traitement
traitement termine
temporaire supprime
3 ligne(s) en cours de traitement
erreur simulee
code : 3
temporaire supprime
```

<details><summary>Rappel</summary>

**Rappel · fichier temporaire et nettoyage** (hors cours) — `mktemp` crée un fichier vide au nom unique dans `/tmp`, et affiche son chemin. `trap 'commandes' EXIT` enregistre des commandes qui s'exécuteront à la **sortie** du script, quelle qu'en soit la raison : fin normale, `exit` sur erreur, ou `Ctrl+C`.

Exemple d'une autre forme : `trap 'echo "fin du script"' EXIT`.

</details>

<details><summary>Indice</summary>

Où placer l'enregistrement du nettoyage : avant ou après la création du temporaire ? Et entre quelles apostrophes, pour que `$tmp` soit lu au moment de la sortie ?

</details>

<details><summary>Solution</summary>

```bash
cat > temporaire.sh << 'EOF'
#!/usr/bin/env bash
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
echo "$tmp" > dernier_tmp.txt
grep ';Toulouse;' donnees/clients.csv > "$tmp"
echo "$(wc -l < "$tmp") ligne(s) en cours de traitement"
if [[ "${1:-}" == "--echec" ]]; then
  echo "erreur simulee" >&2
  exit 3
fi
echo "traitement termine"
EOF
chmod u+x temporaire.sh
./temporaire.sh
[[ -e "$(cat dernier_tmp.txt)" ]] && echo "temporaire present" || echo "temporaire supprime"
./temporaire.sh --echec
echo "code : $?"
[[ -e "$(cat dernier_tmp.txt)" ]] && echo "temporaire present" || echo "temporaire supprime"
```

**Décomposition**

- `trap` juste après `mktemp` : dès que le fichier existe, son nettoyage est garanti.
- Apostrophes : `$tmp` est lu à la sortie, pas à l'enregistrement du `trap`.
- `exit 3` déclenche aussi le nettoyage, et le code 3 est conservé.

**Erreur classique**

- Mettre `rm -f "$tmp"` à la **dernière** ligne du script : chaque sortie anticipée (`exit` sur erreur, `Ctrl+C`) laisse un fichier dans `/tmp`. Sur un serveur, ils s'accumulent par milliers.

</details>

### Ex 59 · P5 · La sauvegarde avec rotation

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Écris `sauvegarde_rotation.sh dossier [garder] [destination]`, qui charge `lib/outils.sh` (ex 49) :

- un dossier lisible est obligatoire (sinon `fatal` avec le code 81) ; `garder` vaut 3 par défaut et doit être un entier (sinon code 80) ; `destination` vaut `archives_rot` par défaut et est créée si besoin ;
- la date du jour, sauf si `DATE_SAUVE` est définie (fiche mix-5, ex 55) ;
- l'archive `<destination>/<nom>_<date>.tar.gz`, avec des chemins courts, puis sa vérification (sinon code 82) et `[INFO] Sauvegarde OK : <archive>` ;
- la rotation : les archives de ce dossier, classées **par nom** de la plus récente à la plus ancienne (la date est dans le nom), au-delà des `garder` premières, sont supprimées avec `[INFO] Rotation : <nom> supprimee`.

Teste-le avec une boucle sur les dates du 1er au 4 novembre 2026, en gardant 3 archives de `donnees`. Puis affiche le contenu de `archives_rot`.

**Résultat attendu :**

```text
[INFO] Sauvegarde OK : archives_rot/donnees_2026-11-01.tar.gz
[INFO] Sauvegarde OK : archives_rot/donnees_2026-11-02.tar.gz
[INFO] Sauvegarde OK : archives_rot/donnees_2026-11-03.tar.gz
[INFO] Sauvegarde OK : archives_rot/donnees_2026-11-04.tar.gz
[INFO] Rotation : donnees_2026-11-01.tar.gz supprimee
donnees_2026-11-02.tar.gz  donnees_2026-11-03.tar.gz  donnees_2026-11-04.tar.gz
```

<details><summary>Indice</summary>

Pourquoi classer par nom plutôt que par date de modification, quand quatre archives sont créées dans la même seconde ? Quelle option de l'affichage des fichiers inverse l'ordre alphabétique ? La boucle de rotation est celle de l'ex 29.

</details>

<details><summary>Solution</summary>

```bash
cat > sauvegarde_rotation.sh << 'EOF'
#!/usr/bin/env bash
set -u
# shellcheck source=lib/outils.sh
source "$(dirname "$0")/lib/outils.sh"

dossier="${1:-}"
garder="${2:-3}"
destination="${3:-archives_rot}"
DATE_SAUVE="${DATE_SAUVE:-$(date +%F)}"

[[ -d "$dossier" && -r "$dossier" ]] || fatal "${dossier:-dossier} n'est pas un dossier lisible" 81
est_entier "$garder" || fatal "'${garder}' n'est pas un nombre d'archives" 80
mkdir -p "$destination" || fatal "impossible de creer ${destination}" 82

nom="$(basename "$dossier")"
archive="${destination}/${nom}_${DATE_SAUVE}.tar.gz"
tar -czf "$archive" -C "$(dirname "$dossier")" "$nom" 2>/dev/null
tar -tzf "$archive" > /dev/null 2>&1 || fatal "archive ${archive} illisible" 82
info "Sauvegarde OK : ${archive}"

n=0
while IFS= read -r f; do
  n=$(( n + 1 ))
  (( n <= garder )) && continue
  rm -f -- "$f"
  info "Rotation : ${f##*/} supprimee"
done < <(ls -r "$destination/${nom}"_*.tar.gz)
EOF
chmod u+x sauvegarde_rotation.sh
for j in 01 02 03 04; do DATE_SAUVE="2026-11-$j" ./sauvegarde_rotation.sh donnees 3; done
ls archives_rot
```

**Décomposition**

- Le script réunit la fiche : bibliothèque, vérifications avec codes, date réglable pour les tests, archive vérifiée, rotation annoncée.
- `ls -r` : ordre alphabétique **inversé** ; avec des dates `AAAA-MM-JJ` dans les noms, c'est du plus récent au plus ancien.
- `DATE_SAUVE="2026-11-$j"` devant le script : la variable vaut pour ce lancement seulement.
- La rotation passe **après** la vérification : une sauvegarde ratée arrête le script avant toute suppression.

**Erreur classique**

- Classer avec `ls -t` ici : les quatre archives ont été créées dans la même seconde, elles ont la même date de modification, et l'ordre ne veut plus rien dire. Une archive copiée d'un autre serveur aurait aussi une date de modification trompeuse ; le nom, lui, ne ment pas.

</details>

### Ex 60 · P5 · La mise en production

**Dossier :** `~/entrainement/mix-6`

**Consigne :** Avant de planifier `sauvegarde_rotation.sh`, trois contrôles :

1. ShellCheck sur le script **et** sur la bibliothèque qu'il charge, avec l'option qui suit les fichiers chargés par `source` ; affiche `aucun defaut` s'il n'a rien à dire.
2. Un lancement exactement comme `cron` : environnement vide sauf `PATH=/usr/bin:/bin` et `DATE_SAUVE=2026-11-05`, par `/bin/sh`, avec des chemins **absolus** pour le script, le dossier `donnees` et la destination `archives_rot`, en gardant 3 archives.
3. Le même lancement, protégé par un verrou posé autour de la commande avec `flock -n /tmp/sauvegarde.lock`, avec `DATE_SAUVE=2026-11-06`.

Affiche enfin le contenu de `archives_rot`.

**Résultat attendu :**

```text
@@OUT@@
```

<details><summary>Indice</summary>

Quelle option de ShellCheck suit les fichiers chargés (son nom évoque les fichiers « externes ») ? Pour le verrou autour d'une commande, voir l'exemple du rappel de l'ex 57.

</details>

<details><summary>Solution</summary>

```bash
shellcheck -x sauvegarde_rotation.sh && echo "aucun defaut"
env -i PATH=/usr/bin:/bin DATE_SAUVE=2026-11-05 /bin/sh -c '/home/maxime/entrainement/mix-6/sauvegarde_rotation.sh /home/maxime/entrainement/mix-6/donnees 3 /home/maxime/entrainement/mix-6/archives_rot'
env -i PATH=/usr/bin:/bin DATE_SAUVE=2026-11-06 /bin/sh -c 'flock -n /tmp/sauvegarde.lock /home/maxime/entrainement/mix-6/sauvegarde_rotation.sh /home/maxime/entrainement/mix-6/donnees 3 /home/maxime/entrainement/mix-6/archives_rot'
ls archives_rot
```

**Décomposition**

- `shellcheck -x` : suit `source`, grâce au commentaire `# shellcheck source=` des ex 49 et 59, et vérifie aussi `lib/outils.sh`.
- Dans l'environnement de `cron`, la bibliothèque est trouvée grâce à `dirname "$0"`, et toutes les commandes sont dans `/usr/bin` ou `/bin`.
- `flock -n` autour de la commande : si la sauvegarde de la nuit précédente tourne encore, la nouvelle s'abstient au lieu de se superposer.
- Chaque lancement garde 3 archives : le 5, puis le 6 novembre font tomber le 2, puis le 3.

**Erreur classique**

- Planifier sans le test `env -i` : un script qui charge sa bibliothèque par un chemin relatif (ex 49) marche dans le terminal et échoue toutes les nuits.

**Pour aller plus loin**

- La ligne de crontab, chaque nuit à 1 h 40, avec un journal : `40 1 * * * flock -n /tmp/sauvegarde.lock /home/maxime/entrainement/mix-6/sauvegarde_rotation.sh /home/maxime/entrainement/mix-6/donnees 3 /home/maxime/entrainement/mix-6/archives_rot >> /home/maxime/entrainement/mix-6/sauvegarde.log 2>&1`.

</details>

---

## Mémo de la fiche

```text
for f in "$d"/*.jpg ; for i in {01..12} ; for (( i=1; i<=n; i++ ))  → répéter
while IFS= read -r l || [[ -n $l ]]; do ; done < f ou < <(cmd)      → lire tout, sans perdre
continue ; break ; while true ; until cond ; read -r x || break     → piloter une boucle
$(( a * 100 / b )) ; (( n++ )) ; 10#$mois ; %02d ; +5 puis /10     → calculer juste
cmd <<< "$var" ; cat > f << EOF (variables) ; << 'EOF' (tel quel)  → texte en entrée
f() { local x; echo "$resultat"; return 1; } ; v=$(f) ; $*          → fonctions
source "$(dirname "$0")/lib/outils.sh" ; type ; command ; unset -f  → bibliothèque, diagnostic
exec 9> verrou ; flock -n 9 ; trap 'rm -f "$tmp"' EXIT ; mktemp     → production sûre
cmd & ; wait ; sleep ; $RANDOM ; $SECONDS ; date -u -d j +%s        → temps et hasard
shellcheck -x ; env -i PATH=/usr/bin:/bin /bin/sh -c '/chemin/s.sh' → avant de planifier
```

## Je sais faire

- [ ] parcourir des fichiers, des plages et des listes, noms à espaces compris, et ne rien faire quand il n'y a rien ;
- [ ] lire un fichier ligne par ligne sans perdre d'espaces, de dernière ligne ni de variables ;
- [ ] calculer des totaux, des moyennes à deux décimales, des pourcentages arrondis et des durées, sans le piège des zéros de tête ;
- [ ] analyser un journal : compter, regrouper, filtrer une plage, produire un rapport ;
- [ ] écrire des fonctions avec variables locales, résultat et code de retour, et les partager dans une bibliothèque ;
- [ ] lire et valider une configuration sans l'exécuter ;
- [ ] attendre, réessayer, verrouiller et nettoyer dans un script de production ;
- [ ] contrôler un script avec ShellCheck et le tester dans les conditions de `cron` avant de le planifier.

*Après la fiche, réponds : « suite », « encore », « plus facile », « plus dur », ou « bloqué ex N : ma commande → ce que j'obtiens ».*
