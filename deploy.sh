#!/bin/bash

# Création d'une copie temporaire pour éviter les modifications pendant l'exécution
if [ "$DEPLOY_TEMP" != "true" ]; then
    cp "$0" "$HOME/deploy-temp.sh"

    # Suppression automatique du fichier temporaire à la fin
    trap 'rm -f "$HOME/deploy-temp.sh"' EXIT
    DEPLOY_TEMP=true bash "$HOME/deploy-temp.sh"

    exit 0
fi

# Arrêt du script en cas d'erreur
set -e 

# Arrête le script si une variable non définie est utilisée. Sans ça, l'utilisation d'une variable non définie est considérée comme une valeure nulle
set -u  

# Détecte les erreurs dans les pipes/en cas d'enchainement de commandes
set -o pipefail

# Variables utilisés
BRIEF_DIR="$HOME/apps/brief-deploiement-serveur"
REPO_GIT="https://github.com/ranelli-apprenant/brief-deploiement-serveur.git"
BRANCH_GIT=$(git branch --show-current)

# Conditions pour savoir les première commandes à utiliser
if [ -d "$BRIEF_DIR/.git" ]; then   # Si le .git existe, on exécute les commandes suivantes
    cd "$BRIEF_DIR"
    echo "Vous vous trouvez dans le dossier du projet"
else    # Si le projet n'existe pas sur la machine
    mkdir -p ~/apps && cd ~/apps # Crée le dossier app s'il n'existe pas et se déplace dedans
    echo "Création du dossier apps"
    git clone "$REPO_GIT" 
    echo "Récupération du repository Git effectué"
    cd "$BRIEF_DIR"
    echo "Vous vous trouvez dans le dossier du projet"
fi

# On passe sur la branche dev si nous n'y sommes pas encore
if [ "$BRANCH_GIT" != "dev" ]; then     # Si nous ne sommes pas dans la branch dev
    if git show-ref --verify --quiet refs/heads/dev; then   # On vérifie si la branche existe déjà et si c'est le cas, on switch dedans
        git switch dev
        echo "Changement vers la branch dev effectué"
    else    # Sinon on la créé puis on switch dedans
        git switch -c dev
        echo "Création de la branch dev et passage dessus effectué"
    fi
fi

# On vérifie s'il y a des modifications effectuées par nous
if [ -n "$(git status --porcelain)" ]; then
    echo "Erreur : des modifications locales sont présentes. Faites un push de vos modifications"
    exit 1
fi

# On récupère les modifications de la branche main
git pull --ff-only origin main

# Création du .env uniquement s'il n'existe pas
if [ ! -f ".env" ]; then     # "-f" vérifie l'existance d'un élément. Donc "! -f" vérifie qu'il n'existe pas
    # cp .env.example .env
    # echo "Fichier .env créé"
    # echo "Veuillez configurer le fichier"
    # nano .env
    echo "Erreur : veuillez crée le fichier .env"
    exit 1
fi

sudo docker compose up -d --build

# On redémarre Nginx pour prendre en compte default.conf
sudo docker compose restart nginx

sudo docker compose ps
sudo docker compose logs api

# Définition de variable pour des tentative de boucle
TENTATIVE_MAX=15
TENTATIVE=1

# curl -f prend en compte les messages d'erreur et les renvoies
until curl -f -s http://127.0.0.1:7700/categories; do   # Boucle qui répère l'instruction tant que la condition échoue | -s masque les informations de curl pour éviter de surcharger en message
    if [ "$TENTATIVE" -ge "$TENTATIVE_MAX" ]; then  # Si TENTATIVE suppérieur ou égal TENTATIVE_MAX
        echo "Erreur : l'application n'a pas démarré correctement."
        exit 1
    fi

    echo "L'application n'est pas encore prête... Tentative $TENTATIVE/$TENTATIVE_MAX"
    TENTATIVE=$((TENTATIVE + 1))
    sleep 2 # Délais de 2 secondes avant de réessayer la boucle
    
done

echo "Application prête"
curl -i http://127.0.0.1:7700/auth
curl -f http://127.0.0.1:7700/categories

# Nettoyage des images orphelines sans toucher aux volumes
sudo docker image prune -f
echo "Nettoyage des images orphelines fait"
echo "Fin du script deploy"
