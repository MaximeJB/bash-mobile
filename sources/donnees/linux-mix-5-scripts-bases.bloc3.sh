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
