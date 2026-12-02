cd ~/entrainement/flux
cat > stock.txt << 'EOF'
pommes;fruits;120;2
lait;cremerie;45;1
riz;epicerie;9;3
laitue;legumes;25;2
beurre;cremerie;30;4
bananes;fruits;100;2
pates;epicerie;10;1
yaourts;cremerie;64;3
oranges;fruits;8;5
EOF
cat > trains.txt << 'EOF'
numero:depart:arrivee:heure
tgv8512:paris:lyon:07h12
ter4401:lyon:grenoble:08h05
tgv6203:marseille:paris:09h30
ic3610:bordeaux:toulouse:10h45
ter8807:nantes:rennes:12h20
EOF
cat > notes_a.txt << 'EOF'
alice 14
bruno 9
chloe 17
david 11
EOF
cat > notes_b.txt << 'EOF'
emma 15
farid 8
gael 12
hugo 19
ines 10
EOF
mkdir -p archives
cat > archives/janvier.txt << 'EOF'
ventes janvier 1200
EOF
cat > archives/fevrier.txt << 'EOF'
ventes fevrier 950
EOF
cat > archives/mars.txt << 'EOF'
ventes mars 1430
EOF
