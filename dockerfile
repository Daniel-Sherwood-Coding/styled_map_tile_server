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

# Allow .htaccess overrides for TileServer PHP routing
RUN echo "<Directory /var/www/html>\n  AllowOverride All\n</Directory>" >> /etc/apache2/apache2.conf

WORKDIR /var/www/html

# Get the latest TileServer PHP release by default
RUN rm -rf /var/www/html/* \
    && git clone --depth 1 https://github.com/maptiler/tileserver-php.git /tmp/tileserver \
    && cp -r /tmp/tileserver/. /var/www/html/ \
    && rm -rf /tmp/tileserver \
    && cp /var/www/html/tileserver.php /var/www/html/index.php \
    && chown -R www-data:www-data /var/www/html

# Optional: make a place for MBTiles data and styles
RUN mkdir -p /var/www/html/data && chown -R www-data:www-data /var/www/html/data

# Note: Mount .mbtiles files at runtime via -v volume mount
# (See docker run command below)

EXPOSE 80

# Default command is already provided by php:apache base image

# Quick usage notes:
# 1) Prepare directory with .mbtiles file(s)
# 2) Build: docker build -t local-tileserver .
# 3) Run with volume mount:
#    docker run -p 8080:80 \
#      -v $(pwd)/data:/var/www/html/data \
#      local-tileserver
# 4) Place uk.mbtiles in ./data/ on your host
# 5) Visit http://localhost:8080/


