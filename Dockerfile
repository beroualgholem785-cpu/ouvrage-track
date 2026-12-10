# Ouvrage Track — hébergement web via Docker.
#
# L'application est un fichier HTML autonome (avec ses bibliothèques en
# libs/) : aucun serveur applicatif n'est nécessaire, seulement un serveur de
# fichiers statiques. Les données de chaque utilisateur restent dans son
# propre navigateur (localStorage) comme aujourd'hui — ce Dockerfile ne fait
# qu'héberger les pages, il ne centralise pas les données sur le serveur.
# (La synchronisation entre appareils reste la fonction "☁ Synchronisation"
# déjà intégrée à l'application, basée sur Firebase.)

# --- Étape 1 : préparation des fichiers --------------------------------
# Reproduit exactement la logique déjà utilisée par le pipeline GitHub
# Actions (.github/workflows/build-apk.yml) : on sert toujours la dernière
# version "www/app_v*.html" en tant que page d'accueil, et on retire les
# anciennes versions / brouillons qui traînent dans www/.
FROM alpine:3.20 AS prep
WORKDIR /src
COPY www/ ./www/
RUN set -e; \
    f=$(ls www/app_v*.html 2>/dev/null | sort -V | tail -1); \
    if [ -z "$f" ]; then echo "Aucun fichier www/app_v*.html trouvé" >&2; exit 1; fi; \
    cp "$f" www/index.html; \
    rm -f www/app_v*.html; \
    find www -maxdepth 1 -name 'index (*).html' -delete; \
    rm -rf www/www

# --- Étape 2 : image finale, serveur web léger --------------------------
FROM nginx:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=prep /src/www/index.html /usr/share/nginx/html/index.html
COPY --from=prep /src/www/libs/ /usr/share/nginx/html/libs/
COPY --from=prep /src/www/icons/ /usr/share/nginx/html/icons/
COPY --from=prep /src/www/manifest.webmanifest /usr/share/nginx/html/manifest.webmanifest
COPY --from=prep /src/www/app-icon.png /usr/share/nginx/html/app-icon.png

EXPOSE 80
