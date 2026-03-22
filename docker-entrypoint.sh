#!/bin/sh
set -e
for f in /var/www/html/data/*.mbtiles; do
  [ -f "$f" ] || continue
  ln -sf "$f" "/var/www/html/$(basename "$f")"
done
exec apache2-foreground
