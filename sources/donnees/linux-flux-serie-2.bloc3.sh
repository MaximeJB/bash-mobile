cd ~/entrainement/flux
cat > journal.log << 'EOF'
08:00 info demarrage du serveur
08:05 info connexion de alice
08:12 alerte disque plein a 80
08:20 info connexion de bruno
08:31 erreur port 8080 indisponible
08:45 info sauvegarde lancee
09:02 info connexion de chloe
09:10 alerte transport des sauvegardes lent
09:25 info sauvegarde terminee
09:40 erreur connexion refusee pour david
09:55 info deconnexion de alice
10:00 info arret du serveur
EOF
cat > prets.txt << 'EOF'
titre;auteur;emprunteur;jours
germinal;zola;martin;12
candide;voltaire;durand;9
les miserables;hugo;martin;100
nadja;breton;petit;10
madame bovary;flaubert;leroy;21
le horla;maupassant;martin;5
bel ami;maupassant;durand;30
la peste;camus;moreau;14
martin eden;london;petit;45
EOF
mkdir -p rapports
cat > rapports/lundi.txt << 'EOF'
rapport du lundi : 3 incidents
EOF
cat > rapports/mardi.txt << 'EOF'
rapport du mardi : 0 incident
EOF
cat > rapports/mercredi.txt << 'EOF'
rapport du mercredi : 1 incident
EOF
cat > rapports/vendredi.txt << 'EOF'
rapport du vendredi : 2 incidents
EOF
