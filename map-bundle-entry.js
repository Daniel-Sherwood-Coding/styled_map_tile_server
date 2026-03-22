import * as ol from 'ol';
import * as proj from 'ol/proj';
import * as olms from 'ol-mapbox-style';

// Main package `ol` has no `proj` export; pages expect `ol.proj.fromLonLat`.
window.ol = {...ol, proj};
window.olms = olms;
