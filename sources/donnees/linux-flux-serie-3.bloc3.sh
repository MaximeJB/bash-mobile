cd ~/entrainement/flux
cat > entrees.txt << 'EOF'
hugo
alice
alice
zoe
bruno
hugo
chloe
alice
bruno
EOF
cat > scores.txt << 'EOF'
42
9
100
7
25
10
EOF
cat > colis.txt << 'EOF'
c104:lyon:7
c087:brest:3
c215:dijon:100
c033:arras:9
c178:nice:10
c201:lyon:12
c092:caen:25
c150:metz:42
EOF
cat > adherents.txt << 'EOF'
nom;prenom;ville;sport;points
laval;julie;nantes;tennis;100
moreau;karim;laval;natation;9
garnier;lucie;rennes;tennis;45
petit;omar;nantes;judo;10
laval;marc;angers;natation;72
roux;emma;laval;judo;250
fabre;leo;rennes;tennis;8
blanc;nina;angers;judo;31
henry;yann;nantes;natation;63
EOF
cat > caisse.log << 'EOF'
08:02 cafe
08:15 cafe
08:31 the
08:50 chocolat
09:12 cafe
09:40 the
10:03 the
10:27 jus
10:45 chocolat
11:10 cafe
EOF
cat > serveurs.txt << 'EOF'
web01      12  paris
db01        9  lyon
web02     100  paris
cache01    45  lille
db02       10  lyon
backup01    7  nantes
EOF
