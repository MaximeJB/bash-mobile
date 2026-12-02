# Linux · Flux et filtres — Série 2 (+40 %) : Tubes et affichage

**Notions couvertes :** le tube `|`, `head` et `tail` (`-n N`, `-n +N`, `-f`), `wc -l` en bout de tube, `more`, `less`, `tee` et `tee -a`. En révision : toutes les redirections de la série 1. Hors cours, expliqués quand ils apparaissent : `head -n -N` (ex 21), `tee` vers deux fichiers (ex 22), `yes` (ex 28), `|&` (ex 30).

**Difficulté +40 % :** chaque palier compte pour son niveau (P1 = 1, P2 = 2, P3 = 3, P5 = 4). La répartition normale d'une série 1 à 4 (P1 ×10, P2 ×10, P3 ×8, P5 ×2) fait en moyenne 2,07 ; celle-ci fait 2,90, soit +40 %. Les données et les questions sont nouvelles par rapport à la série 2 normale.

**Paliers :** P1 Échauffement ×8 · P3 Niveau cours ×9 · P5 Dépassement ×13. Un P1 par notion nouvelle, pas de P2. `tail -f` est présenté en P5 (ex 29), parce qu'il demande deux terminaux.

**Durée estimée :** préparation 10 min, exercices 1 h 30 à 1 h 45.

**Vérifié sur :** Ubuntu 24.04 (GNU coreutils 9.4, bash 5.2, util-linux 2.39, less 590), compte non-root `maxime`, système en anglais (`C.UTF-8` et `en_US.UTF-8`) puis en français (`fr_FR.UTF-8`). `more`, `less` et `tail -f` ont été testés dans un terminal simulé, avec un second processus qui écrit dans le fichier suivi.

**Plan :** Mode d'emploi · 0. Préparation · Palier 1 (ex 1 à 8) · Palier 3 (ex 9 à 17) · Palier 5 (ex 18 à 30) · Mémo · Je sais faire

---

## Mode d'emploi

- **Version +40 % :** cette fiche suppose que tu as fait la série 2 normale.
- **Préparation (section 0) :** tu **copies-colles** 4 blocs gris, numérotés Bloc 1 à Bloc 4, dans l'ordre, sans rien modifier.
- **Exercices :** tu **tapes toi-même** tes commandes. Pour chaque exercice :
  1. lis la **Consigne** ;
  2. cherche la commande et lance-la ;
  3. compare avec le **Résultat attendu**. Il montre ce qui doit apparaître à l'écran et dans les fichiers, jamais la commande.
- **Si tu bloques,** ouvre les aides repliées, dans l'ordre :
  1. **Rappel**, quand il existe : la syntaxe d'une notion nouvelle ;
  2. **Indice** : une question qui oriente ;
  3. **Solution** : la commande, son explication morceau par morceau, et l'erreur classique.
- **Exercices de prédiction (18, 19, 20, 23, 24, 28) :** écris d'abord ta prédiction. Le résultat attendu est replié pour ne pas te la souffler.
- **Messages d'erreur :** ils sont donnés en anglais dans le bloc gris, avec la version française juste en dessous. Ton système affiche l'une ou l'autre selon sa langue (bloc 2).
- **Clavier AZERTY :** le tube `|` se tape avec `AltGr+6`.
- **Commande qui ne rend pas la main :** `q` pour quitter `more` et `less` ; `Ctrl+C` pour arrêter `tail -f`, ou une commande qui attend le clavier parce qu'il lui manque un nom de fichier.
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
mkdir -p ~/entrainement/flux/serie-2-plus40 && cd ~/entrainement/flux/serie-2-plus40
pwd
```

Tu dois voir :

```text
/home/maxime/entrainement/flux/serie-2-plus40
```

⚠️ Chaque nouveau terminal démarre dans ton dossier personnel `~`. Refais `cd ~/entrainement/flux/serie-2-plus40` à chaque fois. Si une commande répond `No such file or directory` à propos d'un fichier de données, c'est presque toujours ça.

### 0.4 Bloc 2 — vérifier les outils et le système

Copie-colle ce bloc, puis Entrée :

```bash
for o in head tail tee more less ip; do command -v $o >/dev/null && echo "$o OK" || echo "$o MANQUANT"; done
echo "LANG=$LANG"
ls --version
```

Tu dois voir ceci, suivi de quelques lignes de copyright de `ls --version`, à ignorer :

```text
head OK
tail OK
tee OK
more OK
less OK
ip OK
LANG=C.UTF-8
ls (GNU coreutils) 9.4
```

- **Si un outil est `MANQUANT` :** tape `sudo apt update && sudo apt install -y iproute2 less util-linux`. Ton mot de passe Linux est demandé, et rien ne s'affiche pendant que tu le tapes : c'est normal. `ip` fait partie du paquet `iproute2`, `more` du paquet `util-linux`. `head`, `tail` et `tee` sont toujours présents.
- **Langue :** `LANG=C.UTF-8`, ou une valeur qui commence par `en_`, donne des messages en anglais (cas habituel sous WSL) ; `LANG=fr_FR.UTF-8` donne des messages en français.
- **Version, d'après la 1re ligne de `ls --version` :**
  - `GNU coreutils 9.4` : Ubuntu 24.04, tout est identique à cette fiche ;
  - `GNU coreutils 8.32` : Ubuntu 22.04, identique, sauf qu'en français les messages disent « de ce **type** » au lieu de « de ce **nom** » ;
  - `uutils coreutils` : Ubuntu 26.04 (outils réécrits en Rust). Mêmes commandes et mêmes contenus de fichiers, mais les messages et les alignements peuvent différer. Je n'ai pas pu tester cette version.

### 0.5 Bloc 3 — créer les fichiers de données

Ce bloc est long : vérifie que ta sélection va jusqu'au **dernier** `EOF`. Copie-colle-le, puis Entrée.

```bash
cd ~/entrainement/flux/serie-2-plus40
cat > capteurs.log << 'EOF'
06:00 serre1 temp 14
06:30 serre2 temp 16
07:00 serre1 humid 80
07:30 serre3 temp 15
08:00 serre2 humid 75
08:30 serre1 temp 17
09:00 serre3 humid 70
09:30 serre2 temp 19
10:00 serre1 humid 68
10:30 serre3 temp 21
11:00 serre2 humid 65
11:30 serre1 temp 23
EOF
cat > inscrits_lundi.txt << 'EOF'
nom;cours;niveau
alves;yoga;debutant
bernard;danse;moyen
costa;yoga;avance
duval;piano;debutant
evrard;danse;debutant
EOF
cat > inscrits_mardi.txt << 'EOF'
nom;cours;niveau
faure;piano;moyen
garcia;yoga;debutant
hamon;danse;avance
ibrahim;piano;debutant
EOF
mkdir -p rapports
cat > rapports/jan.txt << 'EOF'
janvier : 3 pannes
EOF
cat > rapports/fev.txt << 'EOF'
fevrier : 1 panne
EOF
cat > rapports/mar.txt << 'EOF'
mars : 0 panne
EOF
cat > rapports/avr.txt << 'EOF'
avril : 2 pannes
EOF
cat > rapports/mai.txt << 'EOF'
mai : 4 pannes
EOF
```

Tu dois voir : le terminal réaffiche les lignes collées (parfois avec `> ` devant), puis l'invite revient, **sans aucun message**. C'est normal : ce bloc crée des fichiers, il n'affiche rien.

Ce que contiennent ces fichiers :

- `capteurs.log` : les mesures de trois serres, **12 lignes** dans l'ordre chronologique, « heure serre mesure valeur » séparés par des espaces ;
- `inscrits_lundi.txt` : les inscrits d'un atelier le lundi, une **ligne d'en-tête** puis 5 inscrits, champs `nom;cours;niveau` séparés par `;` ;
- `inscrits_mardi.txt` : même format, une ligne d'en-tête puis 4 inscrits ;
- `rapports/` : un dossier de 5 rapports mensuels (`jan.txt`, `fev.txt`, `mar.txt`, `avr.txt`, `mai.txt`), une ligne chacun.

Ne crée jamais ces fichiers avec un éditeur Windows (Bloc-notes, VS Code côté Windows) : il ajoute des fins de ligne Windows (CRLF) qui faussent les comptages.

Ces noms ne doivent **pas** exister, ils servent à provoquer des erreurs : `fantome.txt`, `absent.txt` et `rapports/juin.txt`.

### 0.6 Bloc 4 — vérifier que tout est en place

Copie-colle ce bloc, puis Entrée :

```bash
ls -l
ls -l rapports
ls -l /usr/share/common-licenses/Apache-2.0
```

Tu dois voir ceci. La date et l'heure seront différentes chez toi, et les droits peuvent s'afficher `-rw-rw-r--` au lieu de `-rw-r--r--` :

```text
total 16
-rw-r--r-- 1 maxime maxime  257 Nov  4 16:25 capteurs.log
-rw-r--r-- 1 maxime maxime  118 Nov  4 16:25 inscrits_lundi.txt
-rw-r--r-- 1 maxime maxime   98 Nov  4 16:25 inscrits_mardi.txt
drwxr-xr-x 2 maxime maxime 4096 Nov  4 16:25 rapports
total 20
-rw-r--r-- 1 maxime maxime 17 Nov  4 16:25 avr.txt
-rw-r--r-- 1 maxime maxime 18 Nov  4 16:25 fev.txt
-rw-r--r-- 1 maxime maxime 19 Nov  4 16:25 jan.txt
-rw-r--r-- 1 maxime maxime 15 Nov  4 16:25 mai.txt
-rw-r--r-- 1 maxime maxime 15 Nov  4 16:25 mar.txt
-rw-r--r-- 1 root root 11358 Jan 30  2025 /usr/share/common-licenses/Apache-2.0
```

- Ce qui compte, ce sont les **tailles** : `257`, `118` et `98` dans le dossier de la série ; `17`, `18`, `19`, `15` et `15` dans `rapports`.
- Une taille différente veut dire que le collage a été abîmé ou fait depuis Windows : recolle le bloc 3, il réécrit les fichiers.
- La dernière ligne est le texte de la licence Apache, livré avec Ubuntu (202 lignes). Il sert pour `more` et `less`. Sa date et sa taille peuvent varier d'une version d'Ubuntu à l'autre, mais la ligne doit exister.
- Si un fichier de données est abîmé pendant la série, recolle simplement le bloc 3, puis Entrée.

---

## Palier 1 — Échauffement (ex 1 à 8)

Une notion nouvelle par exercice, une seule commande à trouver. Sa syntaxe est dans le **Rappel** replié de l'exercice : ne l'ouvre que si tu en as besoin.

### Ex 1 · P1 · le tube `|`

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** Combien de lignes affiche `ls -l rapports` ? Obtiens ce nombre sans créer aucun fichier, avec une seule ligne de commande. Pourquoi n'est-ce pas le nombre de rapports ?

**Résultat attendu :**

```text
6
```

<details><summary>Rappel</summary>

**Rappel · le tube `|`** — `cmd1 | cmd2` : la sortie (flux 1) de `cmd1` devient l'entrée (flux 0) de `cmd2`, sans fichier intermédiaire. `cmd2` doit être un **filtre**, c'est-à-dire une commande qui lit son entrée standard (`wc`, `head`, `tail`, `cat`, `less`).

Exemple d'une autre forme : `echo bonjour | wc -c` affiche `8`.

</details>

<details><summary>Indice</summary>

Une commande produit les lignes, une autre les compte : comment brancher la sortie de la première sur l'entrée de la seconde ?

</details>

<details><summary>Solution</summary>

```bash
ls -l rapports | wc -l
```

**Décomposition**

- `ls -l rapports` : la liste détaillée, sur le flux 1.
- `|` : ce flux part dans le tube au lieu de l'écran.
- `wc -l` : lit le tube et compte ses lignes. Le nombre arrive seul, puisque `wc` ne reçoit aucun nom de fichier.
- `6` et non `5` : `ls -l` commence par une ligne `total 20`, qui n'est pas un fichier.

**Erreur classique**

- `ls -l rapports | wc -l rapports` : `wc` reçoit un nom, ignore le tube et essaie de lire le dossier. Il affiche `wc: rapports: Is a directory`, puis `0 rapports`.
  En français : `wc: rapports: est un dossier`

</details>

### Ex 2 · P1 · `head -n`

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** Affiche les 3 premières mesures de `capteurs.log`.

**Résultat attendu :**

```text
06:00 serre1 temp 14
06:30 serre2 temp 16
07:00 serre1 humid 80
```

<details><summary>Rappel</summary>

**Rappel · `head`** — `head f` affiche le **début** de `f` : les 10 premières lignes par défaut. `head -n N f` en affiche N.

Exemple d'une autre forme : `head -n 1 f` affiche seulement la 1re ligne de `f`.

</details>

<details><summary>Indice</summary>

Quelle commande montre le début d'un fichier, et quelle option choisit le nombre de lignes ?

</details>

<details><summary>Solution</summary>

```bash
head -n 3 capteurs.log
```

**Décomposition**

- `head` : le début du fichier.
- `-n 3` : 3 lignes au lieu de 10.

**Erreur classique**

- `head` sans nom de fichier : il attend le clavier. Sors avec `Ctrl+C`.

</details>

### Ex 3 · P1 · `tail -n`

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** Affiche les 2 dernières mesures de `capteurs.log`.

**Résultat attendu :**

```text
11:00 serre2 humid 65
11:30 serre1 temp 23
```

<details><summary>Rappel</summary>

**Rappel · `tail`** — `tail f` affiche la **fin** de `f` : les 10 dernières lignes par défaut. Il accepte la même option `-n N` que `head`.

</details>

<details><summary>Indice</summary>

`head` montre le début ; quelle commande montre la fin ?

</details>

<details><summary>Solution</summary>

```bash
tail -n 2 capteurs.log
```

**Décomposition**

- `tail` : la fin du fichier.
- `-n 2` : les 2 dernières lignes.

**Erreur classique**

- `head -n 2 capteurs.log` : les 2 **premières** mesures (`06:00` et `06:30`).

</details>

### Ex 4 · P1 · `tail -n +N`

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** Affiche `inscrits_lundi.txt` **sans sa ligne d'en-tête** : tous les inscrits, rien d'autre.

**Résultat attendu :**

```text
alves;yoga;debutant
bernard;danse;moyen
costa;yoga;avance
duval;piano;debutant
evrard;danse;debutant
```

<details><summary>Rappel</summary>

**Rappel · `tail -n +N`** — avec un `+` devant le nombre, `tail` affiche **à partir de** la ligne N jusqu'à la fin, au lieu des N dernières lignes.

Lecture : `-n 3` = les 3 dernières lignes ; `-n +3` = de la 3e ligne à la dernière.

</details>

<details><summary>Indice</summary>

L'en-tête est la ligne 1. À partir de quelle ligne faut-il afficher ?

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 inscrits_lundi.txt
```

**Décomposition**

- `-n +2` : de la ligne 2 jusqu'à la fin. Le fichier fait 6 lignes, il en reste 5 : tous les inscrits.
- C'est **la** méthode pour retirer une ligne d'en-tête, quelle que soit la longueur du fichier.

**Erreurs classiques**

- `tail -n 2` (sans `+`) : seulement les 2 derniers inscrits.
- Le `+` mal placé, `tail -n 2+ inscrits_lundi.txt` : `tail: invalid number of lines: ‘2+’`
  En français : `tail: nombre de lignes incorrect: «2+»`

</details>

### Ex 5 · P1 · `more`

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** La licence `/usr/share/common-licenses/Apache-2.0` fait 202 lignes. Lis-la page par page avec `more` : avance de deux pages, puis quitte avant la fin.

**Résultat attendu :**

- Le haut du texte s'affiche, avec `Apache License` et `Version 2.0, January 2004`.
- En bas de l'écran, une ligne de la forme `--More--(12%)`, en français `--Plus--(12%)`. Le pourcentage dépend de la hauteur de ta fenêtre et augmente à chaque page.
- Après avoir quitté, l'invite revient.

<details><summary>Rappel</summary>

**Rappel · `more`** — `more f` affiche `f` page par page, en avançant seulement. `Espace` : page suivante ; `Entrée` : ligne suivante ; `q` : quitter.

</details>

<details><summary>Indice</summary>

Le chemin complet se donne comme n'importe quel nom de fichier. Pour éviter les fautes de frappe, tape le début (`/usr/share/com`), puis appuie sur `Tab` : que fait le terminal ?

</details>

<details><summary>Solution</summary>

```bash
more /usr/share/common-licenses/Apache-2.0
```

Puis `Espace`, `Espace`, et `q`.

**Décomposition**

- `more` remplit l'écran, puis attend une touche.
- `Espace` affiche la page suivante ; le pourcentage indique où tu en es dans le fichier.
- `q` quitte immédiatement.

**Erreur classique**

- Essayer `more` sur un petit fichier comme `capteurs.log` : il tient dans l'écran, donc `more` l'affiche d'un coup et rend la main, sans ligne `--More--`. Ce n'est pas une panne.

</details>

### Ex 6 · P1 · `less`

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** Ouvre la même licence avec `less`. Cherche le mot `patent` (en minuscules), passe à l'occurrence suivante, va à la **fin** du texte, puis quitte.

**Résultat attendu :**

- Après la recherche, l'affichage se place sur la première ligne qui contient le mot, avec le mot en surbrillance. Elle commence (après quelques espaces) par `(except as stated in this section) patent license`.
- L'occurrence suivante est 2 lignes plus bas, sur la ligne qui commence par `where such license applies only to those patent claims`.
- À la fin du texte, `(END)` apparaît en bas de l'écran.
- `less` n'est pas traduit : un mot absent donne `Pattern not found  (press RETURN)`, même en français.

<details><summary>Rappel</summary>

**Rappel · `less`** — `less f` : lecture avec navigation libre. Flèches `↑` `↓` ; `Espace` (page suivante) ; `b` (page précédente) ; `g` (début) ; `G` (fin) ; `/mot` puis Entrée (chercher) ; `n` (occurrence suivante) ; `q` (quitter).

</details>

<details><summary>Indice</summary>

Dans `less`, par quel caractère commence une recherche ? Et quelle touche, en majuscule, mène à la fin ?

</details>

<details><summary>Solution</summary>

```bash
less /usr/share/common-licenses/Apache-2.0
```

Puis tape `/patent` et Entrée, puis `n`, puis `G`, puis `q`.

**Décomposition**

- `/patent` + Entrée : cherche le mot vers le bas et s'y place.
- `n` : occurrence suivante.
- `G` : la fin du texte ; `q` : quitter.
- Contrairement à `more`, `less` permet de remonter (`b`, `↑`) et de chercher.

**Erreur classique**

- Chercher `Patent` avec une majuscule : la recherche est sensible à la casse, et ce mot n'apparaît qu'une fois, bien plus loin dans le texte.

</details>

### Ex 7 · P1 · `tee`

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** En **une seule ligne de commande**, affiche les 4 premières mesures de `capteurs.log` à l'écran **et** enregistre-les dans `matin.txt`.

**Résultat attendu :**

- À l'écran :

```text
06:00 serre1 temp 14
06:30 serre2 temp 16
07:00 serre1 humid 80
07:30 serre3 temp 15
```

- Contenu de `matin.txt` : les mêmes 4 lignes.

<details><summary>Rappel</summary>

**Rappel · `tee`** — `tee f` est un filtre en forme de T : ce qu'il reçoit sur son entrée, il l'écrit dans le fichier `f` (écrasé) **et** le renvoie sur sa sortie, vers l'écran ou la commande suivante. Il se place donc après un tube.

</details>

<details><summary>Indice</summary>

Produis d'abord les 4 lignes, puis fais-les passer par la commande en forme de T : avec quel opérateur entre les deux ?

</details>

<details><summary>Solution</summary>

```bash
head -n 4 capteurs.log | tee matin.txt
cat matin.txt
```

**Décomposition**

- `head -n 4 capteurs.log` : les 4 premières mesures.
- `| tee matin.txt` : `tee` les écrit dans `matin.txt` et les recopie sur sa sortie, donc à l'écran.

**Erreur classique**

- `head -n 4 capteurs.log > matin.txt` : le fichier est rempli, mais rien ne s'affiche.

</details>

### Ex 8 · P1 · `tee -a`

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** Ajoute à la fin de `matin.txt` (ex 7) les 2 dernières mesures, en les voyant aussi à l'écran. Affiche ensuite le fichier.

**Résultat attendu :**

- À l'écran, pendant l'ajout :

```text
11:00 serre2 humid 65
11:30 serre1 temp 23
```

- Contenu de `matin.txt` :

```text
06:00 serre1 temp 14
06:30 serre2 temp 16
07:00 serre1 humid 80
07:30 serre3 temp 15
11:00 serre2 humid 65
11:30 serre1 temp 23
```

<details><summary>Rappel</summary>

**Rappel · `tee -a`** — `tee -a f` ajoute à la fin de `f` au lieu de l'écraser (*append*). C'est à `tee` ce que `>>` est à `>`.

</details>

<details><summary>Indice</summary>

Même construction qu'à l'ex 7 : quelle option empêche `tee` d'effacer le fichier ?

</details>

<details><summary>Solution</summary>

```bash
tail -n 2 capteurs.log | tee -a matin.txt
cat matin.txt
```

**Décomposition**

- `tail -n 2 capteurs.log` : les 2 dernières mesures.
- `| tee -a matin.txt` : `tee` les ajoute à la fin de `matin.txt` et les affiche.

**Erreurs classiques**

- `tee` sans `-a` : `matin.txt` ne contient plus que les 2 dernières mesures.
- Les 2 lignes apparaissent deux fois dans le fichier : tu as lancé la commande deux fois. Relance l'ex 7 (il recrée le fichier), puis celui-ci une seule fois.

</details>

---

## Palier 3 — Niveau cours (ex 9 à 17)

Trois à cinq commandes à enchaîner, avec les tubes, `head`, `tail`, `tee` et les redirections de la série 1, par difficulté croissante. Pas de rappel : si tu as oublié une syntaxe, rouvre le rappel de l'exercice du palier 1 qui l'a introduite, ou regarde le mémo en fin de fiche.

### Ex 9 · P3 · une mesure précise

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** En une seule ligne, affiche la **7e mesure** de `capteurs.log` et enregistre-la en même temps dans `septieme.txt`.

**Résultat attendu :**

- À l'écran :

```text
09:00 serre3 humid 70
```

- Contenu de `septieme.txt` : la même ligne.

<details><summary>Indice</summary>

Si tu gardes les 7 premières lignes, où se trouve la 7e dans ce morceau ? Et quelle commande affiche en enregistrant ?

</details>

<details><summary>Solution</summary>

```bash
head -n 7 capteurs.log | tail -n 1 | tee septieme.txt
```

**Décomposition**

- `head -n 7 capteurs.log` : les lignes 1 à 7.
- `| tail -n 1` : la dernière de ces 7 lignes, donc la 7e du fichier.
- `| tee septieme.txt` : l'enregistre et l'affiche.
- Recette à retenir : la ligne N, c'est `head -n N` puis `tail -n 1`.

**Erreur classique**

- Mettre le nom du fichier à la fin : `head -n 7 | tail -n 1 capteurs.log`. `tail` lit le fichier et affiche sa dernière ligne, pendant que `head`, sans fichier, attend le clavier : le terminal semble bloqué. Sors avec `Ctrl+C`.

</details>

### Ex 10 · P3 · tout enregistrer, n'afficher qu'un peu

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** En une seule ligne, enregistre la liste **complète** des rapports dans `liste_rapports.txt`, mais n'affiche à l'écran que les 2 premiers noms. Vérifie ensuite le nombre de lignes du fichier (le nombre seul).

**Résultat attendu :**

- À l'écran :

```text
avr.txt
fev.txt
```

- La vérification affiche :

```text
5
```

<details><summary>Indice</summary>

La copie complète doit être prise **avant** que la liste soit raccourcie. Où placer `tee` dans le tube ?

</details>

<details><summary>Solution</summary>

```bash
ls rapports | tee liste_rapports.txt | head -n 2
wc -l < liste_rapports.txt
```

**Décomposition**

- `ls rapports` : les 5 noms, par ordre alphabétique (`avr`, `fev`, `jan`, `mai`, `mar`), un par ligne puisqu'ils partent dans un tube.
- `| tee liste_rapports.txt` : copie des 5 noms, qui continuent dans le tube.
- `| head -n 2` : seuls les 2 premiers arrivent à l'écran.

**Erreur classique**

- `ls rapports | head -n 2 | tee liste_rapports.txt` : l'écran est le même, mais le fichier ne contient que 2 noms. `wc -l` affiche `2`.

</details>

### Ex 11 · P3 · compter sans la ligne `total`

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** À partir de `ls -l rapports`, compte les **fichiers** du dossier, sans compter la ligne `total` (ex 1). Seul le nombre doit s'afficher.

**Résultat attendu :**

```text
5
```

<details><summary>Indice</summary>

La ligne `total` est toujours la 1re de `ls -l`. Comment l'enlever avant de compter ?

</details>

<details><summary>Solution</summary>

```bash
ls -l rapports | tail -n +2 | wc -l
```

**Décomposition**

- `ls -l rapports` : 6 lignes, dont la ligne `total`.
- `| tail -n +2` : à partir de la 2e ligne, donc sans `total`.
- `| wc -l` : `5`.

**Erreur classique**

- `ls -l rapports | wc -l | tail -n +2` : `wc -l` produit une seule ligne (`6`), et `tail -n +2` l'enlève. Rien ne s'affiche.

</details>

### Ex 12 · P3 · un bilan des mesures

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** Crée `bilan.txt` contenant, dans l'ordre : la ligne `== debut ==`, les 2 premières mesures, la ligne `== fin ==`, puis les 2 dernières mesures. Rien ne doit s'afficher pendant la création. Affiche ensuite le nombre de lignes du bilan (le nombre seul), puis le bilan.

**Résultat attendu :** l'affichage final est :

```text
6
== debut ==
06:00 serre1 temp 14
06:30 serre2 temp 16
== fin ==
11:00 serre2 humid 65
11:30 serre1 temp 23
```

<details><summary>Indice</summary>

Quatre commandes écrivent dans le même fichier : laquelle doit être la seule à écraser ?

</details>

<details><summary>Solution</summary>

```bash
echo "== debut ==" > bilan.txt
head -n 2 capteurs.log >> bilan.txt
echo "== fin ==" >> bilan.txt
tail -n 2 capteurs.log >> bilan.txt
wc -l < bilan.txt
cat bilan.txt
```

**Décomposition**

- `echo "== debut ==" > bilan.txt` : crée le bilan (et le vide si tu relances l'exercice).
- `head -n 2 capteurs.log >> bilan.txt` et `tail -n 2 capteurs.log >> bilan.txt` : ajoutent le début et la fin des mesures.
- `wc -l < bilan.txt` : le nombre seul.

**Erreur classique**

- Un `>` à la place d'un `>>` : les lignes déjà écrites disparaissent.

</details>

### Ex 13 · P3 · deux fichiers, deux en-têtes

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** Combien d'inscrits au total, lundi et mardi réunis, **sans compter les deux lignes d'en-tête** ? Réunis d'abord les inscrits des deux jours dans `tous_inscrits.txt`, puis affiche le nombre seul.

**Résultat attendu :**

- L'affichage final est :

```text
9
```

- `tous_inscrits.txt` contient les 9 inscrits, de `alves;yoga;debutant` à `ibrahim;piano;debutant`, sans aucune ligne `nom;cours;niveau`.

<details><summary>Indice</summary>

Chaque fichier a son propre en-tête en ligne 1 : faut-il le retirer une fois pour l'ensemble, ou une fois par fichier ?

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 inscrits_lundi.txt > tous_inscrits.txt
tail -n +2 inscrits_mardi.txt >> tous_inscrits.txt
wc -l < tous_inscrits.txt
```

**Décomposition**

- `tail -n +2 inscrits_lundi.txt > tous_inscrits.txt` : les 5 inscrits du lundi, sans l'en-tête.
- `tail -n +2 inscrits_mardi.txt >> tous_inscrits.txt` : ajoute les 4 du mardi, sans l'en-tête.
- `wc -l < tous_inscrits.txt` : `9`.

**Erreur classique**

- Réunir puis retirer l'en-tête : `cat inscrits_lundi.txt inscrits_mardi.txt | tail -n +2 | wc -l` affiche `10`. `tail -n +2` n'enlève que la 1re ligne de l'ensemble ; l'en-tête du mardi reste au milieu et est compté.

</details>

### Ex 14 · P3 · un extrait compté

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** En une seule ligne : enregistre les mesures **4 à 8** de `capteurs.log` dans `extrait.txt`, et n'affiche à l'écran que leur nombre.

**Résultat attendu :**

- À l'écran :

```text
5
```

- Contenu de `extrait.txt` :

```text
07:30 serre3 temp 15
08:00 serre2 humid 75
08:30 serre1 temp 17
09:00 serre3 humid 70
09:30 serre2 temp 19
```

<details><summary>Indice</summary>

Combien de lignes vont de la 4e à la 8e incluse ? Garde d'abord tout jusqu'à la 8e, puis la fin de ce morceau. La copie se prend avant le comptage.

</details>

<details><summary>Solution</summary>

```bash
head -n 8 capteurs.log | tail -n 5 | tee extrait.txt | wc -l
```

**Décomposition**

- `head -n 8 capteurs.log` : les lignes 1 à 8.
- `| tail -n 5` : les 5 dernières de ce morceau, donc les lignes 4 à 8.
- `| tee extrait.txt` : copie dans le fichier, et laisse passer vers la suite.
- `| wc -l` : seul le nombre arrive à l'écran, puisque la sortie de `tee` part dans le tube.

**Erreur classique**

- `tail -n 4` : de la ligne 4 à la ligne 8, il y a **5** lignes, pas 4. Avec 4, l'extrait commence à la ligne 5.

</details>

### Ex 15 · P3 · la jonction de deux fichiers

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** Mets `inscrits_lundi.txt` et `inscrits_mardi.txt` bout à bout, et affiche les lignes **5 à 8** de l'ensemble.

**Résultat attendu :**

```text
duval;piano;debutant
evrard;danse;debutant
nom;cours;niveau
faure;piano;moyen
```

L'en-tête du mardi se retrouve au milieu.

<details><summary>Indice</summary>

D'abord l'ensemble, puis la méthode de l'ex 14 pour un morceau du milieu : combien de lignes de la 5e à la 8e ?

</details>

<details><summary>Solution</summary>

```bash
cat inscrits_lundi.txt inscrits_mardi.txt | head -n 8 | tail -n 4
```

**Décomposition**

- `cat inscrits_lundi.txt inscrits_mardi.txt` : 6 + 5 = 11 lignes à la suite.
- `| head -n 8` : les lignes 1 à 8.
- `| tail -n 4` : les lignes 5, 6, 7 et 8.
- La ligne 7 est l'en-tête du mardi : quand on concatène des fichiers à en-tête, il faut retirer les en-têtes avant (ex 13).

**Erreur classique**

- `head -n 8 inscrits_lundi.txt inscrits_mardi.txt | tail -n 4` : affiche les 4 derniers inscrits du mardi (de `faure` à `ibrahim`). Avec plusieurs fichiers, `head` traite **chaque fichier séparément** et ajoute des titres (ex 23) ; `tail -n 4` ne garde alors que la fin du mardi. Ce n'est plus la jonction.

</details>

### Ex 16 · P3 · inventaire avec erreurs à part

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** Crée d'abord `inventaire.txt` avec la ligne `== inventaire ==`. Puis, en **une seule ligne**, vérifie avec `ls` si `rapports/jan.txt`, `rapports/juin.txt` et `rapports/mai.txt` existent :

- les erreurs vont dans `erreurs_ls.txt` ;
- les noms trouvés sont **ajoutés** à `inventaire.txt` ;
- seul le nombre de fichiers trouvés s'affiche.

**Résultat attendu :**

- À l'écran :

```text
2
```

- Contenu de `inventaire.txt` :

```text
== inventaire ==
rapports/jan.txt
rapports/mai.txt
```

- Contenu de `erreurs_ls.txt` :

```text
ls: cannot access 'rapports/juin.txt': No such file or directory
```

En français : `ls: impossible d'accéder à 'rapports/juin.txt': Aucun fichier ou dossier de ce nom`

<details><summary>Indice</summary>

Sur la ligne du `ls`, chaque flux a sa destination : les erreurs vers un fichier **avant** le tube ; la sortie vers une copie ajoutée, puis vers le comptage. Quelle option de `tee` n'efface pas le titre ?

</details>

<details><summary>Solution</summary>

```bash
echo "== inventaire ==" > inventaire.txt
ls rapports/jan.txt rapports/juin.txt rapports/mai.txt 2> erreurs_ls.txt | tee -a inventaire.txt | wc -l
cat inventaire.txt
cat erreurs_ls.txt
```

**Décomposition**

- `echo "== inventaire ==" > inventaire.txt` : crée le fichier avec son titre.
- `2> erreurs_ls.txt` : les erreurs de `ls` vont dans un fichier. Placée **avant** le tube, la redirection porte sur `ls`.
- `| tee -a inventaire.txt` : les noms trouvés sont ajoutés sous le titre, et continuent dans le tube.
- `| wc -l` : `2`.

**Erreur classique**

- `tee` sans `-a` : le titre `== inventaire ==` est effacé.

</details>

### Ex 17 · P3 · deux fichiers produits par la même ligne

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** En une seule ligne, **sans rien afficher** : enregistre tous les inscrits du lundi, sans l'en-tête, dans `lundi_sans_entete.txt`, et seulement les 2 derniers inscrits dans `derniers.txt`. Vérifie ensuite, avec un seul `wc -l`, le nombre de lignes des deux fichiers.

**Résultat attendu :**

- Pendant la ligne de commande : rien à l'écran.
- La vérification affiche :

```text
  5 lundi_sans_entete.txt
  2 derniers.txt
  7 total
```

- Contenu de `derniers.txt` :

```text
duval;piano;debutant
evrard;danse;debutant
```

<details><summary>Indice</summary>

`tee` prélève une copie au milieu du tube ; ce qui continue peut encore être raccourci. Comment envoyer le bout du tube dans un fichier au lieu de l'écran ?

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 inscrits_lundi.txt | tee lundi_sans_entete.txt | tail -n 2 > derniers.txt
wc -l lundi_sans_entete.txt derniers.txt
```

**Décomposition**

- `tail -n +2 inscrits_lundi.txt` : les 5 inscrits.
- `| tee lundi_sans_entete.txt` : copie intermédiaire des 5 inscrits.
- `| tail -n 2` : les 2 derniers.
- `> derniers.txt` : le résultat final va dans un fichier, donc rien ne s'affiche.

**Erreur classique**

- Oublier `> derniers.txt` : les 2 inscrits s'affichent à l'écran, et `derniers.txt` n'existe pas.

</details>

---

## Palier 5 — Dépassement (ex 18 à 30)

Un peu au-dessus du cours : ce qui passe réellement dans un tube, et quatre outils hors cours.

### Ex 18 · P5 · les erreurs et le tube (prédiction)

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** `fantome.txt` n'existe pas. Écris ta prédiction pour chacune de ces deux commandes : qu'affichent-elles ? Lance-les ensuite.

```bash
ls rapports/jan.txt fantome.txt | wc -l
ls rapports/jan.txt fantome.txt 2>&1 | wc -l
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

1re commande :

```text
ls: cannot access 'fantome.txt': No such file or directory
1
```

En français : `ls: impossible d'accéder à 'fantome.txt': Aucun fichier ou dossier de ce nom`, puis `1`.

2e commande :

```text
2
```

</details>

<details><summary>Indice</summary>

Un tube ne transporte qu'un seul flux : lequel ? Et dans la 2e commande, où `2>&1` envoie-t-il les erreurs de `ls` ?

</details>

<details><summary>Solution</summary>

```bash
ls rapports/jan.txt fantome.txt | wc -l
ls rapports/jan.txt fantome.txt 2>&1 | wc -l
```

**Décomposition**

- 1re commande : seul `rapports/jan.txt` (flux 1) entre dans le tube, et `wc` compte `1`. L'erreur (flux 2) ne passe pas dans le tube : elle s'affiche directement.
- 2e commande : `2>&1` envoie le flux 2 de `ls` là où va son flux 1, c'est-à-dire **dans le tube**. `wc` reçoit le nom et le message : `2`.

**Exactitude**

- Le cours dit : « les erreurs ne passent pas dans le tube ». En réalité : c'est vrai par défaut, mais `2>&1` placé avant le `|` les y fait entrer.

**Erreur classique**

- Prédire `2` pour la 1re commande : les deux lignes s'affichent bien, mais une seule a traversé le tube.

</details>

### Ex 19 · P5 · où placer `2>` (prédiction)

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** `absent.txt` n'existe pas. Les deux commandes veulent compter les fichiers trouvés sans afficher d'erreur. Écris ta prédiction : laquelle y arrive ? Lance-les.

```bash
ls rapports/fev.txt absent.txt | wc -l 2> /dev/null
ls rapports/fev.txt absent.txt 2> /dev/null | wc -l
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

1re commande :

```text
ls: cannot access 'absent.txt': No such file or directory
1
```

En français : `ls: impossible d'accéder à 'absent.txt': Aucun fichier ou dossier de ce nom`, puis `1`.

2e commande :

```text
1
```

</details>

<details><summary>Indice</summary>

Une redirection s'applique à la commande à côté de laquelle elle est écrite. Laquelle des deux commandes produit l'erreur ?

</details>

<details><summary>Solution</summary>

```bash
ls rapports/fev.txt absent.txt | wc -l 2> /dev/null
ls rapports/fev.txt absent.txt 2> /dev/null | wc -l
```

**Décomposition**

- Dans la 1re, `2> /dev/null` est écrit après `wc` : il jette les erreurs de `wc`, qui n'en produit aucune. L'erreur de `ls` s'affiche.
- Dans la 2e, il est écrit avant le `|` : il porte sur `ls`, qui produit l'erreur. Seul le nombre s'affiche.

**Erreur classique**

- Croire qu'une redirection en fin de ligne s'applique à toute la ligne. Chaque commande d'un tube a ses propres redirections.

</details>

### Ex 20 · P5 · le nom de fichier qui court-circuite le tube (prédiction)

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** Cette commande veut afficher les 2 premiers inscrits du mardi, sans l'en-tête. Écris ta prédiction : qu'affiche-t-elle vraiment ? Lance-la, puis corrige-la.

```bash
tail -n +2 inscrits_mardi.txt | head -n 2 inscrits_mardi.txt
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

La commande donnée affiche l'en-tête :

```text
nom;cours;niveau
faure;piano;moyen
```

La commande corrigée affiche :

```text
faure;piano;moyen
garcia;yoga;debutant
```

</details>

<details><summary>Indice</summary>

`head` reçoit deux sources possibles : le tube, et un nom de fichier. Laquelle lit-il ?

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 inscrits_mardi.txt | head -n 2
```

**Décomposition**

- Quand une commande reçoit un **nom de fichier**, elle lit ce fichier et **ignore** son entrée standard, donc le tube.
- Dans la commande donnée, `head` relit tout `inscrits_mardi.txt`, en-tête compris.
- Corrigée, `head` ne reçoit aucun nom : il lit le tube, qui ne contient plus l'en-tête.

**Exactitude**

- Le corrigé du TP du cours, question 5, contient ce piège : la commande placée après le tube reçoit aussi le nom du fichier, donc le tube est ignoré et l'en-tête n'est pas retiré.

**Erreur classique**

- Croire que le tube alimente toujours la commande suivante. Il ne sert que si cette commande ne reçoit **aucun** nom de fichier.

</details>

### Ex 21 · P5 · tout sauf la fin

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** Affiche toutes les mesures de `capteurs.log` **sauf les 3 dernières**, sans compter toi-même les lignes du fichier.

**Résultat attendu :**

```text
06:00 serre1 temp 14
06:30 serre2 temp 16
07:00 serre1 humid 80
07:30 serre3 temp 15
08:00 serre2 humid 75
08:30 serre1 temp 17
09:00 serre3 humid 70
09:30 serre2 temp 19
10:00 serre1 humid 68
```

<details><summary>Rappel</summary>

**Rappel · `head -n -N` (hors cours)** — avec un `-` devant le nombre, `head` affiche tout le fichier **sauf** les N dernières lignes. C'est le symétrique de `tail -n +N`, qui affiche tout à partir de la ligne N.

</details>

<details><summary>Indice</summary>

`tail` a une forme « à partir de » avec un `+`. Quel signe, avec `head`, retire des lignes à la fin ?

</details>

<details><summary>Solution</summary>

```bash
head -n -3 capteurs.log
```

**Décomposition**

- `head -n -3` : tout sauf les 3 dernières lignes, quelle que soit la longueur du fichier (ici 9 lignes sur 12).

**Exactitude**

- Le corrigé du TP du cours, question 4, solution 1, utilise `head -n -1` pour retirer un en-tête **trié en dernier**. C'est fragile : si l'ordre change, l'en-tête n'est plus en dernier, et c'est une vraie ligne qui disparaît. Pour un en-tête, `tail -n +2` au début marche dans tous les cas.

**Erreur classique**

- `head -n 3` : les 3 **premières** lignes. Le signe `-` change tout.

</details>

### Ex 22 · P5 · deux copies en une fois

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** En une seule ligne, affiche les 3 premières mesures **et** enregistre-les à la fois dans `copie1.txt` et dans `copie2.txt`, avec un seul `tee`. Vérifie avec un seul `wc -l`.

**Résultat attendu :**

- À l'écran :

```text
06:00 serre1 temp 14
06:30 serre2 temp 16
07:00 serre1 humid 80
```

- La vérification affiche :

```text
  3 copie1.txt
  3 copie2.txt
  6 total
```

<details><summary>Rappel</summary>

**Rappel · `tee` vers plusieurs fichiers (hors cours)** — `tee f1 f2` écrit ce qu'il reçoit dans **chacun** des fichiers donnés, et le renvoie aussi sur sa sortie. `-a` s'applique alors à tous.

</details>

<details><summary>Indice</summary>

Combien de noms de fichiers `tee` accepte-t-il ?

</details>

<details><summary>Solution</summary>

```bash
head -n 3 capteurs.log | tee copie1.txt copie2.txt
wc -l copie1.txt copie2.txt
```

**Décomposition**

- `head -n 3 capteurs.log` : les 3 premières mesures.
- `| tee copie1.txt copie2.txt` : une copie dans chaque fichier, et l'affichage.

**Erreur classique**

- `| tee copie1.txt | tee copie2.txt` : ça marche aussi, mais avec deux `tee` là où un seul suffit.

</details>

### Ex 23 · P5 · `head` sur plusieurs fichiers (prédiction)

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** `head` reçoit ici deux noms de fichiers. Écris ta prédiction : qu'affiche-t-il ? Lance la commande.

```bash
head -n 2 inscrits_lundi.txt inscrits_mardi.txt
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
==> inscrits_lundi.txt <==
nom;cours;niveau
alves;yoga;debutant

==> inscrits_mardi.txt <==
nom;cours;niveau
faure;piano;moyen
```

Il y a une ligne vide entre les deux morceaux.

</details>

<details><summary>Indice</summary>

`head -n 2` s'applique-t-il à l'ensemble des deux fichiers, ou à chacun ? Et comment savoir quelles lignes viennent de quel fichier ?

</details>

<details><summary>Solution</summary>

```bash
head -n 2 inscrits_lundi.txt inscrits_mardi.txt
```

**Décomposition**

- Avec plusieurs fichiers, `head` traite **chaque fichier séparément** : 2 lignes de chacun.
- Il ajoute un titre `==> nom <==` au-dessus de chaque morceau, et une ligne vide entre les deux. `tail` fait de même.
- Pour les 2 premières lignes de l'**ensemble**, il faut d'abord réunir les fichiers avec `cat`, puis passer par un tube (ex 15).

**Erreur classique**

- Compter les lignes de ce résultat avec `wc -l` en croyant compter des inscrits : les titres et la ligne vide sont comptés aussi (7 lignes).

</details>

### Ex 24 · P5 · l'ordre de `head` et `tail` (prédiction)

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** Les deux commandes utilisent les mêmes outils, dans un ordre différent. Écris ta prédiction : combien de lignes affiche chacune, et lesquelles ? Lance-les.

```bash
head -n 4 capteurs.log | tail -n +2
tail -n +2 capteurs.log | head -n 4
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

1re commande, 3 lignes :

```text
06:30 serre2 temp 16
07:00 serre1 humid 80
07:30 serre3 temp 15
```

2e commande, 4 lignes :

```text
06:30 serre2 temp 16
07:00 serre1 humid 80
07:30 serre3 temp 15
08:00 serre2 humid 75
```

</details>

<details><summary>Indice</summary>

Dans chaque commande, combien de lignes reste-t-il après la 1re étape ? Et que fait la 2e étape à ce morceau ?

</details>

<details><summary>Solution</summary>

```bash
head -n 4 capteurs.log | tail -n +2
tail -n +2 capteurs.log | head -n 4
```

**Décomposition**

- 1re : `head -n 4` garde 4 lignes, puis `tail -n +2` retire la 1re de ces 4. Il en reste **3**.
- 2e : `tail -n +2` retire la 1re ligne du fichier, puis `head -n 4` garde les 4 premières de ce qui reste. Il en reste **4**.
- Chaque étape d'un tube travaille sur ce que lui donne l'étape précédente, pas sur le fichier d'origine.

**Erreur classique**

- Penser que l'ordre des étapes ne change rien. Pour « les N premières lignes sans l'en-tête », c'est `tail -n +2` d'abord.

</details>

### Ex 25 · P5 · garder l'en-tête au-dessus d'une sélection

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** Crée `selection.txt` contenant la ligne d'en-tête de `inscrits_mardi.txt`, puis **seulement les 2 derniers inscrits** du mardi. Affiche-le.

**Résultat attendu :** contenu de `selection.txt` :

```text
nom;cours;niveau
hamon;danse;avance
ibrahim;piano;debutant
```

<details><summary>Indice</summary>

Deux commandes : la 1re crée le fichier avec l'en-tête seul ; la 2e y ajoute les lignes choisies. Quel chevron pour chacune ?

</details>

<details><summary>Solution</summary>

```bash
head -n 1 inscrits_mardi.txt > selection.txt
tail -n 2 inscrits_mardi.txt >> selection.txt
cat selection.txt
```

**Décomposition**

- `head -n 1 inscrits_mardi.txt > selection.txt` : crée le fichier avec l'en-tête.
- `tail -n 2 inscrits_mardi.txt >> selection.txt` : ajoute les 2 derniers inscrits.
- C'est la méthode de base pour garder un en-tête au-dessus d'un résultat. En série 3, elle sert à garder l'en-tête au-dessus d'un tri.

**Erreur classique**

- `>` dans la 2e commande : l'en-tête est écrasé.

</details>

### Ex 26 · P5 · un journal des deux flux, affiché et complété

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** Lance **deux fois** de suite `ls rapports/mai.txt rapports/juin.txt`. À chaque fois, la sortie **et** l'erreur doivent s'afficher à l'écran **et** s'ajouter à la fin de `journal_ls.txt`. Affiche ensuite le journal.

**Résultat attendu :**

- À l'écran, à chaque lancement :

```text
ls: cannot access 'rapports/juin.txt': No such file or directory
rapports/mai.txt
```

En français, la 1re ligne est : `ls: impossible d'accéder à 'rapports/juin.txt': Aucun fichier ou dossier de ce nom`

- Contenu de `journal_ls.txt` : ces 2 lignes, deux fois de suite (4 lignes).

Si tu recommences l'exercice, vide d'abord le journal avec `cat /dev/null > journal_ls.txt`.

<details><summary>Indice</summary>

`tee -a` ne copie que ce qui arrive dans le tube. Comment y faire entrer aussi les erreurs (ex 18) ?

</details>

<details><summary>Solution</summary>

```bash
ls rapports/mai.txt rapports/juin.txt 2>&1 | tee -a journal_ls.txt
ls rapports/mai.txt rapports/juin.txt 2>&1 | tee -a journal_ls.txt
cat journal_ls.txt
```

**Décomposition**

- `2>&1` avant le `|` : les erreurs de `ls` entrent dans le tube avec la sortie.
- `| tee -a journal_ls.txt` : les deux lignes sont ajoutées au journal et affichées.
- Deux lancements, 2 lignes chacun : 4 lignes dans le journal.

**Erreur classique**

- Oublier `2>&1` : l'erreur s'affiche quand même (directement, sans passer par le tube), mais le journal ne contient que `rapports/mai.txt`, deux fois.

</details>

### Ex 27 · P5 · le milieu de la fin

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** Parmi les **8 dernières** mesures de `capteurs.log`, affiche seulement la **2e et la 3e**.

**Résultat attendu :**

```text
08:30 serre1 temp 17
09:00 serre3 humid 70
```

<details><summary>Indice</summary>

Trois étapes : garder la fin, puis le début de cette fin, puis la fin de ce début. Combien de lignes à chaque étape ?

</details>

<details><summary>Solution</summary>

```bash
tail -n 8 capteurs.log | head -n 3 | tail -n 2
```

**Décomposition**

- `tail -n 8 capteurs.log` : les lignes 5 à 12 du fichier.
- `| head -n 3` : les 3 premières de ce morceau (lignes 5, 6 et 7 du fichier).
- `| tail -n 2` : les 2 dernières de ces 3, donc la 2e et la 3e des 8 dernières.

**Erreur classique**

- `tail -n 8 capteurs.log | head -n 2 | tail -n 2` : la 1re et la 2e des 8 dernières (`08:00` et `08:30`), pas la 2e et la 3e.

</details>

### Ex 28 · P5 · un tube peut arrêter la commande de gauche (prédiction)

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** `yes mot` (hors cours) écrit `mot` sur sa sortie, une ligne après l'autre, **sans jamais s'arrêter**. Ne le lance jamais seul : il remplirait l'écran jusqu'à `Ctrl+C`. Écris ta prédiction : cette commande s'arrête-t-elle, et qu'affiche-t-elle ? Lance-la.

```bash
yes festival | head -n 3
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
festival
festival
festival
```

Puis l'invite revient aussitôt.

</details>

<details><summary>Indice</summary>

Que fait `head` une fois qu'il a ses 3 lignes ? Et que devient une commande qui écrit dans un tube que plus personne ne lit ?

</details>

<details><summary>Solution</summary>

```bash
yes festival | head -n 3
```

**Décomposition**

- `head -n 3` lit 3 lignes, les affiche, puis **se termine**.
- Le tube n'a alors plus de lecteur. Au prochain essai d'écriture, `yes` est arrêté automatiquement par le système.
- C'est pour ça que `head` sur une très longue sortie répond instantanément : il ne lit que ce dont il a besoin.

**Erreur classique**

- `yes festival` seul : l'écran défile sans fin. Arrête-le avec `Ctrl+C`.

</details>

### Ex 29 · P5 · suivre un fichier en direct avec deux terminaux

**Dossier :** `~/entrainement/flux/serie-2-plus40`, dans **les deux** terminaux

**Consigne :** Crée `direct.log` avec la ligne `debut des mesures`, puis suis-le en direct dans ce terminal. Ouvre un **2e terminal Ubuntu**, et ajoute depuis celui-ci deux mesures au fichier : `12:00 serre1 temp 25`, puis `12:30 serre2 temp 27`. Regarde le 1er terminal après chaque ajout. Arrête enfin le suivi.

Pour ouvrir un 2e terminal :

- appli Ubuntu : clique sur la flèche `˅` à côté du `+`, en haut de la fenêtre, puis **Ubuntu**. Le `+` seul peut ouvrir PowerShell ;
- VS Code ouvert depuis Ubuntu : clique sur le `+` du panneau Terminal.

**Résultat attendu :**

- 1er terminal : `debut des mesures` s'affiche, puis la commande **ne rend pas la main**. Chaque mesure ajoutée depuis le 2e terminal apparaît aussitôt en dessous :

```text
debut des mesures
12:00 serre1 temp 25
12:30 serre2 temp 27
```

- 2e terminal : rien ne s'affiche.
- Après l'arrêt du suivi, l'invite revient dans le 1er terminal.

<details><summary>Rappel</summary>

**Rappel · `tail -f`** — `tail -f f` affiche la fin de `f`, puis **reste ouvert** et affiche en direct chaque ligne ajoutée au fichier (*follow*). `Ctrl+C` arrête le suivi.

</details>

<details><summary>Indice</summary>

Le suivi en direct est une option de `tail`. Dans le 2e terminal, l'ajout se fait comme en série 1 : dans quel dossier faut-il être d'abord ?

</details>

<details><summary>Solution</summary>

Dans le 1er terminal :

```bash
echo "debut des mesures" > direct.log
tail -f direct.log
```

Dans le 2e terminal :

```bash
cd ~/entrainement/flux/serie-2-plus40
echo "12:00 serre1 temp 25" >> direct.log
echo "12:30 serre2 temp 27" >> direct.log
```

Puis, dans le 1er terminal : `Ctrl+C`.

**Décomposition**

- `tail -f direct.log` : affiche la fin du fichier, puis surveille les ajouts.
- Chaque `echo` du 2e terminal ajoute une ligne avec `>>`, et `tail -f` l'affiche aussitôt.
- Usage réel : suivre le journal d'un serveur pendant qu'il fonctionne.

**Erreurs classiques**

- Oublier le `cd` dans le 2e terminal : `direct.log` est créé dans `~`, un autre fichier, et rien n'apparaît dans le 1er terminal.
- `>` au lieu de `>>` dans le 2e terminal : le fichier est écrasé pendant que `tail -f` le lit, et l'affichage devient incohérent (morceau de ligne, ou message `file truncated`).

</details>

### Ex 30 · P5 · les deux flux dans le tube, en un opérateur

**Dossier :** `~/entrainement/flux/serie-2-plus40`

**Consigne :** Refais la 2e commande de l'ex 18 (compter les lignes produites par `ls rapports/jan.txt fantome.txt`, erreur comprise), mais avec **un seul opérateur** entre `ls` et `wc`, sans `2>&1`.

**Résultat attendu :**

```text
2
```

<details><summary>Rappel</summary>

**Rappel · `|&` (hors cours)** — `cmd1 |& cmd2` envoie les flux 1 **et** 2 de `cmd1` dans le tube. C'est un raccourci propre à bash, qui équivaut à `cmd1 2>&1 | cmd2`, comme `&>` équivaut à `> f 2>&1`.

</details>

<details><summary>Indice</summary>

En série 1, `&>` remplaçait deux redirections pour un fichier. Quel opérateur joue ce rôle pour un tube ?

</details>

<details><summary>Solution</summary>

```bash
ls rapports/jan.txt fantome.txt |& wc -l
```

**Décomposition**

- `|&` : la sortie et les erreurs de `ls` entrent ensemble dans le tube.
- `wc -l` compte le nom trouvé et le message : `2`.

**Erreur classique**

- `| &` avec un espace : bash refuse la ligne avec ``-bash: syntax error near unexpected token `&'``, en français `-bash: erreur de syntaxe près du symbole inattendu « & »`. Les deux caractères doivent être collés.

</details>

---

## Mémo de la série 2 (+40 %)

```text
cmd1 | cmd2              → la sortie de cmd1 devient l'entrée de cmd2 (AltGr+6)
head -n N f / tail -n N f → les N premières / dernières lignes
tail -n +N f             → à partir de la ligne N (+2 : sans l'en-tête)
head -n -N f             → tout sauf les N dernières lignes (hors cours)
head -n N | tail -n 1    → la ligne N
cmd | tee f / tee -a f   → afficher ET enregistrer (écrase / ajoute)
cmd 2> f | cmd2          → erreurs à part ; 2>&1 | ou |& : erreurs dans le tube
more f / less f          → lire page par page ; q quitte, /mot cherche (less)
tail -f f                → suivre un fichier qui grandit ; Ctrl+C arrête
yes mot | head -n 3      → un tube arrête la commande de gauche quand il se ferme
```

## Je sais faire

- [ ] Brancher deux ou trois commandes avec des tubes, et compter le résultat
- [ ] Extraire le début, la fin, une ligne précise ou un morceau du milieu d'un fichier
- [ ] Retirer l'en-tête d'un ou de plusieurs fichiers, ou le garder au-dessus d'une sélection
- [ ] Afficher et enregistrer en même temps avec `tee`, en écrasant ou en ajoutant
- [ ] Produire deux fichiers avec une seule ligne de commande
- [ ] Faire entrer les erreurs dans un tube, ou les tenir à l'écart, en plaçant `2>` au bon endroit
- [ ] Repérer qu'une commande qui reçoit un nom de fichier ignore le tube
- [ ] Lire un long texte avec `more` et `less`, chercher un mot et quitter
- [ ] Suivre un fichier en direct avec `tail -f` et l'arrêter

---

*Après la série, réponds : « suite », « encore », « plus facile », « plus dur », ou « bloqué ex N : ma commande → ce que j'obtiens ».*
