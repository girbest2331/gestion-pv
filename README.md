# PV Manager

Gestionnaire de Procès-Verbaux.

## Déploiement en Production (VPS)

Ce guide explique comment déployer l'application sur un serveur VPS (Virtual Private Server) en utilisant Docker et Nginx comme reverse proxy pour HTTPS.

### Prérequis

1.  **Un VPS** avec un système d'exploitation Linux (ex: Ubuntu 22.04).
2.  **Docker** et **Docker Compose** installés sur le VPS.
3.  **Un nom de domaine** pointant vers l'adresse IP de votre VPS.

### Étape 1: Configuration de l'environnement

1.  **Clonez ce projet** sur votre VPS.
2.  **Créez le fichier d'environnement** à partir du modèle :
    ```bash
    cp .env.template .env
    ```
3.  **Modifiez le fichier `.env`** et remplissez les variables :
    - `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB`: Définissez des informations d'identification robustes pour votre base de données.
    - `APP_DOMAIN`: Entrez votre nom de domaine complet (ex: `gestion.mon-entreprise.com`). **N'incluez pas `https://`**.
    - `NEXTAUTH_SECRET`: Générez une clé secrète forte avec la commande `openssl rand -hex 32` et collez-la ici.
    - `RESEND_API_KEY`, `EMAIL_FROM`, `EMAIL_FROM_NAME`: Configurez si vous avez besoin d'envoyer des e-mails.

### Étape 2: Configuration de Nginx et SSL (Let's Encrypt)

Le `docker-compose.prod.yml` est configuré pour utiliser Nginx avec des certificats SSL. Nous allons utiliser Certbot pour obtenir un certificat gratuit de Let's Encrypt.

1.  **Créez des répertoires** pour Certbot :
    ```bash
    mkdir -p letsencrypt/conf letsencrypt/www
    ```
2.  **Modifiez la configuration Nginx** pour qu'elle corresponde à votre domaine. Ouvrez `nginx/nginx.conf` et décommentez les lignes suivantes en remplaçant `votre-domaine.com` par votre domaine :
    ```nginx
    # Décommenter et modifier ces lignes :
    ssl_certificate /etc/letsencrypt/live/votre-domaine.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/votre-domaine.com/privkey.pem;

    # Décommenter aussi ce bloc :
    location ~ /.well-known/acme-challenge/ {
        allow all;
        root /var/www/certbot;
    }
    ```
3.  **Lancez Nginx temporairement** pour la vérification de domaine :
    ```bash
    docker compose -f docker-compose.prod.yml up -d nginx
    ```
4.  **Obtenez le certificat SSL** avec Certbot :
    ```bash
    docker compose -f docker-compose.prod.yml run --rm certbot certonly --webroot --webroot-path /var/www/certbot -d votre-domaine.com --email votre-email@example.com --agree-tos --no-eff-email
    ```
    *Remplacez `votre-domaine.com` et `votre-email@example.com`.*

5.  **Relancez Nginx** pour qu'il charge les nouveaux certificats :
    ```bash
    docker compose -f docker-compose.prod.yml restart nginx
    ```

### Étape 3: Lancement de l'application

Maintenant que tout est configuré, vous pouvez construire et lancer l'ensemble des services.

1.  **Construisez et lancez les conteneurs** en arrière-plan :
    ```bash
    docker compose -f docker-compose.prod.yml up --build -d
    ```
2.  **Vérifiez les logs** pour vous assurer que tout démarre correctement :
    ```bash
    docker compose -f docker-compose.prod.yml logs -f app
    ```

Votre application devrait maintenant être accessible via `https://votre-domaine.com`.

### Commandes utiles

-   **Arrêter les services** : `docker compose -f docker-compose.prod.yml down`
-   **Voir les logs d'un service** : `docker compose -f docker-compose.prod.yml logs -f <nom_du_service>` (ex: `app`, `nginx`)
-   **Mettre à jour l'application** :
    ```bash
    git pull
    docker compose -f docker-compose.prod.yml up --build -d
    ```
