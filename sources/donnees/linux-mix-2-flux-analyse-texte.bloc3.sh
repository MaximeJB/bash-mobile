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
