cd ~/entrainement/flux/serie-4
cat > serveur.log << 'EOF'
08:00 info demarrage du serveur web
08:02 info ecoute sur le port 80
08:05 alerte port 8080 deja utilise
08:10 info transport des journaux vers la sauvegarde
08:15 erreur connexion base refusee
08:20 info rapport quotidien genere
08:25 erreur disque plein sur /var
08:30 info export des donnees termine
08:35 alerte memoire a 90
08:40 erreur port 443 et port 444 fermes
08:45 info redemarrage planifie
08:50 info arret du serveur web
EOF
cat > contacts.txt << 'EOF'
nom;prenom;ville;service
Durand;Nancy;Metz;compta
Petit;Paul;Nancy;rh
Leroy;Anne;NANCY;compta
Moreau;Luc;Reims;informatique
Garnier;Julie;Lyon;rh
Roux;Eva;nancy;informatique
Ferhat;Lina;Paris;compta
Fabre;Lea;Nancy;direction
Simon;Marc;Nancy;rh
EOF
