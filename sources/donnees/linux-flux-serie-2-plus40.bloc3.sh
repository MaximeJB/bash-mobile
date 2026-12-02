cd ~/entrainement/flux/serie-2-plus40
cat > capteurs.log << 'EOF'
06:00 serre1 temp 14
06:30 serre2 temp 16
07:00 serre1 humid 80
07:30 serre3 temp 15
08:00 serre2 humid 75
08:30 serre1 temp 17
09:00 serre3 humid 70
09:30 serre2 temp 19
10:00 serre1 humid 68
10:30 serre3 temp 21
11:00 serre2 humid 65
11:30 serre1 temp 23
EOF
cat > inscrits_lundi.txt << 'EOF'
nom;cours;niveau
alves;yoga;debutant
bernard;danse;moyen
costa;yoga;avance
duval;piano;debutant
evrard;danse;debutant
EOF
cat > inscrits_mardi.txt << 'EOF'
nom;cours;niveau
faure;piano;moyen
garcia;yoga;debutant
hamon;danse;avance
ibrahim;piano;debutant
EOF
mkdir -p rapports
cat > rapports/jan.txt << 'EOF'
janvier : 3 pannes
EOF
cat > rapports/fev.txt << 'EOF'
fevrier : 1 panne
EOF
cat > rapports/mar.txt << 'EOF'
mars : 0 panne
EOF
cat > rapports/avr.txt << 'EOF'
avril : 2 pannes
EOF
cat > rapports/mai.txt << 'EOF'
mai : 4 pannes
EOF
