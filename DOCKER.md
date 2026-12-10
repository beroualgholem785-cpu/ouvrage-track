# Héberger Ouvrage Track avec Docker

Ouvrage Track est une application 100% dans le navigateur (un seul fichier
HTML avec ses bibliothèques) : Docker sert ici uniquement à mettre cette
page à disposition sur un serveur, un NAS, ou un PC resté allumé, pour que
plusieurs personnes y accèdent par une adresse réseau commune
(`http://adresse-du-serveur:8080`) au lieu d'ouvrir le fichier localement.

**Important : les données ne changent pas d'endroit.** Chaque personne qui
ouvre l'application continue de stocker ses données dans son propre
navigateur (comme aujourd'hui). Docker ne centralise pas automatiquement les
données sur le serveur — pour partager les données entre appareils, utilisez
la fonction « ☁ Synchronisation entre appareils » déjà intégrée à
l'application (menu Import/Export & Paramètres), qui fonctionne indépendamment
de la façon dont vous ouvrez la page.

## Prérequis

- Docker installé sur la machine qui doit héberger l'application (serveur,
  NAS, ou PC) : https://docs.docker.com/get-docker/
- Avoir ce dépôt sur cette machine (`git clone` ou téléchargement du zip du
  code source).

## Démarrer (méthode la plus simple)

Dans le dossier du dépôt :

```
docker compose up -d --build
```

L'application est alors accessible sur `http://<adresse-de-la-machine>:8080`
(ou `http://localhost:8080` depuis la machine elle-même).

Pour l'arrêter :

```
docker compose down
```

## Démarrer sans docker compose

```
docker build -t ouvrage-track .
docker run -d --name ouvrage-track -p 8080:80 --restart unless-stopped ouvrage-track
```

## Mettre à jour après une nouvelle version de l'application

Après avoir récupéré les derniers changements du dépôt (`git pull`) :

```
docker compose up -d --build
```

L'image est reconstruite avec la dernière version de `www/app_v10.html` et
le conteneur redémarre automatiquement.

## Changer le port

Par défaut l'application est servie sur le port **8080**. Pour utiliser un
autre port (ex. 80), modifiez la ligne `ports` dans `docker-compose.yml` :

```
ports:
  - "80:80"
```

## Utiliser un nom de domaine / HTTPS

Ce Dockerfile sert la page en HTTP simple sur le port choisi. Pour un accès
via un nom de domaine avec HTTPS (ex. `https://ouvragetrack.mon-entreprise.dz`),
placez un reverse proxy devant ce conteneur (Nginx Proxy Manager, Traefik,
Caddy...) qui gère le certificat HTTPS et redirige vers
`http://ouvrage-track:80` (ou le port choisi) — une configuration classique,
indépendante de ce dépôt.
