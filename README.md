# custom VectorTileServer style docker workflow
docker file that follows below guide for creating custom styled vectorTileServers 

https://oliverspies.blog/articles/web-maps-creating-self-hosted-and-self-styled-vector-maps-for-your-website

# setup
```bash
mkdir ./data/
```

copy a .mbtiles file that you want to serve. This can be converted from osm.pbf using TileMaker if needs be using 

```bash
sudo docker run -it --rm -v $(pwd):/data ghcr.io/systemed/tilemaker:master /data/united-kingdom-260321.osm.pbf --output /data/uk.mbtiles
``` 


