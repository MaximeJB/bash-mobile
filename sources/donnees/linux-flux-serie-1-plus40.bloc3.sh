cd ~/entrainement/flux/serie-1-plus40
cat > benevoles_a.txt << 'EOF'
amina accueil
bastien buvette
chloe accueil
dylan parking
EOF
cat > benevoles_b.txt << 'EOF'
elsa buvette
farid parking
gina billetterie
hector accueil
iris billetterie
EOF
cat > stands.txt << 'EOF'
crepes;amina;12
vinyles;bastien;4
bd;chloe;9
plantes;dylan;10
bijoux;elsa;100
jeux;farid;7
livres;gina;25
miel;hector;3
EOF
mkdir -p affiches
cat > affiches/rock.txt << 'EOF'
concert rock samedi 21h
EOF
cat > affiches/jazz.txt << 'EOF'
concert jazz vendredi 20h
EOF
cat > affiches/electro.txt << 'EOF'
soiree electro samedi 23h
EOF
cat > sans_accent.txt << 'EOF'
fete
EOF
cat > avec_accent.txt << 'EOF'
fête
EOF
