cd ~/entrainement/mix-3 && rm -rf ./* ./.[!.]* && mkdir -p bin bin2 faux_home
cat > notes.txt << 'EOF'
reunion lundi 9h
appeler le support
commander des cables
EOF
cat > app.conf << 'EOF'
# configuration de l'application
nom=boutique
hote=localhost
port=8080
base_hote=localhost
base_port=5432
journal=/var/log/boutique.log
EOF
cat > bin/salut << 'EOF'
#!/bin/bash
echo "salut $USER, je viens de bin"
EOF
cat > bin2/salut << 'EOF'
#!/bin/bash
echo "salut $USER, je viens de bin2"
EOF
chmod u+x bin/salut bin2/salut
cat > faux_home/.profile << 'EOF'
echo "lu : .profile"
EOF
cat > faux_home/.bashrc << 'EOF'
echo "lu : .bashrc"
EOF
cat > conf.sh << 'EOF'
couleur=bleu
EOF
