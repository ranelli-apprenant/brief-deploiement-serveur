# Questions de compréhension

## 1. Pourquoi le port 7700 est-il publié sur 127.0.0.1 et pas sur 0.0.0.0 ? Qu'est-ce qui changerait ?

Pour qu'on ait accès au serveur uniquement depuis le serveur et pas ailleurs. 0.0.0.0 aurait permis un accès sur toutes les interfaces réseaux.

## 2. Où sont stockées les données de PostgreSQL ? Que se passe-t-il si tu lances docker compose down -v ?

Les données PostgreSQL sont stockées dans le volume Docker qui a été déclaré dans docker-compose.yml. En lançant docker compose down -v, on arrête puis on supprime les conteneurs et volumes du projet. 

## 3. Que se passe-t-il si tu redémarres api : le seed recrée-t-il les utilisateurs ? Pourquoi ?

Le seed ne recrée pas les utilisateurs lors du redémarrage. Il vérifie déjà si les utilisateurs existent déjà avec l'adresse mail et seulement s'ils n'existent pas, il les crée.

## 4. Pourquoi les migrations sont-elles préférées à synchronize: true en production ?

Pour contrôler les modifications apportés à la structure de la base de données.

## 5. Pourquoi .env n'est-il pas dans Git ? Comment l'application le reçoit-elle ?

Car .env détient des données sensibles et ne doit pas être présent dans un dépôt publique. On a .env.exemple qui est publié. Il contient le nom des variables mais pas les valeurs. C'est à l'utilisateur du projet de créer un nouveau .env en copiant le contenu de l'exemple, puis en remplaçant les valeurs de chaque variable.
