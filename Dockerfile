# Dockerfile for Approach 2: self-hosted TileServer PHP + vector tiles
# 1. Base PHP+Apache image
# 2. Install required tools and dependencies
# 3. Fetch TileServer PHP sources
# 4. Add MBTiles data and optional style file(s)
# 5. Configure CORS and serve on port 80

FROM php:8.2-apache

# Install git/unzip/curl for download and .mbtiles handling
RUN apt-get update \
    && apt-get install -y --no-install-recommends git unzip curl \
    && rm -rf /var/lib/apt/lists/*

# Enable Apache rewrite if needed
RUN a2enmod rewrite headers

WORKDIR /var/www/html

# Get the latest TileServer PHP release by default
RUN rm -rf /var/www/html/* \
    && git clone --depth 1 https://github.com/klokantech/tileserver-php.git /var/www/html \
    && chown -R www-data:www-data /var/www/html

# Optional: make a place for MBTiles data and styles
RUN mkdir -p /var/www/html/data && chown -R www-data:www-data /var/www/html/data

# Add placeholder for your .mbtiles file. Replace this in real deployments.
# For build-time embedding, copy from local path:
#   docker build --build-arg MBTILES_FILE=some_area.mbtiles .
ARG MBTILES_FILE
RUN if [ -n "${MBTILES_FILE}" ]; then \
      cp "${MBTILES_FILE}" /var/www/html/data/; \
      chown www-data:www-data "/var/www/html/data/$(basename ${MBTILES_FILE})"; \
    fi

# CORS header helper for OpenLayers requests (anon access allowed)
# Ensure .htaccess in tileserver-php is enabled in your setup.
RUN printf "<IfModule mod_headers.c>\n  Header set Access-Control-Allow-Origin '*'\n  Header set Access-Control-Allow-Methods 'GET,OPTIONS'\n  Header set Access-Control-Allow-Headers 'Origin, X-Requested-With, Content-Type, Accept'\n</IfModule>\n" > /var/www/html/.htaccess

EXPOSE 80

# Default command is already provided by php:apache base image

# Quick usage notes (in README or docs):
# 1) Prepare an .mbtiles file with tilemaker (from .osm.pbf).
# 2) Add it to /data in the container.
# 3) Mount custom style JSON from Maputnik and configure "sources" URL to http://<host>/data/<file>.mbtiles via /tiles.json.
# 4) Run with: docker build --build-arg MBTILES_FILE=yourfile.mbtiles -t local-tileserver .
# 5) docker run -p 8080:80 -v $(pwd)/map-styles.json:/var/www/html/map-styles.json local-tileserver
