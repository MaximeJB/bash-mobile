cd ~/entrainement/mix-4 && rm -rf ./* ./.[!.]* && mkdir -p site/css site/images site/.cache docs config bac/totoro sauvegarde bin
cat > site/index.html << 'EOF'
<html>
<body>bienvenue sur la boutique</body>
</html>
EOF
cat > site/css/style.css << 'EOF'
body { color: navy; }
EOF
head -c 2000 /dev/zero > site/images/logo.png
cat > site/.cache/page1.tmp << 'EOF'
cache de la page 1
EOF
cat > site/.cache/page2.tmp << 'EOF'
cache de la page 2
EOF
cat > site/notes.txt << 'EOF'
penser a renouveler le certificat
EOF
cat > docs/rapport.txt << 'EOF'
rapport annuel : chiffre en hausse
EOF
cat > docs/budget.csv << 'EOF'
poste;montant
materiel;1200
formation;800
EOF
cat > docs/photo.jpg << 'EOF'
photo de l'equipe
EOF
cat > config/app.conf << 'EOF'
port=8080
EOF
cat > config/db.conf << 'EOF'
base=clients
EOF
cat > bac/toto1.txt << 'EOF'
fichier temporaire 1
EOF
cat > bac/toto2.log << 'EOF'
fichier temporaire 2
EOF
cat > bac/garder.txt << 'EOF'
a conserver
EOF
cat > sauvegarde/contrat.txt << 'EOF'
contrat de maintenance
EOF
cat > sauvegarde/factures.csv << 'EOF'
numero;montant
f001;150
EOF
cat > bin/rapport_nuit << 'EOF'
#!/bin/bash
echo "rapport de nuit genere"
EOF
chmod u+x bin/rapport_nuit
for i in $(seq 1 3000); do echo "ligne $i : traitement termine sans erreur"; done > journal.log
