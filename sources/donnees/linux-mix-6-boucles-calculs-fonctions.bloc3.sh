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
