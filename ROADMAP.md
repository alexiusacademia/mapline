# SimpleMap roadmap

## 0.2 — polish
- [x] Curved labels read the right way up (cartography#1, fixed in cartography 0.2.0); river and road names bend along their lines
- [x] Undo and redo of map changes
- [x] Remove downloaded names in view, or forget them all
- [x] Export a layer (GeoJSON, Shapefile, GeoPackage, CSV, KML, GPX, WKT) with its Ids and labels

## 0.3 — working with data
- [x] Attribute table: sort, select, zoom to a row, edit values
- [x] Filter a layer by a field
- [x] Measure distances and areas
- [x] Add, move and delete points

## 0.4 — more sources
- [x] KMZ (KML and GPX were already read)
- [x] Your own tile URL or WMS as a basemap or a layer
- [x] More OpenStreetMap names: roads, barangays and localities, mountains

## 1.0 — release
- [x] Icon (tools/make_icon.tsl); offline place names compiled in, so packages need no data folder
- [ ] Signed and notarized macOS build (unsigned bundle builds); Windows installer (builds, unsigned)
- [ ] simplemap.syncster.dev, install stats

Needs cartography 0.2.0 published (it's a path dependency on ../cartography until then).
