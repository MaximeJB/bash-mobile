# Linux · Flux et analyse de texte — Fiche mix-2

**Notions couvertes :** toutes les notions du module Flux et filtres, **mélangées** comme dans le travail réel : redirections (`<`, `>`, `>>`, `2>`, `2>&1`, `&>`, `&>>`, `/dev/null`), tubes, `tee` et `tee -a`, `head`, `tail` (`-n N`, `-n +N`, `-f`), `less`, `wc`, `sort` (`-t`, `-k`, `-n`, `-r`, `-u`, plusieurs clés), `cut` (`-d`, `-f`, `-c`), `uniq`, `grep` (`-i`, `-v`, `-c`, `-n`), sur des journaux, des exports CSV et les sources système (`/etc/passwd`, `ps -ef`, `ip a`, `ip r`). En révision : `find` (fiche mix-1). Hors cours, expliqués quand ils apparaissent : `uniq -c`, `uniq -d`, `grep -w`, `grep -o`, `grep -x -f`, les crochets et `^` dans un motif, `set -o noclobber`.

**Paliers :** P1 Rappels ×5 · P2 Progression ×8 · P3 Niveau cours ×8 · P5 Dépassement ×39. Le dépassement représente 65 % de la fiche. Chaque exercice de dépassement répond à une question qu'on se pose vraiment devant un journal ou un export : qui, combien, quand, quoi d'anormal.

**Durée estimée :** préparation 15 min, exercices 4 h à 5 h, à découper en 3 ou 4 séances.

**Vérifié sur :** Ubuntu 24.04 (GNU coreutils 9.4, GNU grep 3.11, bash 5.2), avec un compte non-root `maxime`, en anglais (`C.UTF-8` et `en_US.UTF-8`) puis en français (`fr_FR.UTF-8`). La fiche a été exécutée en entier, dans l'ordre : chaque résultat attendu, chaque sortie citée dans une erreur classique et chaque message français vient de cette exécution réelle. Pas testé sur un vrai WSL : les ex 42 et 53 à 56 dépendent de ta machine et donnent une forme ; les ex 49 à 51, interactifs, ont été vérifiés étape par étape.

**Plan :** Mode d'emploi · 0. Préparation · Palier 1 (ex 1 à 5) · Palier 2 (ex 6 à 13) · Palier 3 (ex 14 à 21) · Palier 5 : A. Un journal web (ex 22 à 31) · B. Un export CSV (ex 32 à 40) · C. Maîtriser les flux (ex 41 à 48) · D. Suivre et feuilleter (ex 49 à 52) · E. Interroger le système (ex 53 à 56) · F. Situations complètes (ex 57 à 60) · Mémo · Je sais faire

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
- **Les exercices s'enchaînent :** quelques-uns réutilisent un fichier créé par un exercice précédent (c'est indiqué). Fais-les **dans l'ordre**. Si tes fichiers sont abîmés, recolle les blocs 3 et 4.
- **Copie-colle autorisé :** quand une consigne contient un bloc gris « Prépare : », c'est une mise en place, pas la réponse.
- **Exercices de prédiction (36, 37, 38, 41, 44) :** la consigne donne les commandes. Écris d'abord ta prédiction, lance, puis ouvre le résultat attendu replié.
- **Messages d'erreur :** ils sont donnés en anglais dans le bloc gris, avec la version française juste en dessous. Ton système affiche l'une ou l'autre selon sa langue (bloc 2).
- **Sources système (ex 53 à 56) :** `/etc/passwd`, `ps -ef`, `ip a` et `ip r` décrivent **ta** machine. Le résultat attendu donne une forme, et une commande de contrôle pour comparer.
- **Couleurs :** dans ton terminal, `grep` colore le motif trouvé. C'est normal, le texte est le même que dans la fiche.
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
mkdir -p ~/entrainement/mix-2 && cd ~/entrainement/mix-2
pwd
```

Tu dois voir :

```text
/home/maxime/entrainement/mix-2
```

⚠️ Chaque nouveau terminal démarre dans ton dossier personnel `~`. Refais `cd ~/entrainement/mix-2` à chaque fois. Si une commande répond `No such file or directory` à propos d'un fichier de données, c'est presque toujours ça.

### 0.4 Bloc 2 — vérifier les outils et le système

Copie-colle ce bloc, puis Entrée :

```bash
for o in grep cut sort uniq tee less ip; do command -v $o >/dev/null && echo "$o OK" || echo "$o MANQUANT"; done
echo "LANG=$LANG"
ls --version | head -n 1
```

Tu dois voir ceci (seule la ligne `LANG=` peut différer) :

```text
@@PREP:2@@
```

- **Si `ip` ou `less` est `MANQUANT` :** tape `sudo apt update && sudo apt install -y iproute2 less`. Ton mot de passe Linux est demandé, et rien ne s'affiche pendant que tu le tapes : c'est normal. `ip` fait partie du paquet `iproute2` ; il sert aux ex 55 et 56, et `less` à l'ex 51.
- **Langue :** `LANG=C.UTF-8`, ou une valeur qui commence par `en_`, donne des messages en anglais (cas habituel sous WSL) ; `LANG=fr_FR.UTF-8` donne des messages en français.
- **Version, d'après la ligne de `ls --version` :**
  - `GNU coreutils 9.4` : Ubuntu 24.04, tout est identique à cette fiche ;
  - `GNU coreutils 8.32` : Ubuntu 22.04, identique, sauf qu'en français certains messages disent « de ce **type** » au lieu de « de ce **nom** » ;
  - `uutils coreutils` : Ubuntu 26.04 (outils réécrits en Rust ; `grep` reste celui de GNU). Mêmes commandes, mais les messages et les alignements peuvent différer. Je n'ai pas pu tester cette version.

### 0.5 Bloc 3 — créer les fichiers de données

Ce bloc est long : vérifie que ta sélection va jusqu'au **dernier** `EOF`. Copie-colle-le, puis Entrée.

```bash
cd ~/entrainement/mix-2 && rm -rf ./* && mkdir -p logs
cat > acces.log << 'EOF'
10.0.0.5 2026-11-03 09:58:12 GET /index.html 200 5120
10.0.0.7 2026-11-03 10:01:40 GET /produits.html 200 8340
10.0.0.5 2026-11-03 10:02:03 GET /images/logo.png 200 40404
10.0.0.9 2026-11-03 10:05:51 GET /contact.html 404 312
10.0.0.7 2026-11-03 10:07:19 POST /panier 200 980
10.0.0.12 2026-11-03 10:12:44 GET /admin 403 290
10.0.0.5 2026-11-03 10:15:02 GET /promo.html 404 312
10.0.0.9 2026-11-03 10:18:30 GET /index.html 200 5120
10.0.0.5 2026-11-03 11:02:11 GET /produits.html 200 8340
10.0.0.7 2026-11-03 11:04:56 POST /commande 500 1404
10.0.0.21 2026-11-03 11:09:37 GET /robots.txt 200 64
10.0.0.5 2026-11-03 11:10:05 GET /contact.html 404 312
10.0.0.9 2026-11-03 11:31:48 GET /index.html 200 5120
10.0.0.7 2026-11-03 11:45:13 GET /aide.html 200 2048
EOF
cat > ventes.csv << 'EOF'
date;vendeur;region;produit;quantite;montant
2026-10-01;nordine;sud;clavier;3;87
2026-10-01;lea;nord;ecran;1;189
2026-10-02;marc;est;souris;10;150
2026-10-02;nordine;nord;casque;2;98
2026-10-03;lea;ouest;ecran;2;378
2026-10-03;paul;sud;souris;4;60
2026-10-04;lea;nord;clavier;1;29
2026-10-04;lea;sud;casque;1;49
2026-10-05;nordine;est;ecran;3;567
2026-10-05;nordine;nord;souris;9;135
2026-10-06;marc;sud;cable;100;300
2026-10-06;lea;nord;clavier;5;145
EOF
cat > app.log << 'EOF'
2026-11-03 08:00:01 INFO demarrage de l'application
2026-11-03 08:00:02 INFO connexion a la base reussie
2026-11-03 08:15:40 WARN memoire utilisee a 85%
2026-11-03 08:20:11 ERROR echec de connexion au serveur de mail
2026-11-03 08:20:12 INFO nouvel essai de connexion
2026-11-03 08:20:13 Error connexion au serveur de mail impossible
2026-11-03 09:00:00 INFO sauvegarde terminee
2026-11-03 09:30:27 WARN disque a 90%
2026-11-03 09:45:03 error fichier rapport.pdf introuvable
2026-11-03 10:00:00 INFO verification terminee : 0 errors
2026-11-03 10:30:00 INFO arret de l'application
EOF
cat > utilisateurs.txt << 'EOF'
root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
www-data:x:33:33:www-data:/var/www:/usr/sbin/nologin
alice:x:1000:1000:alice martin:/home/alice:/bin/bash
bob:x:1001:1001:bob durand:/home/bob:/bin/zsh
sync:x:4:65534:sync:/bin:/bin/sync
carla:x:1002:1002:carla petit:/home/carla:/bin/bash
backup:x:34:34:backup:/var/backups:/usr/sbin/nologin
dev:x:1003:1003:compte de dev:/home/dev:/bin/bash
mail:x:8:8:mail:/var/mail:/usr/sbin/nologin
EOF
cat > inventaire.txt << 'EOF'
article    stock  prix
clavier       12    29
ecran          4   189
souris       150    15
cable          9     7
casque        31    49
EOF
cat > participants_2025.txt << 'EOF'
farid
alice
chloe
bruno
emma
david
EOF
cat > participants_2026.txt << 'EOF'
ines
bruno
gaelle
emma
hugo
alice
EOF
cat > texte.txt << 'EOF'
le serveur copie le disque chaque nuit en sauvegarde
le disque principal du serveur est plein
le serveur envoie un rapport de sauvegarde
si le disque sature le serveur arrete la sauvegarde
le rapport signale enfin le serveur et le disque
EOF
cat > logs/web1.log << 'EOF'
INFO requete servie
ERROR delai depasse
INFO requete servie
error page manquante
EOF
cat > logs/web2.log << 'EOF'
INFO requete servie
INFO requete servie
EOF
cat > logs/db.log << 'EOF'
INFO sauvegarde lancee
ERROR verrou sur la table clients
EOF
```

Tu dois voir : le terminal réaffiche les lignes collées (parfois avec `> ` devant), puis l'invite revient, **sans aucun message**. C'est normal : ce bloc crée des fichiers, il n'affiche rien.

Ce que contiennent ces fichiers (sa première ligne vide le dossier `mix-2` : tu peux le recoller à tout moment pour repartir de zéro) :

- `acces.log` : le journal d'un petit site web, **14 lignes**, champs séparés par **un espace** : `adresse date heure méthode page code taille`. Pièges volontaires : le code `404` se cache aussi dans les tailles `40404` et `1404`, l'adresse `10.0.0.1` est le début de `10.0.0.12`, et `10:` se cache dans l'heure `11:10:05`.
- `ventes.csv` : un export de ventes, une **ligne d'en-tête** puis 12 ventes, champs `date;vendeur;region;produit;quantite;montant`. Piège : `nord` est une région, mais aussi le début du vendeur `nordine`.
- `app.log` : le journal d'une application, **11 lignes**, avec des niveaux `INFO`, `WARN` et des erreurs écrites `ERROR`, `Error` ou `error`. Piège : la ligne `0 errors` n'est pas une erreur.
- `utilisateurs.txt` : 10 comptes au format de `/etc/passwd`, champs séparés par `:` (login, mot de passe, uid, gid, description, dossier, shell).
- `inventaire.txt` : un tableau dont les colonnes sont alignées par **plusieurs** espaces, comme les sorties de `ps` ou `df`.
- `participants_2025.txt` et `participants_2026.txt` : deux listes de prénoms, non triées.
- `texte.txt` : cinq phrases, pour compter des mots.
- `logs/` : trois petits journaux, pour la révision de `find`.

Ne crée jamais ces fichiers avec un éditeur Windows (Bloc-notes, VS Code côté Windows) : il ajoute des fins de ligne Windows (CRLF) qui faussent `grep`, `sort` et `uniq`.

Ces noms ne doivent **pas** exister, ils servent à provoquer des erreurs : `fantome.csv`.

### 0.6 Bloc 4 — vérifier que tout est en place

Copie-colle ce bloc, puis Entrée :

```bash
wc -l acces.log ventes.csv app.log utilisateurs.txt inventaire.txt texte.txt
wc -c acces.log ventes.csv
```

Tu dois voir :

```text
  14 acces.log
  13 ventes.csv
  11 app.log
  10 utilisateurs.txt
   6 inventaire.txt
   5 texte.txt
  59 total
 757 acces.log
 452 ventes.csv
1209 total
```

- Ce qui compte : les nombres de lignes et les **tailles** en octets de la dernière partie.
- Une taille différente veut dire que le collage a été abîmé ou fait depuis Windows : recolle le bloc 3, il réécrit tout.

---

## Palier 1 — Rappels (ex 1 à 5)

Une commande à retrouver par exercice, sur les bases du module. La syntaxe est dans le **Rappel** replié : ne l'ouvre que si tu en as besoin.

### Ex 1 · P1 · Les derniers événements

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche les **3 derniers** événements du journal `app.log`.

**Résultat attendu :**

```text
2026-11-03 09:45:03 error fichier rapport.pdf introuvable
2026-11-03 10:00:00 INFO verification terminee : 0 errors
2026-11-03 10:30:00 INFO arret de l'application
```

<details><summary>Rappel</summary>

**Rappel · début et fin** — `head` affiche le début d'un fichier, `tail` la fin : 10 lignes par défaut, `-n N` pour en choisir le nombre. `tail -n +N` affiche à partir de la ligne `N` jusqu'à la fin.

Exemple d'une autre forme : `head -n 1 f` affiche seulement la première ligne, souvent l'en-tête.

</details>

<details><summary>Indice</summary>

Quel outil lit la **fin** d'un fichier, et quelle option fixe le nombre de lignes ?

</details>

<details><summary>Solution</summary>

```bash
tail -n 3 app.log
```

**Décomposition**

- `tail` : la fin du fichier, là où un journal écrit ses lignes les plus récentes.
- `-n 3` : trois lignes au lieu de dix.

**Erreur classique**

- `tail -3 app.log` marche aussi (ancienne syntaxe), mais `tail -n -3` aussi, et `tail -n +3` fait tout autre chose : il affiche **à partir** de la ligne 3. Garde la forme `-n 3`.

</details>

### Ex 2 · P1 · Combien de requêtes ?

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche le nombre de lignes de `acces.log`, c'est-à-dire le nombre de requêtes reçues par le site. Le **nombre seul** doit s'afficher, sans le nom du fichier.

**Résultat attendu :**

```text
14
```

<details><summary>Rappel</summary>

**Rappel · compter** — `wc` compte les lignes (`-l`), les mots (`-w`) et les octets (`-c`). Avec un nom de fichier en argument, il affiche le nom à côté du nombre. S'il lit son **entrée standard**, il ne connaît pas de nom et n'affiche que le nombre.

Exemple d'une autre forme : `ls ~ | wc -l` compte les entrées de ton dossier personnel.

</details>

<details><summary>Indice</summary>

Comment donner le fichier à la commande par son **entrée standard** au lieu de le passer en argument ?

</details>

<details><summary>Solution</summary>

```bash
wc -l < acces.log
```

**Décomposition**

- `wc -l` : compte les lignes.
- `< acces.log` : c'est le **shell** qui ouvre le fichier et le branche sur l'entrée standard de `wc`. `wc` ne voit qu'un flux, sans nom.

**Erreur classique**

- `wc -l acces.log` : affiche `14 acces.log`. Le nombre est juste, mais il faut ensuite le découper pour s'en servir dans un calcul ou une phrase.

</details>

### Ex 3 · P1 · Toutes les erreurs, quelle que soit la casse

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche les lignes de `app.log` qui contiennent `error`, que le mot soit écrit en minuscules, en majuscules ou avec une majuscule.

**Résultat attendu :**

```text
2026-11-03 08:20:11 ERROR echec de connexion au serveur de mail
2026-11-03 08:20:13 Error connexion au serveur de mail impossible
2026-11-03 09:45:03 error fichier rapport.pdf introuvable
2026-11-03 10:00:00 INFO verification terminee : 0 errors
```

<details><summary>Rappel</summary>

**Rappel · `grep`** — `grep motif f` affiche les lignes qui contiennent le motif, même au milieu d'un mot plus long. Options du cours : `-i` ignore la casse, `-v` inverse (lignes qui ne contiennent **pas**), `-c` compte au lieu d'afficher, `-n` numérote.

Exemple d'une autre forme : `grep -v INFO app.log` affiche tout ce qui n'est pas de l'information.

</details>

<details><summary>Indice</summary>

Quelle option dit à la recherche de ne pas distinguer majuscules et minuscules ?

</details>

<details><summary>Solution</summary>

```bash
grep -i error app.log
```

**Décomposition**

- `-i` : `error`, `Error` et `ERROR` correspondent.
- 4 lignes sortent, dont `0 errors`, qui n'est pas une erreur : `error` est contenu dans `errors`. L'ex 24 apprend à l'écarter.

**Erreur classique**

- `grep ERROR app.log` : une seule ligne, les deux autres erreurs passent inaperçues parce que leur casse diffère.

</details>

### Ex 4 · P1 · La colonne des vendeurs

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche seulement la 2e colonne de `ventes.csv`, celle des vendeurs.

**Résultat attendu :**

```text
vendeur
nordine
lea
marc
nordine
lea
paul
lea
lea
nordine
nordine
marc
lea
```

<details><summary>Rappel</summary>

**Rappel · extraire des colonnes** — `cut -d sep -f n f` découpe chaque ligne au séparateur `sep` et garde le champ `n` ; `-f 2,4` garde plusieurs champs, `-f 3-` du 3e à la fin. `cut -c 1-5` garde des caractères par position. Un séparateur spécial comme `;` se met entre apostrophes.

Exemple d'une autre forme : `cut -d: -f1,7 /etc/passwd` affiche le login et le shell de chaque compte.

</details>

<details><summary>Indice</summary>

Quel est le séparateur de ce fichier, et comment le protéger du shell ?

</details>

<details><summary>Solution</summary>

```bash
cut -d';' -f2 ventes.csv
```

**Décomposition**

- `-d';'` : le séparateur est le point-virgule. Les apostrophes l'empêchent d'être pris pour une fin de commande.
- `-f2` : le 2e champ. L'en-tête `vendeur` est une ligne comme les autres, il sort aussi.

**Erreur classique**

- `cut -d; -f2 ventes.csv` : le shell coupe la commande au `;`. `cut` reçoit `-d` sans valeur et répond `cut: option requires an argument -- 'd'`, puis le shell essaie de lancer une commande nommée `-f2`.

</details>

### Ex 5 · P1 · Ne voir que ce qui existe

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Liste avec `ls` les deux fichiers `ventes.csv` et `fantome.csv`, mais fais en sorte que seul ce qui existe s'affiche : aucun message d'erreur à l'écran.

**Résultat attendu :**

```text
ventes.csv
```

<details><summary>Rappel</summary>

**Rappel · jeter les erreurs** — Les messages d'erreur sortent par le flux 2. `2> f` les envoie dans un fichier, `2>/dev/null` les jette : `/dev/null` est un fichier spécial qui avale tout ce qu'on y écrit.

Exemple d'une autre forme : `find / -name hosts 2>/dev/null` cherche dans tout le système sans afficher les refus d'accès.

</details>

<details><summary>Indice</summary>

Par quel numéro de flux sort le message `No such file or directory` ?

</details>

<details><summary>Solution</summary>

```bash
ls ventes.csv fantome.csv 2>/dev/null
```

**Décomposition**

- `ls` écrit `ventes.csv` sur sa sortie standard (flux 1) et l'erreur sur `fantome.csv` sur sa sortie d'erreur (flux 2).
- `2>/dev/null` : le flux 2 part dans `/dev/null`, il ne reste à l'écran que le flux 1.

**Exactitude**

- `/dev/null` n'est pas un dossier, c'est un **périphérique** : `ls -l /dev/null` commence par `c`, comme « caractère ».

**Erreur classique**

- `ls ventes.csv fantome.csv > /dev/null` : c'est la bonne ligne qu'on jette, et l'erreur reste affichée : `ls: cannot access 'fantome.csv': No such file or directory`.

</details>

---

## Palier 2 — Progression (ex 6 à 13)

Deux notions à combiner, en montant vers trois commandes.

### Ex 6 · P2 · Combien de ventes, en-tête exclu ?

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche le nombre de **ventes** de `ventes.csv`, sans compter la ligne d'en-tête.

**Résultat attendu :**

```text
12
```

<details><summary>Indice</summary>

Comment afficher un fichier **à partir de** sa 2e ligne, puis compter ce qui sort ?

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 ventes.csv | wc -l
```

**Décomposition**

- `tail -n +2` : tout le fichier à partir de la ligne 2, donc sans l'en-tête.
- `| wc -l` : compte les lignes reçues par le tube. Pas de nom de fichier, donc le nombre seul.

**Erreur classique**

- `tail -n 2 ventes.csv | wc -l` (sans le `+`) : les 2 **dernières** lignes, et le résultat vaut `2`.

</details>

### Ex 7 · P2 · Les régions, une seule fois chacune

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche la liste triée des régions de `ventes.csv`, chacune **une seule fois**, sans l'en-tête.

**Résultat attendu :**

```text
est
nord
ouest
sud
```

<details><summary>Rappel</summary>

**Rappel · trier sans doublons** — `sort` trie les lignes par ordre alphabétique. `sort -u` trie **et** ne garde qu'un exemplaire de chaque ligne identique.

Exemple d'une autre forme : `cut -d: -f7 /etc/passwd | sort -u` liste les shells utilisés sur la machine.

</details>

<details><summary>Indice</summary>

Trois étapes : enlever l'en-tête, garder la colonne des régions, trier sans répétition. Dans quel ordre ?

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 ventes.csv | cut -d';' -f3 | sort -u
```

**Décomposition**

- `tail -n +2` : enlève l'en-tête, sinon le mot `region` sortirait dans la liste.
- `cut -d';' -f3` : la colonne des régions.
- `sort -u` : trie et supprime les répétitions.

**Erreur classique**

- `cut -d';' -f3 | uniq` sans tri : `uniq` ne supprime que les doublons **côte à côte**, et la plupart des régions sortent plusieurs fois.

</details>

### Ex 8 · P2 · Combien de pages introuvables ?

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Compte les requêtes de `acces.log` qui ont reçu le code `404` (page introuvable). Attention : `404` apparaît aussi dans certaines **tailles**.

**Résultat attendu :**

```text
3
```

<details><summary>Indice</summary>

Dans une ligne, qu'y a-t-il juste avant et juste après le code ? Comment l'inclure dans le motif ?

</details>

<details><summary>Solution</summary>

```bash
grep -c ' 404 ' acces.log
```

**Décomposition**

- `' 404 '` : un espace, le code, un espace. Les apostrophes gardent les espaces dans le motif. `40404` et `1404` ne sont pas entourés d'espaces, ils ne correspondent plus.
- `-c` : affiche le nombre de lignes trouvées au lieu des lignes.

**Erreur classique**

- `grep -c 404 acces.log` affiche `5` : il compte aussi les tailles `40404` et `1404`. Le résultat a l'air plausible, et c'est ce qui le rend dangereux.

</details>

### Ex 9 · P2 · Où sont les erreurs dans le fichier ?

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche les lignes de `app.log` qui contiennent `error`, quelle que soit la casse, précédées de leur **numéro de ligne** dans le fichier.

**Résultat attendu :**

```text
4:2026-11-03 08:20:11 ERROR echec de connexion au serveur de mail
6:2026-11-03 08:20:13 Error connexion au serveur de mail impossible
9:2026-11-03 09:45:03 error fichier rapport.pdf introuvable
10:2026-11-03 10:00:00 INFO verification terminee : 0 errors
```

<details><summary>Indice</summary>

Il te faut deux options de la recherche : laquelle ignore la casse, laquelle ajoute le numéro ?

</details>

<details><summary>Solution</summary>

```bash
grep -n -i error app.log
```

**Décomposition**

- `-n` : ajoute `numéro:` devant chaque ligne trouvée. Le numéro est celui de la ligne **dans le fichier**.
- `-i` : ignore la casse.
- Usage réel : on note le numéro, puis on ouvre le fichier à cette ligne dans un éditeur pour voir le contexte.

**Erreur classique**

- Passer d'abord par un autre filtre, `tail -n 5 app.log | grep -n -i error` : les numéros deviennent ceux des lignes **reçues par le tube** (1 à 5), plus ceux du fichier.

</details>

### Ex 10 · P2 · Garder une trace sans perdre l'affichage

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche les lignes `WARN` de `app.log` **et**, dans la même commande, enregistre-les dans `alertes.txt`.

**Résultat attendu :**

- À l'écran :

```text
2026-11-03 08:15:40 WARN memoire utilisee a 85%
2026-11-03 09:30:27 WARN disque a 90%
```

- Contenu de `alertes.txt` :

```text
2026-11-03 08:15:40 WARN memoire utilisee a 85%
2026-11-03 09:30:27 WARN disque a 90%
```

<details><summary>Rappel</summary>

**Rappel · dupliquer un flux** — `tee f` recopie ce qu'il reçoit à la fois dans le fichier `f` et sur sa sortie standard, donc à l'écran ou dans la suite du tube. Il écrase `f`, sauf avec `tee -a`, qui ajoute à la fin.

Exemple d'une autre forme : `ls -l | tee liste.txt | wc -l` enregistre le listage et affiche seulement le nombre de lignes.

</details>

<details><summary>Indice</summary>

Une redirection `>` envoie tout dans le fichier et plus rien à l'écran. Quel outil fait un « T » dans le tube ?

</details>

<details><summary>Solution</summary>

```bash
grep WARN app.log | tee alertes.txt
```

**Décomposition**

- `grep WARN app.log` : les deux alertes.
- `| tee alertes.txt` : `tee` écrit ce qu'il reçoit dans `alertes.txt` **et** le laisse continuer vers l'écran.

**Erreur classique**

- `grep WARN app.log > alertes.txt` : le fichier est bon, mais rien ne s'affiche. On croit souvent que la commande n'a rien trouvé.

</details>

### Ex 11 · P2 · Compléter un fichier sans l'écraser

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Ajoute **à la fin** de `alertes.txt` (créé à l'ex 10) la ligne `controle manuel : rien a signaler`, sans effacer ce qu'il contient, puis affiche le fichier.

**Résultat attendu :**

- Contenu de `alertes.txt` :

```text
2026-11-03 08:15:40 WARN memoire utilisee a 85%
2026-11-03 09:30:27 WARN disque a 90%
controle manuel : rien a signaler
```

<details><summary>Rappel</summary>

**Rappel · écraser ou ajouter** — `>` crée le fichier ou l'**écrase**. `>>` crée le fichier s'il n'existe pas, sinon **ajoute** à la fin. Les deux sont des redirections du shell, valables pour n'importe quelle commande.

Exemple d'une autre forme : `date >> historique.txt` ajoute une ligne horodatée à chaque lancement.

</details>

<details><summary>Indice</summary>

Quel opérateur de redirection ajoute au lieu d'écraser ?

</details>

<details><summary>Solution</summary>

```bash
echo "controle manuel : rien a signaler" >> alertes.txt
cat alertes.txt
```

**Décomposition**

- `echo "texte"` : produit la ligne. Les guillemets gardent le texte en un seul argument, deux-points et espaces compris.
- `>> alertes.txt` : ajoute la ligne à la fin, les deux alertes restent.

**Erreur classique**

- Un seul `>` : `alertes.txt` ne contient plus que la ligne de contrôle. Les deux alertes sont perdues, sans avertissement.

</details>

### Ex 12 · P2 · Les trois réponses les plus lourdes

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche les **3 plus grandes tailles** de réponse de `acces.log` (dernier champ), de la plus grande à la plus petite.

**Résultat attendu :**

```text
40404
8340
8340
```

<details><summary>Rappel</summary>

**Rappel · trier des nombres** — Sans option, `sort` compare des **caractères** : `9` passe après `100`, car `9` est plus grand que `1`. `-n` compare des nombres, `-r` inverse l'ordre.

Exemple d'une autre forme : `cut -d: -f3 /etc/passwd | sort -n | tail -n 1` affiche le plus grand uid de la machine.

</details>

<details><summary>Indice</summary>

Une fois la colonne extraite, quelles deux options de tri faut-il pour avoir les plus grands nombres en haut ?

</details>

<details><summary>Solution</summary>

```bash
cut -d' ' -f7 acces.log | sort -rn | head -n 3
```

**Décomposition**

- `cut -d' ' -f7` : le 7e champ, la taille.
- `sort -rn` : numérique et décroissant.
- `head -n 3` : les trois premières lignes, donc les trois plus grandes. `8340` sort deux fois : deux requêtes ont cette taille.

**Erreur classique**

- `sort -r` sans `-n` : tri alphabétique inversé, qui commence par `980`, puis `8340`, parce que le caractère `9` est le plus grand.

</details>

### Ex 13 · P2 · Les comptes qui ouvrent un vrai shell

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche seulement le **login** des comptes de `utilisateurs.txt` dont le shell est `/bin/bash`.

**Résultat attendu :**

```text
root
alice
carla
dev
```

<details><summary>Indice</summary>

D'abord garder les bonnes lignes, ensuite garder la bonne colonne. Quel motif identifie le shell sans risque de confusion ?

</details>

<details><summary>Solution</summary>

```bash
grep ':/bin/bash' utilisateurs.txt | cut -d: -f1
```

**Décomposition**

- `grep ':/bin/bash'` : le `:` devant garantit qu'on vise le **début** d'un champ, ici le shell.
- `cut -d: -f1` : le login, 1er champ.

**Erreur classique**

- Faire `cut` avant `grep` : `cut -d: -f1 utilisateurs.txt | grep bash` ne garde que les logins, qui ne contiennent jamais `bash`. Résultat vide.

</details>

---

## Palier 3 — Niveau cours (ex 14 à 21)

Le niveau des exercices de référence du module : trier un fichier système, compter des valeurs distinctes, séparer les flux, travailler un fichier à en-tête.

### Ex 14 · P3 · Les comptes par ordre alphabétique

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche `utilisateurs.txt` trié sur le **login** (1er champ, séparateur `:`).

**Résultat attendu :**

```text
alice:x:1000:1000:alice martin:/home/alice:/bin/bash
backup:x:34:34:backup:/var/backups:/usr/sbin/nologin
bob:x:1001:1001:bob durand:/home/bob:/bin/zsh
carla:x:1002:1002:carla petit:/home/carla:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
dev:x:1003:1003:compte de dev:/home/dev:/bin/bash
mail:x:8:8:mail:/var/mail:/usr/sbin/nologin
root:x:0:0:root:/root:/bin/bash
sync:x:4:65534:sync:/bin:/bin/sync
www-data:x:33:33:www-data:/var/www:/usr/sbin/nologin
```

<details><summary>Rappel</summary>

**Rappel · trier sur un champ** — `sort -t sep -k debut,fin` trie sur un champ précis : `-t` donne le séparateur, `-k 3,3` le champ 3 seul, `-k 3` du champ 3 jusqu'à la fin de la ligne. Les options `n` et `r` peuvent se coller à la clé : `-k 3,3n`.

Exemple d'une autre forme : `sort -t';' -k 6,6nr ventes.csv` trierait les ventes du plus gros montant au plus petit.

</details>

<details><summary>Indice</summary>

Quel séparateur et quel numéro de champ faut-il donner au tri ?

</details>

<details><summary>Solution</summary>

```bash
sort -t: -k1,1 utilisateurs.txt
```

**Décomposition**

- `-t:` : le séparateur est le deux-points.
- `-k1,1` : seulement le 1er champ, le login.
- Ici, `sort utilisateurs.txt` tout court donnerait le même ordre, puisque la ligne **commence** par le login. La clé devient indispensable dès qu'on trie sur un autre champ.

**Erreur classique**

- `sort -k1,1 utilisateurs.txt` sans `-t:` : `sort` découpe aux espaces, et le 1er « champ » va jusqu'au premier espace, `alice:x:1000:1000:alice` par exemple. Ça marche ici par chance, et ça casse sur un autre champ.

</details>

### Ex 15 · P3 · Les comptes par numéro, dans un fichier

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Trie `utilisateurs.txt` par **uid** (3e champ) **numérique**, résultat dans `uid_trie.txt`. Affiche ensuite seulement les 3 premières lignes de ce fichier.

**Résultat attendu :**

```text
root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
sync:x:4:65534:sync:/bin:/bin/sync
```

<details><summary>Indice</summary>

Quelle lettre ajoutée à la clé rend le tri numérique ? Et quelle redirection envoie le résultat dans un fichier ?

</details>

<details><summary>Solution</summary>

```bash
sort -t: -k3,3n utilisateurs.txt > uid_trie.txt
head -n 3 uid_trie.txt
```

**Décomposition**

- `-k3,3n` : le 3e champ, comparé comme un nombre.
- `> uid_trie.txt` : rien ne s'affiche, tout part dans le fichier.
- `head -n 3` : `root` (0), `daemon` (1), `sync` (4).

**Erreur classique**

- `-k3,3` sans `n` : tri alphabétique des uid, où `1000` passe avant `33` et `4`. Les trois premières lignes deviennent `root` (0), `daemon` (1), puis `alice` (1000).

</details>

### Ex 16 · P3 · Combien de shells différents ?

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Compte le nombre de shells **différents** utilisés dans `utilisateurs.txt` (7e champ). Le résultat est un seul nombre.

**Résultat attendu :**

```text
4
```

<details><summary>Rappel</summary>

**Rappel · `uniq`** — `uniq` supprime les lignes identiques **qui se suivent**. Pour supprimer tous les doublons, on trie d'abord : `sort | uniq`, qui revient au même que `sort -u`.

Exemple d'une autre forme : `cut -d';' -f2 ventes.csv | sort | uniq` liste les vendeurs une seule fois chacun.

</details>

<details><summary>Indice</summary>

Il faut quatre étapes : extraire, rapprocher les doublons, les supprimer, compter. Quel outil pour chacune ?

</details>

<details><summary>Solution</summary>

```bash
cut -d: -f7 utilisateurs.txt | sort | uniq | wc -l
```

**Décomposition**

- `cut -d: -f7` : la colonne des shells.
- `sort` : rapproche les shells identiques.
- `uniq` : n'en garde qu'un de chaque.
- `wc -l` : compte les lignes restantes : `/bin/bash`, `/bin/sync`, `/bin/zsh`, `/usr/sbin/nologin`.

**Exactitude**

- Le cours dit que `uniq` supprime les doublons « à l'affichage » et qu'il faut trier avant. Plus exactement : `uniq` ne compare une ligne qu'avec **la précédente**. Le tri n'est qu'un moyen de rendre les doublons voisins.

**Erreur classique**

- Oublier `sort` : `uniq` ne voit pas les doublons séparés, et le compte vaut `9` au lieu de `4`.

</details>

### Ex 17 · P3 · Séparer les résultats et les erreurs

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Lance `ls` sur `ventes.csv` et `fantome.csv` : la sortie normale doit aller dans `ok.txt`, les erreurs dans `err.txt`, les deux en écrasement. Affiche ensuite les deux fichiers.

**Résultat attendu :**

- À l'écran, après la commande `ls` : rien.
- Contenu de `ok.txt` :

```text
ventes.csv
```

- Contenu de `err.txt` :

```text
ls: cannot access 'fantome.csv': No such file or directory
```

En français : @@FR@@

<details><summary>Rappel</summary>

**Rappel · deux flux, deux fichiers** — `cmd > f1 2> f2` : le flux 1 va dans `f1`, le flux 2 dans `f2`. On peut écrire `1>` au lieu de `>`, c'est la même chose.

Exemple d'une autre forme : `find /etc -name '*.conf' > trouves.txt 2> refus.txt` garde séparément les résultats et les refus d'accès.

</details>

<details><summary>Indice</summary>

Quel numéro de flux pour la sortie normale, quel numéro pour les erreurs ?

</details>

<details><summary>Solution</summary>

```bash
ls ventes.csv fantome.csv > ok.txt 2> err.txt
cat ok.txt
cat err.txt
```

**Décomposition**

- `> ok.txt` : le flux 1, `ventes.csv`, va dans `ok.txt`.
- `2> err.txt` : le flux 2, le message d'erreur, va dans `err.txt`.
- Rien ne s'affiche : les deux flux sont redirigés.

**Erreur classique**

- `ls ventes.csv fantome.csv > ok.txt 2> ok.txt` : les deux flux ouvrent **séparément** le même fichier et s'écrasent l'un l'autre. Le contenu dépend de l'ordre d'écriture : c'est le « résultat aléatoire » dont parle le cours.

</details>

### Ex 18 · P3 · Une copie de la liste dans un troisième fichier

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Même `ls` qu'à l'ex 17, avec les erreurs dans `err.txt`. Cette fois, la sortie normale doit **s'afficher** et être **ajoutée** à la fin de `liste.txt`, en une seule ligne de commande. Lance-la **deux fois**, puis affiche `liste.txt`.

**Résultat attendu :**

- À l'écran, à chaque lancement :

```text
ventes.csv
```

- Contenu de `liste.txt` après les deux lancements :

```text
ventes.csv
ventes.csv
```

<details><summary>Rappel</summary>

**Rappel · ajouter avec `tee`** — `tee -a f` ajoute à la fin de `f` au lieu de l'écraser, et laisse passer le flux.

Exemple d'une autre forme : `date | tee -a historique.txt` affiche la date et l'ajoute à l'historique.

</details>

<details><summary>Indice</summary>

La redirection des erreurs doit-elle se placer avant ou après le tube, sachant que les erreurs ne passent pas dans le tube ?

</details>

<details><summary>Solution</summary>

```bash
ls ventes.csv fantome.csv 2> err.txt | tee -a liste.txt
ls ventes.csv fantome.csv 2> err.txt | tee -a liste.txt
cat liste.txt
```

**Décomposition**

- `2> err.txt` : s'applique à `ls`, car il est écrit avant le `|`.
- `| tee -a liste.txt` : le flux 1 de `ls` est affiché et ajouté au fichier.
- Deux lancements : deux lignes dans `liste.txt`.

**Erreur classique**

- `tee liste.txt` sans `-a` : le fichier est réécrit à chaque lancement et ne contient jamais qu'une ligne.
- `ls ventes.csv fantome.csv | tee -a liste.txt 2> err.txt` : le `2>` s'applique à `tee`, et l'erreur de `ls` s'affiche à l'écran.

</details>

### Ex 19 · P3 · Les ventes classées par vendeur

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche les ventes de `ventes.csv` triées par **vendeur** (2e champ), sans la ligne d'en-tête.

**Résultat attendu :**

```text
2026-10-01;lea;nord;ecran;1;189
2026-10-03;lea;ouest;ecran;2;378
2026-10-04;lea;nord;clavier;1;29
2026-10-04;lea;sud;casque;1;49
2026-10-06;lea;nord;clavier;5;145
2026-10-02;marc;est;souris;10;150
2026-10-06;marc;sud;cable;100;300
2026-10-01;nordine;sud;clavier;3;87
2026-10-02;nordine;nord;casque;2;98
2026-10-05;nordine;est;ecran;3;567
2026-10-05;nordine;nord;souris;9;135
2026-10-03;paul;sud;souris;4;60
```

<details><summary>Indice</summary>

L'en-tête doit disparaître **avant** le tri, sinon il serait trié avec le reste. Quel outil enlève la 1re ligne ?

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 ventes.csv | sort -t';' -k2,2
```

**Décomposition**

- `tail -n +2` : à partir de la 2e ligne.
- `sort -t';' -k2,2` : trié sur le vendeur. Pour un même vendeur, `sort` départage avec la ligne entière, qui commence par la date : les ventes de `lea` restent dans l'ordre chronologique.

**Exactitude**

- Le corrigé du cours écrit `tail -n +2 licence.txt | sort`, suivi des options de tri **et** du nom `licence.txt`. Le nom de fichier passé à `sort` lui fait **ignorer** le tube : il relit tout le fichier, en-tête compris. C'est le piège que cette solution évite.

**Erreur classique**

- `tail -n +2 ventes.csv | sort -t';' -k2,2 ventes.csv` : la même erreur que le corrigé, la ligne `date;vendeur;region;produit;quantite;montant` apparaît au milieu du résultat.

</details>

### Ex 20 · P3 · Les ventes de la région nord

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Compte les ventes réalisées dans la **région** `nord`. Attention : `nord` se cache aussi dans le nom d'un vendeur.

**Résultat attendu :**

```text
5
```

<details><summary>Indice</summary>

Pour ne chercher que dans la colonne des régions, que faut-il faire **avant** de chercher le mot ?

</details>

<details><summary>Solution</summary>

```bash
cut -d';' -f3 ventes.csv | grep -c nord
```

**Décomposition**

- `cut -d';' -f3` : il ne reste que la colonne des régions ; le vendeur `nordine` a disparu.
- `grep -c nord` : compte les lignes qui contiennent `nord`.

**Erreur classique**

- `grep -c nord ventes.csv` affiche `7` : il compte aussi les ventes de `nordine` dans d'autres régions. C'est pour ça qu'on fait `cut` **avant** `grep`.

</details>

### Ex 21 · P3 · Le produit de la plus grosse vente

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche seulement le **produit** (4e champ) de la vente qui a le plus gros **montant** (6e champ).

**Résultat attendu :**

```text
ecran
```

<details><summary>Indice</summary>

Si les lignes sont triées par montant croissant, où se trouve la plus grosse vente ? Et comment ne garder qu'un champ de cette ligne ?

</details>

<details><summary>Solution</summary>

```bash
sort -t';' -k6,6n ventes.csv | tail -n 1 | cut -d';' -f4
```

**Décomposition**

- `sort -t';' -k6,6n` : trié par montant croissant. L'en-tête, dont le 6e champ `montant` n'est pas un nombre, vaut 0 et passe en **premier** : il ne gêne pas.
- `tail -n 1` : la dernière ligne, donc le plus gros montant (567).
- `cut -d';' -f4` : le produit.

**Erreur classique**

- Oublier `n` dans la clé : `sort` compare les montants comme du texte. L'en-tête `montant` commence par une lettre, qui passe après tous les chiffres : il finit en dernière ligne, et le résultat devient `produit`, le titre de la colonne.

</details>

---

## Palier 5 — Dépassement · A. Un journal web (ex 22 à 31)

Un serveur web écrit une ligne par requête. Ces exercices posent les questions qu'on pose vraiment à ce journal : qui vient, quoi, quand, et qu'est-ce qui échoue.

### Ex 22 · P5 · Qui visite le plus le site ?

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche les **3 adresses** qui ont envoyé le plus de requêtes, avec leur nombre de requêtes, de la plus active à la moins active.

**Résultat attendu :**

```text
      5 10.0.0.5
      4 10.0.0.7
      3 10.0.0.9
```

<details><summary>Rappel</summary>

**Rappel · compter les répétitions** (hors cours) — `uniq -c` fait comme `uniq`, mais écrit devant chaque ligne le **nombre** de fois où elle se répétait. Comme `uniq`, il ne regroupe que des lignes voisines : on trie avant.

Exemple d'une autre forme : `cut -d: -f7 /etc/passwd | sort | uniq -c` compte les comptes par shell.

</details>

<details><summary>Indice</summary>

Une fois les adresses comptées, le nombre est en début de ligne. Comment trier sur ce nombre, du plus grand au plus petit ?

</details>

<details><summary>Solution</summary>

```bash
cut -d' ' -f1 acces.log | sort | uniq -c | sort -rn | head -n 3
```

**Décomposition**

- `cut -d' ' -f1` : les adresses.
- `sort | uniq -c` : regroupe les adresses identiques et les compte.
- `sort -rn` : trie sur le nombre, en tête de ligne, du plus grand au plus petit.
- `head -n 3` : le podium.
- C'est **la** chaîne la plus utile de tout le module : elle répond à « quoi revient le plus souvent ? » sur n'importe quelle colonne.

**Erreur classique**

- Oublier le premier `sort` : `uniq -c` compte des séries de lignes voisines, et la même adresse apparaît plusieurs fois avec des petits nombres.

</details>

### Ex 23 · P5 · Les pages introuvables

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche la liste triée des **pages** (5e champ) qui ont renvoyé `404`, chacune une seule fois. C'est la liste des liens cassés à réparer.

**Résultat attendu :**

```text
/contact.html
/promo.html
```

<details><summary>Indice</summary>

Tu sais déjà filtrer les vraies `404` (ex 8). Que reste-t-il à faire ensuite, en deux étapes ?

</details>

<details><summary>Solution</summary>

```bash
grep ' 404 ' acces.log | cut -d' ' -f5 | sort -u
```

**Décomposition**

- `grep ' 404 '` : les trois requêtes en échec.
- `cut -d' ' -f5` : la page demandée.
- `sort -u` : `/contact.html` a échoué deux fois, il ne sort qu'une fois.

**Erreur classique**

- Faire `cut` avant `grep` : la colonne des pages ne contient pas le code, et `grep ' 404 '` ne trouve plus rien.

</details>

### Ex 24 · P5 · Cette adresse est-elle venue ?

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Compte les requêtes envoyées par l'adresse `10.0.0.1` exactement. Attention : `10.0.0.12` commence comme elle.

**Résultat attendu :**

```text
0
```

<details><summary>Rappel</summary>

**Rappel · mot entier** (hors cours) — `grep -w motif` ne garde que les lignes où le motif forme un **mot entier**, c'est-à-dire non collé à une lettre, un chiffre ou un `_`.

Exemple d'une autre forme : `grep -i -w error app.log` écarte la ligne `0 errors`.

</details>

<details><summary>Indice</summary>

`10.0.0.1` est contenu dans `10.0.0.12`. Quelle option exige que le motif ne soit pas collé à un autre chiffre ?

</details>

<details><summary>Solution</summary>

```bash
grep -c -w 10.0.0.1 acces.log
```

**Décomposition**

- `-w` : dans `10.0.0.12`, le motif est suivi du chiffre `2`, donc ce n'est pas un mot entier.
- `-c` : `0`. L'adresse n'est jamais venue.

**Exactitude**

- Pour `grep`, le point d'un motif veut dire « **n'importe quel caractère** » : `10.0.0.1` attraperait aussi `10a0b0c1`. Pour un motif exact, `grep -F` (hors cours) prend chaque caractère tel quel.

**Erreur classique**

- `grep -c 10.0.0.1 acces.log` affiche `1` : la requête de `10.0.0.12`. On conclut à tort que l'adresse est venue.

</details>

### Ex 25 · P5 · L'heure de pointe

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Compte les requêtes reçues entre **10 h 00 et 10 h 59**. Attention : `10:` se cache aussi dans l'heure `11:10:05`.

**Résultat attendu :**

```text
7
```

<details><summary>Indice</summary>

Dans une ligne, quel caractère précède toujours l'heure ? Inclus-le dans le motif.

</details>

<details><summary>Solution</summary>

```bash
grep -c ' 10:' acces.log
```

**Décomposition**

- `' 10:'` : l'heure commence juste après un espace. Dans `11:10:05`, `10:` est précédé de `:`, il n'est plus attrapé.
- `-c` : 7 requêtes entre 10 h et 11 h.

**Erreur classique**

- `grep -c 10: acces.log` affiche `8` : la requête de 11 h 10 est comptée en trop.
- `grep -c 10 acces.log` : chaque adresse commence par `10.`, et le résultat vaut `14`.

</details>

### Ex 26 · P5 · Quelles méthodes, et combien ?

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche, pour chaque méthode HTTP utilisée (4e champ), le nombre de requêtes correspondantes.

**Résultat attendu :**

```text
     12 GET
      2 POST
```

<details><summary>Indice</summary>

C'est la chaîne de l'ex 22, sans le classement final. Quelles étapes gardes-tu ?

</details>

<details><summary>Solution</summary>

```bash
cut -d' ' -f4 acces.log | sort | uniq -c
```

**Décomposition**

- `cut -d' ' -f4` : la méthode.
- `sort | uniq -c` : regroupe et compte.
- Usage réel : les `POST` modifient des données (panier, commande). Un pic de `POST` inattendu est un signal d'alerte.

**Erreur classique**

- `grep -c GET acces.log` puis `grep -c POST acces.log` : ça marche, mais il faut connaître les méthodes **à l'avance**. La chaîne `sort | uniq -c` découvre toute seule les valeurs présentes.

</details>

### Ex 27 · P5 · Le début et la fin de l'activité

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche l'**heure** (3e champ) de la première requête du journal, puis celle de la dernière.

**Résultat attendu :**

```text
09:58:12
11:45:13
```

<details><summary>Indice</summary>

Le journal est écrit dans l'ordre chronologique. Quels outils donnent sa première et sa dernière ligne ?

</details>

<details><summary>Solution</summary>

```bash
head -n 1 acces.log | cut -d' ' -f3
tail -n 1 acces.log | cut -d' ' -f3
```

**Décomposition**

- `head -n 1` puis `cut -f3` : l'heure de la première ligne.
- `tail -n 1` puis `cut -f3` : l'heure de la dernière.
- On compte sur l'ordre d'écriture du journal, pas sur un tri : c'est fiable pour un journal, qui n'écrit qu'à la fin.

**Erreur classique**

- `cut -d' ' -f3 acces.log | head -n 1` donne le même résultat, mais découpe tout le fichier pour n'en garder qu'une ligne. Sur un vrai journal de plusieurs millions de lignes, filtrer d'abord avec `head` ou `tail` est bien plus rapide.

</details>

### Ex 28 · P5 · La réponse la plus lourde, et sa page

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche la **page** et la **taille** de la réponse la plus lourde du journal, sur une seule ligne.

**Résultat attendu :**

```text
/images/logo.png 40404
```

<details><summary>Indice</summary>

Trier les lignes entières sur le 7e champ, garder la dernière, puis ne garder que deux champs. Quel séparateur donner au tri ?

</details>

<details><summary>Solution</summary>

```bash
sort -t' ' -k7,7n acces.log | tail -n 1 | cut -d' ' -f5,7
```

**Décomposition**

- `sort -t' ' -k7,7n` : trie les **lignes entières** sur la taille, en gardant tous les champs.
- `tail -n 1` : la plus lourde.
- `cut -d' ' -f5,7` : la page et la taille, séparées par un espace.
- Usage réel : une image de 40 Ko sur chaque page, c'est la première chose à compresser.

**Erreur classique**

- Extraire la taille d'abord (`cut -f7 | sort -n | tail -n 1`) : on obtient `40404`, mais on a perdu la page. Pour garder le contexte, on trie les lignes complètes, puis on découpe à la fin.

</details>

### Ex 29 · P5 · Toutes les requêtes en échec

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche toutes les requêtes en **échec** : celles dont le code commence par `4` (erreur du client) ou par `5` (erreur du serveur).

**Résultat attendu :**

```text
10.0.0.9 2026-11-03 10:05:51 GET /contact.html 404 312
10.0.0.12 2026-11-03 10:12:44 GET /admin 403 290
10.0.0.5 2026-11-03 10:15:02 GET /promo.html 404 312
10.0.0.7 2026-11-03 11:04:56 POST /commande 500 1404
10.0.0.5 2026-11-03 11:10:05 GET /contact.html 404 312
```

<details><summary>Rappel</summary>

**Rappel · un caractère parmi plusieurs** (hors cours) — Dans un motif de `grep`, `[45]` veut dire « un `4` ou un `5` », et `[0-9]` « un chiffre ».

Exemple d'une autre forme : `grep '2026-1[01]-' f` garde les lignes d'octobre ou de novembre 2026.

</details>

<details><summary>Indice</summary>

Un code fait trois chiffres, entourés d'espaces. Comment écrire « un 4 ou un 5, puis deux chiffres » ?

</details>

<details><summary>Solution</summary>

```bash
grep ' [45][0-9][0-9] ' acces.log
```

**Décomposition**

- `[45]` : le premier chiffre du code est `4` ou `5`.
- `[0-9][0-9]` : deux chiffres quelconques.
- Les espaces autour : on vise le code, pas une taille comme `40404` ou `1404`.
- Résultat : trois `404`, un `403` (page interdite) et un `500` (panne du serveur sur `/commande`).

**Erreur classique**

- Oublier les apostrophes : le shell peut interpréter les crochets comme un motif de **noms de fichiers**, et les espaces coupent le motif en plusieurs arguments.

</details>

### Ex 30 · P5 · Un rapport prêt à envoyer

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Crée le fichier `rapport_web.txt` qui contient, dans cet ordre : la ligne `== visiteurs les plus actifs ==`, le podium de l'ex 22, la ligne `== pages introuvables ==`, puis la liste de l'ex 23. Affiche-le ensuite.

**Résultat attendu :**

- Contenu de `rapport_web.txt` :

```text
== visiteurs les plus actifs ==
      5 10.0.0.5
      4 10.0.0.7
      3 10.0.0.9
== pages introuvables ==
/contact.html
/promo.html
```

<details><summary>Indice</summary>

Quatre morceaux à mettre bout à bout dans le même fichier : lequel crée le fichier, lesquels ajoutent ?

</details>

<details><summary>Solution</summary>

```bash
echo "== visiteurs les plus actifs ==" > rapport_web.txt
cut -d' ' -f1 acces.log | sort | uniq -c | sort -rn | head -n 3 >> rapport_web.txt
echo "== pages introuvables ==" >> rapport_web.txt
grep ' 404 ' acces.log | cut -d' ' -f5 | sort -u >> rapport_web.txt
cat rapport_web.txt
```

**Décomposition**

- Le premier `echo` crée (ou vide) le fichier avec `>`.
- Les trois commandes suivantes **ajoutent** avec `>>`.
- La redirection se place à la fin de chaque tube : c'est la sortie de la **dernière** commande qui va dans le fichier.

**Erreur classique**

- Placer `>> rapport_web.txt` au milieu du tube, après `sort` par exemple : la suite du tube ne reçoit plus rien, et le fichier contient la liste non comptée.

</details>

### Ex 31 · P5 · La page la plus demandée

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche la page la plus demandée du site, avec son nombre de requêtes.

**Résultat attendu :**

```text
      3 /index.html
```

<details><summary>Indice</summary>

La chaîne de l'ex 22 marche-t-elle sur une autre colonne ? Et combien de marches faut-il à ce podium ?

</details>

<details><summary>Solution</summary>

```bash
cut -d' ' -f5 acces.log | sort | uniq -c | sort -rn | head -n 1
```

**Décomposition**

- `cut -d' ' -f5` : les pages.
- `sort | uniq -c | sort -rn` : classement par nombre de requêtes.
- `head -n 1` : la première, `/index.html`, demandée 3 fois.

**Erreur classique**

- Demander un podium de 2 : la 2e place est partagée par `/contact.html` et `/produits.html` (2 requêtes chacune), et `head -n 2` en choisit une sans prévenir. Avant de croire un classement, regarde s'il y a des ex æquo.

</details>

---

## Palier 5 — Dépassement · B. Un export CSV (ex 32 à 40)

Un tableur exporté en texte : garder l'en-tête, trier sur plusieurs critères, compter par catégorie, et éviter les pièges de `sort -u`, `uniq` et `cut`.

### Ex 32 · P5 · Un tri qui garde l'en-tête en haut

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Crée `ventes_triees.csv` : la ligne d'en-tête en **première** ligne, puis les ventes triées du plus gros montant au plus petit. Affiche ensuite les 4 premières lignes de ce fichier.

**Résultat attendu :**

```text
date;vendeur;region;produit;quantite;montant
2026-10-05;nordine;est;ecran;3;567
2026-10-03;lea;ouest;ecran;2;378
2026-10-06;marc;sud;cable;100;300
```

<details><summary>Indice</summary>

Fais-le en deux écritures dans le même fichier : d'abord l'en-tête seul, ensuite le reste trié. Quelles redirections pour chacune ?

</details>

<details><summary>Solution</summary>

```bash
head -n 1 ventes.csv > ventes_triees.csv
tail -n +2 ventes.csv | sort -t';' -k6,6nr >> ventes_triees.csv
head -n 4 ventes_triees.csv
```

**Décomposition**

- `head -n 1 ventes.csv >` : crée le fichier avec l'en-tête seul.
- `tail -n +2 | sort -t';' -k6,6nr` : les ventes sans en-tête, triées par montant décroissant.
- `>>` : ajoutées **sous** l'en-tête.
- Usage réel : le fichier reste lisible par un tableur, qui attend l'en-tête en première ligne.

**Erreur classique**

- `sort -t';' -k6,6nr ventes.csv > ventes_triees.csv` : l'en-tête vaut 0 pour le tri numérique et finit en **dernière** ligne. Un tableur le prend alors pour une vente.

</details>

### Ex 33 · P5 · Par région, puis du plus gros montant au plus petit

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche, sans l'en-tête, la région et le montant de chaque vente, triés par **région** (ordre alphabétique) puis, dans une même région, par **montant décroissant**.

**Résultat attendu :**

```text
est;567
est;150
nord;189
nord;145
nord;135
nord;98
nord;29
ouest;378
sud;300
sud;87
sud;60
sud;49
```

<details><summary>Rappel</summary>

**Rappel · plusieurs clés** — `sort` accepte plusieurs `-k` : il trie sur la première clé, et ne regarde la deuxième qu'en cas d'égalité sur la première. Chaque clé peut avoir ses propres options collées : `n`, `r`.

Exemple d'une autre forme : `sort -t: -k4,4n -k1,1 utilisateurs.txt` trie par groupe, puis par login.

</details>

<details><summary>Indice</summary>

Deux clés : laquelle en premier ? Et à laquelle colles-tu `n` et `r`, sans toucher à l'autre ?

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 ventes.csv | sort -t';' -k3,3 -k6,6nr | cut -d';' -f3,6
```

**Décomposition**

- `-k3,3` : d'abord la région, en ordre alphabétique.
- `-k6,6nr` : à région égale, le montant en numérique décroissant. Le `nr` ne vaut que pour cette clé.
- `cut -d';' -f3,6` : à la fin, pour ne pas couper les champs dont le tri a besoin.

**Erreur classique**

- `sort -t';' -nr -k3,3 -k6,6` : `-nr` placé seul s'applique à **toutes** les clés, la région comprise. Les noms de régions valent tous 0 en numérique : seul le montant décide, et les régions sortent mélangées (`est;567`, `ouest;378`, `sud;300`, et ainsi de suite).

</details>

### Ex 34 · P5 · Le meilleur vendeur

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche le vendeur qui a réalisé le **plus de ventes**, avec son nombre de ventes.

**Résultat attendu :**

```text
      5 lea
```

<details><summary>Indice</summary>

C'est le podium de l'ex 22, sur la colonne des vendeurs. Qu'est-ce qui change à cause de l'en-tête ?

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 ventes.csv | cut -d';' -f2 | sort | uniq -c | sort -rn | head -n 1
```

**Décomposition**

- `tail -n +2` : sans l'en-tête, sinon `vendeur` serait compté comme un vendeur.
- `cut | sort | uniq -c | sort -rn` : le classement par nombre de ventes.
- `head -n 1` : `lea`, 5 ventes.

**Erreur classique**

- Confondre « le plus de ventes » et « le plus gros chiffre d'affaires » : cette chaîne **compte des lignes**, elle n'additionne pas les montants. Additionner une colonne demande un autre outil (`awk`, ou une boucle Bash, fiche mix-6).

</details>

### Ex 35 · P5 · L'activité de chaque région

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche le nombre de ventes de **chaque** région, de la plus active à la moins active.

**Résultat attendu :**

```text
      5 nord
      4 sud
      2 est
      1 ouest
```

<details><summary>Indice</summary>

Même chaîne qu'à l'ex 34 : quelle colonne, et qu'est-ce qu'on retire à la fin ?

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 ventes.csv | cut -d';' -f3 | sort | uniq -c | sort -rn
```

**Décomposition**

- `cut -d';' -f3` : la région.
- `sort | uniq -c | sort -rn` : le compte par région, trié.
- Pas de `head` : on veut le tableau complet.

**Erreur classique**

- `grep -c nord ventes.csv` pour la ligne `nord` : 7 au lieu de 5, à cause de `nordine` (ex 20). La chaîne `cut | sort | uniq -c` ne regarde que la bonne colonne.

</details>

### Ex 36 · P5 · Dédoublonner sur une seule colonne

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Lance cette commande, mais **avant**, écris ta prédiction : combien de lignes sortiront, et lesquelles ?

```bash
tail -n +2 ventes.csv | sort -t';' -k2,2 -u
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
2026-10-01;lea;nord;ecran;1;189
2026-10-02;marc;est;souris;10;150
2026-10-01;nordine;sud;clavier;3;87
2026-10-03;paul;sud;souris;4;60
```

</details>

<details><summary>Indice</summary>

Avec une clé, deux lignes sont-elles « identiques » quand elles sont égales en entier, ou quand leurs **clés** sont égales ? Combien de vendeurs différents y a-t-il ?

</details>

<details><summary>Solution</summary>

Pour voir les ventes de `lea` qui ont disparu :

```bash
grep ';lea;' ventes.csv
```

**Décomposition**

- `-k2,2 -u` : `-u` compare **seulement la clé**. Toutes les ventes de `lea` ont la même clé, `sort` n'en garde qu'une : la première rencontrée.
- 4 lignes sortent, une par vendeur, et 8 ventes disparaissent.
- Usage réel : c'est exactement ce qu'on veut pour « un exemple de vente par vendeur », et une catastrophe si l'on croyait supprimer des doublons **exacts**.

**Exactitude**

- Le cours présente `-u` comme « supprime les doublons ». Avec `-k`, il supprime les lignes qui ont la même **clé**, même si le reste de la ligne diffère.

**Erreur classique**

- Utiliser `sort -u -k2,2` pour nettoyer un fichier de ses doublons exacts : on perd des lignes qui n'étaient pas des doublons. Pour des doublons exacts, `sort -u` sans `-k`.

</details>

### Ex 37 · P5 · Dédoublonner sans trier

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Lance ces commandes, mais **avant**, écris ta prédiction pour les deux nombres.

```bash
tail -n +2 ventes.csv | cut -d';' -f2 | uniq | wc -l
tail -n +2 ventes.csv | cut -d';' -f2 | sort | uniq | wc -l
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
10
4
```

</details>

<details><summary>Indice</summary>

Dans la colonne des vendeurs, combien de fois un même nom apparaît-il **deux fois de suite** ?

</details>

<details><summary>Solution</summary>

Pour voir la colonne telle que `uniq` la reçoit :

```bash
tail -n +2 ventes.csv | cut -d';' -f2
```

**Décomposition**

- Sans tri, `uniq` ne fusionne que les répétitions voisines : `lea` (lignes 7 et 8) et `nordine` (lignes 9 et 10). Il reste 10 lignes sur 12.
- Avec tri, toutes les répétitions deviennent voisines : 4 vendeurs.

**Erreur classique**

- Conclure « il y a 10 vendeurs différents ». Le chiffre est faux sans que rien ne le signale. Devant un `uniq`, demande-toi toujours : « est-ce trié ? »

</details>

### Ex 38 · P5 · Demander les colonnes dans l'autre ordre

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Lance cette commande, mais **avant**, écris ta prédiction : dans quel ordre sortent le produit et le vendeur ?

```bash
cut -d';' -f4,2 ventes.csv | head -n 3
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
vendeur;produit
nordine;clavier
lea;ecran
```

</details>

<details><summary>Indice</summary>

L'outil de découpage lit-il ta liste de champs comme un ordre d'affichage, ou comme un ensemble de champs à garder ?

</details>

<details><summary>Solution</summary>

`cut` garde toujours les champs dans leur ordre d'origine, quelle que soit la façon de les écrire :

```bash
cut -d';' -f2,4 ventes.csv | head -n 3
```

**Décomposition**

- `-f4,2` est lu comme « les champs 2 et 4 », dans l'ordre du fichier : vendeur puis produit.
- Les deux commandes affichent la même chose.

**Exactitude**

- Le cours présente `-f 3,5` comme « les champs à extraire ». Il ne dit pas que `cut` ne peut **pas** les réordonner. Pour échanger deux colonnes, il faut un autre outil, comme `awk` (hors cours).

**Erreur classique**

- Construire un fichier « produit;vendeur » avec `cut -f4,2` et l'importer tel quel : les colonnes sont inversées par rapport à ce qu'on croit.

</details>

### Ex 39 · P5 · Un tableau aligné par des espaces

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Dans `inventaire.txt`, les colonnes sont alignées par **plusieurs** espaces. Affiche la colonne des **prix**, sans l'en-tête, du moins cher au plus cher. La colonne des prix occupe les caractères 17 à 22 de chaque ligne.

**Résultat attendu :** les espaces de début de ligne font partie du résultat.

```text
     7
    15
    29
    49
   189
```

<details><summary>Rappel</summary>

**Rappel · découper par position** — `cut -c debut-fin` garde les caractères de la position `debut` à la position `fin` de chaque ligne, sans se soucier des séparateurs. C'est la bonne méthode pour un tableau à colonnes de largeur fixe.

Exemple d'une autre forme : `cut -c1-10 inventaire.txt` garde la colonne des noms d'articles.

</details>

<details><summary>Indice</summary>

Pourquoi un découpage aux espaces échoue-t-il ici ? Et quelle option de découpage travaille par position ?

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 inventaire.txt | cut -c17-22 | sort -n
```

**Décomposition**

- `tail -n +2` : sans l'en-tête.
- `cut -c17-22` : les caractères 17 à 22, la colonne des prix, espaces d'alignement compris.
- `sort -n` : le tri numérique ignore les espaces en tête.

**Exactitude**

- Le cours le dit : contrairement à `sort`, `cut` ne regroupe pas plusieurs espaces consécutifs. Avec `-d' '`, chaque espace sépare un champ, et la plupart des champs sont **vides**.

**Erreur classique**

- `cut -d' ' -f3 inventaire.txt` : des lignes vides ou des morceaux au hasard, car le 3e « champ » est souvent un vide entre deux espaces.

</details>

### Ex 40 · P5 · Les articles du moins stocké au plus stocké

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche les lignes de `inventaire.txt`, sans l'en-tête, triées par **stock** (2e colonne) croissant.

**Résultat attendu :**

```text
ecran          4   189
cable          9     7
clavier       12    29
casque        31    49
souris       150    15
```

<details><summary>Indice</summary>

Le découpage en colonnes se perd avec plusieurs espaces, mais le tri les regroupe. Quel séparateur le tri utilise-t-il quand on ne lui en donne pas ?

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 inventaire.txt | sort -k2,2n
```

**Décomposition**

- Sans `-t`, `sort` découpe les champs au passage entre « blancs » et « non-blancs » : plusieurs espaces comptent comme un seul séparateur.
- `-k2,2n` : le stock, en numérique.
- Usage réel : c'est comme ça qu'on trie la sortie de `ps` ou de `df`, dont les colonnes sont alignées par des espaces.

**Erreur classique**

- `sort -t' ' -k2,2n` : avec `-t' '`, chaque espace devient un séparateur, comme pour `cut`, et le 2e champ est vide sur toutes les lignes. `sort` retombe alors sur l'ordre alphabétique des lignes entières : `cable`, `casque`, `clavier`, `ecran`, `souris`.

</details>

---

## Palier 5 — Dépassement · C. Maîtriser les flux (ex 41 à 48)

Diriger chaque flux où il faut : l'ordre des redirections, les erreurs dans un tube, l'ajout, et les écrasements qu'on regrette.

### Ex 41 · P5 · L'ordre des redirections

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Lance ces commandes, mais **avant**, écris ta prédiction : qu'affiche l'écran, et combien de lignes contient chaque fichier ?

```bash
ls ventes.csv fantome.csv > tout1.txt 2>&1
ls ventes.csv fantome.csv 2>&1 > tout2.txt
wc -l tout1.txt tout2.txt
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

L'alignement des nombres de `wc` peut varier d'un espace selon la langue du système.

```text
ls: cannot access 'fantome.csv': No such file or directory
 2 tout1.txt
 1 tout2.txt
 3 total
```

En français : @@FR@@

</details>

<details><summary>Indice</summary>

`2>&1` veut dire « le flux 2 va **là où va le flux 1 en ce moment** ». Au moment où il est lu, où va le flux 1 dans chacune des deux commandes ?

</details>

<details><summary>Solution</summary>

Les redirections se lisent de gauche à droite. Pour tout mettre dans un fichier, la forme sûre est :

```bash
ls ventes.csv fantome.csv &> tout3.txt
```

**Décomposition**

- Ligne 1 : `> tout1.txt` envoie d'abord le flux 1 dans le fichier, puis `2>&1` envoie le flux 2 au même endroit. Tout est dans `tout1.txt`, rien à l'écran.
- Ligne 2 : `2>&1` est lu en premier, quand le flux 1 va encore à l'écran : les erreurs restent à l'écran. Ensuite seulement, `> tout2.txt` dévie le flux 1.
- `&> tout3.txt` : les deux flux dans le fichier, sans question d'ordre.

**Exactitude**

- Le cours dit que « les erreurs sont traitées avant les sorties ». En réalité, il n'y a pas de priorité : les redirections s'appliquent **dans l'ordre où elles sont écrites**.

**Erreur classique**

- Écrire `2>&1 > f` dans un script qui doit tout journaliser : les erreurs n'arrivent jamais dans le journal, justement quand on en a besoin.

</details>

### Ex 42 · P5 · Les dossiers que la recherche n'a pas pu explorer

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Lance une recherche de tous les fichiers ordinaires de `/etc`, mais ne garde que les **messages d'erreur**, et compte ceux qui contiennent `Permission denied`. Les résultats normaux ne doivent pas s'afficher.

**Résultat attendu :** un nombre, qui dépend de ta machine (souvent entre 1 et 5 sous Ubuntu WSL). Pour voir les messages eux-mêmes, enlève la dernière étape de ta chaîne.

```text
2
```

<details><summary>Indice</summary>

Les erreurs ne passent pas dans le tube. L'ex 41 montre comment diriger le flux 2 là où va le flux 1, **puis** envoyer le flux 1 ailleurs. Où envoyer les résultats normaux ?

</details>

<details><summary>Solution</summary>

```bash
find /etc -type f 2>&1 >/dev/null | grep -c 'Permission denied'
```

**Décomposition**

- `2>&1` : le flux 2 va là où va le flux 1, c'est-à-dire dans le tube.
- `>/dev/null` : **ensuite**, le flux 1 (les noms de fichiers) part à la poubelle. Le flux 2, lui, reste branché sur le tube.
- `grep -c 'Permission denied'` : compte les refus.
- C'est l'ordre « à l'envers » de l'ex 41, utilisé exprès : seules les erreurs passent dans le tube.

**Erreur classique**

- `find /etc -type f >/dev/null 2>&1 | grep -c denied` : les deux flux partent à la poubelle, `grep` ne reçoit rien et affiche `0`.

</details>

### Ex 43 · P5 · Un journal complet, en ajout

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Lance **deux fois** `ls ventes.csv fantome.csv`, en ajoutant à chaque fois la sortie **et** les erreurs à la fin de `journal.txt`, avec une seule redirection. Rien ne doit s'afficher. Affiche ensuite `journal.txt`.

**Résultat attendu :**

- Contenu de `journal.txt` :

```text
ls: cannot access 'fantome.csv': No such file or directory
ventes.csv
ls: cannot access 'fantome.csv': No such file or directory
ventes.csv
```

En français : @@FR@@

<details><summary>Rappel</summary>

**Rappel · tout ajouter** — `&> f` envoie les flux 1 et 2 dans `f` en l'écrasant. `&>> f` les **ajoute** à la fin de `f`. C'est la forme courte de `>> f 2>&1`.

Exemple d'une autre forme : `date &>> historique.txt` ajoute la date, et une éventuelle erreur, à l'historique.

</details>

<details><summary>Indice</summary>

Tu connais la redirection courte qui envoie les deux flux dans un fichier. Comment la transformer pour qu'elle ajoute au lieu d'écraser ?

</details>

<details><summary>Solution</summary>

```bash
ls ventes.csv fantome.csv &>> journal.txt
ls ventes.csv fantome.csv &>> journal.txt
cat journal.txt
```

**Décomposition**

- `&>>` : flux 1 et flux 2, en ajout.
- Chaque lancement ajoute 2 lignes : l'erreur, puis le nom trouvé. `ls` signale les fichiers introuvables avant d'afficher les autres.
- Usage réel : c'est la forme des lignes de `crontab` qui journalisent un script (fiche mix-4).

**Erreur classique**

- `&>` au lieu de `&>>` : le journal est réécrit à chaque lancement et ne garde que le dernier.

</details>

### Ex 44 · P5 · Trier un fichier dans lui-même

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Lance ces commandes **sur une copie**, mais **avant**, écris ta prédiction : combien de lignes reste-t-il dans `copie.txt` ?

```bash
cp utilisateurs.txt copie.txt
sort copie.txt > copie.txt
wc -l copie.txt
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
0 copie.txt
```

</details>

<details><summary>Indice</summary>

Qui agit en premier : le shell qui prépare la redirection `>`, ou la commande qui lit le fichier ?

</details>

<details><summary>Solution</summary>

Le shell ouvre `copie.txt` en écriture, ce qui le **vide**, avant même de lancer `sort`. `sort` lit alors un fichier vide. L'ex 45 montre la bonne méthode. Pour le constater :

```bash
cat copie.txt
```

**Décomposition**

- `> copie.txt` : préparé par le shell **avant** le lancement de la commande. Il tronque le fichier à 0 octet.
- `sort copie.txt` : lit un fichier déjà vide, et écrit un résultat vide.
- Le contenu est perdu. Seul l'original `utilisateurs.txt` te sauve ici.

**Erreur classique**

- Faire ce tri sur un fichier dont on n'a pas de copie. Le même piège existe avec `grep motif f > f`, `cut -d: -f1 f > f`, et toute commande qui lit le fichier qu'elle écrit.

</details>

### Ex 45 · P5 · Remplacer un fichier par sa version triée, proprement

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Prépare une nouvelle copie :

```bash
cp utilisateurs.txt copie.txt
```

Remplace le contenu de `copie.txt` par sa version triée par uid numérique, **sans** le vider par erreur. Le remplacement ne doit avoir lieu que si le tri a réussi. Affiche ensuite les 2 premières lignes de `copie.txt`.

**Résultat attendu :**

```text
root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
```

<details><summary>Rappel</summary>

**Rappel · enchaîner sur succès** — `cmd1 && cmd2` lance `cmd2` seulement si `cmd1` a réussi. C'est un opérateur du shell, vu en détail dans le cours de programmation Bash.

Exemple d'une autre forme : `mkdir sauvegarde && cp notes.txt sauvegarde/` ne copie que si le dossier a bien été créé.

</details>

<details><summary>Indice</summary>

Si on ne peut pas écrire dans le fichier qu'on lit, où écrire d'abord ? Et quelle commande remplace ensuite l'ancien par le nouveau ?

</details>

<details><summary>Solution</summary>

```bash
sort -t: -k3,3n copie.txt > copie.tmp && mv copie.tmp copie.txt
head -n 2 copie.txt
```

**Décomposition**

- `> copie.tmp` : le résultat va dans un fichier temporaire ; `copie.txt` reste intact pendant le tri.
- `&& mv copie.tmp copie.txt` : si le tri a réussi, le fichier trié prend la place de l'original.
- Usage réel : c'est la méthode sûre pour modifier un fichier avec n'importe quel filtre.

**Erreur classique**

- `;` au lieu de `&&` : si le tri échoue (fichier mal écrit, disque plein), `mv` remplace quand même l'original par un fichier vide ou incomplet.

**Pour aller plus loin**

- `sort -o copie.txt copie.txt` (hors cours) : `sort` sait écrire dans le fichier qu'il trie, parce qu'il lit tout **avant** d'ouvrir le fichier de sortie.

</details>

### Ex 46 · P5 · Deux copies et un compte, en une ligne

**Dossier :** `~/entrainement/mix-2`

**Consigne :** En **une seule ligne**, enregistre les vraies erreurs de `app.log` (le mot `error` entier, quelle que soit la casse) dans **deux** fichiers, `erreurs_a.txt` et `erreurs_b.txt`, et affiche seulement leur **nombre**.

**Résultat attendu :**

- À l'écran :

```text
3
```

- Contenu de `erreurs_b.txt` (et de `erreurs_a.txt`, identique) :

```text
2026-11-03 08:20:11 ERROR echec de connexion au serveur de mail
2026-11-03 08:20:13 Error connexion au serveur de mail impossible
2026-11-03 09:45:03 error fichier rapport.pdf introuvable
```

<details><summary>Indice</summary>

L'outil qui fait un « T » dans le tube accepte-t-il plusieurs noms de fichiers ? Et qu'est-ce qui reçoit sa sortie ?

</details>

<details><summary>Solution</summary>

```bash
grep -i -w error app.log | tee erreurs_a.txt erreurs_b.txt | wc -l
```

**Décomposition**

- `grep -i -w error` : les trois vraies erreurs ; `0 errors` est écarté par `-w`.
- `tee erreurs_a.txt erreurs_b.txt` : écrit dans les deux fichiers et laisse passer le flux.
- `wc -l` : reçoit la suite du tube et n'affiche que le nombre.
- Usage réel : un fichier pour soi, un pour un collègue, et le chiffre pour le compte rendu.

**Erreur classique**

- `tee erreurs_a.txt | tee erreurs_b.txt` : marche aussi, mais un seul `tee` suffit, il accepte plusieurs fichiers.

</details>

### Ex 47 · P5 · Compter tout ce qu'affiche une commande

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Compte **toutes** les lignes qu'affiche `ls ventes.csv fantome.csv`, message d'erreur compris. Seul le nombre doit apparaître.

**Résultat attendu :**

```text
2
```

<details><summary>Indice</summary>

Par défaut, quel flux entre dans le tube ? Comment y faire entrer l'autre ?

</details>

<details><summary>Solution</summary>

```bash
ls ventes.csv fantome.csv 2>&1 | wc -l
```

**Décomposition**

- `2>&1` : le flux 2 rejoint le flux 1, donc le tube.
- `wc -l` : compte les deux lignes.

**Erreur classique**

- `ls ventes.csv fantome.csv | wc -l` : l'erreur s'affiche à l'écran, **à côté** du compte, et le compte vaut `1`. Les erreurs ne passent pas dans le tube.

</details>

### Ex 48 · P5 · Se protéger d'un écrasement accidentel

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Active l'option du shell qui interdit à `>` d'écraser un fichier existant. Essaie ensuite d'écraser `alertes.txt` avec le texte `test`, et constate le refus. Désactive enfin l'option.

**Résultat attendu :**

```text
-bash: alertes.txt: cannot overwrite existing file
```

En français : @@FR@@

<details><summary>Rappel</summary>

**Rappel · protection contre l'écrasement** (hors cours) — `set -o noclobber` interdit à `>` d'écraser un fichier qui existe ; `>>` reste permis. `>|` force l'écrasement malgré tout. `set +o noclobber` désactive l'option. Elle ne vaut que pour le terminal en cours.

Exemple d'une autre forme : avec l'option active, `date >| f` écrase quand même `f`.

</details>

<details><summary>Indice</summary>

Quelle commande du shell active une option nommée, et avec quel signe la désactive-t-on ?

</details>

<details><summary>Solution</summary>

```bash
set -o noclobber
echo test > alertes.txt
set +o noclobber
```

**Décomposition**

- `set -o noclobber` : active la protection.
- `echo test > alertes.txt` : refusé, le fichier existe. Son contenu est intact.
- `set +o noclobber` : avec `set`, le `-` active et le `+` désactive, à l'inverse de ce qu'on attend.

**Erreur classique**

- Oublier de désactiver l'option : plus tard dans le même terminal, `> f` échoue sur des fichiers qu'on voulait vraiment réécrire. Ferme le terminal ou tape `set +o noclobber`.

**Pour aller plus loin**

- Ajouter `set -o noclobber` à ton `~/.bashrc` (fiche mix-3) protège tous tes terminaux, et `>|` reste là pour les écrasements voulus.

</details>

---

## Palier 5 — Dépassement · D. Suivre et feuilleter (ex 49 à 52)

Lire un journal pendant qu'il s'écrit, feuilleter un long fichier, extraire un passage précis.

### Ex 49 · P5 · Suivre un journal en direct

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Ouvre **deux** terminaux Ubuntu, tous les deux dans `~/entrainement/mix-2`. Dans le premier, affiche `app.log` et **reste** à l'écoute des nouvelles lignes. Dans le second, ajoute à `app.log` la ligne `2026-11-03 11:00:00 INFO test en direct`. Regarde le premier terminal, puis arrête l'écoute.

**Résultat attendu :** dans le premier terminal, les 10 dernières lignes de `app.log` s'affichent, la commande ne rend pas la main, puis, au moment où tu valides dans le second terminal, cette ligne apparaît toute seule en bas :

```text
2026-11-03 11:00:00 INFO test en direct
```

Après `Ctrl+C`, l'invite revient.

<details><summary>Rappel</summary>

**Rappel · suivre un fichier** — `tail -f f` affiche la fin de `f`, puis **attend** et affiche chaque nouvelle ligne au moment où elle est écrite. La commande ne s'arrête jamais seule : `Ctrl+C` l'interrompt.

Exemple d'une autre forme : `tail -n 0 -f f` n'affiche rien au départ, seulement les nouvelles lignes.

</details>

<details><summary>Indice</summary>

Quelle option de l'outil qui lit la fin d'un fichier le fait « suivre » ? Et dans le second terminal, quelle redirection ajoute une ligne ?

</details>

<details><summary>Solution</summary>

Dans le premier terminal :

```bash
tail -f app.log
```

Dans le second terminal :

```bash
echo "2026-11-03 11:00:00 INFO test en direct" >> app.log
```

Puis, dans le premier terminal, `Ctrl+C`.

**Décomposition**

- `tail -f` : affiche la fin, puis surveille le fichier.
- `>>` dans le second terminal : ajoute la ligne à la fin, `tail` la voit et l'affiche aussitôt.
- Usage réel : on lance `tail -f` sur le journal d'un serveur, puis on reproduit le problème, et on voit en direct ce qu'il écrit.

**Erreur classique**

- Utiliser `>` dans le second terminal : le fichier est vidé puis réécrit. `tail` affiche `tail: app.log: file truncated`, et tout le journal est perdu sauf la nouvelle ligne.

</details>

### Ex 50 · P5 · Ne surveiller que les erreurs

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Même montage à deux terminaux. Dans le premier, surveille `app.log` en direct, mais n'affiche que les vraies erreurs (le mot `error` entier, quelle que soit la casse). Dans le second, ajoute d'abord la ligne `2026-11-03 11:05:00 INFO tout va bien`, puis la ligne `2026-11-03 11:06:00 ERROR disque plein`. Arrête ensuite l'écoute.

**Résultat attendu :** dans le premier terminal, les erreurs déjà présentes dans les 10 dernières lignes s'affichent, puis seule la ligne `ERROR` apparaît quand tu l'ajoutes ; la ligne `INFO` n'apparaît jamais :

```text
2026-11-03 11:06:00 ERROR disque plein
```

<details><summary>Indice</summary>

Le suivi produit un flux qui ne s'arrête pas. Peut-on le faire passer dans un tube vers un filtre, comme n'importe quel flux ?

</details>

<details><summary>Solution</summary>

Dans le premier terminal :

```bash
tail -f app.log | grep -i -w error
```

Dans le second terminal :

```bash
echo "2026-11-03 11:05:00 INFO tout va bien" >> app.log
echo "2026-11-03 11:06:00 ERROR disque plein" >> app.log
```

Puis, dans le premier terminal, `Ctrl+C`.

**Décomposition**

- `tail -f app.log` : un flux sans fin des lignes du journal.
- `| grep -i -w error` : `grep` filtre ce flux au fil de l'eau, ligne par ligne.
- `Ctrl+C` arrête les deux commandes du tube.

**Erreur classique**

- Ajouter un filtre de plus, `tail -f app.log | grep -i error | cut -d' ' -f4-` : rien ne s'affiche pendant longtemps. `grep` garde sa sortie en mémoire tant qu'elle va dans un tube au lieu d'un écran. `grep --line-buffered` (hors cours) le force à transmettre chaque ligne aussitôt.

</details>

### Ex 51 · P5 · Feuilleter un long texte

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Ouvre la licence `/usr/share/common-licenses/GPL-3`, environ 670 lignes, dans le visualiseur qui permet d'avancer, de reculer et de chercher. Cherche le mot `warranty`, passe à l'occurrence suivante, puis à la précédente, va à la fin du fichier, et quitte.

**Résultat attendu :** le texte s'affiche page par page, sans rendre la main. Après ta recherche, la première ligne qui contient `warranty` est en haut de l'écran, et le mot est surligné. Après l'aller à la fin, la dernière ligne indique `(END)`. En quittant, l'invite revient, et le texte de la licence disparaît de l'écran.

<details><summary>Rappel</summary>

**Rappel · `less`** — `less f` affiche `f` page par page. Touches : `Espace` page suivante, `b` page précédente, `/mot` puis Entrée cherche vers le bas, `n` occurrence suivante, `N` précédente, `g` début, `G` fin, `q` quitte. `more` fait la même chose en plus simple, mais seulement vers l'avant.

Exemple d'une autre forme : `ps -ef | less` permet de feuilleter une longue sortie de commande.

</details>

<details><summary>Indice</summary>

Quel visualiseur permet de reculer, et quelle touche y lance une recherche ?

</details>

<details><summary>Solution</summary>

```bash
less /usr/share/common-licenses/GPL-3
```

Tape ensuite, dans `less` : `/warranty` puis Entrée, puis `n`, puis `N`, puis `G`, puis `q`.

**Décomposition**

- `/warranty` : cherche vers le bas et surligne toutes les occurrences.
- `n` / `N` : occurrence suivante / précédente.
- `G` : fin du fichier ; `q` : quitte.
- Usage réel : lire un gros journal sans le charger dans un éditeur, et y chercher une heure ou un message.

**Erreur classique**

- Taper `Ctrl+C` pour sortir : `less` l'ignore. C'est `q` qui quitte.
- `cat` sur ce fichier : les 670 lignes défilent d'un coup, et seule la fin reste visible.

</details>

### Ex 52 · P5 · Un passage précis du journal

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche les lignes **4 à 6** de `app.log`, et seulement elles.

**Résultat attendu :**

```text
2026-11-03 08:20:11 ERROR echec de connexion au serveur de mail
2026-11-03 08:20:12 INFO nouvel essai de connexion
2026-11-03 08:20:13 Error connexion au serveur de mail impossible
```

<details><summary>Indice</summary>

Si tu gardes d'abord les 6 premières lignes, combien en garder ensuite, et à quel bout ?

</details>

<details><summary>Solution</summary>

```bash
head -n 6 app.log | tail -n 3
```

**Décomposition**

- `head -n 6` : les lignes 1 à 6.
- `tail -n 3` : les 3 dernières de ces 6, donc 4, 5 et 6.
- Usage réel : `grep -n` (ex 9) donne un numéro de ligne, et cette chaîne montre ce qui s'est passé juste autour.

**Erreur classique**

- `tail -n +4 app.log | head -n 6` : à partir de la ligne 4, six lignes, donc les lignes 4 à 9. Pour « de 4 à 6 », c'est `tail -n +4 app.log | head -n 3`.

</details>

---

## Palier 5 — Dépassement · E. Interroger le système (ex 53 à 56)

Les mêmes outils, appliqués à **ta** machine. Les résultats varient : la fiche donne la forme attendue et une commande pour comparer.

### Ex 53 · P5 · Ta propre fiche de compte

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche **ta** ligne de `/etc/passwd`, et seulement elle, sans taper ton login en clair : utilise la variable qui contient ton nom d'utilisateur. Attention à ne pas attraper une autre ligne qui contiendrait ton login plus loin.

**Résultat attendu :** une seule ligne, de cette forme (uid et description peuvent différer) :

```text
maxime:x:1000:1000:,,,:/home/maxime:/bin/bash
```

Pour comparer : `getent passwd maxime` (hors cours) affiche la même ligne.

<details><summary>Rappel</summary>

**Rappel · début de ligne et variable** (hors cours) — Dans un motif de `grep`, `^` veut dire « en **début** de ligne ». `$USER` est une variable du shell qui contient ton login ; entre guillemets doubles, le shell la remplace par sa valeur avant de lancer la commande.

Exemple d'une autre forme : `grep '^#' /etc/fstab` affiche les lignes de commentaire, celles qui commencent par `#`.

</details>

<details><summary>Indice</summary>

Le login est le 1er champ, suivi de `:`. Comment ancrer le motif en début de ligne, et pourquoi faut-il des guillemets doubles plutôt que des apostrophes ?

</details>

<details><summary>Solution</summary>

```bash
grep "^$USER:" /etc/passwd
```

**Décomposition**

- `"^$USER:"` : le shell remplace `$USER` par `maxime`, et `grep` reçoit `^maxime:` : la ligne doit **commencer** par `maxime:`.
- Le `:` final écarte un login plus long, comme `maxime2`.
- Le 7e champ te dit quel shell s'ouvre quand tu te connectes.

**Erreur classique**

- Des apostrophes, `'^$USER:'` : le shell ne remplace pas la variable, `grep` cherche le texte `$USER` littéral, et ne trouve rien.

</details>

### Ex 54 · P5 · Tes processus en cours

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Compte les processus qui t'appartiennent dans la sortie de `ps -ef`, **sans** compter les commandes `grep` de ta propre ligne de commande.

**Résultat attendu :** un nombre, qui dépend de ce qui tourne (souvent entre 2 et 5 sous WSL : ton shell, `ps` lui-même, et ce que tu as lancé). Pour comparer, enlève la dernière étape de ta chaîne et regarde les lignes.

```text
3
```

<details><summary>Indice</summary>

Quel motif ne garde que les lignes qui **commencent** par ton login suivi d'un espace ? Et comment retirer ensuite les lignes de la recherche elle-même ?

</details>

<details><summary>Solution</summary>

```bash
ps -ef | grep "^$USER " | grep -v grep | wc -l
```

**Décomposition**

- `ps -ef` : tous les processus, le propriétaire en 1re colonne.
- `grep "^$USER "` : les lignes qui commencent par ton login.
- `grep -v grep` : retire les deux `grep` du tube, qui t'appartiennent aussi.
- `wc -l` : le compte.

**Erreur classique**

- Oublier `grep -v grep` : le compte inclut les deux `grep` de la chaîne, qui n'existaient pas avant que tu la lances.

</details>

### Ex 55 · P5 · Ton adresse sur le réseau

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche seulement ton adresse **IPv4** sur le réseau, avec son masque (`/20` par exemple), sans l'adresse locale `127.0.0.1` ni les adresses IPv6.

**Résultat attendu :** une seule ligne de cette forme ; les nombres varient à chaque démarrage de WSL :

```text
172.28.144.5/20
```

Pour comparer : `ip a` affiche tout, la ligne utile est celle qui commence par `inet` sous `eth0`.

<details><summary>Indice</summary>

`inet` est aussi le début de `inet6`. Quel motif écarte IPv6 ? Les lignes utiles commencent par 4 espaces : quel numéro de champ porte l'adresse si l'on découpe à chaque espace ?

</details>

<details><summary>Solution</summary>

```bash
ip a | grep 'inet ' | grep -v 127.0.0.1 | cut -d' ' -f6
```

**Décomposition**

- `grep 'inet '` : avec l'espace, `inet6` ne correspond plus.
- `grep -v 127.0.0.1` : retire l'adresse locale, celle de `lo`.
- `cut -d' ' -f6` : la ligne commence par 4 espaces, donc les champs 1 à 4 sont vides, le 5e est `inet` et le 6e l'adresse.

**Exactitude**

- Le cours filtre `ip a` avec `grep inet`. En réalité, `inet` attrape aussi les lignes `inet6`, d'où l'espace dans le motif.

**Erreur classique**

- `cut -d' ' -f2` en pensant que l'adresse est le 2e mot : avec les espaces de début de ligne, le champ 2 est vide.

</details>

### Ex 56 · P5 · Par où sortent tes paquets

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche seulement l'adresse de ta **passerelle** par défaut, lue dans la table de routage.

**Résultat attendu :** une seule adresse de cette forme ; elle varie selon les machines :

```text
172.28.144.1
```

Pour comparer : `ip r` affiche toute la table ; la passerelle est le 3e mot de la ligne `default`.

<details><summary>Indice</summary>

Quelle ligne de la table de routage commence par `default` ? Et quel mot de cette ligne est l'adresse ?

</details>

<details><summary>Solution</summary>

```bash
ip r | grep default | cut -d' ' -f3
```

**Décomposition**

- `ip r` : la table de routage.
- `grep default` : la route par défaut, `default via 172.28.144.1 dev eth0`.
- `cut -d' ' -f3` : le 3e mot, après `default` et `via`.
- Usage réel : si internet ne répond pas, la première question est « est-ce que je joins ma passerelle ? ».

**Erreur classique**

- Lire l'adresse de la ligne `172.28.144.0/20 dev eth0` : c'est le **réseau** local, pas la passerelle.

</details>

---

## Palier 5 — Dépassement · F. Situations complètes (ex 57 à 60)

Comparer deux listes, faire le point sur plusieurs journaux, analyser un texte.

### Ex 57 · P5 · Qui est venu les deux années ?

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche, triés, les participants présents **à la fois** dans `participants_2025.txt` et dans `participants_2026.txt`.

**Résultat attendu :**

```text
alice
bruno
emma
```

<details><summary>Rappel</summary>

**Rappel · garder les doublons** (hors cours) — `uniq -d` n'affiche que les lignes qui apparaissent **plusieurs fois** de suite, une fois chacune. `uniq -u` fait l'inverse : seulement celles qui n'apparaissent qu'une fois.

Exemple d'une autre forme : `cut -d: -f3 /etc/passwd | sort | uniq -d` repère des uid attribués à deux comptes.

</details>

<details><summary>Indice</summary>

Si tu tries les deux listes ensemble, à quoi reconnaît-on quelqu'un qui était là les deux années ?

</details>

<details><summary>Solution</summary>

```bash
sort participants_2025.txt participants_2026.txt | uniq -d
```

**Décomposition**

- `sort f1 f2` : trie les deux fichiers comme un seul ; un prénom présent dans les deux listes apparaît deux fois de suite.
- `uniq -d` : ne garde que ces prénoms-là.

**Erreur classique**

- `cat participants_2025.txt participants_2026.txt | uniq -d` sans tri : les doublons ne sont pas voisins, et rien ne sort.

</details>

### Ex 58 · P5 · Qui est nouveau cette année ?

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche, triés, les participants de 2026 qui n'étaient **pas** là en 2025.

**Résultat attendu :**

```text
gaelle
hugo
ines
```

<details><summary>Rappel</summary>

**Rappel · une liste de motifs** (hors cours) — `grep -f fichier` prend ses motifs dans un fichier, un par ligne. `-x` exige que le motif corresponde à la ligne **entière**. Combinés avec `-v` : « les lignes qui ne sont égales à aucune ligne du fichier ».

Exemple d'une autre forme : `grep -x -f interdits.txt saisies.txt` affiche les saisies qui figurent dans une liste noire.

</details>

<details><summary>Indice</summary>

Les prénoms de 2025 peuvent servir de **motifs**. Comment inverser la recherche, et pourquoi exiger des lignes entières ?

</details>

<details><summary>Solution</summary>

```bash
grep -v -x -f participants_2025.txt participants_2026.txt | sort
```

**Décomposition**

- `-f participants_2025.txt` : chaque prénom de 2025 devient un motif.
- `-x` : `emma` ne doit correspondre qu'à la ligne `emma`, pas à `emmanuel`.
- `-v` : on garde les lignes de 2026 qui ne correspondent à **aucun** motif.
- `| sort` : pour une liste lisible.

**Erreur classique**

- Inverser les deux fichiers : `grep -v -x -f participants_2026.txt participants_2025.txt` donne les absents de 2026, ceux qui ne sont **pas revenus**. C'est une autre question, utile aussi.

</details>

### Ex 59 · P5 · Combien d'erreurs dans chaque journal ?

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Pour chacun des fichiers `.log` du dossier `logs`, affiche son chemin et son nombre de vraies erreurs (le mot `error` entier, quelle que soit la casse), en une seule commande `find`, triés par nom.

**Résultat attendu :**

```text
logs/db.log:1
logs/web1.log:2
logs/web2.log:0
```

<details><summary>Indice</summary>

Quand l'outil de recherche de texte reçoit **plusieurs** fichiers et compte, qu'affiche-t-il devant chaque nombre ? Comment lui donner tous les fichiers d'un coup (fiche mix-1, ex 48) ?

</details>

<details><summary>Solution</summary>

```bash
find logs -name '*.log' -exec grep -c -i -w error {} + | sort
```

**Décomposition**

- `find logs -name '*.log'` : les trois journaux.
- `-exec grep -c -i -w error {} +` : un seul `grep` reçoit les trois fichiers. Avec plusieurs fichiers, `grep -c` écrit `fichier:nombre`.
- `| sort` : l'ordre de `find` n'est pas trié.
- `web2.log:0` apparaît aussi : un journal sans erreur, c'est une information.

**Erreur classique**

- `-exec grep -c -i -w error {} \;` : un `grep` par fichier, qui n'écrit que le nombre, sans le nom. On obtient `2`, `0`, `1` sans savoir à quoi ils correspondent.

</details>

### Ex 60 · P5 · Les mots qui reviennent le plus

**Dossier :** `~/entrainement/mix-2`

**Consigne :** Affiche les **5 mots** les plus fréquents de `texte.txt`, avec leur nombre d'apparitions, du plus fréquent au moins fréquent.

**Résultat attendu :**

```text
      9 le
      5 serveur
      4 disque
      3 sauvegarde
      2 rapport
```

<details><summary>Rappel</summary>

**Rappel · un mot par ligne** (hors cours) — `grep -o motif` n'affiche pas la ligne entière, mais **chaque morceau** qui correspond au motif, un par ligne. Avec le motif `[a-z]*` (« une suite de lettres minuscules »), chaque mot devient une ligne.

Exemple d'une autre forme : `grep -o '[0-9]*' f` sort chaque nombre de `f` sur sa propre ligne.

</details>

<details><summary>Indice</summary>

Une fois chaque mot sur sa propre ligne, c'est un classement comme à l'ex 22. Quelle option de la recherche découpe le texte en mots ?

</details>

<details><summary>Solution</summary>

```bash
grep -o '[a-z]*' texte.txt | sort | uniq -c | sort -rn | head -n 5
```

**Décomposition**

- `grep -o '[a-z]*'` : chaque suite de lettres sort sur sa propre ligne.
- `sort | uniq -c | sort -rn | head -n 5` : le classement, encore lui.
- Usage réel : la même chaîne trouve les messages d'erreur les plus fréquents d'un journal, les mots-clés d'un document, les commandes que tu tapes le plus (`history`).

**Erreur classique**

- Oublier les apostrophes autour de `[a-z]*` : le shell peut le remplacer par des noms de fichiers du dossier courant avant que `grep` le voie.

</details>

---

## Mémo de la fiche

```text
tail -n +2 f | sort                  → enlever l'en-tête avant de trier ou de compter
cut -d';' -f3 f | grep -c x          → chercher dans une seule colonne
sort -t';' -k3,3 -k6,6nr f           → deux clés, la 2e numérique décroissante
cut | sort | uniq -c | sort -rn | head → le classement : ce qui revient le plus
grep -c ' 404 ' f / grep -w / grep -i → motif délimité, mot entier, sans la casse
cmd > ok 2> err / cmd &>> journal    → séparer les flux / tout ajouter au journal
cmd 2>&1 | grep x / 2>&1 >/dev/null  → erreurs dans le tube / seulement les erreurs
cmd | tee -a f | wc -l               → garder une copie et continuer le tube
sort f > f.tmp && mv f.tmp f         → modifier un fichier sans le vider
tail -f f | grep x                   → suivre un journal en direct, filtré
```

## Je sais faire

- [ ] enlever un en-tête, extraire une colonne, trier sur un ou deux champs, en numérique ou non ;
- [ ] compter et classer les valeurs d'une colonne avec `sort | uniq -c | sort -rn` ;
- [ ] écrire un motif `grep` précis : délimité par des espaces, mot entier, sans la casse ;
- [ ] reconnaître les pièges de `uniq` sans tri, de `sort -u -k`, de `cut` avec plusieurs espaces ;
- [ ] diriger chaque flux où je veux, dans le bon ordre, y compris vers un tube ;
- [ ] produire un fichier de rapport en plusieurs étapes, sans rien écraser par erreur ;
- [ ] suivre un journal en direct et feuilleter un long fichier ;
- [ ] interroger le système (comptes, processus, réseau) avec les mêmes outils.

*Après la fiche, réponds : « suite », « encore », « plus facile », « plus dur », ou « bloqué ex N : ma commande → ce que j'obtiens ».*
