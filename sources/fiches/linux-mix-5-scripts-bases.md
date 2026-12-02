# Linux · Scripts Bash, les bases — Fiche mix-5

**Notions couvertes :** le script (shebang `#!/usr/bin/env bash`, commentaires, droit `x`, lancement par `bash`, `./` ou chemin absolu), les options `-x`, `-e`, `-u` et `set`, les variables (affectation sans espace, `${}`, guillemets, affectation pour une commande), les manipulations `${#var}`, `${var,,}`, `${var^^}`, `${var:-défaut}`, `${var:?message}`, `${var#motif}`, `${var%motif}`, `${var:pos:len}`, `${var/motif/remplacement}`, la substitution de commande `$( )`, `read` (clavier, tube, fichier, `IFS`, `-r`, la variable `_`), les paramètres positionnels (`$0`, `$1`, `$#`, `$@`, `$*`, `shift`), les codes de retour (`$?`, `exit`, conventions), les enchaînements `;`, `&&`, `||`, les tests `[[ ]]` (chaînes, nombres, fichiers, `!`, `&&`, `||`), `if`/`elif`/`else`, `case`. En liant : `grep`, `cut`, `tr`, `tar`, `find`, `date`, `df`, redirections et `cron`. Hors cours, expliqués quand ils apparaissent : `printf`, `>&2`, `read -p`, `=~`, `-nt`, `basename`, `shellcheck` (recommandé par le cours).

**Paliers :** P1 Rappels ×5 · P2 Progression ×8 · P3 Niveau cours ×8 · P5 Dépassement ×39. Le dépassement représente 65 % de la fiche. Il apprend à écrire des scripts qu'on peut confier à quelqu'un d'autre : qui vérifient ce qu'on leur donne, s'arrêtent proprement, disent ce qui ne va pas et tournent sans surprise dans `cron`.

**Durée estimée :** préparation 10 min, exercices 5 h à 6 h, à découper en 4 séances.

**Vérifié sur :** Ubuntu 24.04 (bash 5.2, GNU coreutils 9.4, ShellCheck 0.9.0), avec un compte non-root `maxime`, un `PATH` standard d'Ubuntu, en anglais (`C.UTF-8` et `en_US.UTF-8`) puis en français (`fr_FR.UTF-8`). La fiche a été exécutée en entier, dans l'ordre : chaque script des solutions a été créé et lancé, les saisies au clavier ont été rejouées, et chaque résultat attendu vient de cette exécution ; chaque « Erreur classique » qui cite un message a été provoquée pour de vrai. Pas testé sur un vrai WSL : l'ex 43 dépend de l'occupation de ton disque et donne une forme. Avec ShellCheck 0.8 (Ubuntu 22.04), le texte des remarques peut légèrement différer.

**Plan :** Mode d'emploi · 0. Préparation · Palier 1 (ex 1 à 5) · Palier 2 (ex 6 à 13) · Palier 3 (ex 14 à 21) · Palier 5 : A. Des scripts qui ne trahissent pas (ex 22 à 30) · B. Paramètres et saisies (ex 31 à 38) · C. Tester avant d'agir (ex 39 à 47) · D. Travailler sur les noms (ex 48 à 54) · E. Des outils complets (ex 55 à 60) · Mémo · Je sais faire

---

## Mode d'emploi

- **Préparation (section 0) :** tu **copies-colles** 4 blocs gris, numérotés Bloc 1 à Bloc 4, dans l'ordre, sans rien modifier.
- **Exercices :** tu **tapes toi-même** tes commandes et tes scripts. Pour chaque exercice :
  1. lis la **Consigne** ;
  2. écris le script ou la commande, et lance-le ;
  3. compare avec le **Résultat attendu**. Il montre ce qui doit apparaître à l'écran et dans les fichiers, jamais le script.
- **Écrire un script :** avec `vi` (fiche mix-3), ou avec `code nom.sh` (VS Code), ou en tapant un bloc `cat > nom.sh << 'EOF'`, puis le contenu, puis une ligne `EOF`. Les solutions utilisent ce dernier bloc, parce qu'il crée le fichier d'un coup, exactement : tu peux t'en servir pour comparer avec ton propre fichier.
- **Si tu bloques,** ouvre les aides repliées, dans l'ordre :
  1. **Rappel**, quand il existe : la syntaxe d'une notion qui apparaît pour la première fois ;
  2. **Indice** : une question qui oriente ;
  3. **Solution** : le script, son explication morceau par morceau, et l'erreur classique.
- **Saisies au clavier :** quand un script attend une réponse, la consigne indique quoi taper, puis `Entrée`.
- **Copie-colle autorisé :** quand une consigne contient un bloc gris « Prépare : », c'est une mise en place, pas la réponse.
- **Exercices de prédiction (14, 22, 44) :** la consigne donne les commandes. Écris d'abord ta prédiction, lance, puis ouvre le résultat attendu replié.
- **Messages d'erreur :** ils sont donnés en anglais dans le bloc gris, avec la version française juste en dessous. Ton système affiche l'une ou l'autre selon sa langue (bloc 2). Dans un script, Bash fait commencer ses messages par le nom du script et le numéro de ligne : `./essai.sh: line 3:` en anglais, `./essai.sh: ligne 3:` en français.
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
mkdir -p ~/entrainement/mix-5 && cd ~/entrainement/mix-5
pwd
```

Tu dois voir :

```text
/home/maxime/entrainement/mix-5
```

⚠️ Chaque nouveau terminal démarre dans ton dossier personnel `~`. Refais `cd ~/entrainement/mix-5` à chaque fois : les scripts de la fiche sont lancés depuis ce dossier.

### 0.4 Bloc 2 — vérifier les outils

Copie-colle ce bloc, puis Entrée :

```bash
for o in bash shellcheck tar df; do command -v $o >/dev/null && echo "$o OK" || echo "$o MANQUANT"; done
echo "LANG=$LANG"
bash --version | head -n 1 | cut -d' ' -f1-4
```

Tu dois voir ceci (seule la ligne `LANG=` peut différer, et la version de Bash peut être `5.1` ou `5.2`) :

```text
@@PREP:2@@
```

- **Si `shellcheck` est `MANQUANT`** : tape `sudo apt update && sudo apt install -y shellcheck`. Ton mot de passe Linux est demandé, et rien ne s'affiche pendant que tu le tapes : c'est normal. Le cours recommande cet outil, qui relit un script et signale ses défauts.
- **Langue :** `LANG=C.UTF-8`, ou une valeur qui commence par `en_`, donne des messages en anglais (cas habituel sous WSL) ; `LANG=fr_FR.UTF-8` donne des messages en français.

### 0.5 Bloc 3 — créer les fichiers de données

Vérifie que ta sélection va jusqu'au **dernier** `EOF`. Copie-colle le bloc, puis Entrée.

```bash
cd ~/entrainement/mix-5 && chmod -R u+rwX . 2>/dev/null; rm -rf ./* ./.[!.]* && mkdir -p donnees photos archives prive bac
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
EOF
cat > donnees/rapport.txt << 'EOF'
rapport mensuel
tout est conforme
EOF
touch donnees/vide.txt
echo "photo 1" > photos/IMG_0001.JPG
echo "photo 2" > "photos/vacances 2026.jpg"
echo "photo 3" > photos/plage.jpeg
touch archives/sauve_2026-10-04.tar.gz archives/sauve_2026-10-05.tar.gz
echo "temporaire" > bac/a.tmp
echo "temporaire" > bac/b.tmp
echo "a garder" > bac/garder.txt
echo "ne pas modifier" > donnees/lecture_seule.txt && chmod 444 donnees/lecture_seule.txt
echo "confidentiel" > prive/secret.txt && chmod 000 prive/secret.txt
ln -s donnees/rapport.txt lien_rapport
```

Tu dois voir : le terminal réaffiche les lignes collées (parfois avec `> ` devant), puis l'invite revient, **sans aucun message**.

Ce que contiennent ces fichiers (la première ligne du bloc vide le dossier `mix-5` : tu peux le recoller à tout moment pour repartir de zéro) :

- `donnees/comptes.txt` : 6 comptes au format de `/etc/passwd` (`login:x:uid:gid:commentaire:dossier:shell`).
- `donnees/clients.csv` : un en-tête et 5 clients, séparés par `;`.
- `donnees/rapport.txt` : un petit rapport ; `donnees/vide.txt` : un fichier **vide** ; `donnees/lecture_seule.txt` : un fichier en lecture seule.
- `photos/` : trois photos, dont une avec un **espace** dans le nom, et des extensions différentes.
- `archives/` : deux archives vides, avec une date dans le nom.
- `bac/` : un bac à sable pour un script de nettoyage.
- `prive/secret.txt` : un fichier que personne ne peut lire (droits `000`).
- `lien_rapport` : un lien symbolique vers le rapport.

Ces noms ne doivent **pas** exister au départ : `bonjour.sh`, `params.sh`, `fantome.txt`.

### 0.6 Bloc 4 — vérifier que tout est en place

Copie-colle ce bloc, puis Entrée :

```bash
find . -type f | sort
ls -l prive/secret.txt lien_rapport | cut -c1-10
wc -c donnees/comptes.txt donnees/clients.csv
```

Tu dois voir :

```text
./archives/sauve_2026-10-04.tar.gz
./archives/sauve_2026-10-05.tar.gz
./bac/a.tmp
./bac/b.tmp
./bac/garder.txt
./donnees/clients.csv
./donnees/comptes.txt
./donnees/lecture_seule.txt
./donnees/rapport.txt
./donnees/vide.txt
./photos/IMG_0001.JPG
./photos/plage.jpeg
./photos/vacances 2026.jpg
./prive/secret.txt
lrwxrwxrwx
----------
294 donnees/comptes.txt
108 donnees/clients.csv
402 total
```

- Ce qui compte : la liste des fichiers, les droits du fichier secret et du lien, et les **tailles**.
- Une taille différente veut dire que le collage a été abîmé ou fait depuis Windows : recolle le bloc 3.

---

## Palier 1 — Rappels (ex 1 à 5)

Les briques de tout script : le fichier lui-même, son lancement, le résultat d'une commande, son code de retour, un test.

### Ex 1 · P1 · Un premier script

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Crée le script `bonjour.sh`. Il contient trois lignes : le shebang qui fait démarrer Bash (la forme recommandée par le cours), un commentaire qui dit à quoi sert le script, et une commande qui affiche `Bonjour depuis un script`. Lance-le **sans** le rendre exécutable, en le confiant directement à Bash.

**Résultat attendu :**

```text
Bonjour depuis un script
```

<details><summary>Rappel</summary>

**Rappel · le script** — Un script est un fichier texte qui contient des commandes, exécutées dans l'ordre. Sa première ligne, le **shebang**, commence par `#!` et donne l'interpréteur : `#!/usr/bin/env bash` (le cours la recommande : `env` cherche `bash` dans le `PATH`). Une ligne qui commence par `#` est un commentaire. `bash fichier` lance le script **sans** avoir besoin du droit `x`.

Exemple d'une autre forme : `#!/bin/bash`, l'« ancienne norme » du cours, avec un chemin fixe.

</details>

<details><summary>Indice</summary>

Quels sont les deux caractères du début du shebang, et quel programme le cours place-t-il devant le nom de l'interpréteur ? Pour lancer sans droit d'exécution, à quel programme donnes-tu le nom du fichier ?

</details>

<details><summary>Solution</summary>

```bash
cat > bonjour.sh << 'EOF'
#!/usr/bin/env bash
# Affiche un message de bienvenue
echo "Bonjour depuis un script"
EOF
bash bonjour.sh
```

**Décomposition**

- `cat > bonjour.sh << 'EOF'` : écrit dans `bonjour.sh` toutes les lignes jusqu'à `EOF`. Les apostrophes autour du premier `EOF` empêchent le shell de toucher au texte.
- `#!/usr/bin/env bash` : la 1re ligne, sans espace avant `#!`.
- `bash bonjour.sh` : Bash lit le fichier et exécute ses lignes. Le shebang est alors un simple commentaire.

**Erreur classique**

- `./bonjour.sh` à ce stade : `-bash: ./bonjour.sh: Permission denied`. Le droit `x` manque (ex 2).

</details>

### Ex 2 · P1 · Le lancer comme une commande

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Rends `bonjour.sh` exécutable pour toi seul, puis lance-le deux fois : par son chemin relatif, puis par son chemin absolu.

**Résultat attendu :**

```text
Bonjour depuis un script
Bonjour depuis un script
```

<details><summary>Indice</summary>

Quel droit, pour qui (fiche mix-1) ? Quel préfixe désigne un fichier du dossier courant ? Et quelle variable contient le chemin absolu du dossier courant, pour éviter de le taper ?

</details>

<details><summary>Solution</summary>

```bash
chmod u+x bonjour.sh
./bonjour.sh
"$PWD/bonjour.sh"
```

**Décomposition**

- `chmod u+x` : le propriétaire peut exécuter. Pour l'exécuter, l'interpréteur doit aussi pouvoir le **lire** : le droit `r` est déjà là.
- `./bonjour.sh` : chemin relatif ; c'est le système qui lit le shebang et lance `bash`.
- `"$PWD/bonjour.sh"` : chemin absolu, ici `/home/maxime/entrainement/mix-5/bonjour.sh`.

**Exactitude**

- Le cours dit que le shebang est **obligatoire**. Sans lui, le script est lancé par le shell qui l'appelle, ou par `sh` : un script qui marche dans ton terminal peut alors échouer dans `cron` (ex 59).

**Erreur classique**

- `bonjour.sh` tout court : `bonjour.sh: command not found`. Le dossier courant n'est **pas** dans le `PATH`, et le cours insiste : il ne doit jamais y être, pour des raisons de sécurité.

</details>

### Ex 3 · P1 · Capturer le résultat d'une commande

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Dans le terminal, range dans la variable `nb` le nombre de lignes de `donnees/comptes.txt`, **seul**, sans le nom du fichier. Affiche ensuite la phrase `6 comptes` en utilisant cette variable.

**Résultat attendu :**

```text
6 comptes
```

<details><summary>Rappel</summary>

**Rappel · la substitution de commande** — `$(commande)` est remplacé par ce que `commande` affiche sur sa sortie standard. On peut ranger ce texte dans une variable, ou l'utiliser au milieu d'une autre commande.

Exemple d'une autre forme : `cp /etc/hosts "hosts.$(date +%F)"`, l'exemple du cours, copie un fichier avec la date du jour dans son nom.

</details>

<details><summary>Indice</summary>

Comment le compteur de lignes peut-il compter sans connaître le nom du fichier (fiche mix-2) ? Et comment coller la variable et le mot `comptes` dans la même phrase ?

</details>

<details><summary>Solution</summary>

```bash
nb=$(wc -l < donnees/comptes.txt)
echo "${nb} comptes"
```

**Décomposition**

- `wc -l < donnees/comptes.txt` : le fichier arrive par l'entrée standard, `wc` n'affiche que le nombre.
- `nb=$( )` : pas d'espace autour du `=`.
- `"${nb} comptes"` : guillemets doubles et accolades, la forme que le cours conseille.

**Erreur classique**

- `nb=$(wc -l donnees/comptes.txt)` : la variable contient `6 donnees/comptes.txt`, et la phrase devient `6 donnees/comptes.txt comptes`.

</details>

### Ex 4 · P1 · Le verdict d'une commande

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Cherche **sans rien afficher** si `donnees/comptes.txt` contient `alice`, puis affiche le code de retour de cette recherche. Fais de même avec `zoe`.

**Résultat attendu :**

```text
0
1
```

<details><summary>Rappel</summary>

**Rappel · le code de retour** — Chaque commande se termine par un nombre entre 0 et 255 : `0` veut dire succès (« vrai »), toute autre valeur un échec (« faux »). `$?` contient le code de la **dernière** commande. `grep -q` n'affiche rien et répond seulement par son code : 0 trouvé, 1 pas trouvé, 2 erreur.

Exemple d'une autre forme : `ls /etc/erreur 2>/dev/null; echo $?` affiche `2`.

</details>

<details><summary>Indice</summary>

Quelle option rend la recherche silencieuse ? Et quand faut-il lire `$?` : tout de suite après, ou plus tard ?

</details>

<details><summary>Solution</summary>

```bash
grep -q alice donnees/comptes.txt; echo $?
grep -q zoe donnees/comptes.txt; echo $?
```

**Décomposition**

- `0` : `alice` est trouvée ; `1` : `zoe` ne l'est pas.
- `;` : enchaîne deux commandes sur une ligne, la seconde quoi qu'il arrive.

**Erreur classique**

- Lire `$?` deux fois de suite : le second `echo $?` affiche le code du premier `echo`, donc `0`, quel que soit le résultat de `grep`. Pour garder un code, on le range tout de suite : `code=$?`.

</details>

### Ex 5 · P1 · Un test sur un fichier

**Dossier :** `~/entrainement/mix-5`

**Consigne :** En une ligne, affiche `rapport present` **seulement si** `donnees/rapport.txt` est un fichier ordinaire. Puis la même ligne avec `fantome.txt` et le message `fantome present` : rien ne doit s'afficher.

**Résultat attendu :**

```text
rapport present
```

<details><summary>Rappel</summary>

**Rappel · le test `[[ ]]`** — `[[ expression ]]` ne fait rien d'autre que répondre par un code de retour : 0 si l'expression est vraie, 1 sinon. `-f fichier` : est un fichier ordinaire ; `-d` : un dossier ; `-e` : existe. Des espaces sont **obligatoires** après `[[` et avant `]]`.

Exemple d'une autre forme : `[[ -d "$HOME" ]] || echo "pas de dossier personnel"` affiche le message seulement si le test échoue.

</details>

<details><summary>Indice</summary>

Quel opérateur lance la commande suivante **seulement** si la précédente a réussi ?

</details>

<details><summary>Solution</summary>

```bash
[[ -f donnees/rapport.txt ]] && echo "rapport present"
[[ -f fantome.txt ]] && echo "fantome present"
```

**Décomposition**

- `[[ -f donnees/rapport.txt ]]` : code 0, donc `echo` s'exécute.
- `[[ -f fantome.txt ]]` : code 1, `&&` ne lance pas `echo`.

**Erreur classique**

- `[[-f donnees/rapport.txt]]` sans espaces : Bash cherche une commande nommée `[[-f`, et répond `-bash: [[-f: command not found`.

</details>

---

## Palier 2 — Progression (ex 6 à 13)

Les premiers vrais scripts : recevoir des arguments, poser une question, découper un nom, choisir entre deux ou plusieurs chemins.

### Ex 6 · P2 · Un script qui reçoit des arguments

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `params.sh`, qui affiche quatre lignes : `script : ` suivi du chemin utilisé pour le lancer, `premier : ` suivi du 1er argument, `deuxieme : ` suivi du 2e, et `nombre : ` suivi du nombre d'arguments. Rends-le exécutable et lance-le avec les arguments du cours : `une`, `poule` et `sur un mur` (ce dernier en **un seul** argument).

**Résultat attendu :**

```text
script : ./params.sh
premier : une
deuxieme : poule
nombre : 3
```

<details><summary>Rappel</summary>

**Rappel · les paramètres positionnels** — Dans un script, `$0` est le chemin utilisé pour le lancer, `$1` le 1er argument, `$2` le 2e, et ainsi de suite ; à partir du 10e, les accolades sont obligatoires : `${10}`. `$#` est le nombre d'arguments, sans compter `$0`. Des guillemets autour d'un argument en font **un seul**, même avec des espaces.

Exemple d'une autre forme : `./copie.sh "mon fichier.txt" /tmp` reçoit 2 arguments, pas 3.

</details>

<details><summary>Indice</summary>

Quelles variables spéciales pour le chemin du script, les deux premiers arguments et leur nombre ? Comment taper `sur un mur` pour qu'il ne compte que pour un ?

</details>

<details><summary>Solution</summary>

```bash
cat > params.sh << 'EOF'
#!/usr/bin/env bash
echo "script : $0"
echo "premier : $1"
echo "deuxieme : $2"
echo "nombre : $#"
EOF
chmod u+x params.sh
./params.sh une poule "sur un mur"
```

**Décomposition**

- `$0` : `./params.sh`, exactement comme on l'a tapé.
- `$#` : 3, car `"sur un mur"` est un seul argument.

**Erreur classique**

- `echo "dixieme : $10"` : Bash lit `$1` suivi du caractère `0`, et affiche `une0`. Il faut `${10}`.

</details>

### Ex 7 · P2 · Chaque argument, tel qu'il a été donné

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `liste.sh`, qui affiche chacun de ses arguments entre crochets, un par ligne, en respectant les espaces à l'intérieur d'un argument. Lance-le avec les mêmes arguments qu'à l'ex 6.

**Résultat attendu :**

```text
[une]
[poule]
[sur un mur]
```

<details><summary>Rappel</summary>

**Rappel · `printf`** (hors cours) — `printf`, suivi d'un format entre apostrophes puis de valeurs, affiche les valeurs selon le format ; `%s` est remplacé par une valeur, `\n` est un retour à la ligne. S'il y a plus de valeurs que de `%s`, le format est **réutilisé** pour les suivantes.

Exemple d'une autre forme : `printf '%s = %s\n' nom Dupont ville Lyon` affiche deux lignes, `nom = Dupont` et `ville = Lyon`.

</details>

<details><summary>Indice</summary>

Le cours distingue `$@`, `$*`, `"$@"` et `"$*"`. Laquelle des quatre formes garde chaque argument séparé **et** intact ?

</details>

<details><summary>Solution</summary>

```bash
cat > liste.sh << 'EOF'
#!/usr/bin/env bash
printf '[%s]\n' "$@"
EOF
chmod u+x liste.sh
./liste.sh une poule "sur un mur"
```

**Décomposition**

- `"$@"` : un mot par argument, exactement comme ils ont été donnés : `une`, `poule`, `sur un mur`.
- `printf '[%s]\n'` : le format est réutilisé pour chaque argument.

**Erreur classique**

- `$@` sans guillemets : `sur un mur` est redécoupé en 3 mots, et on obtient 5 lignes. Avec `"$*"`, tout est collé en **une** seule ligne `[une poule sur un mur]`.

</details>

### Ex 8 · P2 · Poser une question

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `accueil.sh`, qui affiche `Ton prenom ?`, lit la réponse au clavier, puis affiche `Bienvenue <prenom> !`. Lance-le.

**Résultat attendu :** ta saisie apparaît entre les deux lignes.

```text
Ton prenom ?
Bienvenue Nas !
```

<details><summary>Rappel</summary>

**Rappel · `read`** — `read variable` attend une ligne sur l'entrée standard (le clavier, dans un terminal) et la range dans `variable`. Sans nom de variable, la ligne va dans `REPLY`. L'option `-r` garde les `\` tels quels : le cours la recommande.

Exemple d'une autre forme : `read -r ville pays` range le 1er mot dans `ville` et **tout le reste** dans `pays`.

</details>

<details><summary>Indice</summary>

Trois lignes après le shebang : afficher, lire, afficher. Dans quelle variable ranger la réponse, et avec quelle option de lecture ?

</details>

<details><summary>Solution</summary>

```bash
cat > accueil.sh << 'EOF'
#!/usr/bin/env bash
echo "Ton prenom ?"
read -r prenom
echo "Bienvenue ${prenom} !"
EOF
chmod u+x accueil.sh
./accueil.sh
```

Tape ensuite : `Nas`, puis Entrée.

**Décomposition**

- `read -r prenom` : le script s'arrête et attend ta ligne.
- `${prenom}` : la réponse, réutilisée dans la phrase.

**Erreur classique**

- `read $prenom` : le `$` donne à `read` la **valeur** de la variable (vide), pas son nom. La réponse part dans `REPLY`, et le script affiche `Bienvenue  !`.

</details>

### Ex 9 · P2 · Le nom sans l'extension, l'extension sans le nom

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Dans le terminal, crée la variable `fichier` qui vaut `sauvegarde.tar.gz`. Affiche ensuite, sur trois lignes et sans autre commande que `echo` : le nom sans la **dernière** extension (`sauvegarde.tar`), la dernière extension seule (`gz`), et le nom sans **aucune** extension (`sauvegarde`).

**Résultat attendu :**

```text
sauvegarde.tar
gz
sauvegarde
```

<details><summary>Rappel</summary>

**Rappel · couper au début ou à la fin** — `${var#motif}` enlève au **début** la plus courte partie qui correspond au motif, `${var##motif}` la plus longue. `${var%motif}` enlève à la **fin** la plus courte, `${var%%motif}` la plus longue. Le motif suit les règles de `*` et `?` du shell.

Exemple d'une autre forme : `chemin=/var/log/syslog` ; `nom=${chemin##*/}` range `syslog` dans `nom`.

</details>

<details><summary>Indice</summary>

L'extension est ce qui suit un point. Pour la retirer, tu coupes à la fin un point suivi de n'importe quoi : la plus courte ou la plus longue correspondance ? Et pour garder seulement l'extension, que coupes-tu au début ?

</details>

<details><summary>Solution</summary>

```bash
fichier="sauvegarde.tar.gz"
echo "${fichier%.*}"
echo "${fichier##*.}"
echo "${fichier%%.*}"
```

**Décomposition**

- `${fichier%.*}` : enlève `.gz`, la plus courte fin qui commence par un point.
- `${fichier##*.}` : enlève `sauvegarde.tar.`, le plus long début qui finit par un point.
- `${fichier%%.*}` : enlève `.tar.gz`, la plus longue fin qui commence par un point.

**Erreur classique**

- `${fichier#*.}` (un seul `#`) : enlève seulement `sauvegarde.`, et affiche `tar.gz`.

</details>

### Ex 10 · P2 · Une valeur par défaut

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `meteo.sh`, qui affiche `Ville : ` suivi du 1er argument, ou de `Toulouse` si aucun argument n'est donné. Lance-le sans argument, puis avec `Lyon`.

**Résultat attendu :**

```text
Ville : Toulouse
Ville : Lyon
```

<details><summary>Rappel</summary>

**Rappel · valeur par défaut** — `${var:-défaut}` vaut `défaut` si `var` est vide ou n'existe pas, et la valeur de `var` sinon. `${var-défaut}` (sans `:`) n'utilise `défaut` que si `var` n'existe **pas** du tout. Aucune des deux formes ne modifie `var`.

Exemple d'une autre forme : `editeur=${EDITOR:-vi}`.

</details>

<details><summary>Indice</summary>

Le 1er argument est une variable comme les autres. Quelle forme de `${ }` donne une valeur de secours ?

</details>

<details><summary>Solution</summary>

```bash
cat > meteo.sh << 'EOF'
#!/usr/bin/env bash
ville="${1:-Toulouse}"
echo "Ville : ${ville}"
EOF
chmod u+x meteo.sh
./meteo.sh
./meteo.sh Lyon
```

**Décomposition**

- `${1:-Toulouse}` : `$1` est vide sans argument, donc `Toulouse`.
- Ranger le résultat dans une variable au **nom parlant**, `ville`, rend la suite du script lisible.

**Erreur classique**

- `${1-Toulouse}` puis `./meteo.sh ""` : l'argument existe mais il est vide, et le script affiche `Ville : ` sans rien. Avec `:-`, une chaîne vide déclenche aussi la valeur par défaut.

</details>

### Ex 11 · P2 · Deux chemins selon le fichier

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `existe.sh`, qui reçoit un chemin en argument. S'il s'agit d'un fichier ordinaire, il affiche `<chemin> : fichier present` ; sinon, `<chemin> : absent ou pas un fichier`. Teste-le avec `donnees/rapport.txt`, `donnees` et `fantome.txt`.

**Résultat attendu :**

```text
donnees/rapport.txt : fichier present
donnees : absent ou pas un fichier
fantome.txt : absent ou pas un fichier
```

<details><summary>Rappel</summary>

**Rappel · `if`** — `if commande ; then commandes ; else commandes ; fi` : si `commande` réussit (code 0), Bash exécute la branche `then`, sinon la branche `else`, qui est facultative. Le plus souvent, `commande` est un test `[[ ]]`, mais toute commande convient. Le mot `fi` ferme le bloc.

Exemple d'une autre forme :

```text
if grep -q root /etc/passwd
then
  echo "root existe"
fi
```

</details>

<details><summary>Indice</summary>

Quel test reconnaît un fichier ordinaire ? Pourquoi mettre le chemin entre guillemets dans le test ?

</details>

<details><summary>Solution</summary>

```bash
cat > existe.sh << 'EOF'
#!/usr/bin/env bash
if [[ -f "$1" ]]; then
  echo "$1 : fichier present"
else
  echo "$1 : absent ou pas un fichier"
fi
EOF
chmod u+x existe.sh
./existe.sh donnees/rapport.txt
./existe.sh donnees
./existe.sh fantome.txt
```

**Décomposition**

- `if [[ -f "$1" ]]; then` : le `;` permet d'écrire `then` sur la même ligne que `if`.
- `donnees` est un dossier : le test `-f` échoue, branche `else`.
- L'indentation de deux espaces ne sert qu'au lecteur, mais elle le sert beaucoup.

**Erreur classique**

- Oublier `fi` : Bash arrive à la fin du fichier sans avoir fermé le `if`, et répond `./existe.sh: line 6: syntax error: unexpected end of file`. Rien n'est exécuté.

</details>

### Ex 12 · P2 · Refuser de travailler sans argument

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `compte.sh`, qui affiche le nombre de lignes du fichier donné en argument. S'il n'y a **aucun** argument, il affiche `Usage : ./compte.sh fichier` et s'arrête avec le code de retour 1. Teste-le sans argument, en affichant ensuite son code de retour, puis avec `donnees/clients.csv`.

**Résultat attendu :**

```text
Usage : ./compte.sh fichier
1
6
```

<details><summary>Rappel</summary>

**Rappel · comparer des nombres, sortir d'un script** — Dans `[[ ]]`, les nombres se comparent avec `-eq` (égal), `-ne` (différent), `-lt` (inférieur), `-le`, `-gt` (supérieur), `-ge`. `exit`, suivi d'un nombre, arrête le script immédiatement, avec ce nombre pour code de retour.

Exemple d'une autre forme : `[[ "$#" -gt 3 ]] && echo "trop d'arguments"`.

</details>

<details><summary>Indice</summary>

Quelle variable donne le nombre d'arguments, et quel opérateur teste « strictement inférieur à 1 » ? Que faut-il faire, juste après le message, pour que le reste du script ne s'exécute pas ?

</details>

<details><summary>Solution</summary>

```bash
cat > compte.sh << 'EOF'
#!/usr/bin/env bash
if [[ "$#" -lt 1 ]]; then
  echo "Usage : $0 fichier"
  exit 1
fi
wc -l < "$1"
EOF
chmod u+x compte.sh
./compte.sh
echo $?
./compte.sh donnees/clients.csv
```

**Décomposition**

- `"$#" -lt 1` : moins d'un argument.
- `$0` dans le message : le nom réel du script, même s'il est renommé un jour.
- `exit 1` : le code que voit `$?`, puis `cron`, ou un autre script.

**Erreur classique**

- `[[ $# < 1 ]]` : `<` compare des **chaînes** dans l'ordre alphabétique. Ça marche ici par chance ; mais `[[ 10 < 9 ]]` est vrai, parce que `1` vient avant `9`.

</details>

### Ex 13 · P2 · Un menu de commandes

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `service.sh`, qui reçoit une action en argument : pour `start`, il affiche `Demarrage` ; pour `stop`, `Arret` ; pour `status`, `Etat : actif`. Pour toute autre valeur, il affiche `Action inconnue : <valeur>` et s'arrête avec le code 2. Teste `start`, `status`, puis `restart`, suivi de son code de retour.

**Résultat attendu :**

```text
Demarrage
Etat : actif
Action inconnue : restart
2
```

<details><summary>Rappel</summary>

**Rappel · `case`** — `case valeur in motif) commandes ;; esac` compare `valeur` à chaque motif, dans l'ordre, et exécute la **première** branche qui correspond. `;;` termine une branche ; `|` sépare plusieurs motifs ; `*)` attrape tout le reste, et se met en dernier.

Exemple d'une autre forme :

```text
case "$reponse" in
  [oO]|oui) echo "d'accord" ;;
  *) echo "tant pis" ;;
esac
```

</details>

<details><summary>Indice</summary>

Combien de branches, et laquelle doit être la dernière ? Que met-on à la fin de chaque branche, et quel mot ferme le bloc ?

</details>

<details><summary>Solution</summary>

```bash
cat > service.sh << 'EOF'
#!/usr/bin/env bash
case "$1" in
  start)  echo "Demarrage" ;;
  stop)   echo "Arret" ;;
  status) echo "Etat : actif" ;;
  *)
    echo "Action inconnue : $1"
    exit 2
    ;;
esac
EOF
chmod u+x service.sh
./service.sh start
./service.sh status
./service.sh restart
echo $?
```

**Décomposition**

- Chaque branche finit par `;;`.
- `*)` : tout ce qui n'a pas correspondu avant ; ici, l'erreur et `exit 2`.
- C'est la forme des scripts de démarrage des services sous Linux.

**Erreur classique**

- Mettre `*)` en **premier** : il attrape toutes les valeurs, et `start` affiche `Action inconnue : start`.

</details>

---

## Palier 3 — Niveau cours (ex 14 à 21)

Les exemples du cours de programmation Bash, refaits pour de vrai, avec leurs pièges.

### Ex 14 · P3 · Les espaces autour du égal

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Le cours donne une série d'affectations ratées. Lance ces lignes dans le terminal, mais **avant**, écris ta prédiction : pour chacune, que fait vraiment Bash ?

```bash
ficASauver= "tutu"
nbJours =5
maVar= true
echo "[${maVar}]"
vide= ""
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
-bash: tutu: command not found
-bash: nbJours: command not found
[]
-bash: : command not found
```

En français : @@FR@@

</details>

<details><summary>Indice</summary>

Pour Bash, `nom=valeur` collés forment une affectation. Que devient une affectation suivie d'un espace puis d'un mot ? Et un mot suivi d'un espace puis de `=5` ?

</details>

<details><summary>Solution</summary>

Rien à corriger : c'est une observation. La bonne écriture est toujours `nom=valeur`, sans aucun espace.

**Décomposition**

- `ficASauver= "tutu"` : `ficASauver` reçoit une valeur **vide**, le temps de lancer la commande `tutu`, qui n'existe pas.
- `nbJours =5` : Bash lance une commande `nbJours` avec l'argument `=5`.
- `maVar= true` : même mécanisme, mais la commande `true` existe ; elle ne fait rien. `maVar` n'est pas modifiée, d'où `[]`.
- `vide= ""` : affectation vide, puis lancement d'une commande dont le nom est vide, d'où le nom absent dans le message.

**Exactitude**

- Le cours dit que `vide= ""` exécute la commande `vide=` avec un paramètre vide, et affiche `vide= : commande introuvable`. En réalité, `vide=` est une affectation, et c'est la chaîne vide `""` que Bash tente d'exécuter : le message ne contient aucun nom.

**Erreur classique**

- Croire que `maVar= true` a mis `true` dans `maVar` parce qu'aucune erreur ne s'affiche. Le silence ne prouve rien : seul `echo "[${maVar}]"` le montre.

</details>

### Ex 15 · P3 · La sauvegarde du cours, sans danger

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Le cours construit une sauvegarde avec deux variables, le fichier à sauver et un nombre de jours, et finit par `find . -type f -mtime +5 -delete`. Écris `sauve_fichier.sh` :

- en tête, `ficASauver` vaut `donnees/rapport.txt` et `nbJours` vaut `5` ;
- le script affiche `Sauvegarde de <fichier>`, puis copie le fichier sous le même nom suivi de `.bak` ;
- il affiche `Copies de plus de <nbJours> jours :`, puis la liste des fichiers `.bak` de `donnees` modifiés il y a plus de `nbJours` jours, **sans rien supprimer**.

Lance-le, puis affiche les fichiers de `donnees` dont le nom commence par `rapport`.

**Résultat attendu :**

```text
Sauvegarde de donnees/rapport.txt
Copies de plus de 5 jours :
donnees/rapport.txt  donnees/rapport.txt.bak
```

<details><summary>Rappel</summary>

**Rappel · variables dans un script** — Une variable rangée en tête de script sert de **réglage** : on change sa valeur à un seul endroit. Le cours conseille de toujours l'écrire `"${nom}"`, entre guillemets doubles et avec accolades.

Exemple d'une autre forme : `dossierLogs="/var/log"` puis `du -sh "${dossierLogs}"` (la place qu'il occupe).

</details>

<details><summary>Indice</summary>

Où placer `${nbJours}` dans le critère d'âge de la recherche (fiche mix-1) ? Quels critères limitent la recherche aux copies `.bak` du dossier `donnees` ?

</details>

<details><summary>Solution</summary>

```bash
cat > sauve_fichier.sh << 'EOF'
#!/usr/bin/env bash
# Sauvegarde d'un fichier, d'apres l'exemple du cours
ficASauver="donnees/rapport.txt"
nbJours=5
echo "Sauvegarde de ${ficASauver}"
cp "${ficASauver}" "${ficASauver}.bak"
echo "Copies de plus de ${nbJours} jours :"
find donnees -type f -name '*.bak' -mtime +"${nbJours}"
EOF
chmod u+x sauve_fichier.sh
./sauve_fichier.sh
ls donnees/rapport*
```

**Décomposition**

- `"${ficASauver}.bak"` : les accolades séparent le nom de la variable du texte qui suit.
- La liste est vide : la copie vient d'être faite.
- Une fois la liste vérifiée, `-delete` ajouté **à la fin** du `find` ferait le ménage, comme dans le cours.

**Exactitude**

- Le `find . -type f -mtime +5 -delete` du cours agit sur le **dossier courant**, quel qu'il soit, et sur **tous** les fichiers. Lancé depuis ton dossier personnel, il efface tout ce qui a plus de 5 jours. Ici, la recherche est limitée à `donnees` et aux `.bak`, et testée avant toute suppression.

**Erreur classique**

- `cp $ficASauver $ficASauver.bak` : sans accolades, Bash cherche une variable `ficASauver` puis colle `.bak`, ce qui marche ; mais avec `_bak`, il chercherait une variable `ficASauver_bak`, vide.

</details>

### Ex 16 · P3 · Décaler les arguments

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `decale.sh`, qui reproduit l'exemple du cours : il affiche la liste de ses arguments suivie de leur nombre entre parenthèses, se décale d'un argument, affiche à nouveau, se décale de deux, et affiche une dernière fois. Lance-le avec `une poule sur un mur` (5 arguments).

**Résultat attendu :**

```text
une poule sur un mur (5)
poule sur un mur (4)
un mur (2)
```

<details><summary>Rappel</summary>

**Rappel · `shift`** — `shift` décale les arguments vers la gauche : l'ancien `$2` devient `$1`, et l'ancien `$1` est **perdu**. `shift n` décale de `n`. `$#` diminue d'autant ; `$0` ne change jamais.

Exemple d'une autre forme : `option="$1"; shift` garde le 1er argument à part, et laisse les autres dans `"$@"`.

</details>

<details><summary>Indice</summary>

Quelle ligne affiche tous les arguments et leur nombre ? Combien de fois l'écrire, et entre quels décalages ?

</details>

<details><summary>Solution</summary>

```bash
cat > decale.sh << 'EOF'
#!/usr/bin/env bash
echo "$@ ($#)"
shift
echo "$@ ($#)"
shift 2
echo "$@ ($#)"
EOF
chmod u+x decale.sh
./decale.sh une poule sur un mur
```

**Décomposition**

- 1re ligne : les 5 arguments.
- Après `shift` : `une` est perdu, il en reste 4.
- Après `shift 2` : `poule` et `sur` sont perdus, il en reste 2.

**Erreur classique**

- Décaler de plus que le nombre d'arguments, `shift 3` quand il n'en reste que 2 : `shift` échoue (code 1) et ne décale **rien**. Le script continue avec les mêmes arguments.

</details>

### Ex 17 · P3 · Un script qui sert de filtre

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `mot2.sh`, le filtre du cours : il lit **une** ligne sur son entrée standard, range le 1er mot, le 2e mot et tout le reste dans trois variables, puis affiche `Le 2eme mot est : <mot>` et `La phrase etait : <les trois variables>`. Donne-lui ensuite, par un tube, la ligne `softirq 668219291 239190 68512420`, puis l'en-tête de `donnees/clients.csv`, avec ses `;` remplacés par des espaces.

**Résultat attendu :**

```text
Le 2eme mot est : 668219291
La phrase etait : softirq 668219291 239190 68512420
Le 2eme mot est : ville
La phrase etait : nom ville montant
```

<details><summary>Indice</summary>

Avec trois variables, où va le reste de la ligne (ex 8) ? Pour l'en-tête, quel filtre remplace un caractère par un autre ?

</details>

<details><summary>Solution</summary>

```bash
cat > mot2.sh << 'EOF'
#!/usr/bin/env bash
read -r debut deuxiemeMot leReste
echo "Le 2eme mot est : ${deuxiemeMot}"
echo "La phrase etait : ${debut} ${deuxiemeMot} ${leReste}"
EOF
chmod u+x mot2.sh
echo "softirq 668219291 239190 68512420" | ./mot2.sh
head -n 1 donnees/clients.csv | tr ';' ' ' | ./mot2.sh
```

**Décomposition**

- Dans un tube, l'entrée standard du script n'est plus le clavier : `read` lit la ligne envoyée par la commande précédente. Le script devient un **filtre**, comme `grep` ou `cut`.
- `leReste` reçoit `239190 68512420` : la dernière variable prend tout ce qui reste.

**Erreur classique**

- Envoyer un fichier de plusieurs lignes : `read` n'en lit qu'**une**, la première, et le script ignore le reste. Lire toutes les lignes demande une boucle (fiche mix-6).

**Pour aller plus loin**

- L'exemple du cours, `tail -n 1 /proc/stat | ./mot2.sh`, donne des nombres qui changent à chaque fois.

</details>

### Ex 18 · P3 · Les champs d'une ligne de comptes

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Dans le terminal, sans script : lis la **première** ligne de `donnees/comptes.txt` en la découpant sur les `:`, en ne gardant que le login, l'uid et le shell ; les champs inutiles vont dans la variable `_`, comme le conseille le cours. Affiche ensuite `root 0 /bin/bash` avec tes trois variables.

**Résultat attendu :**

```text
root 0 /bin/bash
```

<details><summary>Rappel</summary>

**Rappel · découper avec `IFS`** — `read` découpe la ligne selon les caractères de la variable `IFS` (par défaut : espace, tabulation, retour à la ligne). `IFS=: read -r a b` change le séparateur **pour cette commande seulement**. Par convention, `_` reçoit les champs dont on n'a pas besoin.

Exemple d'une autre forme : `IFS=';' read -r nom ville montant < fichier.csv` découpe une ligne de CSV.

</details>

<details><summary>Indice</summary>

Une ligne de comptes a 7 champs : combien de variables faut-il donner à la lecture, et à quelles places mettre `_` ? Comment donner le fichier à la lecture sans passer par un tube ?

</details>

<details><summary>Solution</summary>

```bash
IFS=: read -r login _ uid _ _ _ shell < donnees/comptes.txt
echo "$login $uid $shell"
```

**Décomposition**

- 7 variables pour 7 champs : `login`, `_` (le `x`), `uid`, `_` (gid), `_` (commentaire), `_` (dossier), `shell`.
- `< donnees/comptes.txt` : `read` lit la 1re ligne du fichier.
- `IFS=:` devant `read` : le séparateur habituel du shell n'est pas modifié.

**Erreur classique**

- `grep '^alice:' donnees/comptes.txt | IFS=: read -r login _ uid _ _ _ shell` puis `echo "$login"` : une ligne vide. Dans un tube, `read` tourne dans un **sous-shell**, et ses variables disparaissent avec lui. La fiche mix-6 donne la bonne forme.

</details>

### Ex 19 · P3 · Réservé à l'administrateur

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `root.sh`, d'après l'exemple du cours : si l'utilisateur n'est pas `root` (son uid n'est pas 0), le script écrit `Vous n'etes pas root` sur la **sortie d'erreur** et s'arrête avec le code 1 ; sinon, il affiche `Bonjour root`. Lance-le et affiche son code de retour ; puis relance-le en jetant sa sortie d'erreur, et affiche encore le code.

**Résultat attendu :**

```text
Vous n'etes pas root
1
1
```

<details><summary>Rappel</summary>

**Rappel · écrire sur la sortie d'erreur** — `commande >&2` envoie ce qu'affiche la commande sur la sortie d'erreur (descripteur 2) au lieu de la sortie standard. À l'écran, rien ne change ; mais une redirection `2>` le capte, et un `>` ne l'emporte pas avec les résultats.

Exemple d'une autre forme : `printf 'Erreur : %s\n' "$fichier" >&2`.

</details>

<details><summary>Indice</summary>

Quelle variable de Bash contient l'uid de l'utilisateur, et quel opérateur numérique veut dire « différent » ? Le message apparaît-il encore avec `2>/dev/null` ?

</details>

<details><summary>Solution</summary>

```bash
cat > root.sh << 'EOF'
#!/usr/bin/env bash
if [[ "$UID" -ne 0 ]]; then
  echo "Vous n'etes pas root" >&2
  exit 1
fi
echo "Bonjour root"
EOF
chmod u+x root.sh
./root.sh
echo $?
./root.sh 2>/dev/null
echo $?
```

**Décomposition**

- `$UID` : 1000 pour `maxime`, 0 pour `root`.
- `>&2` : le message part sur la sortie d'erreur ; avec `2>/dev/null`, il disparaît, mais le code reste `1`.
- Un script bien écrit sépare les **résultats** (sortie standard) des **messages** (sortie d'erreur).

**Erreur classique**

- `[[ "$USER" == "root" ]]` : `USER` est une simple variable, qu'on peut modifier (`USER=root ./script.sh`). `UID` est fourni par Bash et ne peut pas être changé.

**Pour aller plus loin**

- `sudo ./root.sh` lance le script en tant que `root`, après ton mot de passe : il affiche `Bonjour root`.

</details>

### Ex 20 · P3 · Une commande comme condition

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Le cours montre que `if` accepte **n'importe quelle** commande. Écris `copie.sh`, qui copie récursivement le dossier donné en argument vers `copie_<dossier>`, sans afficher les messages de `cp`. Si la copie réussit, il affiche `Copie terminee` ; sinon, `Erreur de copie` sur la sortie d'erreur, et il s'arrête avec le code 1. Teste-le avec `donnees`, puis avec `prive` (qui contient un fichier illisible), suivi du code de retour.

**Résultat attendu :**

```text
Copie terminee
Erreur de copie
1
```

<details><summary>Indice</summary>

Que met-on directement après `if`, à la place d'un test ? Où rediriger les messages d'erreur de la copie pour qu'il reste silencieux ?

</details>

<details><summary>Solution</summary>

```bash
cat > copie.sh << 'EOF'
#!/usr/bin/env bash
if cp -r "$1" "copie_$1" 2>/dev/null; then
  echo "Copie terminee"
else
  echo "Erreur de copie" >&2
  exit 1
fi
EOF
chmod u+x copie.sh
./copie.sh donnees
./copie.sh prive
echo $?
```

**Décomposition**

- `if cp`, suivi de ses arguments, puis `; then` : c'est le code de retour de `cp` qui choisit la branche.
- `prive/secret.txt` est illisible : `cp` échoue, code différent de 0, branche `else`.

**Erreur classique**

- `if [[ cp -r "$1" "copie_$1" ]]` : `[[ ]]` attend une expression de test, pas une commande. Bash refuse la ligne entière : `conditional binary operator expected`, puis `syntax error near`, et le script s'arrête.

**Pour aller plus loin**

- Après l'échec, `copie_prive` existe quand même, **incomplet**. Un vrai script de copie supprime ce reste, ou copie d'abord dans un nom provisoire, puis renomme seulement en cas de succès.

</details>

### Ex 21 · P3 · Oui ou non

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `confirme.sh`, qui affiche `Confirmer la suppression ? (oui/non)`, lit la réponse, et affiche `Confirme` pour `o`, `O`, ou `oui` écrit avec n'importe quelles majuscules ; `Annule` pour `n`, `N` ou `non` de la même façon ; sinon, `Reponse non comprise : <reponse>` et le code 2. Lance-le trois fois, en répondant `Oui`, puis `n`, puis `peut-etre`.

**Résultat attendu :** tes saisies apparaissent après chaque question.

```text
Confirmer la suppression ? (oui/non)
Confirme
Confirmer la suppression ? (oui/non)
Annule
Confirmer la suppression ? (oui/non)
Reponse non comprise : peut-etre
```

<details><summary>Indice</summary>

Dans un motif de choix multiple, comment écrire « o ou O » avec des crochets, puis « oui » avec n'importe quelles majuscules ? Quel caractère sépare deux motifs pour une même branche ?

</details>

<details><summary>Solution</summary>

```bash
cat > confirme.sh << 'EOF'
#!/usr/bin/env bash
echo "Confirmer la suppression ? (oui/non)"
read -r reponse
case "$reponse" in
  [oO]|[oO][uU][iI]) echo "Confirme" ;;
  [nN]|[nN][oO][nN]) echo "Annule" ;;
  *)
    echo "Reponse non comprise : ${reponse}"
    exit 2
    ;;
esac
EOF
chmod u+x confirme.sh
./confirme.sh
```

Tape ensuite : `Oui`, puis Entrée.

```bash
./confirme.sh
```

Tape ensuite : `n`, puis Entrée.

```bash
./confirme.sh
```

Tape ensuite : `peut-etre`, puis Entrée.

**Décomposition**

- `[oO]` : un seul caractère, `o` ou `O`.
- `[oO][uU][iI]` : trois caractères, chacun dans les deux casses : `oui`, `Oui`, `OUI`.
- `|` : deux motifs pour une même branche, comme dans le cours.

**Erreur classique**

- `[oui])` : les crochets désignent **un seul** caractère parmi `o`, `u`, `i`. La branche accepte `u` ou `i`, mais pas `oui`.

**Pour aller plus loin**

- `case "${reponse,,}" in o|oui)` met d'abord la réponse en minuscules (ex 42) : deux motifs suffisent.

</details>

---

## Palier 5 — Dépassement · A. Des scripts qui ne trahissent pas (ex 22 à 30)

Un script qui marche une fois n'est pas fini. Cette section apprend à le rendre sûr : il s'arrête quand quelque chose ne va pas, il dit pourquoi, et il ne détruit rien par accident.

### Ex 22 · P5 · Une option dans le shebang

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Le cours propose un shebang qui passe l'option `-u` à Bash. Lance ces commandes, mais **avant**, écris ta prédiction : que va répondre le script ?

```bash
printf '#!/usr/bin/env bash -u\necho "bonjour $1"\n' > shebang.sh
chmod u+x shebang.sh
./shebang.sh Nas
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
/usr/bin/env: ‘bash -u’: No such file or directory
/usr/bin/env: use -[v]S to pass options in shebang lines
```

En français : @@FR@@

</details>

<details><summary>Indice</summary>

Sous Linux, le système découpe-t-il ce qui suit le nom de l'interpréteur en plusieurs arguments ? Quel nom de programme le lanceur reçoit-il alors à chercher ?

</details>

<details><summary>Solution</summary>

`env` reçoit **un seul** argument, `bash -u`, et cherche un programme qui porte ce nom, espace compris. Pour passer des options, il faut `-S` (« split ») :

```bash
printf '#!/usr/bin/env -S bash -u\necho "bonjour $1"\n' > shebang.sh
./shebang.sh Nas
./shebang.sh
```

**Décomposition**

- Avec `-S`, `env` découpe lui-même `bash -u` en deux mots.
- `./shebang.sh Nas` : `bonjour Nas`.
- `./shebang.sh` sans argument : `-u` refuse `$1`, qui n'existe pas, et arrête le script.

**Exactitude**

- Le cours écrit `#!/usr/bin/env bash -u` et dit que le système lance `/usr/bin/env bash -u script.sh`. Sous Linux, c'est faux : tout ce qui suit l'interpréteur arrive en **un seul** argument. Le cours donne d'ailleurs la bonne forme quelques lignes plus loin : `#!/usr/bin/env -S bash -u -e`.

**Erreur classique**

- Contourner avec `#!/bin/bash -u -e` : Bash reçoit l'unique argument `-u -e`, et refuse l'option avec `/bin/bash: - : invalid option`. Une seule option collée (`#!/bin/bash -u`) marche, mais c'est la seule.

</details>

### Ex 23 · P5 · Suivre un script pas à pas

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Prépare un script qui ne fait pas ce qu'on attend :

```bash
cat > facture.sh << 'EOF'
#!/usr/bin/env bash
client="Dupont"
fichier="facture_${clinet}.txt"
echo "Creation de ${fichier}"
EOF
chmod u+x facture.sh
./facture.sh
```

Le nom du client manque. **Sans modifier le script**, fais afficher à Bash chaque commande, avec ses valeurs remplacées, juste avant de l'exécuter. Repère la ligne fautive.

**Résultat attendu :**

```text
+ client=Dupont
+ fichier=facture_.txt
+ echo 'Creation de facture_.txt'
Creation de facture_.txt
```

<details><summary>Rappel</summary>

**Rappel · les options de Bash** — `-x` affiche chaque commande, précédée de `+`, avec les variables déjà remplacées ; `-u` arrête le script si une variable jamais définie est utilisée ; `-e` l'arrête à la première commande qui échoue. On les donne au lancement (`bash -x`, suivi du script), dans le shebang (ex 22), ou dans le script avec `set -x` (et `set +x` pour arrêter).

Exemple d'une autre forme : `set -x` juste avant un passage douteux, puis `set +x` juste après, pour ne tracer que lui.

</details>

<details><summary>Indice</summary>

À quel programme donner le script, et avec quelle option, pour voir ce qui est **réellement** exécuté ?

</details>

<details><summary>Solution</summary>

```bash
bash -x facture.sh
```

**Décomposition**

- `+ client=Dupont` : la 1re affectation est correcte.
- `+ fichier=facture_.txt` : le nom est déjà vide **ici**. La faute est donc sur cette ligne : `clinet` au lieu de `client`.
- Les lignes `+` vont sur la sortie d'erreur : `bash -x facture.sh 2> trace.txt` les range dans un fichier.

**Erreur classique**

- `./facture.sh -x` : `-x` devient le **1er argument** du script, pas une option de Bash. Le script s'exécute normalement, sans trace.

</details>

### Ex 24 · P5 · Qu'une faute de frappe arrête tout

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Plutôt que de chercher les fautes à la main, demande à Bash de refuser toute variable jamais définie. Réécris `facture.sh` en ajoutant cette option **dans le corps** du script, juste après le shebang. Lance-le, affiche son code de retour, puis corrige la faute et relance.

**Résultat attendu :**

```text
./facture.sh: line 4: clinet: unbound variable
1
Creation de facture_Dupont.txt
```

En français : @@FR@@

<details><summary>Indice</summary>

Quelle commande du cours active une option de Bash depuis l'intérieur du script ? Quelle option repère les variables jamais définies ?

</details>

<details><summary>Solution</summary>

```bash
cat > facture.sh << 'EOF'
#!/usr/bin/env bash
set -u
client="Dupont"
fichier="facture_${clinet}.txt"
echo "Creation de ${fichier}"
EOF
./facture.sh
echo $?
cat > facture.sh << 'EOF'
#!/usr/bin/env bash
set -u
client="Dupont"
fichier="facture_${client}.txt"
echo "Creation de ${fichier}"
EOF
./facture.sh
```

**Décomposition**

- `set -u` : dès la ligne 4, `clinet` n'existe pas ; Bash donne le numéro de ligne et s'arrête, code 1.
- `echo "Creation de"` n'est jamais exécuté : aucun fichier au nom faux ne serait créé.
- `cat > facture.sh` remplace le contenu ; le droit `x` reste.

**Exactitude**

- Le cours dit que `-u` « affiche un message » quand une variable n'a pas été valorisée. Dans un script, il fait plus : il **arrête** le script. Mais une variable qui existe et qui est vide (`nom=`) ne déclenche rien.

**Erreur classique**

- Avec `set -u`, un argument facultatif absent arrête aussi le script : `$1: unbound variable`. Pour un argument facultatif, on écrit `${1:-}` ou `${1:-valeur}` (ex 10).

</details>

### Ex 25 · P5 · Ne pas continuer après un échec

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Prépare un script de ménage, qui se place dans un dossier avant d'agir (ici, il ne fait qu'annoncer ce qu'il ferait) :

```bash
cat > menage.sh << 'EOF'
#!/usr/bin/env bash
cd "$1"
echo "Nettoyage de $(pwd)"
echo "Les fichiers .tmp d'ici seraient supprimes"
EOF
chmod u+x menage.sh
./menage.sh dossier_absent
```

Le `cd` a échoué, mais le script a continué, **dans le mauvais dossier**. Avec une vraie suppression, il aurait nettoyé `mix-5`. Réécris-le pour qu'il s'arrête à la première commande qui échoue, avec l'option du cours. Teste avec `dossier_absent`, affiche le code de retour, puis teste avec `bac`.

**Résultat attendu :**

```text
./menage.sh: line 3: cd: dossier_absent: No such file or directory
1
Nettoyage de /home/maxime/entrainement/mix-5/bac
Les fichiers .tmp d'ici seraient supprimes
```

En français : @@FR@@

<details><summary>Indice</summary>

L'option qui arrête un script à la première erreur s'active, comme à l'ex 24, avec une commande placée au début du script. Laquelle ?

</details>

<details><summary>Solution</summary>

```bash
cat > menage.sh << 'EOF'
#!/usr/bin/env bash
set -e
cd "$1"
echo "Nettoyage de $(pwd)"
echo "Les fichiers .tmp d'ici seraient supprimes"
EOF
./menage.sh dossier_absent
echo $?
./menage.sh bac
```

**Décomposition**

- `set -e` : `cd` échoue, le script s'arrête aussitôt, avec le code de `cd`.
- Avec `bac`, tout réussit.
- Le `cd` du script ne déplace **pas** ton terminal : le script tourne dans un shell fils.

**Exactitude**

- Le cours dit que `-e` arrête le script « à la moindre erreur ». Pas tout à fait : une commande qui échoue dans la condition d'un `if`, avant un `&&` ou un `||`, ou au milieu d'un tube, ne l'arrête pas. C'est pourquoi beaucoup d'administrateurs préfèrent écrire la protection eux-mêmes : `cd "$1" || exit 1`.

**Erreur classique**

- Écrire `cd "$1" && echo "Nettoyage de $1"` avec `set -e` : un échec **avant** le dernier `&&` n'arrête pas le script. `echo` est sauté, mais les lignes suivantes s'exécutent, dans le mauvais dossier.

</details>

### Ex 26 · P5 · Un garde-fou avant une suppression

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Prépare un dossier à vider :

```bash
mkdir -p corbeille && touch corbeille/vieux1 corbeille/vieux2
```

Écris `vide.sh`, qui supprime tout le contenu du dossier donné en argument avec `rm -rf`, mais qui refuse de démarrer, avec le message `dossier a vider manquant`, si l'argument est absent ou vide. Teste-le sans argument, affiche son code de retour, puis vide `corbeille` et compte ce qui y reste.

**Résultat attendu :**

```text
./vide.sh: line 2: 1: dossier a vider manquant
1
0
```

En français : @@FR@@

<details><summary>Rappel</summary>

**Rappel · l'assertion** — `${var:?message}` vaut la valeur de `var` ; mais si `var` est vide ou n'existe pas, Bash affiche `message` et **arrête** le script. `${var?message}` (sans `:`) ne réagit que si `var` n'existe pas.

Exemple d'une autre forme : `echo "Base : ${BASE:?variable BASE obligatoire}"`.

</details>

<details><summary>Indice</summary>

Que devient `"$1"/*` quand `$1` est vide ? Quelle forme de `${ }` arrête le script à ce moment-là, avant que la suppression ne parte ?

</details>

<details><summary>Solution</summary>

```bash
cat > vide.sh << 'EOF'
#!/usr/bin/env bash
rm -rf "${1:?dossier a vider manquant}"/*
EOF
chmod u+x vide.sh
./vide.sh
echo $?
./vide.sh corbeille
ls corbeille | wc -l
```

**Décomposition**

- Sans argument, `${1:?dossier a vider manquant}` arrête le script avant `rm`, avec le nom du paramètre en cause (`1`) et le message.
- Avec `corbeille`, la ligne devient `rm -rf "corbeille"/*`.

**Erreur classique**

- Sans garde-fou, `rm -rf "$1"/*` avec un `$1` vide devient `rm -rf /*` : la suppression de **tout** ce que ton compte peut effacer, à partir de la racine. En 2015, un script d'installation d'un logiciel connu, Steam pour Linux, a effacé ainsi les fichiers de ses utilisateurs, avec une ligne de cette forme.

</details>

### Ex 27 · P5 · Un nom de fichier avec un espace

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Prépare un script qui donne la taille d'un fichier :

```bash
cat > taille.sh << 'EOF'
#!/usr/bin/env bash
fichier=$1
wc -c $fichier
EOF
chmod u+x taille.sh
./taille.sh "photos/vacances 2026.jpg"
```

Il échoue sur un nom qui contient un espace. Fais relire le script par l'outil que recommande le cours, au format compact d'**une ligne** par remarque. Corrige ce qu'il signale, et relance.

**Résultat attendu :**

```text
@@OUT@@
```

<details><summary>Rappel</summary>

**Rappel · ShellCheck** (recommandé par le cours) — `shellcheck script.sh` relit un script **sans l'exécuter** et signale les défauts, chacun avec un code `SCxxxx` qu'on peut chercher sur `shellcheck.net`. `-f gcc` donne une ligne par remarque : `fichier:ligne:colonne: gravité: message [code]`. Rien ne s'affiche si tout va bien.

Exemple d'une autre forme : `shellcheck *.sh` relit tous les scripts du dossier.

</details>

<details><summary>Indice</summary>

Quelle option de format donne une ligne par remarque ? Et que conseille ShellCheck autour d'une variable ?

</details>

<details><summary>Solution</summary>

```bash
shellcheck -f gcc taille.sh
cat > taille.sh << 'EOF'
#!/usr/bin/env bash
fichier=$1
wc -c "$fichier"
EOF
./taille.sh "photos/vacances 2026.jpg"
```

**Décomposition**

- `taille.sh:3:7` : ligne 3, colonne 7, le `$fichier` sans guillemets.
- `SC2086` : sans guillemets, Bash coupe la valeur aux espaces ; `wc` reçoit `photos/vacances` et `2026.jpg`, deux fichiers qui n'existent pas.
- `fichier=$1` n'est pas signalé : dans une affectation, Bash ne coupe pas.

**Erreur classique**

- Corriger seulement l'appel, avec des guillemets autour de l'argument : le script reçoit bien un seul argument, mais il le recoupe lui-même à la ligne 3. Les guillemets doivent être **partout** où la variable est utilisée.

</details>

### Ex 28 · P5 · Des erreurs bien rangées

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `lire.sh`, qui affiche le fichier donné en argument. Il suit la convention de codes de retour de l'ENFiP, donnée dans le cours : en tête, `ERR_PARAM` vaut 80 et `ERR_LECTURE` 81. S'il n'a pas **exactement** un argument, il écrit `Usage : <script> fichier` sur la sortie d'erreur et sort avec `ERR_PARAM` ; si le fichier n'est pas lisible, il écrit `Erreur : <fichier> illisible` sur la sortie d'erreur et sort avec `ERR_LECTURE`. Teste dans cet ordre : `donnees/rapport.txt` ; `prive/secret.txt` puis son code ; `prive/secret.txt` en jetant la sortie d'erreur, puis son code ; sans argument, puis son code.

**Résultat attendu :**

```text
rapport mensuel
tout est conforme
Erreur : prive/secret.txt illisible
81
81
Usage : ./lire.sh fichier
80
```

<details><summary>Indice</summary>

Quel test reconnaît un fichier lisible, et comment l'inverser ? Où écrire les messages pour qu'ils ne se mêlent pas au contenu affiché ?

</details>

<details><summary>Solution</summary>

```bash
cat > lire.sh << 'EOF'
#!/usr/bin/env bash
ERR_PARAM=80
ERR_LECTURE=81
if [[ "$#" -ne 1 ]]; then
  echo "Usage : $0 fichier" >&2
  exit "$ERR_PARAM"
fi
if [[ ! -r "$1" ]]; then
  echo "Erreur : $1 illisible" >&2
  exit "$ERR_LECTURE"
fi
cat "$1"
EOF
chmod u+x lire.sh
./lire.sh donnees/rapport.txt
./lire.sh prive/secret.txt
echo $?
./lire.sh prive/secret.txt 2>/dev/null
echo $?
./lire.sh
echo $?
```

**Décomposition**

- Les vérifications d'abord, le travail ensuite : la méthode du cours (« faire les tests nécessaires sur les valeurs utilisées »).
- Un code **par cause** : celui qui lance le script, ou `cron`, sait pourquoi il a échoué sans lire le message.
- Convention ENFiP du cours : 0 vrai, 1 faux, 80 et plus pour les erreurs à traiter.

**Erreur classique**

- `exit $ERR_LECTURE` avec une variable mal tapée, `$ERR_LECTUR` : `exit` sans valeur garde le code de la dernière commande, ici `echo`, donc 0. Le script échoue en annonçant un succès. Avec `set -u`, la faute serait détectée.

</details>

### Ex 29 · P5 · Un script qu'on peut lancer de partout

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Prépare un script qui compte les comptes, et lance-le depuis ton dossier personnel :

```bash
cat > nb_comptes.sh << 'EOF'
#!/usr/bin/env bash
wc -l < donnees/comptes.txt
EOF
chmod u+x nb_comptes.sh
cd ~
entrainement/mix-5/nb_comptes.sh
cd ~/entrainement/mix-5
```

Le chemin `donnees/comptes.txt` est compris depuis le dossier **courant**, qui n'est pas celui du script. Réécris `nb_comptes.sh` pour qu'il se place d'abord dans **son propre dossier**, déduit du chemin utilisé pour le lancer, et s'arrête avec le code 80 si c'est impossible. Relance-le depuis ton dossier personnel, puis reviens dans `mix-5`.

**Résultat attendu :**

```text
6
```

<details><summary>Indice</summary>

Quelle variable contient le chemin utilisé pour lancer le script (ex 6) ? Quelle coupe de `${ }` enlève le dernier `/` et ce qui le suit (ex 9) ?

</details>

<details><summary>Solution</summary>

```bash
cat > nb_comptes.sh << 'EOF'
#!/usr/bin/env bash
cd "${0%/*}" || exit 80
wc -l < donnees/comptes.txt
EOF
cd ~
entrainement/mix-5/nb_comptes.sh
cd ~/entrainement/mix-5
```

**Décomposition**

- `$0` vaut `entrainement/mix-5/nb_comptes.sh` ; `${0%/*}` enlève `/nb_comptes.sh`, et laisse `entrainement/mix-5`.
- `|| exit 80` : si le `cd` échoue, rien d'autre ne s'exécute (ex 25).
- Le `cd` ne vaut que pour le script ; ton terminal reste dans `~`.

**Erreur classique**

- Lancer le script par `bash nb_comptes.sh`, depuis son propre dossier : `$0` vaut `nb_comptes.sh`, sans `/`, `${0%/*}` ne coupe rien, et `cd` échoue avec `cd: nb_comptes.sh: Not a directory`. `cd "$(dirname "$0")"` (ex 53) gère aussi ce cas.

</details>

### Ex 30 · P5 · Ton modèle de script

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Le cours conseille de te constituer un modèle de script. Écris `modele.sh`, avec les sections du cours en commentaires et ce qu'elles doivent contenir :

- le shebang, puis `set -u` ;
- `# Valeurs des erreurs` : `ERR_PARAM=80` et `ERR_FICHIER=81` ;
- `# Variables globales` : rien pour l'instant ;
- `# Fonctions` : rien pour l'instant (fiche mix-6) ;
- `# Programme principal` : exactement un argument, sinon `Usage : <script> fichier` sur la sortie d'erreur et `ERR_PARAM` ; un fichier lisible, sinon `Erreur : <fichier> illisible` sur la sortie d'erreur et `ERR_FICHIER` ; puis `Traitement de <fichier>`.

Vérifie ensuite qu'il n'a **aucune** erreur de syntaxe et que ShellCheck n'a **rien** à dire, sans l'exécuter. Puis lance-le sans argument, avec son code, et avec `donnees/rapport.txt`.

**Résultat attendu :**

```text
@@OUT@@
```

<details><summary>Rappel</summary>

**Rappel · vérifier sans exécuter** (hors cours) — `bash -n`, suivi du script, lit le script et signale les erreurs de **syntaxe** (un `fi` oublié, un guillemet non fermé), sans exécuter aucune commande. Il n'affiche rien si la syntaxe est correcte.

Exemple d'une autre forme : vérifier ton `~/.bashrc` avant de le recharger, en donnant son chemin à `bash -n`.

</details>

<details><summary>Indice</summary>

Le programme principal reprend `lire.sh` (ex 28). Pour les deux vérifications, quelle option de l'interpréteur, et quel outil ?

</details>

<details><summary>Solution</summary>

```bash
cat > modele.sh << 'EOF'
#!/usr/bin/env bash
set -u

# Valeurs des erreurs
ERR_PARAM=80
ERR_FICHIER=81

# Variables globales

# Fonctions

# Programme principal
if [[ "$#" -ne 1 ]]; then
  echo "Usage : $0 fichier" >&2
  exit "$ERR_PARAM"
fi
if [[ ! -r "$1" ]]; then
  echo "Erreur : $1 illisible" >&2
  exit "$ERR_FICHIER"
fi
echo "Traitement de $1"
EOF
chmod u+x modele.sh
bash -n modele.sh
shellcheck modele.sh
./modele.sh
echo $?
./modele.sh donnees/rapport.txt
```

**Décomposition**

- `bash -n` et `shellcheck` : silencieux, donc rien à signaler.
- Les sections vides restent : elles disent au lecteur où ranger chaque chose.
- Pour un nouvel outil : `cp modele.sh outil.sh`, puis on remplace la dernière ligne par le vrai travail. Les ex 55 à 60 partent de ce modèle.

**Erreur classique**

- Croire que `bash -n` suffit : il ne voit que la syntaxe. Une variable mal tapée ou un guillemet manquant autour d'une variable passent sans un mot ; c'est le travail de `set -u` et de ShellCheck.

</details>

---

## Palier 5 — Dépassement · B. Paramètres et saisies (ex 31 à 38)

Ce qu'un script reçoit vient d'un humain ou d'un autre programme : il faut le vérifier, lui donner des valeurs par défaut, et le transmettre intact.

### Ex 31 · P5 · Un nombre, et rien d'autre

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `jours.sh`, qui reçoit un nombre de jours, destiné plus tard à un critère d'âge de `find`. S'il ne s'agit pas d'un nombre entier positif (uniquement des chiffres), le script écrit `Erreur : '<valeur>' n'est pas un nombre entier positif` sur la sortie d'erreur et sort avec le code 80 ; sinon, il affiche `Recherche des fichiers de plus de <n> jours`. Teste `7`, puis `abc` suivi du code de retour, puis `-3`, puis une chaîne vide `""`.

**Résultat attendu :**

```text
Recherche des fichiers de plus de 7 jours
Erreur : 'abc' n'est pas un nombre entier positif
80
Erreur : '-3' n'est pas un nombre entier positif
Erreur : '' n'est pas un nombre entier positif
```

<details><summary>Rappel</summary>

**Rappel · comparer à un motif** (hors cours) — Dans `[[ ]]`, `chaine =~ motif` réussit si `chaine` contient un passage qui correspond au motif, écrit comme pour `grep -E` : `^` le début, `$` la fin, `[0-9]` un chiffre, `+` « une fois ou plus ». Le motif s'écrit **sans** guillemets.

Exemple d'une autre forme : `[[ "$code" =~ ^[A-Z]{2}$ ]]` vérifie un code de deux lettres majuscules.

</details>

<details><summary>Indice</summary>

Quel motif décrit « du début à la fin, uniquement des chiffres, au moins un » ? Comment inverser le test pour traiter d'abord le cas d'erreur ?

</details>

<details><summary>Solution</summary>

```bash
cat > jours.sh << 'EOF'
#!/usr/bin/env bash
if [[ ! "${1:-}" =~ ^[0-9]+$ ]]; then
  echo "Erreur : '${1:-}' n'est pas un nombre entier positif" >&2
  exit 80
fi
echo "Recherche des fichiers de plus de $1 jours"
EOF
chmod u+x jours.sh
./jours.sh 7
./jours.sh abc
echo $?
./jours.sh -3
./jours.sh ""
```

**Décomposition**

- `^[0-9]+$` : uniquement des chiffres, du premier au dernier caractère.
- `-3` est refusé : le `-` n'est pas un chiffre. Une chaîne vide aussi : il faut au moins un chiffre.
- `${1:-}` : le script reste utilisable avec `set -u`, même sans argument.
- Usage réel : `find -mtime +abc` répondrait par une erreur obscure ; ici, le message dit exactement ce qui ne va pas.

**Erreur classique**

- `[[ "$1" =~ "^[0-9]+$" ]]` : avec des guillemets, le motif devient un texte **ordinaire**, et `7` ne contient pas la suite de caractères `^[0-9]+$`. Tout est refusé.

</details>

### Ex 32 · P5 · Une question avec une réponse par défaut

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `question.sh`, qui pose la question `Dossier a sauvegarder [donnees] : ` **sur la même ligne** que la saisie, et range la réponse dans `dossier`. Si la réponse est vide, `dossier` vaut `donnees`. Le script affiche ensuite `Sauvegarde de <dossier>`. Lance-le en répondant `photos`, puis relance-le en appuyant **seulement** sur Entrée.

**Résultat attendu :** la question et ta saisie apparaissent avant chaque ligne.

```text
Sauvegarde de photos
Sauvegarde de donnees
```

<details><summary>Rappel</summary>

**Rappel · la question dans `read`** (hors cours) — `read -p "texte" variable` affiche `texte` sans retour à la ligne, puis attend la saisie juste après. Le texte part sur la sortie d'erreur, et n'est affiché que si l'entrée vient du clavier.

Exemple d'une autre forme : `read -r -p "Ton age : " age`.

</details>

<details><summary>Indice</summary>

Quelle option de la lecture affiche la question ? Et quelle forme de `${ }` remplace une valeur vide par une valeur de secours (ex 10) ?

</details>

<details><summary>Solution</summary>

```bash
cat > question.sh << 'EOF'
#!/usr/bin/env bash
read -r -p "Dossier a sauvegarder [donnees] : " dossier
dossier="${dossier:-donnees}"
echo "Sauvegarde de ${dossier}"
EOF
chmod u+x question.sh
./question.sh
```

Tape ensuite : `photos`, puis Entrée.

```bash
./question.sh
```

Puis appuie seulement sur Entrée.

**Décomposition**

- `[donnees]` dans la question : la convention qui annonce la valeur par défaut.
- `dossier="${dossier:-donnees}"` : la variable prend sa valeur définitive une fois pour toutes ; la suite du script n'a plus à s'en soucier.

**Erreur classique**

- `read -rp dossier "Dossier : "` : `-p` prend le mot qui le **suit** comme question. `dossier` devient la question, `Dossier : ` le nom de la variable, et Bash refuse ce nom (`not a valid identifier`).

</details>

### Ex 33 · P5 · Un chemin Windows dans WSL

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Sous WSL, le disque `C:` de Windows est visible dans `/mnt/c`. Écris `wsl_chemin.sh`, qui demande `Chemin Windows ?`, lit un chemin comme `C:\Users\maxym\Documents`, et affiche son équivalent Linux : `/mnt/c/Users/maxym/Documents`. Les `\` deviennent des `/`, la lettre du lecteur passe en minuscule. Lance-le et tape `C:\Users\maxym\Documents`.

**Résultat attendu :** ta saisie apparaît après la question.

```text
Chemin Windows ?
/mnt/c/Users/maxym/Documents
```

<details><summary>Rappel</summary>

**Rappel · remplacer et extraire** — `${var/motif/rempl}` remplace la **première** correspondance, `${var//motif/rempl}` **toutes**. `${var:pos:long}` extrait `long` caractères à partir de la position `pos` (la première est 0) ; `${var:pos}` va jusqu'à la fin. `${var,,}` met tout en minuscules, `${var^^}` en majuscules.

Exemple d'une autre forme : `date="07/11/2026"` ; `iso=${date//\//-}` range `07-11-2026` dans `iso`.

</details>

<details><summary>Indice</summary>

Quelle option de la lecture garde les `\` intacts ? Dans un motif, comment écrire un `\` littéral ? À quelle position commence le reste du chemin, après `C:` ?

</details>

<details><summary>Solution</summary>

```bash
cat > wsl_chemin.sh << 'EOF'
#!/usr/bin/env bash
echo "Chemin Windows ?"
read -r chemin
chemin="${chemin//\\//}"
lecteur="${chemin:0:1}"
echo "/mnt/${lecteur,,}${chemin:2}"
EOF
chmod u+x wsl_chemin.sh
./wsl_chemin.sh
```

Tape ensuite : `C:\Users\maxym\Documents`, puis Entrée.

**Décomposition**

- `read -r` : les `\` restent des `\`.
- `${chemin//\\//}` : chaque `\` (écrit `\\` dans le motif) devient `/`.
- `${chemin:0:1}` : `C` ; `${lecteur,,}` : `c`.
- `${chemin:2}` : tout ce qui suit `C:`.

**Erreur classique**

- `read chemin` sans `-r` : `read` mange les `\`, le chemin devient `C:UsersmaxymDocuments`, et le résultat `/mnt/cUsersmaxymDocuments`.

**Pour aller plus loin**

- WSL fournit déjà cet outil : `wslpath 'C:\Users\maxym'` affiche `/mnt/c/Users/maxym`. Ton script montre comment il fonctionne.

</details>

### Ex 34 · P5 · Un jour saisi à la française

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `date_iso.sh`, qui demande `Date (JJ/MM/AAAA) ?`, lit une date comme `07/11/2026` en la découpant **directement** en trois variables, et affiche la même date au format `AAAA-MM-JJ`, celui qui se trie bien dans les noms de fichiers (fiche mix-4). Lance-le et tape `07/11/2026`.

**Résultat attendu :** ta saisie apparaît après la question.

```text
Date (JJ/MM/AAAA) ?
2026-11-07
```

<details><summary>Indice</summary>

Quel séparateur donner à la lecture, pour cette commande seulement (ex 18) ? Dans quel ordre recoller les trois morceaux ?

</details>

<details><summary>Solution</summary>

```bash
cat > date_iso.sh << 'EOF'
#!/usr/bin/env bash
echo "Date (JJ/MM/AAAA) ?"
IFS=/ read -r jour mois annee
echo "${annee}-${mois}-${jour}"
EOF
chmod u+x date_iso.sh
./date_iso.sh
```

Tape ensuite : `07/11/2026`, puis Entrée.

**Décomposition**

- `IFS=/` : `read` coupe aux `/`, pour cette lecture seulement.
- Trois variables pour trois morceaux, recollés dans l'ordre inverse, avec des `-`.

**Erreur classique**

- `read -r jour mois annee` sans `IFS=/` : la saisie ne contient aucun espace, `jour` reçoit tout `07/11/2026`, les deux autres restent vides, et le script affiche `--07/11/2026`.

</details>

### Ex 35 · P5 · Une option pour en dire plus

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `compte2.sh`, qui affiche le nombre de lignes du fichier donné en argument. Si le **premier** argument est `-v`, le script affiche d'abord `Fichier : <fichier>`, puis le nombre. Teste sans `-v`, puis avec `-v`, sur `donnees/clients.csv`.

**Résultat attendu :**

```text
6
Fichier : donnees/clients.csv
6
```

<details><summary>Indice</summary>

Comment savoir si `$1` vaut `-v` ? Une fois l'option repérée, comment faire pour que le nom du fichier redevienne `$1` (ex 16) ?

</details>

<details><summary>Solution</summary>

```bash
cat > compte2.sh << 'EOF'
#!/usr/bin/env bash
bavard=non
if [[ "${1:-}" == "-v" ]]; then
  bavard=oui
  shift
fi
if [[ "$bavard" == "oui" ]]; then
  echo "Fichier : $1"
fi
wc -l < "$1"
EOF
chmod u+x compte2.sh
./compte2.sh donnees/clients.csv
./compte2.sh -v donnees/clients.csv
```

**Décomposition**

- `[[ "${1:-}" == "-v" ]]` : compare deux chaînes.
- `shift` : `-v` est retiré, le fichier redevient `$1`. Le reste du script n'a pas besoin de savoir qu'il y avait une option.
- C'est le principe de toutes les commandes Linux : les options d'abord, les fichiers ensuite.

**Erreur classique**

- Oublier `shift` : `$1` vaut toujours `-v`. Le script annonce `Fichier : -v`, puis la redirection échoue : `-v: No such file or directory`.

</details>

### Ex 36 · P5 · Copier sans jamais écraser

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `copie_sure.sh source destination`. Il refuse de travailler, sur la sortie d'erreur :

- sans **exactement** deux arguments : `Usage : <script> source destination`, code 80 ;
- si la source n'est pas un fichier ordinaire : `Erreur : <source> n'est pas un fichier`, code 81 ;
- si la destination existe déjà : `Refus : <destination> existe deja`, code 82.

Sinon, il copie et affiche `Copie de <source> vers <destination>`. Teste avec le seul argument `donnees/rapport.txt` (et le code), puis copie `donnees/rapport.txt` vers `rapport_copie.txt`, puis recommence la même copie (et le code).

**Résultat attendu :**

```text
Usage : ./copie_sure.sh source destination
80
Copie de donnees/rapport.txt vers rapport_copie.txt
Refus : rapport_copie.txt existe deja
82
```

<details><summary>Indice</summary>

Trois vérifications, trois `if`, chacune avec son message et son code. Quel test reconnaît un chemin qui existe, quel que soit son type ?

</details>

<details><summary>Solution</summary>

```bash
cat > copie_sure.sh << 'EOF'
#!/usr/bin/env bash
if [[ "$#" -ne 2 ]]; then
  echo "Usage : $0 source destination" >&2
  exit 80
fi
if [[ ! -f "$1" ]]; then
  echo "Erreur : $1 n'est pas un fichier" >&2
  exit 81
fi
if [[ -e "$2" ]]; then
  echo "Refus : $2 existe deja" >&2
  exit 82
fi
cp "$1" "$2" && echo "Copie de $1 vers $2"
EOF
chmod u+x copie_sure.sh
./copie_sure.sh donnees/rapport.txt
echo $?
./copie_sure.sh donnees/rapport.txt rapport_copie.txt
./copie_sure.sh donnees/rapport.txt rapport_copie.txt
echo $?
```

**Décomposition**

- `-e "$2"` : la destination existe, fichier ou dossier.
- `cp "$1" "$2" && echo` : le message n'apparaît que si la copie a réussi.
- Usage réel : un script de déploiement qui écrase un fichier de configuration en production fait perdre des réglages ; celui-ci refuse.

**Erreur classique**

- Tester `-f "$2"` au lieu de `-e "$2"` : si la destination est un **dossier**, le test échoue, et `cp` copie le fichier **dans** ce dossier, à l'insu du script.

</details>

### Ex 37 · P5 · Transmettre les arguments intacts

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `cherche_rapport.sh`, qui cherche dans `donnees/rapport.txt`, sans tenir compte des majuscules, en passant à la commande de recherche **tous** ses arguments, tels qu'ils ont été donnés, options comprises. Teste avec `"tout est"` (un seul argument avec un espace), puis avec l'option `-c` suivie de `rapport`.

**Résultat attendu :**

```text
tout est conforme
1
```

<details><summary>Indice</summary>

Quelle forme de la liste des arguments garde chacun intact (ex 7) ? Où la placer dans la commande de recherche ?

</details>

<details><summary>Solution</summary>

```bash
cat > cherche_rapport.sh << 'EOF'
#!/usr/bin/env bash
grep -i "$@" donnees/rapport.txt
EOF
chmod u+x cherche_rapport.sh
./cherche_rapport.sh "tout est"
./cherche_rapport.sh -c rapport
```

**Décomposition**

- `"$@"` : `grep` reçoit exactement les arguments du script ; `"tout est"` reste **un** motif, `-c` reste une option.
- Un tel script s'appelle une **enveloppe** (« wrapper ») : il fixe une partie de la commande et laisse le reste à l'utilisateur.

**Erreur classique**

- `grep -i $* donnees/rapport.txt` : `tout est` est recoupé ; `grep` cherche `tout` dans un fichier nommé `est`, puis dans le rapport, et répond `grep: est: No such file or directory`, avant la ligne trouvée.

</details>

### Ex 38 · P5 · Un fichier, ou l'entrée standard

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `lignes.sh`, qui affiche le nombre de lignes du fichier donné en argument, ou, **sans** argument, le nombre de lignes reçues sur son entrée standard, comme le font `wc` ou `grep`. Teste avec `donnees/clients.csv`, puis en lui envoyant par un tube les clients de Lyon.

**Résultat attendu :**

```text
6
2
```

<details><summary>Rappel</summary>

**Rappel · l'entrée standard comme fichier** (hors cours) — `/dev/stdin` est un nom de fichier spécial qui désigne l'entrée standard du programme. Une commande qui attend un nom de fichier peut ainsi lire un tube.

Exemple d'une autre forme : `echo "bonjour" | cat /dev/stdin` affiche `bonjour`.

</details>

<details><summary>Indice</summary>

Quelle forme de `${ }` donne une valeur de secours au 1er argument ? Quel nom de fichier spécial utiliser comme valeur de secours ?

</details>

<details><summary>Solution</summary>

```bash
cat > lignes.sh << 'EOF'
#!/usr/bin/env bash
wc -l < "${1:-/dev/stdin}"
EOF
chmod u+x lignes.sh
./lignes.sh donnees/clients.csv
grep Lyon donnees/clients.csv | ./lignes.sh
```

**Décomposition**

- `${1:-/dev/stdin}` : le fichier donné, ou l'entrée standard.
- Le même script sert seul ou au milieu d'un tube : c'est un vrai filtre.

**Erreur classique**

- Lancer `./lignes.sh` seul, sans tube : le script attend des lignes **au clavier**, comme `cat` sans argument. `Ctrl+D` termine la saisie ; `Ctrl+C` abandonne.

</details>

---

## Palier 5 — Dépassement · C. Tester avant d'agir (ex 39 à 47)

Un script prudent regarde avant de toucher : ce qu'est un chemin, ce qu'on a le droit d'en faire, si une copie est à jour, ce que vaut vraiment un nombre.

### Ex 39 · P5 · Qu'est-ce que c'est ?

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `quoi.sh`, qui affiche ce qu'est le chemin donné en argument : `<chemin> : lien symbolique`, `dossier`, `fichier vide`, `fichier`, ou `n'existe pas`. Teste-le, dans cet ordre, avec `lien_rapport`, `donnees`, `donnees/vide.txt`, `donnees/rapport.txt` et `fantome.txt`.

**Résultat attendu :**

```text
lien_rapport : lien symbolique
donnees : dossier
donnees/vide.txt : fichier vide
donnees/rapport.txt : fichier
fantome.txt : n'existe pas
```

<details><summary>Rappel</summary>

**Rappel · plusieurs branches, plusieurs tests** — `if`, puis un ou plusieurs `elif`, puis `else` et `fi` : Bash essaie les conditions dans l'ordre et exécute la **première** qui réussit. Tests de fichiers du cours : `-e` existe, `-f` fichier ordinaire, `-d` dossier, `-L` lien symbolique, `-s` taille non nulle, `-r`, `-w`, `-x` lisible, modifiable, exécutable.

Exemple d'une autre forme : `[[ -s journal.log ]] || echo "journal vide"`.

</details>

<details><summary>Indice</summary>

Un lien vers un fichier passe aussi le test « fichier ordinaire », car le test suit le lien. Quel test faut-il donc placer en **premier** ? Et comment reconnaître un fichier vide ?

</details>

<details><summary>Solution</summary>

```bash
cat > quoi.sh << 'EOF'
#!/usr/bin/env bash
if [[ -L "$1" ]]; then
  echo "$1 : lien symbolique"
elif [[ -d "$1" ]]; then
  echo "$1 : dossier"
elif [[ -f "$1" && ! -s "$1" ]]; then
  echo "$1 : fichier vide"
elif [[ -f "$1" ]]; then
  echo "$1 : fichier"
else
  echo "$1 : n'existe pas"
fi
EOF
chmod u+x quoi.sh
./quoi.sh lien_rapport
./quoi.sh donnees
./quoi.sh donnees/vide.txt
./quoi.sh donnees/rapport.txt
./quoi.sh fantome.txt
```

**Décomposition**

- `-L` en premier : c'est le seul test qui regarde le lien lui-même, et non sa cible.
- `-f "$1" && ! -s "$1"` : un fichier ordinaire de taille nulle.
- `else` : tout le reste, donc ce qui n'existe pas.

**Erreur classique**

- Mettre `-f` avant `-L` : `lien_rapport` est annoncé comme `fichier`, parce que sa cible en est un.

</details>

### Ex 40 · P5 · Ce que j'ai le droit de faire

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `droits.sh`, qui affiche pour le fichier donné une ligne `<fichier> : lecture oui|non, ecriture oui|non`, du point de vue de l'utilisateur qui lance le script. Teste avec `donnees/rapport.txt`, `donnees/lecture_seule.txt` et `prive/secret.txt`.

**Résultat attendu :**

```text
donnees/rapport.txt : lecture oui, ecriture oui
donnees/lecture_seule.txt : lecture oui, ecriture non
prive/secret.txt : lecture non, ecriture non
```

<details><summary>Indice</summary>

Pour chaque droit, une variable qui vaut `oui` ou `non` selon le résultat d'un test : comment l'écrire sur une seule ligne avec les deux enchaînements, sur succès et sur échec ?

</details>

<details><summary>Solution</summary>

```bash
cat > droits.sh << 'EOF'
#!/usr/bin/env bash
[[ -r "$1" ]] && lecture=oui || lecture=non
[[ -w "$1" ]] && ecriture=oui || ecriture=non
echo "$1 : lecture ${lecture}, ecriture ${ecriture}"
EOF
chmod u+x droits.sh
./droits.sh donnees/rapport.txt
./droits.sh donnees/lecture_seule.txt
./droits.sh prive/secret.txt
```

**Décomposition**

- `-r` et `-w` répondent pour **toi**, compte tenu du propriétaire, du groupe et des autres (fiche mix-1).
- `test && a || b` : ici sans risque, car une affectation ne peut pas échouer.

**Exactitude**

- Le cours déconseille de mélanger `&&` et `||` sur une ligne. Il a raison en général : `a && b || c` lance aussi `c` si `b` échoue. Le mélange n'est sûr que si `b` ne peut pas échouer, comme une affectation ou un `echo`.

**Erreur classique**

- Lancer le script avec `sudo` : `root` passe outre les droits, et `-r prive/secret.txt` devient vrai. Les tests disent ce que peut faire **l'utilisateur qui lance**, pas ce qu'indiquent les droits affichés.

</details>

### Ex 41 · P5 · La copie est-elle à jour ?

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Prépare une copie, puis une modification de l'original faite après :

```bash
cp donnees/rapport.txt rapport.copie
sleep 1
echo "ajout du jour" >> donnees/rapport.txt
```

Écris `a_jour.sh original copie`, qui affiche `pas de copie` si la copie n'existe pas, `copie perimee` si l'original est **plus récent** que la copie, et `copie a jour` sinon. Teste avec `rapport.copie`, puis refais la copie et reteste, puis teste avec `absente.copie`.

**Résultat attendu :**

```text
copie perimee
copie a jour
pas de copie
```

<details><summary>Rappel</summary>

**Rappel · comparer des dates** (hors cours) — `[[ a -nt b ]]` (« newer than ») est vrai si `a` a été modifié **après** `b`, ou si `b` n'existe pas ; `-ot` (« older than ») fait l'inverse.

Exemple d'une autre forme : `[[ script.sh -ot modele.sh ]] && echo "le modele a change depuis"`.

</details>

<details><summary>Indice</summary>

Quel test d'abord, pour que l'absence de copie ne soit pas confondue avec une copie périmée ? Lequel ensuite, pour comparer les dates ?

</details>

<details><summary>Solution</summary>

```bash
cat > a_jour.sh << 'EOF'
#!/usr/bin/env bash
if [[ ! -e "$2" ]]; then
  echo "pas de copie"
elif [[ "$1" -nt "$2" ]]; then
  echo "copie perimee"
else
  echo "copie a jour"
fi
EOF
chmod u+x a_jour.sh
./a_jour.sh donnees/rapport.txt rapport.copie
cp donnees/rapport.txt rapport.copie
./a_jour.sh donnees/rapport.txt rapport.copie
./a_jour.sh donnees/rapport.txt absente.copie
```

**Décomposition**

- `-nt` compare les dates de modification.
- Après `cp`, la copie est plus récente que l'original : `copie a jour`.
- Usage réel : ne refaire une sauvegarde, une compilation ou un export que si la source a changé.

**Erreur classique**

- Tester `-nt` en premier : avec une copie absente, `-nt` est vrai, et le script annonce `copie perimee` au lieu de `pas de copie`.

</details>

### Ex 42 · P5 · Une photo, quelle que soit l'extension

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `est_photo.sh`, qui affiche `<nom> : photo` si le nom finit par `.jpg` ou `.jpeg`, **sans tenir compte des majuscules**, et `<nom> : pas une photo` sinon. Teste avec `photos/IMG_0001.JPG`, `"photos/vacances 2026.jpg"`, `photos/plage.jpeg` et `donnees/rapport.txt`.

**Résultat attendu :**

```text
photos/IMG_0001.JPG : photo
photos/vacances 2026.jpg : photo
photos/plage.jpeg : photo
donnees/rapport.txt : pas une photo
```

<details><summary>Rappel</summary>

**Rappel · comparer à un motif du shell** — Dans `[[ ]]`, `chaine == motif` accepte les caractères `*` et `?` du shell **si le motif n'est pas entre guillemets** : `[[ "$f" == *.csv ]]` est vrai pour tout nom qui finit par `.csv`. `${var,,}` donne la valeur en minuscules.

Exemple d'une autre forme : `[[ "$HOSTNAME" == srv-* ]] && echo "serveur"`.

</details>

<details><summary>Indice</summary>

Comment mettre le nom en minuscules avant de comparer ? Comment écrire « finit par l'une ou l'autre extension » dans un seul test ?

</details>

<details><summary>Solution</summary>

```bash
cat > est_photo.sh << 'EOF'
#!/usr/bin/env bash
nom="${1,,}"
if [[ "$nom" == *.jpg || "$nom" == *.jpeg ]]; then
  echo "$1 : photo"
else
  echo "$1 : pas une photo"
fi
EOF
chmod u+x est_photo.sh
./est_photo.sh photos/IMG_0001.JPG
./est_photo.sh "photos/vacances 2026.jpg"
./est_photo.sh photos/plage.jpeg
./est_photo.sh donnees/rapport.txt
```

**Décomposition**

- `${1,,}` : `photos/img_0001.jpg`, le test ne voit plus de majuscules.
- `||` **à l'intérieur** de `[[ ]]` : l'un ou l'autre motif.
- Le message affiche `$1`, le nom d'origine, pas la version en minuscules.

**Erreur classique**

- `[[ "$nom" == "*.jpg" ]]` : entre guillemets, `*` est un caractère ordinaire, et seul un fichier nommé exactement `*.jpg` correspondrait.

</details>

### Ex 43 · P5 · Une alerte de remplissage du disque

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `alerte_disque.sh`, qui mesure le pourcentage d'occupation du système de fichiers `/` et le compare à un seuil donné en argument, 80 par défaut. Au-dessus du seuil ou égal, il écrit `ALERTE : / occupe a <n> %, seuil <s> %` sur la sortie d'erreur et sort avec le code 1 ; sinon, il affiche `OK : / occupe a <n> %, seuil <s> %`. Teste sans argument, puis avec un seuil de `1`, suivi du code de retour.

**Résultat attendu :** le pourcentage dépend de ton disque. De cette forme :

```text
OK : / occupe a 3 %, seuil 80 %
ALERTE : / occupe a 3 %, seuil 1 %
1
```

<details><summary>Rappel</summary>

**Rappel · l'occupation des disques** (hors cours) — `df` affiche l'occupation des systèmes de fichiers. `df --output=pcent /` n'affiche que la colonne du pourcentage pour `/`, avec un titre : `Use%` puis, par exemple, ` 3%`.

Exemple d'une autre forme : `df -h /home` affiche taille, espace utilisé et disponible, en unités lisibles.

</details>

<details><summary>Indice</summary>

Comment garder la dernière ligne de cette sortie, puis supprimer tout ce qui n'est pas un chiffre (fiche mix-3, filtre de remplacement de caractères) ? Quel opérateur numérique veut dire « supérieur ou égal » ?

</details>

<details><summary>Solution</summary>

```bash
cat > alerte_disque.sh << 'EOF'
#!/usr/bin/env bash
seuil="${1:-80}"
occupe=$(df --output=pcent / | tail -n 1 | tr -dc '0-9')
if [[ "$occupe" -ge "$seuil" ]]; then
  echo "ALERTE : / occupe a ${occupe} %, seuil ${seuil} %" >&2
  exit 1
fi
echo "OK : / occupe a ${occupe} %, seuil ${seuil} %"
EOF
chmod u+x alerte_disque.sh
./alerte_disque.sh
./alerte_disque.sh 1
echo $?
```

**Décomposition**

- `tail -n 1` : la ligne du pourcentage, sans le titre.
- `tr -dc '0-9'` : supprime (`-d`) tout ce qui n'est **pas** (`-c`, complément) un chiffre : espaces, `%` et retour à la ligne.
- `-ge` : comparaison **numérique**.
- Usage réel : planifié dans `cron` toutes les heures, avec sa sortie d'erreur envoyée dans un journal, ce script prévient avant que le disque ne soit plein.

**Erreur classique**

- `[[ "$occupe" > "$seuil" ]]` : comparaison alphabétique, et `9` passe après `80`. Un disque à 9 % déclenche l'alerte.

</details>

### Ex 44 · P5 · Les pièges des comparaisons

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Le cours prévient que certaines comparaisons ne font pas ce qu'on croit. Lance ces lignes, mais **avant**, écris ta prédiction : `vrai` ou `faux` pour chacune ?

```bash
[[ "2" > "100" ]] && echo vrai || echo faux
[[ 2 -gt 100 ]] && echo vrai || echo faux
[[ 01 == 1 ]] && echo vrai || echo faux
[[ 01 -eq 1 ]] && echo vrai || echo faux
[[ "photo.jpg" == *.jpg ]] && echo vrai || echo faux
[[ "photo.jpg" == "*.jpg" ]] && echo vrai || echo faux
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
vrai
faux
faux
vrai
vrai
faux
```

</details>

<details><summary>Indice</summary>

`>` et `==` comparent des **chaînes**, caractère par caractère ; `-gt` et `-eq` comparent des **nombres**. Que vaut le premier caractère de chaque côté ? Et un motif entre guillemets reste-t-il un motif ?

</details>

<details><summary>Solution</summary>

Rien à corriger : la règle est de choisir l'opérateur selon ce qu'on compare.

**Décomposition**

- `"2" > "100"` : `2` vient après `1` dans l'ordre des caractères, donc vrai. `2 -gt 100` : faux, comme en calcul.
- `01 == 1` : deux chaînes différentes. `01 -eq 1` : le même nombre.
- `== *.jpg` : motif ; `== "*.jpg"` : texte exact.

**Exactitude**

- Le cours dit que `==` et `!=` « ne fonctionnent pas » sur les nombres. Plus précisément, ils fonctionnent, mais sur le **texte** : `[[ 42 == 42 ]]` est vrai, `[[ 042 == 42 ]]` est faux. Pour comparer des valeurs numériques, il faut `-eq`, `-ne`, `-lt`, `-le`, `-gt`, `-ge`.

**Erreur classique**

- Un script de supervision qui teste `[[ "$charge" > "8" ]]` : une charge de `10` n'est **pas** signalée, car `1` vient avant `8`.

</details>

### Ex 45 · P5 · Garder le code de retour exact

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `compte_existe.sh login fichier`, qui cherche si une ligne du fichier commence par `<login>:`, et distingue **trois** cas grâce au code de retour de la recherche : `<login> : compte present` (code 0), `<login> : compte absent` (code 1), ou, si le fichier est illisible, `Erreur : <fichier> illisible (code <n>)` sur la sortie d'erreur. Le script sort avec ce même code. Teste `alice` puis `zoe` dans `donnees/comptes.txt`, puis `alice` dans `fantome.txt`, en affichant chaque fois le code de retour.

**Résultat attendu :**

```text
alice : compte present
0
zoe : compte absent
1
Erreur : fantome.txt illisible (code 2)
2
```

<details><summary>Indice</summary>

Une recherche silencieuse répond par 0, 1 ou 2 (ex 4). Comment ranger ce code **tout de suite** dans une variable, puis choisir le message selon sa valeur ?

</details>

<details><summary>Solution</summary>

```bash
cat > compte_existe.sh << 'EOF'
#!/usr/bin/env bash
grep -q "^${1}:" "$2" 2>/dev/null
code=$?
case "$code" in
  0) echo "$1 : compte present" ;;
  1) echo "$1 : compte absent" ;;
  *) echo "Erreur : $2 illisible (code ${code})" >&2 ;;
esac
exit "$code"
EOF
chmod u+x compte_existe.sh
./compte_existe.sh alice donnees/comptes.txt
echo $?
./compte_existe.sh zoe donnees/comptes.txt
echo $?
./compte_existe.sh alice fantome.txt
echo $?
```

**Décomposition**

- `"^${1}:"` : le login en début de ligne, suivi de `:`. Sans le `:`, `bob` trouverait aussi `bobby`.
- `code=$?` juste après : le code ne sera pas écrasé par la commande suivante.
- `exit "$code"` : celui qui appelle le script reçoit la même information.

**Exactitude**

- Le cours prévient que `!` masque le code de retour. C'est exactement le piège évité ici : `if ! grep -q "^${1}:" "$2"` mettrait dans le même sac « compte absent » et « fichier illisible ».

**Erreur classique**

- `if ! grep -q "^${1}:" "$2"; then echo "absent"; fi` : avec `fantome.txt`, le script affirme que le compte est absent, alors qu'il n'a pas pu lire le fichier.

</details>

### Ex 46 · P5 · Des conditions groupées

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Prépare un dossier fermé, que son propriétaire ne peut pas traverser :

```bash
mkdir -p ferme && chmod 600 ferme
```

Écris `accessible.sh`, qui affiche `<chemin> : accessible` si le chemin est un fichier ordinaire **lisible**, **ou** un dossier **traversable** ; sinon `<chemin> : inaccessible`. Un seul test `[[ ]]`, avec des parenthèses, comme dans le cours. Teste avec `donnees/rapport.txt`, `prive/secret.txt`, `donnees` et `ferme`.

**Résultat attendu :**

```text
donnees/rapport.txt : accessible
prive/secret.txt : inaccessible
donnees : accessible
ferme : inaccessible
```

<details><summary>Indice</summary>

Deux groupes de deux conditions, reliés par « ou ». Quels tests pour « lisible » et pour « traversable » ? Où placer les parenthèses ?

</details>

<details><summary>Solution</summary>

```bash
cat > accessible.sh << 'EOF'
#!/usr/bin/env bash
if [[ ( -f "$1" && -r "$1" ) || ( -d "$1" && -x "$1" ) ]]; then
  echo "$1 : accessible"
else
  echo "$1 : inaccessible"
fi
EOF
chmod u+x accessible.sh
./accessible.sh donnees/rapport.txt
./accessible.sh prive/secret.txt
./accessible.sh donnees
./accessible.sh ferme
```

**Décomposition**

- `( -f && -r )` : un fichier qu'on peut lire.
- `( -d && -x )` : pour un dossier, `-x` veut dire « traversable », le droit d'y entrer (fiche mix-1).
- `ferme` a les droits `rw-` : pas de `x`, donc inaccessible.

**Erreur classique**

- Oublier les parenthèses : `&&` est prioritaire sur `||`, donc le résultat est le même ici. Mais le lecteur, lui, doit réfléchir à la priorité ; les parenthèses rendent la règle évidente.

</details>

### Ex 47 · P5 · Confirmer en retapant le nom

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Prépare un dossier à vider :

```bash
mkdir -p vieux && touch vieux/f1 vieux/f2
```

Écris `purge.sh dossier`, qui affiche `Pour vider <dossier>, retape son nom :`, lit la saisie, et ne vide le dossier que si la saisie est **exactement** son nom : il affiche alors `<dossier> vide`. Sinon, il écrit `Confirmation incorrecte, rien n'est fait` sur la sortie d'erreur et sort avec le code 1. Lance `./purge.sh vieux` en tapant `vieu`, puis relance-le en tapant `vieux`, et compte enfin ce qui reste dans `vieux`.

**Résultat attendu :** tes saisies apparaissent après chaque question.

```text
Pour vider vieux, retape son nom :
Confirmation incorrecte, rien n'est fait
Pour vider vieux, retape son nom :
vieux vide
0
```

<details><summary>Indice</summary>

Quel opérateur de `[[ ]]` teste que deux chaînes sont **différentes** ? Et quelle protection de l'ex 26 garder devant la suppression ?

</details>

<details><summary>Solution</summary>

```bash
cat > purge.sh << 'EOF'
#!/usr/bin/env bash
echo "Pour vider $1, retape son nom :"
read -r saisie
if [[ "$saisie" != "$1" ]]; then
  echo "Confirmation incorrecte, rien n'est fait" >&2
  exit 1
fi
rm -rf "${1:?}"/*
echo "$1 vide"
EOF
chmod u+x purge.sh
./purge.sh vieux
```

Tape ensuite : `vieu`, puis Entrée.

```bash
./purge.sh vieux
```

Tape ensuite : `vieux`, puis Entrée.

```bash
ls vieux | wc -l
```

**Décomposition**

- `!=` : comparaison de chaînes, exacte, caractère par caractère.
- Retaper le nom oblige à **lire** ce qu'on va détruire : c'est la confirmation qu'utilisent les grands services en ligne pour supprimer un projet.
- `${1:?}` : le garde-fou de l'ex 26 reste, même derrière la confirmation.

**Erreur classique**

- `[[ $saisie != $1 ]]` sans guillemets à droite : le côté droit devient un **motif**. Avec `./purge.sh 'v*'`, toute saisie qui commence par `v` serait acceptée.

</details>

---

## Palier 5 — Dépassement · D. Travailler sur les noms (ex 48 à 54)

Les manipulations `${ }` du cours, appliquées à ce qu'on traite tous les jours : des logins, des noms de fichiers, des dates, des numéros qu'il ne faut pas afficher en clair.

### Ex 48 · P5 · Un login propre

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `login.sh`, qui reçoit un login proposé, le met en **minuscules**, puis vérifie sa longueur : entre 3 et 8 caractères, il affiche `login : <login> (<n> caracteres)` ; sinon, il écrit `Erreur : '<login>' fait <n> caracteres (3 a 8 attendus)` sur la sortie d'erreur et sort avec le code 80. Teste avec `Alice`, `Al` et `Alexandrine`.

**Résultat attendu :**

```text
login : alice (5 caracteres)
Erreur : 'al' fait 2 caracteres (3 a 8 attendus)
Erreur : 'alexandrine' fait 11 caracteres (3 a 8 attendus)
```

<details><summary>Rappel</summary>

**Rappel · la longueur** — `${#var}` est le nombre de caractères de la valeur de `var`. Avec `$#`, il ne faut pas confondre : `$#` compte les **arguments** du script.

Exemple d'une autre forme : `mdp="secret"` ; `[[ ${#mdp} -lt 12 ]] && echo "mot de passe trop court"`.

</details>

<details><summary>Indice</summary>

Quelle forme de `${ }` met en minuscules (ex 42), et laquelle donne la longueur ? Comment écrire « moins de 3 **ou** plus de 8 » dans un seul test ?

</details>

<details><summary>Solution</summary>

```bash
cat > login.sh << 'EOF'
#!/usr/bin/env bash
login="${1,,}"
taille="${#login}"
if [[ "$taille" -lt 3 || "$taille" -gt 8 ]]; then
  echo "Erreur : '${login}' fait ${taille} caracteres (3 a 8 attendus)" >&2
  exit 80
fi
echo "login : ${login} (${taille} caracteres)"
EOF
chmod u+x login.sh
./login.sh Alice
./login.sh Al
./login.sh Alexandrine
```

**Décomposition**

- `${1,,}` : `alice`. On normalise **avant** de vérifier, pour que la règle s'applique à ce qui sera vraiment utilisé.
- `${#login}` rangé dans `taille` : la valeur sert deux fois, dans le test et dans le message.

**Erreur classique**

- `[[ "$taille" -lt 3 && "$taille" -gt 8 ]]` : aucun nombre n'est à la fois inférieur à 3 et supérieur à 8. Le test n'est jamais vrai, et `Alexandrine` est accepté.

</details>

### Ex 49 · P5 · Le jour caché dans un nom d'archive

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `date_archive.sh`, qui reçoit le chemin d'une archive comme `archives/sauve_2026-10-04.tar.gz` et affiche `<nom> : sauvegarde du <date> (annee <annee>)`, où `<nom>` est le nom sans le dossier. Teste avec les deux archives du dossier `archives`.

**Résultat attendu :**

```text
sauve_2026-10-04.tar.gz : sauvegarde du 2026-10-04 (annee 2026)
sauve_2026-10-05.tar.gz : sauvegarde du 2026-10-05 (annee 2026)
```

<details><summary>Indice</summary>

Trois coupes successives : le dossier au début, le préfixe `sauve_` au début, les extensions à la fin. Pour chacune, faut-il la plus courte ou la plus longue correspondance ? Et l'année, à quelle position commence-t-elle, sur combien de caractères ?

</details>

<details><summary>Solution</summary>

```bash
cat > date_archive.sh << 'EOF'
#!/usr/bin/env bash
nom="${1##*/}"
jour="${nom#sauve_}"
jour="${jour%%.*}"
echo "${nom} : sauvegarde du ${jour} (annee ${jour:0:4})"
EOF
chmod u+x date_archive.sh
./date_archive.sh archives/sauve_2026-10-04.tar.gz
./date_archive.sh archives/sauve_2026-10-05.tar.gz
```

**Décomposition**

- `${1##*/}` : enlève le plus long début qui finit par `/`, donc le dossier.
- `${nom#sauve_}` : enlève le préfixe.
- `${jour%%.*}` : enlève la plus longue fin qui commence par un point, donc `.tar.gz` en entier.
- `${jour:0:4}` : 4 caractères à partir de la position 0.
- Usage réel : retrouver la date d'une sauvegarde par son nom, même si le fichier a été copié et que sa date de modification a changé.

**Erreur classique**

- `${jour%.*}` (un seul `%`) : seul `.gz` part, et la date devient `2026-10-04.tar`.

</details>

### Ex 50 · P5 · Des noms de photos normalisés

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `normalise.sh`, qui renomme le fichier donné : son nom passe en minuscules, et ses espaces deviennent des `_` ; le dossier ne change pas. Le script affiche `<ancien chemin> -> <nouveau chemin>`, ou `<chemin> : deja normalise` s'il n'y a rien à changer. Il ne doit **jamais** écraser un fichier existant. Teste avec les trois photos, puis affiche le contenu de `photos`.

**Résultat attendu :**

```text
photos/IMG_0001.JPG -> photos/img_0001.jpg
photos/vacances 2026.jpg -> photos/vacances_2026.jpg
photos/plage.jpeg : deja normalise
img_0001.jpg  plage.jpeg  vacances_2026.jpg
```

<details><summary>Indice</summary>

Séparer d'abord le dossier et le nom (ex 9), transformer le nom (ex 33 et 42), puis comparer l'ancien et le nouveau nom. Quelle option du déplacement refuse d'écraser ?

</details>

<details><summary>Solution</summary>

```bash
cat > normalise.sh << 'EOF'
#!/usr/bin/env bash
dossier="${1%/*}"
nom="${1##*/}"
nouveau="${nom,,}"
nouveau="${nouveau// /_}"
if [[ "$nom" == "$nouveau" ]]; then
  echo "$1 : deja normalise"
else
  mv -n -- "$1" "${dossier}/${nouveau}"
  echo "$1 -> ${dossier}/${nouveau}"
fi
EOF
chmod u+x normalise.sh
./normalise.sh photos/IMG_0001.JPG
./normalise.sh "photos/vacances 2026.jpg"
./normalise.sh photos/plage.jpeg
ls photos
```

**Décomposition**

- `${nouveau// /_}` : **tous** les espaces deviennent `_`.
- `mv -n` : « no clobber », ne remplace jamais un fichier existant. `--` marque la fin des options, au cas où un nom commencerait par `-`.
- Usage réel : des noms sans espaces ni majuscules évitent la moitié des erreurs de scripts (ex 27).

**Erreur classique**

- `mv` sans `-n` : si `photos/img_0001.jpg` existe déjà, il est remplacé **sans question** par la photo renommée, et l'ancienne est perdue.

</details>

### Ex 51 · P5 · Changer le début et la fin d'un nom

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Une nouvelle règle de nommage arrive : les archives doivent commencer par `archive_` au lieu de `sauve_`, et finir par `.tgz` au lieu de `.tar.gz`. Écris `renomme_archive.sh`, qui renomme l'archive donnée selon cette règle, sans jamais écraser, et affiche `<ancien nom> -> <nouveau nom>`. Teste avec les deux archives, puis affiche le contenu de `archives`.

**Résultat attendu :**

```text
sauve_2026-10-04.tar.gz -> archive_2026-10-04.tgz
sauve_2026-10-05.tar.gz -> archive_2026-10-05.tgz
archive_2026-10-04.tgz  archive_2026-10-05.tgz
```

<details><summary>Rappel</summary>

**Rappel · remplacer au début ou à la fin** — `${var/#motif/rempl}` ne remplace `motif` que s'il est **au début** de la valeur ; `${var/%motif/rempl}` que s'il est **à la fin**. Ailleurs, rien ne change.

Exemple d'une autre forme : `url="http://exemple.fr"` ; `echo "${url/#http:/https:}"` affiche `https://exemple.fr`.

</details>

<details><summary>Indice</summary>

Quel caractère, après le premier `/` de `${ }`, accroche le motif au début ? Et lequel à la fin ?

</details>

<details><summary>Solution</summary>

```bash
cat > renomme_archive.sh << 'EOF'
#!/usr/bin/env bash
dossier="${1%/*}"
nom="${1##*/}"
nouveau="${nom/#sauve_/archive_}"
nouveau="${nouveau/%.tar.gz/.tgz}"
mv -n -- "$1" "${dossier}/${nouveau}"
echo "${nom} -> ${nouveau}"
EOF
chmod u+x renomme_archive.sh
./renomme_archive.sh archives/sauve_2026-10-04.tar.gz
./renomme_archive.sh archives/sauve_2026-10-05.tar.gz
ls archives
```

**Décomposition**

- `/#sauve_` : seulement en tête du nom.
- `/%.tar.gz` : seulement en fin de nom.
- Accrocher les motifs évite de toucher un `sauve_` ou un `.tar.gz` qui apparaîtraient **au milieu** d'un nom.

**Erreur classique**

- `${nom/.tar/.tgz}` : remplace le premier `.tar` trouvé, et `sauve_2026-10-04.tar.gz` devient `sauve_2026-10-04.tgz.gz`.

</details>

### Ex 52 · P5 · Masquer un numéro sensible

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Dans un journal ou un message, un numéro de compte ne doit jamais apparaître en clair. Écris `masque.sh`, qui affiche le numéro donné avec tous ses caractères remplacés par `X`, **sauf les 4 derniers**. Un numéro de 4 caractères ou moins est refusé : `Erreur : numero trop court` sur la sortie d'erreur, code 80. Teste avec `FR7630001007941234567890185`, puis avec `1234`.

**Résultat attendu :**

```text
XXXXXXXXXXXXXXXXXXXXXXX0185
Erreur : numero trop court
```

<details><summary>Indice</summary>

Deux morceaux : tout sauf les 4 derniers caractères, puis les 4 derniers. Comment extraire chacun avec `${var:pos:long}`, en comptant depuis la fin ? Et comment remplacer **chaque** caractère d'un morceau par `X` ?

</details>

<details><summary>Solution</summary>

```bash
cat > masque.sh << 'EOF'
#!/usr/bin/env bash
numero="$1"
if [[ "${#numero}" -le 4 ]]; then
  echo "Erreur : numero trop court" >&2
  exit 80
fi
debut="${numero:0:-4}"
echo "${debut//?/X}${numero: -4}"
EOF
chmod u+x masque.sh
./masque.sh FR7630001007941234567890185
./masque.sh 1234
```

**Décomposition**

- `${numero:0:-4}` : à partir de 0, tout sauf les 4 derniers caractères.
- `${debut//?/X}` : `?` correspond à **un** caractère quelconque ; chacun devient `X`.
- `${numero: -4}` : les 4 derniers caractères. L'espace avant `-4` est obligatoire.
- Usage réel : c'est ainsi que les relevés et les journaux affichent un IBAN ou un numéro fiscal.

**Erreur classique**

- `${numero:-4}` sans espace : c'est la forme « valeur par défaut » de l'ex 10. Le numéro n'étant pas vide, il s'affiche **en entier**, en clair.

</details>

### Ex 53 · P5 · Découper un chemin, même sans dossier

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `decoupe.sh`, qui affiche, pour le chemin donné, quatre lignes : `dossier : `, `nom : `, `base : ` (le nom sans sa dernière extension) et `extension : `. Un chemin sans `/` a pour dossier `.` ; un nom sans point a pour extension `(aucune)`. Teste avec `/home/maxime/entrainement/mix-5/donnees/clients.csv`, puis avec `notes`.

**Résultat attendu :**

```text
dossier : /home/maxime/entrainement/mix-5/donnees
nom : clients.csv
base : clients
extension : csv
dossier : .
nom : notes
base : notes
extension : (aucune)
```

<details><summary>Indice</summary>

Que donne `${chemin%/*}` quand le chemin ne contient aucun `/` ? Quel test avec un motif (ex 42) permet de traiter ce cas à part, et de même pour le point ?

</details>

<details><summary>Solution</summary>

```bash
cat > decoupe.sh << 'EOF'
#!/usr/bin/env bash
chemin="$1"
nom="${chemin##*/}"
if [[ "$chemin" == */* ]]; then
  dossier="${chemin%/*}"
else
  dossier="."
fi
if [[ "$nom" == *.* ]]; then
  base="${nom%.*}"
  extension="${nom##*.}"
else
  base="$nom"
  extension="(aucune)"
fi
echo "dossier : ${dossier}"
echo "nom : ${nom}"
echo "base : ${base}"
echo "extension : ${extension}"
EOF
chmod u+x decoupe.sh
./decoupe.sh /home/maxime/entrainement/mix-5/donnees/clients.csv
./decoupe.sh notes
```

**Décomposition**

- `[[ "$chemin" == */* ]]` : le chemin contient-il un `/` ?
- Sans `/`, `${chemin%/*}` ne coupe rien et rendrait `notes` comme dossier : d'où le cas à part.
- Les cas limites (pas de dossier, pas d'extension) sont ceux qui cassent les scripts en production.

**Erreur classique**

- `extension="${nom##*.}"` sans test : pour `notes`, rien n'est coupé, et l'extension annoncée est `notes`.

**Pour aller plus loin**

- `dirname chemin` et `basename chemin` (hors cours) font le même découpage, cas limites compris : `dirname notes` affiche `.`. Les ex 55 et 60 s'en servent.

</details>

### Ex 54 · P5 · Un IBAN saisi n'importe comment

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `iban.sh`, qui demande `IBAN ?`, lit la saisie, puis la **nettoie** : sans espaces et en majuscules. Si le résultat ne fait pas 27 caractères ou ne commence pas par `FR`, le script écrit `IBAN invalide : <n> caracteres, 27 attendus, commencant par FR` sur la sortie d'erreur et sort avec le code 80 ; sinon, il affiche `IBAN valide : ` suivi de l'IBAN masqué comme à l'ex 52. Lance-le en tapant `fr76 3000 1007 9412 3456 7890 185`, puis relance-le en tapant `FR76 1234`.

**Résultat attendu :** tes saisies apparaissent après chaque question.

```text
IBAN ?
IBAN valide : XXXXXXXXXXXXXXXXXXXXXXX0185
IBAN ?
IBAN invalide : 8 caracteres, 27 attendus, commencant par FR
```

<details><summary>Indice</summary>

Quelles formes de `${ }` suppriment tous les espaces (ex 33) et mettent en majuscules ? Comment écrire « ne commence pas par FR » avec un motif ?

</details>

<details><summary>Solution</summary>

```bash
cat > iban.sh << 'EOF'
#!/usr/bin/env bash
echo "IBAN ?"
read -r iban
iban="${iban// /}"
iban="${iban^^}"
if [[ "${#iban}" -ne 27 || "$iban" != FR* ]]; then
  echo "IBAN invalide : ${#iban} caracteres, 27 attendus, commencant par FR" >&2
  exit 80
fi
debut="${iban:0:-4}"
echo "IBAN valide : ${debut//?/X}${iban: -4}"
EOF
chmod u+x iban.sh
./iban.sh
```

Tape ensuite : `fr76 3000 1007 9412 3456 7890 185`, puis Entrée.

```bash
./iban.sh
```

Tape ensuite : `FR76 1234`, puis Entrée.

**Décomposition**

- `${iban// /}` : remplacement par **rien**, donc suppression de tous les espaces.
- `${iban^^}` : `fr76` devient `FR76`.
- `"$iban" != FR*` : le motif n'est pas entre guillemets, il reste un motif.
- Nettoyer d'abord, vérifier ensuite : l'utilisateur tape comme il veut, le script travaille sur une forme unique.

**Exactitude**

- Un vrai contrôle d'IBAN vérifie aussi sa **clé** (les 2 chiffres après `FR`) par un calcul modulo 97. Il faut l'arithmétique de Bash, vue dans la fiche mix-6.

**Erreur classique**

- Vérifier la longueur **avant** de nettoyer : `fr76 3000 1007 9412 3456 7890 185` compte 33 caractères avec ses espaces, et un IBAN correct est refusé.

</details>

---

## Palier 5 — Dépassement · E. Des outils complets (ex 55 à 60)

Des outils qu'on pourrait confier à un collègue : partis du modèle de l'ex 30, ils vérifient tout, disent ce qui ne va pas avec un code précis, et tournent aussi bien dans le terminal que dans `cron`.

### Ex 55 · P5 · Un outil de sauvegarde

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `sauvegarde.sh dossier [destination]`, à partir de ton modèle (ex 30) :

- un ou deux arguments, sinon `Usage : <script> dossier [destination]` sur la sortie d'erreur, code 80 ;
- `dossier` doit être un dossier lisible, sinon `Erreur : <dossier> n'est pas un dossier lisible`, code 81 ; un `/` final éventuel est retiré ;
- `destination` vaut `archives` par défaut, et elle est créée si besoin ;
- l'archive gzip s'appelle `<destination>/<nom du dossier>_<date>.tar.gz`, avec des chemins courts à l'intérieur ;
- la date est celle du jour, **sauf** si la variable `DATE_SAUVE` est déjà définie : on peut ainsi tester le script avec une date fixe ;
- l'archive est relue ; si elle est illisible : `Erreur : archive <archive> illisible`, code 82 ;
- tout va bien : `Sauvegarde OK : <archive> (<n> elements)`.

Teste, avec la date fixée pour cette seule commande : `donnees` avec la date `2026-11-07` ; `donnees/` (avec le `/`) vers `copies`, avec la date `2026-11-08`. Puis `fantome`, avec son code ; puis sans argument, avec son code.

**Résultat attendu :**

```text
Sauvegarde OK : archives/donnees_2026-11-07.tar.gz (7 elements)
Sauvegarde OK : copies/donnees_2026-11-08.tar.gz (7 elements)
Erreur : fantome n'est pas un dossier lisible
81
Usage : ./sauvegarde.sh dossier [destination]
80
```

<details><summary>Indice</summary>

Quelle forme de `${ }` donne la date du jour **seulement** si `DATE_SAUVE` est vide ? Comment donner une valeur à une variable pour une seule commande (fiche mix-3) ? Quelle coupe retire un `/` final ?

</details>

<details><summary>Solution</summary>

```bash
cat > sauvegarde.sh << 'EOF'
#!/usr/bin/env bash
set -u

# Valeurs des erreurs
ERR_PARAM=80
ERR_DOSSIER=81
ERR_ARCHIVE=82

# Variables globales
DATE_SAUVE="${DATE_SAUVE:-$(date +%F)}"

# Programme principal
if [[ "$#" -lt 1 || "$#" -gt 2 ]]; then
  echo "Usage : $0 dossier [destination]" >&2
  exit "$ERR_PARAM"
fi
dossier="${1%/}"
destination="${2:-archives}"
if [[ ! -d "$dossier" || ! -r "$dossier" ]]; then
  echo "Erreur : ${dossier} n'est pas un dossier lisible" >&2
  exit "$ERR_DOSSIER"
fi
mkdir -p "$destination" || exit "$ERR_ARCHIVE"
nom="$(basename "$dossier")"
archive="${destination}/${nom}_${DATE_SAUVE}.tar.gz"
tar -czf "$archive" -C "$(dirname "$dossier")" "$nom"
if ! tar -tzf "$archive" > /dev/null 2>&1; then
  echo "Erreur : archive ${archive} illisible" >&2
  exit "$ERR_ARCHIVE"
fi
echo "Sauvegarde OK : ${archive} ($(tar -tzf "$archive" | wc -l) elements)"
EOF
chmod u+x sauvegarde.sh
DATE_SAUVE=2026-11-07 ./sauvegarde.sh donnees
DATE_SAUVE=2026-11-08 ./sauvegarde.sh donnees/ copies
./sauvegarde.sh fantome
echo $?
./sauvegarde.sh
echo $?
```

**Décomposition**

- `DATE_SAUVE="${DATE_SAUVE:-$(date +%F)}"` : la date du jour, sauf si quelqu'un l'a fixée. En temps normal, personne ne la fixe ; pour un test, on la fixe et le résultat devient prévisible.
- `DATE_SAUVE=2026-11-07 ./sauvegarde.sh donnees` : la variable n'existe que pour cette commande.
- `${1%/}` : `donnees/` devient `donnees`, et le nom de l'archive reste propre.
- `-C "$(dirname "$dossier")" "$nom"` : des chemins courts, d'où qu'on lance le script (fiche mix-4, ex 9).

**Erreur classique**

- `archive="${destination}/${dossier}_${DATE_SAUVE}.tar.gz"` avec `donnees/` : le nom devient `copies/donnees/_2026-11-08.tar.gz`, dans un dossier `copies/donnees` qui n'existe pas, et `tar` échoue.

</details>

### Ex 56 · P5 · Diagnostiquer un compte

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `verif_compte.sh login`, qui cherche la ligne du compte dans `donnees/comptes.txt` (chemin rangé dans une variable en tête du script) et affiche `<login> : <categorie> (uid <uid>), <connexion>`, où la catégorie est `systeme` pour un uid inférieur à 1000 et `utilisateur` sinon, et la connexion `sans connexion` si le shell finit par `nologin`, `connexion par <shell>` sinon. Un compte introuvable donne `<login> : compte inconnu` sur la sortie d'erreur et le code 1. Teste `alice`, `www-data`, `carole`, puis `zoe` avec son code.

**Résultat attendu :**

```text
alice : utilisateur (uid 1000), connexion par /bin/bash
www-data : systeme (uid 33), sans connexion
carole : utilisateur (uid 1002), sans connexion
zoe : compte inconnu
1
```

<details><summary>Rappel</summary>

**Rappel · chaîne vide ou non** — Dans `[[ ]]`, `-z chaine` est vrai si la chaîne est **vide** ; `-n chaine` si elle ne l'est pas.

Exemple d'une autre forme : `[[ -n "${EDITOR:-}" ]] && echo "editeur choisi : $EDITOR"`.

</details>

<details><summary>Indice</summary>

Comment ranger la ligne trouvée dans une variable (ex 3), puis reconnaître qu'elle est vide ? Pour l'uid, quel filtre découpe sur `:` ? Pour le shell, dernier champ de la ligne, quelle coupe de `${ }` suffit ?

</details>

<details><summary>Solution</summary>

```bash
cat > verif_compte.sh << 'EOF'
#!/usr/bin/env bash
set -u
FICHIER_COMPTES="donnees/comptes.txt"
if [[ "$#" -ne 1 ]]; then
  echo "Usage : $0 login" >&2
  exit 80
fi
ligne=$(grep "^${1}:" "$FICHIER_COMPTES")
if [[ -z "$ligne" ]]; then
  echo "$1 : compte inconnu" >&2
  exit 1
fi
uid=$(echo "$ligne" | cut -d: -f3)
shell="${ligne##*:}"
if [[ "$uid" -lt 1000 ]]; then
  categorie="systeme"
else
  categorie="utilisateur"
fi
case "$shell" in
  */nologin) connexion="sans connexion" ;;
  *) connexion="connexion par ${shell}" ;;
esac
echo "$1 : ${categorie} (uid ${uid}), ${connexion}"
EOF
chmod u+x verif_compte.sh
./verif_compte.sh alice
./verif_compte.sh www-data
./verif_compte.sh carole
./verif_compte.sh zoe
echo $?
```

**Décomposition**

- `"^${1}:"` : le login exact, en début de ligne (ex 45).
- `-z "$ligne"` : rien trouvé.
- `${ligne##*:}` : tout ce qui suit le dernier `:`, donc le shell.
- `*/nologin)` : un motif de `case` ; les comptes de service n'ont pas le droit d'ouvrir une session.
- Usage réel : auditer les comptes d'un serveur. Pointe `FICHIER_COMPTES` vers `/etc/passwd`, et le même script marche sur ta machine.

**Erreur classique**

- `grep "$1" "$FICHIER_COMPTES"` sans `^` ni `:` : `root` trouverait aussi une ligne dont le dossier est `/root`, et un login partiel comme `ali` trouverait `alice`.

</details>

### Ex 57 · P5 · Un rapport par ville

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `rapport_clients.sh ville`, qui accepte la ville écrite n'importe comment (`toulouse`, `PARIS`) et la remet sous la forme du fichier : une majuscule puis des minuscules. Il compte les clients de `donnees/clients.csv` de cette ville et affiche `Clients a <Ville> (<n>) : <noms separes par un espace>`. Sans client : `Aucun client a <Ville>` sur la sortie d'erreur, code 1. Teste avec `toulouse`, `PARIS` et `nantes`.

**Résultat attendu :**

```text
Clients a Toulouse (2) : Dupont Bernard
Clients a Paris (1) : Petit
Aucun client a Nantes
```

<details><summary>Indice</summary>

Deux étapes pour la forme : tout en minuscules, puis la première lettre en majuscule. Quel motif retrouve la ville dans une ligne, sans confondre avec un nom ? Comment transformer une liste d'un nom par ligne en une seule ligne ?

</details>

<details><summary>Solution</summary>

```bash
cat > rapport_clients.sh << 'EOF'
#!/usr/bin/env bash
set -u
if [[ "$#" -ne 1 ]]; then
  echo "Usage : $0 ville" >&2
  exit 80
fi
ville="${1,,}"
ville="${ville^}"
nb=$(grep -c ";${ville};" donnees/clients.csv)
if [[ "$nb" -eq 0 ]]; then
  echo "Aucun client a ${ville}" >&2
  exit 1
fi
noms=$(grep ";${ville};" donnees/clients.csv | cut -d';' -f1 | tr '\n' ' ')
echo "Clients a ${ville} (${nb}) : ${noms% }"
EOF
chmod u+x rapport_clients.sh
./rapport_clients.sh toulouse
./rapport_clients.sh PARIS
./rapport_clients.sh nantes
```

**Décomposition**

- `${ville^}` : la **première** lettre en majuscule (`${var^^}` les met toutes).
- `";${ville};"` : la ville est le 2e champ, entourée de `;`.
- `tr '\n' ' '` : les retours à la ligne deviennent des espaces ; `${noms% }` enlève l'espace final.

**Erreur classique**

- `grep -c "$ville"` sans les `;` : une ville dont le nom est contenu dans celui d'un client, ou dans une autre ville, serait comptée à tort.

</details>

### Ex 58 · P5 · Un nettoyage avec mode essai

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Écris `nettoie.sh [-n] dossier`, qui supprime les fichiers `*.tmp` du dossier donné. Avec l'option `-n`, il ne supprime **rien** : il affiche `Seraient supprimes :` puis la liste triée. Sans `-n`, il supprime et affiche `<n> fichier(s) supprime(s) dans <dossier>`. Un argument qui n'est pas un dossier donne `Erreur : <arg> n'est pas un dossier` sur la sortie d'erreur et le code 81. Teste avec `-n bac`, puis `bac`, puis affiche le contenu de `bac`.

**Résultat attendu :**

```text
Seraient supprimes :
bac/a.tmp
bac/b.tmp
2 fichier(s) supprime(s) dans bac
garder.txt
```

<details><summary>Indice</summary>

L'option se traite comme à l'ex 35. Ensuite, la même recherche sert trois fois : pour lister, pour compter, pour supprimer. Pourquoi compter **avant** de supprimer ?

</details>

<details><summary>Solution</summary>

```bash
cat > nettoie.sh << 'EOF'
#!/usr/bin/env bash
set -u
essai=non
if [[ "${1:-}" == "-n" ]]; then
  essai=oui
  shift
fi
dossier="${1:?Usage : nettoie.sh [-n] dossier}"
if [[ ! -d "$dossier" ]]; then
  echo "Erreur : ${dossier} n'est pas un dossier" >&2
  exit 81
fi
if [[ "$essai" == "oui" ]]; then
  echo "Seraient supprimes :"
  find "$dossier" -type f -name '*.tmp' | sort
  exit 0
fi
nb=$(find "$dossier" -type f -name '*.tmp' | wc -l)
find "$dossier" -type f -name '*.tmp' -delete
echo "${nb} fichier(s) supprime(s) dans ${dossier}"
EOF
chmod u+x nettoie.sh
./nettoie.sh -n bac
./nettoie.sh bac
ls bac
```

**Décomposition**

- `-n` : le « mode essai » de nombreux outils (`rsync -n`, `make -n`) : on regarde avant de faire.
- `exit 0` après la liste : en mode essai, le script s'arrête avant toute suppression.
- Compter avant : après `-delete`, il n'y a plus rien à compter.

**Erreur classique**

- Placer le test de `-n` **après** `dossier="$1"` : `dossier` vaut `-n`, et le script répond `Erreur : -n n'est pas un dossier`.

</details>

### Ex 59 · P5 · Le shebang, pour cron

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Le cours insiste : le shebang est obligatoire, à cause de `cron` qui utilise `sh` au lieu de `bash`. Vérifie-le. Prépare un script **sans** shebang, qui marche dans ton terminal :

```bash
printf '[[ -d donnees ]] && echo "test double crochet OK"\n' > sans_shebang.sh
chmod u+x sans_shebang.sh
./sans_shebang.sh
```

Lance-le maintenant comme `cron` le ferait : environnement vide sauf `PATH=/usr/bin:/bin`, par `/bin/sh` (fiche mix-4, ex 37). Puis ajoute le shebang en 1re ligne, et relance-le de la même façon.

**Résultat attendu :**

```text
./sans_shebang.sh: 1: [[: not found
test double crochet OK
```

<details><summary>Indice</summary>

Quelle commande vide l'environnement avant de lancer un programme ? Quand un fichier exécutable n'a pas de shebang, quel shell le lit : celui qui le lance, ou Bash ?

</details>

<details><summary>Solution</summary>

```bash
env -i PATH=/usr/bin:/bin /bin/sh -c ./sans_shebang.sh
printf '#!/usr/bin/env bash\n[[ -d donnees ]] && echo "test double crochet OK"\n' > sans_shebang.sh
env -i PATH=/usr/bin:/bin /bin/sh -c ./sans_shebang.sh
```

**Décomposition**

- Sans shebang, le shell qui lance le fichier l'exécute **lui-même**. Depuis ton terminal, c'est Bash, et tout marche. Depuis `cron`, c'est `sh`, qui ne connaît pas `[[`.
- Avec le shebang, c'est le système qui lit la 1re ligne et lance Bash, quel que soit le lanceur.
- `env` est dans `/usr/bin` : le shebang `#!/usr/bin/env bash` fonctionne avec le `PATH` réduit de `cron`.

**Erreur classique**

- Tester un script uniquement depuis son terminal, puis le planifier : il échoue la nuit, avec un message que personne ne lit. Le test « comme `cron` » coûte une ligne.

</details>

### Ex 60 · P5 · Le contrôle avant la mise en service

**Dossier :** `~/entrainement/mix-5`

**Consigne :** Avant de confier `sauvegarde.sh` à `cron`, deux contrôles :

1. Fais relire les quatre outils, `sauvegarde.sh`, `verif_compte.sh`, `rapport_clients.sh` et `nettoie.sh`, par ShellCheck, et affiche `aucun defaut` seulement s'il n'a **rien** à dire.
2. Lance `sauvegarde.sh` exactement comme `cron` le fera : environnement vide sauf `PATH=/usr/bin:/bin` et `DATE_SAUVE=2026-11-09`, par `/bin/sh`, avec des chemins **absolus** pour le script, le dossier `donnees` et la destination `archives`.

**Résultat attendu :**

```text
@@OUT@@
```

<details><summary>Indice</summary>

ShellCheck réussit quand il ne trouve rien : quel enchaînement affiche un message seulement dans ce cas ? Pour le second contrôle, quelles variables donner à l'environnement vide ?

</details>

<details><summary>Solution</summary>

```bash
shellcheck sauvegarde.sh verif_compte.sh rapport_clients.sh nettoie.sh && echo "aucun defaut"
env -i PATH=/usr/bin:/bin DATE_SAUVE=2026-11-09 /bin/sh -c '/home/maxime/entrainement/mix-5/sauvegarde.sh /home/maxime/entrainement/mix-5/donnees /home/maxime/entrainement/mix-5/archives'
```

**Décomposition**

- `shellcheck`, suivi des fichiers, puis `&& echo` : ShellCheck réussit (code 0) quand il n'a rien à signaler.
- L'archive est créée à un chemin absolu ; `dirname` et `basename` donnent des chemins courts à l'intérieur.
- Le script tourne avec le `PATH` de `cron` : toutes ses commandes (`date`, `tar`, `dirname`, `basename`, `wc`) sont dans `/usr/bin` ou `/bin`.

**Erreur classique**

- Tester avec des chemins relatifs, depuis `mix-5` : tout marche, mais `cron` lance les tâches depuis ton dossier personnel (fiche mix-4, ex 39), où ni `donnees` ni `archives` n'existent.

**Pour aller plus loin**

- La ligne de crontab correspondante, pour une sauvegarde chaque nuit à 2 h 10, avec un journal : `10 2 * * * /home/maxime/entrainement/mix-5/sauvegarde.sh /home/maxime/entrainement/mix-5/donnees /home/maxime/entrainement/mix-5/archives >> /home/maxime/entrainement/mix-5/sauvegarde.log 2>&1`. Ici, aucun `%` à protéger : la date est calculée **dans** le script.

</details>

---

## Mémo de la fiche

```text
#!/usr/bin/env bash ; chmod u+x s.sh ; ./s.sh       → écrire, autoriser, lancer
$0 $1 $# "$@" shift ; read -r -p "question " var    → arguments, saisies
${v:-defaut} ${v:?message} ${#v} ${v,,} ${v^^} ${v^} → défaut, garde-fou, longueur, casse
${v#m} ${v##m} ${v%m} ${v%%m} ${v:p:l} ${v//m/r}    → couper, extraire, remplacer
$( ) ; code=$? ; exit 80 ; echo "message" >&2       → capturer, codes, erreurs
[[ -f -d -L -s -r -w -x -nt ]] ; -eq -ne -lt -ge    → tests de fichiers, de nombres
[[ $a == *.jpg ]] ; [[ $a =~ ^[0-9]+$ ]] ; -z -n    → motif, expression régulière, vide
if elif else fi ; case "$x" in a|b) ;; *) ;; esac   → choisir
set -u ; set -e ; bash -x ; bash -n ; shellcheck    → fiabiliser
env -i PATH=/usr/bin:/bin /bin/sh -c ./s.sh         → tester comme cron
```

## Je sais faire

- [ ] écrire un script avec le bon shebang, le rendre exécutable et le lancer de plusieurs façons ;
- [ ] recevoir des arguments, les transmettre intacts, traiter une option, poser une question avec une valeur par défaut ;
- [ ] vérifier ce que je reçois (nombre d'arguments, entier, fichier lisible) avant d'agir ;
- [ ] renvoyer un code de retour précis et écrire les erreurs sur la sortie d'erreur ;
- [ ] choisir entre plusieurs cas avec `if`, `elif` et `case`, sans tomber dans les pièges des comparaisons ;
- [ ] découper, transformer et masquer des noms et des numéros avec `${ }` ;
- [ ] trouver une erreur avec `-x`, `-u`, `bash -n` et ShellCheck, et protéger une suppression ;
- [ ] tester un script dans les conditions de `cron` avant de le planifier.

*Après la fiche, réponds : « suite », « encore », « plus facile », « plus dur », ou « bloqué ex N : ma commande → ce que j'obtiens ».*
