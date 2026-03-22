# custom VectorTileServer style docker workflow
docker file that follows below guide for creating custom styled vectorTileServers 

https://oliverspies.blog/articles/web-maps-creating-self-hosted-and-self-styled-vector-maps-for-your-website

# setup
```bash
mkdir ./data/
```

copy a `.mbtiles` file that you want to serve (for example `data/uk.mbtiles`). This can be converted from `.osm.pbf` using TileMaker:

```bash
sudo docker run -it --rm -v $(pwd):/data ghcr.io/systemed/tilemaker:master /data/united-kingdom-260321.osm.pbf --output /data/uk.mbtiles
```

**Why maps can look empty:** TileServer PHP only discovers `*.mbtiles` in `/var/www/html/`, not inside `data/`. This image’s entrypoint symlinks `data/*.mbtiles` into the web root so `-v $(pwd)/data:/var/www/html/data` works. If you use an unmodified upstream image instead, bind the file directly, e.g. `-v $(pwd)/data/uk.mbtiles:/var/www/html/uk.mbtiles`.

After `docker build -t local-tileserver .`, run:

```bash
sudo docker run -p 8080:80 -v $(pwd)/data/uk.mbtiles:/var/www/html/uk.mbtiles local-tileserver
```

Open `http://localhost:8080/` for TileServer’s UI, or **`http://localhost:8080/styled-map.html`** for the same tiles with the bundled OSM Liberty style via [ol-mapbox-style](https://github.com/openlayers/ol-mapbox-style) and OpenLayers.

