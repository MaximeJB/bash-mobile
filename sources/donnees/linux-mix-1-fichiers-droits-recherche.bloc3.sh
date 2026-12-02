cd ~/entrainement/mix-1 && chmod -R u+rwx . 2>/dev/null; rm -rf ./* ./.[!.]*
mkdir -p projet/src projet/docs projet/logs projet/build outils
cat > projet/src/main.py << 'EOF'
import utils

def main():
    print("demarrage")
    utils.saluer("equipe")

main()
EOF
cat > projet/src/utils.py << 'EOF'
def saluer(nom):
    print("bonjour " + nom)
EOF
cat > projet/src/config.ini << 'EOF'
[base]
hote=localhost
utilisateur=admin
password=azerty123
EOF
cat > projet/docs/guide.md << 'EOF'
# guide du projet
installer python 3
lancer main.py
EOF
cat > projet/docs/notes.txt << 'EOF'
reunion du lundi : revoir la sauvegarde
reunion du jeudi : nettoyer les journaux
EOF
cat > projet/docs/.brouillon.md << 'EOF'
idee : ajouter des tests
EOF
cat > "projet/docs/compte rendu.txt" << 'EOF'
compte rendu de la reunion de lundi
EOF
cat > projet/logs/app.log << 'EOF'
info demarrage
info connexion utilisateur
info arret
EOF
cat > projet/logs/app.log.1 << 'EOF'
info demarrage
alerte memoire
EOF
cat > projet/logs/app.log.2 << 'EOF'
info demarrage
EOF
cat > projet/logs/erreurs.log << 'EOF'
erreur : disque presque plein
erreur : connexion refusee
EOF
touch projet/logs/vide.log
cat > "projet/rapport final.txt" << 'EOF'
rapport final du projet
EOF
cat > projet/vacances.JPG << 'EOF'
photo de vacances
EOF
cat > projet/plage.jpg << 'EOF'
photo de plage
EOF
head -c 150000 /dev/zero > projet/data.bin
ln -s logs/erreurs.log projet/dernier.log
ln -s logs/app.log.9 projet/ancien.lnk
cat > outils/sauve.sh << 'EOF'
#!/bin/bash
echo "sauvegarde OK"
EOF
cat > outils/nettoie.sh << 'EOF'
#!/bin/bash
echo "nettoyage OK"
EOF
cat > -oups.txt << 'EOF'
fichier cree par erreur
EOF
chmod -R u=rwX,go=rX projet outils
touch -d '3 days ago' projet/logs/app.log
touch -d '15 days ago' projet/logs/app.log.1
touch -d '40 days ago' projet/logs/app.log.2
