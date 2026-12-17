BRIEF_DIR="$HOME/apps/brief-deploiement-serveur"

# Copie du script de déploiement
cp "$BRIEF_DIR/deploy.sh" "$BRIEF_DIR/deploy-temp.sh"

# On lance la copie du script de déploiement temporaire
bash "$BRIEF_DIR/deploy-temp.sh"

# On supprimer la copie
rm "$BRIEF_DIR/deploy-temp.sh"