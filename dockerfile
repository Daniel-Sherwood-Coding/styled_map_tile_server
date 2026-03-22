# TileServer PHP + OpenLayers + ol-mapbox-style (https://github.com/openlayers/ol-mapbox-style)
# Build ol / ol-mapbox-style browser bundles, then serve with Apache + PHP.

FROM node:22-bookworm-slim AS ol_assets
WORKDIR /npm
COPY map-bundle-entry.js .
# ol-mapbox-style dist/olms.js is CommonJS with require("ol/..."); bundle for the browser.
RUN npm install ol@10.6.1 ol-mapbox-style@13.4.0 esbuild@0.25.0 --no-package-lock \
    && npx esbuild map-bundle-entry.js --bundle --format=iife --outfile=map-bundle.js --platform=browser \
    && cp node_modules/ol/ol.css ol.css

FROM php:8.2-apache

RUN apt-get update \
    && apt-get install -y --no-install-recommends git unzip curl \
    && rm -rf /var/lib/apt/lists/*

RUN a2enmod rewrite headers
RUN echo "<Directory /var/www/html>\n  AllowOverride All\n</Directory>" >> /etc/apache2/apache2.conf

WORKDIR /var/www/html

RUN rm -rf /var/www/html/* \
    && git clone --depth 1 https://github.com/maptiler/tileserver-php.git /tmp/tileserver \
    && cp -r /tmp/tileserver/. /var/www/html/ \
    && rm -rf /tmp/tileserver \
    && cp /var/www/html/tileserver.php /var/www/html/index.php \
    && chown -R www-data:www-data /var/www/html

RUN mkdir -p /var/www/html/data /var/www/html/vendor \
    && chown -R www-data:www-data /var/www/html/data /var/www/html/vendor

COPY --from=ol_assets /npm/map-bundle.js /var/www/html/vendor/map-bundle.js
COPY --from=ol_assets /npm/ol.css /var/www/html/vendor/ol.css
COPY osm_liberty.json /var/www/html/osm_liberty.json
COPY styled-map.html /var/www/html/styled-map.html

COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

EXPOSE 80
ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]

# Quick usage:
#   docker build -t local-tileserver .
#   docker run -p 8080:80 -v $(pwd)/data:/var/www/html/data local-tileserver
#   http://localhost:8080/styled-map.html  — styled vector map (default layer uk)
#   http://localhost:8080/styled-map.html?layer=mytiles — other .mbtiles basename
