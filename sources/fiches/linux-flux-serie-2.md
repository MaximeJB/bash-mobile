# Linux · Flux et filtres — Série 2 : Tubes et affichage

**Notions couvertes :** le tube `|`, `head` et `tail` (`-n N`, `-n +N`, `-f`), `wc -l` en bout de tube, `more`, `less`, `tee` et `tee -a`. En révision : les redirections de la série 1.

**Paliers :** P1 Échauffement ×10 · P2 Assemblage ×10 · P3 Niveau cours ×8 · P5 Dépassement ×2

**Durée estimée :** 1 h à 1 h 15 (préparation 5 min, puis 1 à 3 min par exercice).

**Vérifié sur :** Ubuntu 24.04 (GNU coreutils 9.4, bash 5.2, util-linux 2.39, less 590), utilisateur non-root, système en anglais puis en français. Chaque résultat attendu est la sortie réelle des commandes.

**Plan :** Mode d'emploi · 0. Préparation · Palier 1 (ex 1 à 10) · Palier 2 (ex 11 à 20) · Palier 3 (ex 21 à 28) · Palier 5 (ex 29 et 30) · Mémo · Je sais faire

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
- **Exercices de prédiction (6, 24, 30) :** écris d'abord ta prédiction. Le résultat attendu est replié pour ne pas te la souffler.
- **Messages d'erreur :** ils sont donnés en anglais, avec la version française juste en dessous. Ton système affiche l'une ou l'autre selon sa langue (vu en série 1, bloc 2).
- **Clavier AZERTY :** le tube `|` se tape avec `AltGr+6`.
- **Commande qui ne rend pas la main :** `q` pour quitter `more` et `less` ; `Ctrl+C` pour arrêter `tail -f` ou une commande qui attend le clavier par erreur.

---

## 0. Préparation (environ 5 min)

Même méthode qu'en série 1 : pour chaque bloc, sélectionne tout le texte gris, `Ctrl+C`, colle dans le terminal Ubuntu (clic droit, `Ctrl+Shift+V`, ou `Ctrl+V` dans VS Code), puis **appuie sur Entrée** : un bloc collé ne s'exécute pas tout seul.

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

C'est le même dossier qu'en série 1. Les fichiers de la série 1 y restent : ils ne gênent pas, et les noms de la série 2 sont tous nouveaux.

⚠️ Chaque nouveau terminal démarre dans ton dossier personnel `~`. Refais `cd ~/entrainement/flux` à chaque fois.

### 0.2 Bloc 2 — vérifier les outils et le système

Copie-colle ce bloc, puis Entrée :

```bash
for o in ip less more; do command -v $o >/dev/null && echo "$o OK" || echo "$o MANQUANT"; done
echo "LANG=$LANG"
ls --version
```

Tu dois voir ceci, suivi de quelques lignes de copyright de `ls --version`, à ignorer :

```text
ip OK
less OK
more OK
LANG=C.UTF-8
ls (GNU coreutils) 9.4
```

- **Si un outil est `MANQUANT` :** tape `sudo apt update && sudo apt install -y iproute2 less util-linux`. Ton mot de passe Linux est demandé, et rien ne s'affiche pendant que tu le tapes : c'est normal. `ip` est dans le paquet `iproute2`, `more` dans `util-linux`.
- **Langue :** avec `LANG=C.UTF-8` (ou une valeur qui commence par `en_`), les messages sont en anglais ; avec `fr_FR.UTF-8`, en français.
- **Version :** les mêmes remarques qu'en série 1 s'appliquent. `GNU coreutils 9.4` (Ubuntu 24.04) : tout est identique à cette fiche. `uutils coreutils` (Ubuntu 26.04) : mêmes commandes et mêmes contenus, mais certains messages en français sont formulés autrement.

### 0.3 Bloc 3 — créer les fichiers de données

Ce bloc est long : vérifie que ta sélection va jusqu'au **dernier** `EOF`. Copie-colle-le, puis Entrée.

```bash
cd ~/entrainement/flux
cat > journal.log << 'EOF'
08:00 info demarrage du serveur
08:05 info connexion de alice
08:12 alerte disque plein a 80
08:20 info connexion de bruno
08:31 erreur port 8080 indisponible
08:45 info sauvegarde lancee
09:02 info connexion de chloe
09:10 alerte transport des sauvegardes lent
09:25 info sauvegarde terminee
09:40 erreur connexion refusee pour david
09:55 info deconnexion de alice
10:00 info arret du serveur
EOF
cat > prets.txt << 'EOF'
titre;auteur;emprunteur;jours
germinal;zola;martin;12
candide;voltaire;durand;9
les miserables;hugo;martin;100
nadja;breton;petit;10
madame bovary;flaubert;leroy;21
le horla;maupassant;martin;5
bel ami;maupassant;durand;30
la peste;camus;moreau;14
martin eden;london;petit;45
EOF
mkdir -p rapports
cat > rapports/lundi.txt << 'EOF'
rapport du lundi : 3 incidents
EOF
cat > rapports/mardi.txt << 'EOF'
rapport du mardi : 0 incident
EOF
cat > rapports/mercredi.txt << 'EOF'
rapport du mercredi : 1 incident
EOF
cat > rapports/vendredi.txt << 'EOF'
rapport du vendredi : 2 incidents
EOF
```

Tu dois voir : le terminal réaffiche les lignes collées (parfois avec `> ` devant), puis l'invite revient, **sans aucun message**. La vérification se fait avec le bloc 4.

Si l'invite reste bloquée sur `> `, il manquait le dernier `EOF` dans ta sélection : tape `EOF` puis Entrée, et recolle le bloc 3 en entier.

Ce que contiennent ces fichiers :

- `journal.log` : le journal d'un serveur, **12 lignes**, « heure type message » séparés par des espaces ;
- `prets.txt` : les prêts d'une bibliothèque, une **ligne d'en-tête** puis 9 prêts, champs `titre;auteur;emprunteur;jours` séparés par `;` ;
- `rapports/` : un dossier de 4 petits rapports (lundi, mardi, mercredi, vendredi).

Ces noms ne doivent **pas** exister, ils servent à provoquer des erreurs : `fantome.txt`, `absent.log`, `rapports/jeudi.txt`.

### 0.4 Bloc 4 — vérifier que tout est en place

Copie-colle ce bloc, puis Entrée :

```bash
ls -l journal.log prets.txt
ls rapports
ls -l /usr/share/common-licenses/GPL-3
```

Tu dois voir ceci. La date, l'heure et parfois les droits (`-rw-rw-r--`) diffèrent chez toi :

```text
-rw-r--r-- 1 maxime maxime 395 Nov  1 15:00 journal.log
-rw-r--r-- 1 maxime maxime 276 Nov  1 15:00 prets.txt
lundi.txt  mardi.txt  mercredi.txt  vendredi.txt
-rw-r--r-- 1 root root 35149 Jan 30  2025 /usr/share/common-licenses/GPL-3
```

- Ce qui compte, ce sont les **tailles 395 et 276**. Une taille différente (par exemple 407 pour `journal.log`) veut dire que le collage a été abîmé ou fait depuis Windows : recolle le bloc 3.
- La dernière ligne est le texte de la licence GPL, livré avec Ubuntu. C'est un long texte (674 lignes) qui sert pour `more` et `less`. Sa date peut différer, mais la ligne doit exister.
- Si un fichier de données est abîmé pendant la série, recolle simplement le bloc 3, puis Entrée.

---

## Palier 1 — Échauffement (ex 1 à 10)

Une notion nouvelle par exercice, une seule commande à trouver. Sa syntaxe est dans le **Rappel** replié de l'exercice : ne l'ouvre que si tu en as besoin.

### Ex 1 · P1 · head

**Dossier :** `~/entrainement/flux`

**Consigne :** `journal.log` contient 12 lignes. Affiche son début avec `head`, **sans option**. Combien de lignes s'affichent, et quelle est la dernière affichée ?

**Résultat attendu :**

```text
08:00 info demarrage du serveur
08:05 info connexion de alice
08:12 alerte disque plein a 80
08:20 info connexion de bruno
08:31 erreur port 8080 indisponible
08:45 info sauvegarde lancee
09:02 info connexion de chloe
09:10 alerte transport des sauvegardes lent
09:25 info sauvegarde terminee
09:40 erreur connexion refusee pour david
```

<details><summary>Rappel</summary>

**Rappel · `head`** — `head f` affiche le **début** du fichier `f`.

</details>

<details><summary>Indice</summary>

Le nom du fichier se place après la commande, comme pour `cat`.

</details>

<details><summary>Solution</summary>

```bash
head journal.log
```

**Décomposition**

- `head` sans option affiche les **10 premières lignes** : de `08:00` à `09:40`.
- Les 2 dernières lignes du fichier (`09:55` et `10:00`) ne s'affichent pas.
- Si un fichier a 10 lignes ou moins, `head` l'affiche en entier.

**Erreur classique**

- `head` seul, sans nom de fichier : il attend le clavier, comme `cat` en série 1. Sors avec `Ctrl+C`.

</details>

### Ex 2 · P1 · head -n

**Dossier :** `~/entrainement/flux`

**Consigne :** Affiche la ligne d'en-tête de `prets.txt` et les 2 premiers prêts, rien de plus.

**Résultat attendu :**

```text
titre;auteur;emprunteur;jours
germinal;zola;martin;12
candide;voltaire;durand;9
```

<details><summary>Rappel</summary>

**Rappel · `-n N`** — `head -n N f` affiche les N premières lignes de `f`, au lieu de 10.

</details>

<details><summary>Indice</summary>

L'en-tête plus 2 prêts : combien de lignes en tout, en partant du début ?

</details>

<details><summary>Solution</summary>

```bash
head -n 3 prets.txt
```

**Décomposition**

- `-n 3` : les 3 premières lignes, soit l'en-tête (ligne 1) et les 2 premiers prêts (lignes 2 et 3).
- La forme courte `head -3 prets.txt` donne le même résultat, mais le cours utilise `-n 3`.

**Erreur classique**

- `head -n 2` : tu oublies que l'en-tête compte comme une ligne, et tu n'obtiens qu'un seul prêt.

</details>

### Ex 3 · P1 · tail

**Dossier :** `~/entrainement/flux`

**Consigne :** Affiche les 2 derniers événements de `journal.log`.

**Résultat attendu :**

```text
09:55 info deconnexion de alice
10:00 info arret du serveur
```

<details><summary>Rappel</summary>

**Rappel · `tail`** — `tail f` affiche la **fin** du fichier `f` : les 10 dernières lignes par défaut. Il accepte la même option `-n N` que `head`.

</details>

<details><summary>Indice</summary>

`head` montre le début ; quelle commande montre la fin ?

</details>

<details><summary>Solution</summary>

```bash
tail -n 2 journal.log
```

**Décomposition**

- `tail` : la fin du fichier.
- `-n 2` : les 2 dernières lignes.
- Sans option, `tail journal.log` afficherait les 10 dernières, de `08:12` à `10:00`.

**Erreur classique**

- `head -n 2 journal.log` : les 2 **premières** lignes (`08:00`, `08:05`).

</details>

### Ex 4 · P1 · tail -n +N

**Dossier :** `~/entrainement/flux`

**Consigne :** Affiche `prets.txt` **sans sa ligne d'en-tête** : tous les prêts, rien d'autre.

**Résultat attendu :**

```text
germinal;zola;martin;12
candide;voltaire;durand;9
les miserables;hugo;martin;100
nadja;breton;petit;10
madame bovary;flaubert;leroy;21
le horla;maupassant;martin;5
bel ami;maupassant;durand;30
la peste;camus;moreau;14
martin eden;london;petit;45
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
tail -n +2 prets.txt
```

**Décomposition**

- `-n +2` : à partir de la ligne 2, jusqu'à la fin. Le fichier fait 10 lignes, il en reste 9 : tous les prêts, sans l'en-tête.
- C'est **la** méthode pour retirer une ligne d'en-tête. Elle marche quelle que soit la longueur du fichier.

**Erreurs classiques**

- `tail -n 2 prets.txt` (sans `+`) : seulement les 2 derniers prêts.
- `tail -n +1` : à partir de la ligne 1, donc tout le fichier, en-tête compris.
- `tail -n 2+ prets.txt` (le `+` mal placé) : `tail: invalid number of lines: ‘2+’`
  (FR : `tail: nombre de lignes incorrect: «2+»`)

</details>

### Ex 5 · P1 · le tube `|`

**Dossier :** `~/entrainement/flux`

**Consigne :** Affiche le nombre de fichiers du dossier `rapports`, sans créer de fichier intermédiaire. Seul le nombre doit s'afficher.

**Résultat attendu :**

```text
4
```

<details><summary>Rappel</summary>

**Rappel · le tube `|`** — `cmd1 | cmd2` : la sortie (flux 1) de `cmd1` devient l'entrée (flux 0) de `cmd2`, sans fichier intermédiaire. `AltGr+6` sur un clavier AZERTY.

`cmd2` doit être un **filtre**, c'est-à-dire une commande qui lit son entrée standard : `wc`, `head`, `tail`, `cat`, `less`… `ls` n'en est pas un.

</details>

<details><summary>Indice</summary>

Une commande liste les fichiers, une autre compte des lignes. Il reste à brancher la sortie de la première sur l'entrée de la seconde.

</details>

<details><summary>Solution</summary>

```bash
ls rapports | wc -l
```

**Décomposition**

- `ls rapports` : la liste des fichiers du dossier, sur le flux 1.
- `|` : ce flux part dans le tube au lieu de l'écran.
- `wc -l` : lit le tube (son flux 0) et compte les lignes.
- Ça marche parce que, vers un tube comme vers un fichier, `ls` écrit **un nom par ligne** (série 1, ex 16) : 4 lignes = 4 fichiers.

**Erreur classique**

- `ls rapports | wc -l rapports` : `wc` reçoit un nom (`rapports`), donc il **ignore le tube** et essaie de lire le dossier :
  `wc: rapports: Is a directory` puis `0 rapports`
  (FR : `wc: rapports: est un dossier`)

</details>

### Ex 6 · P1 · les erreurs et le tube (prédiction)

**Dossier :** `~/entrainement/flux`

**Consigne :** Avant de lancer cette commande, écris ta prédiction : quelles lignes s'afficheront, et quel nombre ? `fantome.txt` n'existe pas.

```bash
ls journal.log prets.txt fantome.txt | wc -l
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
ls: cannot access 'fantome.txt': No such file or directory
2
```

En français : `ls: impossible d'accéder à 'fantome.txt': Aucun fichier ou dossier de ce nom`, puis `2`.

</details>

<details><summary>Rappel</summary>

**Rappel · ce que transporte le tube** — le tube ne transporte que le **flux 1**. Le flux 2 (les erreurs) n'y entre pas : il va là où il allait déjà, l'écran par défaut.

</details>

<details><summary>Indice</summary>

Parmi les lignes que produit `ls`, lesquelles sortent par le flux 1 ? Ce sont les seules que `wc` reçoit.

</details>

<details><summary>Solution</summary>

```bash
ls journal.log prets.txt fantome.txt | wc -l
```

**Décomposition**

- `ls` produit 2 noms sur le flux 1 : ils passent dans le tube, et `wc -l` en compte **2**.
- Le message sur `fantome.txt` sort par le flux 2 : il ne passe **pas** dans le tube, il s'affiche directement à l'écran.
- Le cours le dit ainsi : « les erreurs ne passent pas dans le tube ».

**Erreur de raisonnement classique**

- Prédire `3` : ce serait vrai seulement si les erreurs entraient dans le tube. Tu verras comment les y faire entrer à l'ex 30.

</details>

### Ex 7 · P1 · more

**Dossier :** `~/entrainement/flux`

**Consigne :** La licence `/usr/share/common-licenses/GPL-3` fait 674 lignes. Lis-la page par page avec `more` : avance de deux pages, puis quitte avant la fin.

**Résultat attendu :**

- Le haut du texte s'affiche, avec `GNU GENERAL PUBLIC LICENSE` et `Version 3, 29 June 2007`.
- En bas de l'écran, une ligne comme `--More--(3%)` (FR : `--Plus--(3%)`). Le pourcentage dépend de la hauteur de ta fenêtre, et il augmente à chaque page.
- Après avoir quitté, l'invite revient.

<details><summary>Rappel</summary>

**Rappel · `more`** — `more f` affiche `f` page par page, en avançant seulement. `Espace` = page suivante, `Entrée` = ligne suivante, `q` = quitter.

</details>

<details><summary>Indice</summary>

Le chemin complet se donne comme n'importe quel nom de fichier. Pour éviter les fautes de frappe, tape le début (`/usr/share/com`) et appuie sur `Tab` : le terminal complète tout seul.

</details>

<details><summary>Solution</summary>

```bash
more /usr/share/common-licenses/GPL-3
```

Puis `Espace`, `Espace`, et `q`.

**Décomposition**

- `more` remplit l'écran, puis attend ta touche.
- `Espace` affiche la page suivante ; le pourcentage indique où tu en es dans le fichier.
- `q` quitte immédiatement, sans aller jusqu'à la fin.

**Erreur classique**

- Tester `more` sur un petit fichier comme `journal.log` : il tient dans l'écran, donc `more` l'affiche d'un coup et rend la main, sans ligne `--More--`. Ce n'est pas une panne.

</details>

### Ex 8 · P1 · less

**Dossier :** `~/entrainement/flux`

**Consigne :** Ouvre la même licence avec `less`. Cherche le mot `warranty`, passe à l'occurrence suivante, reviens au tout début du texte, puis quitte.

**Résultat attendu :**

- Après la recherche, l'affichage se place sur la première ligne qui contient `warranty`, avec le mot en surbrillance : `that there is no warranty for this free software.  For both users' and`
- L'occurrence suivante descend plus bas dans le texte ; le retour au début réaffiche `GNU GENERAL PUBLIC LICENSE`.
- Si tu cherches un mot absent, `less` affiche `Pattern not found  (press RETURN)`. `less` n'est pas traduit en français.

<details><summary>Rappel</summary>

**Rappel · `less`** — `less f` : lecture avec navigation libre. Flèches `↑` `↓`, `Espace` (page suivante), `b` (page précédente), `g` (début), `G` (fin), `/mot` puis Entrée (chercher), `n` (occurrence suivante), `q` (quitter).

</details>

<details><summary>Indice</summary>

La recherche commence par une barre oblique, tapée directement dans `less`. Les touches pour revenir au début et quitter sont dans le rappel.

</details>

<details><summary>Solution</summary>

```bash
less /usr/share/common-licenses/GPL-3
```

Puis tape `/warranty` et Entrée, puis `n`, puis `g`, puis `q`.

**Décomposition**

- `/warranty` + Entrée : cherche le mot vers le bas et s'y place.
- `n` : occurrence suivante (le texte en contient 10 en minuscules).
- `g` : retour à la première ligne. `q` : quitter.
- Contrairement à `more`, `less` permet de remonter (`b`, `↑`) et de chercher.

**Erreur classique**

- Chercher `Warranty` ou `WARRANTY` : la recherche est sensible à la casse, elle ne trouve pas les mêmes lignes.

</details>

### Ex 9 · P1 · tee

**Dossier :** `~/entrainement/flux`

**Consigne :** En **une seule ligne de commande**, affiche les 3 premières lignes de `journal.log` à l'écran **et** enregistre-les dans `debut.txt`. Vérifie ensuite le fichier.

**Résultat attendu :**

- À l'écran :

```text
08:00 info demarrage du serveur
08:05 info connexion de alice
08:12 alerte disque plein a 80
```

- Contenu de `debut.txt` : les mêmes 3 lignes.

<details><summary>Rappel</summary>

**Rappel · `tee`** — `tee f` est un filtre en forme de T : ce qu'il reçoit par son entrée, il l'écrit dans le fichier `f` (écrasé) **et** le renvoie sur sa sortie (l'écran, ou la commande suivante). Il se place donc après un tube.

</details>

<details><summary>Indice</summary>

Produis d'abord les 3 lignes (ex 2). Puis fais-les passer par la commande en forme de T.

</details>

<details><summary>Solution</summary>

```bash
head -n 3 journal.log | tee debut.txt
cat debut.txt
```

**Décomposition**

- `head -n 3 journal.log` : les 3 premières lignes.
- `| tee debut.txt` : `tee` les écrit dans `debut.txt` et les recopie sur sa sortie, donc à l'écran.

**Erreurs classiques**

- `head -n 3 journal.log > debut.txt` : le fichier est rempli, mais rien ne s'affiche.
- `tee debut.txt` sans tube devant : `tee` attend le clavier. Sors avec `Ctrl+C`.

</details>

### Ex 10 · P1 · tee -a

**Dossier :** `~/entrainement/flux`

**Consigne :** Ajoute à la fin de `debut.txt` (ex 9) les 2 dernières lignes de `journal.log`, en les voyant aussi à l'écran. Vérifie le fichier.

**Résultat attendu :**

- À l'écran :

```text
09:55 info deconnexion de alice
10:00 info arret du serveur
```

- Contenu de `debut.txt` :

```text
08:00 info demarrage du serveur
08:05 info connexion de alice
08:12 alerte disque plein a 80
09:55 info deconnexion de alice
10:00 info arret du serveur
```

<details><summary>Rappel</summary>

**Rappel · `tee -a`** — `-a` (pour *append*, ajouter) : `tee` ajoute à la fin du fichier au lieu de l'écraser. C'est à `tee` ce que `>>` est à `>`.

</details>

<details><summary>Indice</summary>

Même construction qu'à l'ex 9, mais cette fois `tee` ne doit pas effacer le fichier.

</details>

<details><summary>Solution</summary>

```bash
tail -n 2 journal.log | tee -a debut.txt
cat debut.txt
```

**Décomposition**

- `tail -n 2 journal.log` : les 2 dernières lignes.
- `| tee -a debut.txt` : `tee` les ajoute à la fin de `debut.txt` et les affiche.

**Erreurs classiques**

- `tee` sans `-a` : `debut.txt` ne contient plus que les 2 dernières lignes.
- Les 2 lignes apparaissent deux fois : tu as lancé la commande deux fois. Relance la commande de l'ex 9 (elle recrée le fichier), puis celle-ci une seule fois.

</details>

---

## Palier 2 — Assemblage (ex 11 à 20)

Deux notions déjà vues à combiner, donc pas de rappel. Si tu as oublié une syntaxe, rouvre le rappel de l'exercice du palier 1 qui l'a introduite, ou regarde le mémo en fin de fichier.

### Ex 11 · P2 · head + tail

**Dossier :** `~/entrainement/flux`

**Consigne :** Affiche uniquement la **5e ligne** de `journal.log`.

**Résultat attendu :**

```text
08:31 erreur port 8080 indisponible
```

<details><summary>Indice</summary>

Garde d'abord les 5 premières lignes. Parmi elles, laquelle veux-tu ?

</details>

<details><summary>Solution</summary>

```bash
head -n 5 journal.log | tail -n 1
```

**Décomposition**

- `head -n 5 journal.log` : les lignes 1 à 5.
- `| tail -n 1` : la dernière de ces 5 lignes, c'est-à-dire la 5e du fichier.
- Recette à retenir : la ligne N = `head -n N` puis `tail -n 1`.

**Erreur classique**

- Mettre le nom du fichier à la fin : `head -n 5 | tail -n 1 journal.log`. `tail` lit le fichier et affiche sa dernière ligne (`10:00 info arret du serveur`), pendant que `head`, sans fichier, attend le clavier : le terminal semble bloqué. Sors avec `Ctrl+C`.

</details>

### Ex 12 · P2 · tail -n +N + wc -l

**Dossier :** `~/entrainement/flux`

**Consigne :** Combien de prêts contient `prets.txt`, sans compter la ligne d'en-tête ? Seul le nombre doit s'afficher.

**Résultat attendu :**

```text
9
```

<details><summary>Indice</summary>

Retire d'abord l'en-tête, puis compte ce qui reste.

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 prets.txt | wc -l
```

**Décomposition**

- `tail -n +2 prets.txt` : tout le fichier sauf l'en-tête (9 lignes).
- `| wc -l` : compte ces lignes. Le nombre arrive seul, puisque `wc` lit un tube et pas un fichier nommé.

**Erreur classique**

- `wc -l prets.txt` : `10 prets.txt`. L'en-tête est compté, et le nom s'affiche.

</details>

### Ex 13 · P2 · head + `>`

**Dossier :** `~/entrainement/flux`

**Consigne :** Enregistre dans `extrait.txt` l'en-tête de `prets.txt` et ses 3 premiers prêts, sans rien afficher.

**Résultat attendu :**

- À l'écran : rien.
- Contenu de `extrait.txt` :

```text
titre;auteur;emprunteur;jours
germinal;zola;martin;12
candide;voltaire;durand;9
les miserables;hugo;martin;100
```

<details><summary>Indice</summary>

Combien de lignes depuis le début du fichier ? Et comment envoyer un résultat dans un fichier plutôt qu'à l'écran (série 1) ?

</details>

<details><summary>Solution</summary>

```bash
head -n 4 prets.txt > extrait.txt
cat extrait.txt
```

**Décomposition**

- `head -n 4 prets.txt` : l'en-tête et les 3 premiers prêts.
- `> extrait.txt` : la sortie va dans le fichier, qui est créé ou écrasé.

**Erreur classique**

- `head -n 4 prets.txt | extrait.txt` : après un tube, il faut une **commande**, pas un fichier. Le shell répond `command not found`. Pour écrire dans un fichier, c'est `>`.

</details>

### Ex 14 · P2 · tail + `>>`

**Dossier :** `~/entrainement/flux`

**Consigne :** Complète `extrait.txt` (ex 13) avec le **dernier** prêt de `prets.txt`, sans rien afficher.

**Résultat attendu :** contenu de `extrait.txt` :

```text
titre;auteur;emprunteur;jours
germinal;zola;martin;12
candide;voltaire;durand;9
les miserables;hugo;martin;100
martin eden;london;petit;45
```

<details><summary>Indice</summary>

Une seule ligne, prise à la fin du fichier ; et un ajout, pas un écrasement.

</details>

<details><summary>Solution</summary>

```bash
tail -n 1 prets.txt >> extrait.txt
cat extrait.txt
```

**Décomposition**

- `tail -n 1 prets.txt` : la dernière ligne.
- `>> extrait.txt` : ajoutée à la fin du fichier.

**Erreur classique**

- `>` au lieu de `>>` : `extrait.txt` ne contient plus que `martin eden;london;petit;45`. Relance l'ex 13, puis celui-ci.

</details>

### Ex 15 · P2 · ls + head

**Dossier :** `~/entrainement/flux`

**Consigne :** Affiche seulement les 2 premiers noms du dossier `rapports`.

**Résultat attendu :**

```text
lundi.txt
mardi.txt
```

<details><summary>Indice</summary>

La liste produite par `ls` peut être filtrée comme le contenu d'un fichier, à condition de passer par un tube.

</details>

<details><summary>Solution</summary>

```bash
ls rapports | head -n 2
```

**Décomposition**

- `ls rapports` : la liste triée par ordre alphabétique (lundi, mardi, mercredi, vendredi), un nom par ligne puisqu'elle part dans un tube.
- `| head -n 2` : les 2 premières lignes.

**Erreur classique**

- `head -n 2 rapports` : `head` ne lit pas un dossier.
  `head: error reading 'rapports': Is a directory`
  (FR : `head: erreur de lecture dans 'rapports': est un dossier`)

</details>

### Ex 16 · P2 · cat + wc -l

**Dossier :** `~/entrainement/flux`

**Consigne :** Combien de lignes au total dans `journal.log` et `prets.txt` réunis ? Seul le nombre doit s'afficher.

**Résultat attendu :**

```text
22
```

<details><summary>Indice</summary>

Mets les deux fichiers bout à bout (série 1), puis compte ce qui sort.

</details>

<details><summary>Solution</summary>

```bash
cat journal.log prets.txt | wc -l
```

**Décomposition**

- `cat journal.log prets.txt` : les 12 + 10 lignes à la suite.
- `| wc -l` : un seul nombre, sans nom.

**Erreur classique**

- `wc -l journal.log prets.txt` : le total est bien là, mais avec une ligne par fichier et les noms :
  ` 12 journal.log`, ` 10 prets.txt`, ` 22 total`.

</details>

### Ex 17 · P2 · `2>` + tube

**Dossier :** `~/entrainement/flux`

**Consigne :** Parmi `journal.log`, `prets.txt` et `fantome.txt`, compte avec `ls` ceux qui existent. Seul le nombre doit s'afficher, **sans** message d'erreur.

**Résultat attendu :**

```text
2
```

<details><summary>Indice</summary>

L'erreur ne passe pas dans le tube (ex 6) : il faut la jeter avant. Sur quelle commande la redirection doit-elle porter ?

</details>

<details><summary>Solution</summary>

```bash
ls journal.log prets.txt fantome.txt 2> /dev/null | wc -l
```

**Décomposition**

- `2> /dev/null` est placé **avant** le tube : il porte sur `ls`, qui est la commande qui produit l'erreur.
- `| wc -l` compte les 2 noms trouvés.

**Erreur classique**

- Placer la redirection à la fin : `… | wc -l 2> /dev/null`. Elle porte alors sur `wc`, qui ne produit aucune erreur : le message de `ls` s'affiche toujours.

</details>

### Ex 18 · P2 · cat + less

**Dossier :** `~/entrainement/flux`

**Consigne :** Lis dans `less` le journal suivi des prêts, comme un seul texte. Va à la fin, puis quitte.

**Résultat attendu :**

- `less` affiche le début du journal. Si ta fenêtre est assez haute, tout tient sur un écran.
- À la fin du texte, la dernière ligne est `martin eden;london;petit;45`, et `(END)` apparaît en bas.
- Après avoir quitté, l'invite revient.

<details><summary>Indice</summary>

`less` est aussi un filtre : il peut lire ce qui arrive par un tube.

</details>

<details><summary>Solution</summary>

```bash
cat journal.log prets.txt | less
```

Puis `G`, puis `q`.

**Décomposition**

- `cat journal.log prets.txt` : les deux fichiers bout à bout.
- `| less` : `less` lit le tube au lieu d'un fichier. Pratique pour lire une sortie trop longue pour l'écran.
- `G` : aller à la fin. `q` : quitter.

**Erreur classique**

- Croire que le terminal est bloqué : `less` attend tes touches. Quitte avec `q`.

</details>

### Ex 19 · P2 · tail -n +N + head

**Dossier :** `~/entrainement/flux`

**Consigne :** Affiche les 3 premiers prêts de `prets.txt`, **sans** l'en-tête.

**Résultat attendu :**

```text
germinal;zola;martin;12
candide;voltaire;durand;9
les miserables;hugo;martin;100
```

<details><summary>Indice</summary>

Deux étapes : enlever l'en-tête, puis garder le début de ce qui reste. L'ordre des deux étapes compte.

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 prets.txt | head -n 3
```

**Décomposition**

- `tail -n +2 prets.txt` : les 9 prêts, sans l'en-tête.
- `| head -n 3` : les 3 premiers.

**Erreur classique**

- L'ordre inverse, `head -n 3 prets.txt | tail -n +2` : `head` garde l'en-tête et 2 prêts, puis `tail` retire l'en-tête. Il ne reste que **2** prêts (`germinal` et `candide`).

</details>

### Ex 20 · P2 · echo + tee -a

**Dossier :** `~/entrainement/flux`

**Consigne :** Le fichier `suivi.txt` doit contenir, dans l'ordre : `suivi du jour`, puis `controle 11h`, puis `controle 12h`. Les deux lignes de contrôle doivent aussi s'afficher à l'écran au moment où tu les ajoutes.

**Résultat attendu :**

- À l'écran, au moment des ajouts : `controle 11h`, puis `controle 12h`.
- Contenu de `suivi.txt` :

```text
suivi du jour
controle 11h
controle 12h
```

<details><summary>Indice</summary>

La 1re ligne crée le fichier, sans affichage (série 1). Pour les deux suivantes, il faut à la fois afficher et ajouter.

</details>

<details><summary>Solution</summary>

```bash
echo "suivi du jour" > suivi.txt
echo "controle 11h" | tee -a suivi.txt
echo "controle 12h" | tee -a suivi.txt
cat suivi.txt
```

**Décomposition**

- `echo … > suivi.txt` : crée le fichier avec sa 1re ligne, sans rien afficher.
- `echo … | tee -a suivi.txt` : la ligne passe par `tee`, qui l'ajoute au fichier et l'affiche.

**Erreur classique**

- `tee` sans `-a` : chaque contrôle écrase le fichier, et il ne reste que `controle 12h`.

</details>

---

## Palier 3 — Niveau cours (ex 21 à 28)

Trois ou quatre éléments à enchaîner : tubes, `head`, `tail`, `tee` et les redirections de la série 1.

### Ex 21 · P3 · un morceau du milieu, affiché et enregistré

**Dossier :** `~/entrainement/flux`

**Consigne :** En une seule ligne, affiche les **lignes 4 à 6** de `journal.log` et enregistre-les en même temps dans `milieu.txt`.

**Résultat attendu :**

- À l'écran :

```text
08:20 info connexion de bruno
08:31 erreur port 8080 indisponible
08:45 info sauvegarde lancee
```

- Contenu de `milieu.txt` : les mêmes 3 lignes.

<details><summary>Indice</summary>

Garde tout jusqu'à la ligne 6, puis la fin de ce morceau : combien de lignes va de 4 à 6 ? Il reste à afficher et enregistrer en même temps.

</details>

<details><summary>Solution</summary>

```bash
head -n 6 journal.log | tail -n 3 | tee milieu.txt
```

**Décomposition**

- `head -n 6 journal.log` : les lignes 1 à 6.
- `| tail -n 3` : les 3 dernières de ce morceau, donc les lignes 4, 5 et 6.
- `| tee milieu.txt` : enregistre et affiche.
- Autre solution correcte : `tail -n +4 journal.log | head -n 3 | tee milieu.txt`.

**Erreur classique**

- `tail -n 4` au lieu de `tail -n 3` : de la ligne 4 à la ligne 6, il y a **3** lignes, pas 4. Avec 4, tu obtiens les lignes 3 à 6.

</details>

### Ex 22 · P3 · enregistrer et compter en une ligne

**Dossier :** `~/entrainement/flux`

**Consigne :** En une seule ligne : enregistre tous les prêts, **sans l'en-tête**, dans `donnees.txt`, et affiche seulement leur nombre.

**Résultat attendu :**

- À l'écran :

```text
9
```

- `donnees.txt` contient les 9 prêts, de `germinal;zola;martin;12` à `martin eden;london;petit;45`.

<details><summary>Indice</summary>

Le flux doit être copié dans un fichier en chemin, puis continuer vers un comptage.

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 prets.txt | tee donnees.txt | wc -l
```

**Décomposition**

- `tail -n +2 prets.txt` : les 9 prêts.
- `| tee donnees.txt` : copie dans le fichier, et laisse passer le flux vers la suite.
- `| wc -l` : compte. Seul ce nombre s'affiche : la sortie de `tee` est partie dans le tube, pas à l'écran.

**Erreur classique**

- `tail -n +2 prets.txt > donnees.txt | wc -l` : affiche `0`. Le `>` envoie tout dans le fichier, et il ne reste plus rien pour le tube.

</details>

### Ex 23 · P3 · vérifier des rapports, trois destinations

**Dossier :** `~/entrainement/flux`

**Consigne :** Crée d'abord `presents.txt` avec la ligne `== verification ==`. Puis, en une seule ligne, vérifie avec `ls` si `rapports/lundi.txt`, `rapports/jeudi.txt` et `rapports/vendredi.txt` existent :

- les erreurs vont dans `absents_ls.txt` ;
- les noms trouvés sont **ajoutés** à `presents.txt` ;
- seul le nombre de fichiers trouvés s'affiche.

**Résultat attendu :**

- À l'écran :

```text
2
```

- Contenu de `presents.txt` :

```text
== verification ==
rapports/lundi.txt
rapports/vendredi.txt
```

- Contenu de `absents_ls.txt` :

```text
ls: cannot access 'rapports/jeudi.txt': No such file or directory
```

<details><summary>Indice</summary>

Sur la ligne du `ls`, chaque flux a sa destination : les erreurs vers un fichier avant le tube ; la sortie vers une copie ajoutée, puis vers le comptage.

</details>

<details><summary>Solution</summary>

```bash
echo "== verification ==" > presents.txt
ls rapports/lundi.txt rapports/jeudi.txt rapports/vendredi.txt 2> absents_ls.txt | tee -a presents.txt | wc -l
cat presents.txt
cat absents_ls.txt
```

**Décomposition**

- `echo … > presents.txt` : crée le fichier avec son titre.
- `2> absents_ls.txt` : les erreurs de `ls` vont dans un fichier, **avant** le tube.
- `| tee -a presents.txt` : les noms trouvés sont ajoutés à la suite du titre, et continuent dans le tube.
- `| wc -l` : affiche le nombre de noms trouvés.

**Erreur classique**

- `tee` sans `-a` : le titre `== verification ==` est effacé.

</details>

### Ex 24 · P3 · le nom de fichier qui court-circuite le tube (prédiction)

**Dossier :** `~/entrainement/flux`

**Consigne :** Cette commande veut compter les prêts sans l'en-tête. Écris ta prédiction : qu'affiche-t-elle ? Lance-la ensuite.

```bash
tail -n +2 prets.txt | wc -l prets.txt
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

```text
10 prets.txt
```

Ce n'est **pas** `9` : l'en-tête a été compté.

</details>

<details><summary>Indice</summary>

`wc` reçoit deux sources possibles : le tube, et un nom de fichier. Laquelle lit-il ?

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 prets.txt | wc -l
```

**Décomposition**

- Quand une commande reçoit un **nom de fichier**, elle lit ce fichier et **ignore** son entrée standard, donc le tube.
- Ici, `wc` relit tout `prets.txt`, en-tête compris : `10`, avec le nom.
- La commande correcte (ex 12) ne donne aucun nom à `wc`, qui lit alors le tube : `9`.

**Erreur classique**

- Croire que le tube alimente toujours la commande suivante. Il ne sert que si cette commande lit son entrée standard, c'est-à-dire si on ne lui donne **aucun** nom de fichier.

**Exactitude**

- Le corrigé du TP du cours, question 5, contient ce piège : la commande placée après le tube reçoit aussi le nom du fichier, donc le tube est ignoré et l'en-tête n'est pas retiré.

</details>

### Ex 25 · P3 · un résumé du journal

**Dossier :** `~/entrainement/flux`

**Consigne :** Crée `resume.txt` contenant : la ligne `== resume du journal ==`, puis les 2 premières lignes de `journal.log`, puis ses 2 dernières. Affiche ensuite le nombre de lignes de `resume.txt` (le nombre seul), puis son contenu.

**Résultat attendu :** l'affichage final est :

```text
5
== resume du journal ==
08:00 info demarrage du serveur
08:05 info connexion de alice
09:55 info deconnexion de alice
10:00 info arret du serveur
```

<details><summary>Indice</summary>

Trois commandes écrivent dans le même fichier : une seule doit écraser. Le nombre seul s'obtient en donnant le fichier à `wc` par son entrée standard (série 1).

</details>

<details><summary>Solution</summary>

```bash
echo "== resume du journal ==" > resume.txt
head -n 2 journal.log >> resume.txt
tail -n 2 journal.log >> resume.txt
wc -l < resume.txt
cat resume.txt
```

**Décomposition**

- `echo … > resume.txt` : crée le fichier avec le titre.
- `head -n 2 … >> resume.txt` puis `tail -n 2 … >> resume.txt` : ajoutent le début, puis la fin du journal.
- `wc -l < resume.txt` : le nombre seul.

**Erreur classique**

- Un `>` à la place d'un `>>` : les lignes déjà écrites disparaissent.

</details>

### Ex 26 · P3 · deux fichiers produits par la même ligne

**Dossier :** `~/entrainement/flux`

**Consigne :** En une seule ligne, sans rien afficher, enregistre tous les prêts sans l'en-tête dans `tous_prets.txt`, et seulement les 3 premiers prêts dans `premiers.txt`. Vérifie ensuite le nombre de lignes des deux fichiers, avec une seule commande.

**Résultat attendu :**

- Pendant la ligne de commande : rien à l'écran.
- La vérification affiche :

```text
  9 tous_prets.txt
  3 premiers.txt
 12 total
```

<details><summary>Indice</summary>

`tee` prélève une copie au milieu du tube ; ce qui continue peut encore être raccourci, puis envoyé dans un fichier au lieu de l'écran.

</details>

<details><summary>Solution</summary>

```bash
tail -n +2 prets.txt | tee tous_prets.txt | head -n 3 > premiers.txt
wc -l tous_prets.txt premiers.txt
```

**Décomposition**

- `tail -n +2 prets.txt` : les 9 prêts.
- `| tee tous_prets.txt` : copie intermédiaire des 9 prêts.
- `| head -n 3` : les 3 premiers.
- `> premiers.txt` : le résultat final va dans un fichier, donc rien ne s'affiche.

**Erreur classique**

- Oublier `> premiers.txt` : les 3 prêts s'affichent à l'écran, et `premiers.txt` n'existe pas.

</details>

### Ex 27 · P3 · la jonction de deux fichiers

**Dossier :** `~/entrainement/flux`

**Consigne :** Mets `journal.log` et `prets.txt` bout à bout, et affiche les lignes **12 à 14** de l'ensemble : la fin du premier fichier et le début du second.

**Résultat attendu :**

```text
10:00 info arret du serveur
titre;auteur;emprunteur;jours
germinal;zola;martin;12
```

<details><summary>Indice</summary>

D'abord l'ensemble, puis la méthode de l'ex 21 pour un morceau du milieu.

</details>

<details><summary>Solution</summary>

```bash
cat journal.log prets.txt | head -n 14 | tail -n 3
```

**Décomposition**

- `cat journal.log prets.txt` : 22 lignes à la suite.
- `| head -n 14` : les lignes 1 à 14.
- `| tail -n 3` : les lignes 12, 13 et 14.
- À observer : l'en-tête de `prets.txt` se retrouve au **milieu**. Quand on concatène des fichiers à en-tête, il faut retirer les en-têtes avant.

**Erreur classique**

- `head -n 14 journal.log prets.txt | tail -n 3` : avec plusieurs fichiers, `head` traite **chaque fichier séparément** (jusqu'à 14 lignes de chacun) et ajoute des titres `==> journal.log <==`. Tu obtiens les 3 derniers prêts (`bel ami`, `la peste`, `martin eden`) au lieu de la jonction.

</details>

### Ex 28 · P3 · erreurs à part, dernière ligne à l'écran

**Dossier :** `~/entrainement/flux`

**Consigne :** `cat journal.log absent.log` produit le journal et une erreur, car `absent.log` n'existe pas. En une ligne, n'affiche que la **dernière ligne** produite, l'erreur étant rangée dans `erreurs_cat.txt`. Affiche ensuite le nombre d'erreurs rangées (le nombre seul).

**Résultat attendu :** l'affichage final est :

```text
10:00 info arret du serveur
1
```

Contenu de `erreurs_cat.txt` : `cat: absent.log: No such file or directory`
(FR : `cat: absent.log: Aucun fichier ou dossier de ce nom`)

<details><summary>Indice</summary>

La redirection des erreurs se place sur la commande qui les produit, avant le tube. Le comptage final se fait sans afficher de nom de fichier.

</details>

<details><summary>Solution</summary>

```bash
cat journal.log absent.log 2> erreurs_cat.txt | tail -n 1
wc -l < erreurs_cat.txt
```

**Décomposition**

- `cat journal.log absent.log` : le journal sur le flux 1, l'erreur sur le flux 2.
- `2> erreurs_cat.txt` : l'erreur de `cat` va dans le fichier.
- `| tail -n 1` : la dernière ligne du journal.
- `wc -l < erreurs_cat.txt` : `1` erreur.

**Erreur classique**

- Oublier `2> erreurs_cat.txt` : le message s'affiche à l'écran (il ne passe pas dans le tube), au-dessus de la dernière ligne.

</details>

---

## Palier 5 — Dépassement (ex 29 et 30)

### Ex 29 · P5 · suivre un fichier en direct avec deux terminaux

**Dossier :** `~/entrainement/flux` (dans **les deux** terminaux)

**Consigne :** Crée `direct.log` avec la ligne `debut du suivi`, puis suis-le en direct dans ce terminal. Ouvre un **2e terminal Ubuntu**, ajoute deux lignes au fichier depuis ce 2e terminal (`commande 1 recue`, puis `commande 2 recue`), et regarde le 1er terminal après chaque ajout. Arrête enfin le suivi.

Ouvrir un 2e terminal :

- appli Ubuntu : clique sur la flèche `˅` à côté du `+` en haut de la fenêtre, puis **Ubuntu**. Le `+` seul peut ouvrir PowerShell ;
- VS Code ouvert depuis Ubuntu : clique sur le `+` du panneau Terminal.

**Résultat attendu :**

- 1er terminal : `debut du suivi` s'affiche, puis la commande **ne rend pas la main**. Chaque ligne ajoutée depuis le 2e terminal apparaît aussitôt en dessous :

```text
debut du suivi
commande 1 recue
commande 2 recue
```

- 2e terminal : rien ne s'affiche.
- Après l'arrêt, l'invite revient dans le 1er terminal.

<details><summary>Rappel</summary>

**Rappel · `tail -f`** — `tail -f f` affiche les dernières lignes de `f`, puis **reste ouvert** et affiche en direct chaque ligne ajoutée au fichier. `Ctrl+C` arrête le suivi.

</details>

<details><summary>Indice</summary>

Le suivi en direct est une option de `tail`. Dans le 2e terminal, l'ajout se fait comme en série 1. N'oublie pas d'y aller d'abord dans le bon dossier.

</details>

<details><summary>Solution</summary>

1er terminal :

```bash
echo "debut du suivi" > direct.log
tail -f direct.log
```

2e terminal :

```bash
cd ~/entrainement/flux
echo "commande 1 recue" >> direct.log
echo "commande 2 recue" >> direct.log
```

Puis, dans le 1er terminal : `Ctrl+C`.

**Décomposition**

- `tail -f direct.log` : affiche la fin du fichier, puis surveille les ajouts.
- Chaque `echo … >> direct.log` du 2e terminal ajoute une ligne, que `tail -f` affiche aussitôt.
- Usage réel : suivre le journal d'un serveur pendant qu'il fonctionne.

**Erreurs classiques**

- Oublier le `cd` dans le 2e terminal : `direct.log` est créé dans `~`, un autre fichier, et rien n'apparaît dans le 1er terminal.
- `>` au lieu de `>>` dans le 2e terminal : le fichier est écrasé pendant que `tail -f` le lit. L'affichage devient incohérent. Avec ces lignes-là, le 1er terminal affiche juste `e` (la fin de `commande 1 recue`), parce que `tail` reprend la lecture là où il s'était arrêté dans l'ancien fichier. Avec d'autres longueurs de ligne, tu peux aussi voir `tail: direct.log: file truncated`.

</details>

### Ex 30 · P5 · faire entrer les erreurs dans le tube (prédiction)

**Dossier :** `~/entrainement/flux`

**Consigne :** Écris ta prédiction pour chacune de ces deux commandes : qu'affichent-elles ? Lance-les ensuite.

```bash
ls journal.log fantome.txt | wc -l
ls journal.log fantome.txt 2>&1 | wc -l
```

**Résultat attendu :** replié ci-dessous. Ouvre-le seulement après avoir écrit ta prédiction.

<details><summary>Résultat attendu</summary>

1re commande :

```text
ls: cannot access 'fantome.txt': No such file or directory
1
```

2e commande :

```text
2
```

</details>

<details><summary>Indice</summary>

Dans la 2e commande, le flux 2 est envoyé là où va le flux 1 (série 1). Et où va le flux 1 de `ls` ?

</details>

<details><summary>Solution</summary>

```bash
ls journal.log fantome.txt 2>&1 | wc -l
```

**Décomposition**

- 1re commande : seul `journal.log` entre dans le tube (flux 1), et `wc` compte `1`. L'erreur s'affiche directement (ex 6).
- 2e commande : `2>&1` envoie le flux 2 de `ls` là où va son flux 1, c'est-à-dire **dans le tube**. `wc` reçoit le nom et le message : `2`. Plus rien ne s'affiche à part le nombre.
- `2>&1` se place **avant** le `|`, sur la commande dont on veut capturer les erreurs.
- Usage réel : filtrer ou compter les erreurs d'une commande avec les outils de tube (`grep`, en série 4).

**Erreur classique**

- `ls journal.log fantome.txt | wc -l 2>&1` : le `2>&1` porte sur `wc`, pas sur `ls`. L'erreur de `ls` s'affiche toujours, et le compte reste `1`.

</details>

---

## Mémo de la série 2

```text
cmd1 | cmd2            → la sortie de cmd1 devient l'entrée de cmd2 (AltGr+6)
head -n N f            → les N premières lignes (10 sans option)
tail -n N f            → les N dernières lignes (10 sans option)
tail -n +N f           → à partir de la ligne N (+2 = sans l'en-tête)
head -n N | tail -n 1  → la ligne N
cmd | wc -l            → compter les lignes produites, sans nom de fichier
cmd | tee f / tee -a f → afficher ET enregistrer (écrase / ajoute)
more f / less f        → lire page par page ; q pour quitter, /mot pour chercher (less)
tail -f f              → suivre un fichier qui grandit ; Ctrl+C pour arrêter
cmd 2> f | … / 2>&1 |  → erreurs à part / erreurs dans le tube (avant le |)
```

## Je sais faire

- [ ] Afficher le début, la fin, ou une ligne précise d'un fichier
- [ ] Retirer une ligne d'en-tête avec `tail -n +2`
- [ ] Enchaîner deux ou trois commandes avec des tubes
- [ ] Expliquer pourquoi les erreurs ne passent pas dans le tube, et les y faire entrer
- [ ] Ne pas donner de nom de fichier à la commande qui doit lire le tube
- [ ] Afficher et enregistrer en même temps avec `tee`, en écrasant ou en ajoutant
- [ ] Produire deux fichiers avec une seule ligne de commande
- [ ] Lire un long texte avec `more` et `less`, chercher un mot et quitter
- [ ] Suivre un fichier en direct avec `tail -f` et l'arrêter

---

*Après la série, réponds : « suite », « encore », « plus facile », « plus dur », ou « bloqué ex N : ma commande → ce que j'obtiens ».*
