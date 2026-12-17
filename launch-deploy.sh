#!/bin/bash

set -e

BRIEF_DIR="$HOME/apps/brief-deploiement-serveur"

# Copie du script de déploiement
cp "$BRIEF_DIR/deploy.sh" "$BRIEF_DIR/deploy-temp.sh"

# Commande trap prévoit la suppression du fichier temporaire à la fin du script lancé, y compris s'il échoue
trap 'rm -f "$BRIEF_DIR/deploy-temp.sh"' EXIT

# On lance la copie du script de déploiement temporaire
bash "$BRIEF_DIR/deploy-temp.sh"