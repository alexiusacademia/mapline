# SimpleMap

A simple map viewer for macOS, written in [Tessel](https://tessel.syncster.dev)
on the [cartography](https://cartography-package.syncster.dev) package.
Website: https://simplemap.syncster.dev (`website/`, deployed by Netlify on
every push to main).

- **Layers pane (left):** basemap picker (OpenStreetMap, OpenTopoMap, Esri,
  USGS, or none); layers top-first, each with show/hide, a swatch, a style
  button and a right-click menu (zoom to, style, rename, move up/down, move
  to group, remove); groups (folders) that fold, hide and move as one;
  drag rows to reorder (a layer dropped on a group goes into it, below the
  last row goes to the bottom); the clicked feature's attributes below.
- **Place names:** the T button (or Layer → Add Place Names) adds them as
  a layer you switch on and off like any other: **online** (Esri's
  transparent label tiles: detailed, needs the internet) or **offline**
  (Natural Earth's 7,342 cities and towns, which come with the app, more
  as you zoom in, styled like any layer). Use them over a basemap without
  names: Esri Light Gray, Dark Gray or Shaded Relief (no names), or
  imagery. `tools/places` rebuilds `data/places.geojson` from Natural
  Earth's `ne_10m_populated_places_simple` shapefile, and
  `python3 tools/places/make_csv.py` turns it into `data/places.csv`,
  which the app carries as an asset (`[app] assets` in `tessel.toml`).
- **Names from OpenStreetMap:** the T button (or Layer → Names from
  OpenStreetMap) downloads names for the area in view: **river and creek
  names**, **road names**, **barangay and locality names**, and **mountain
  names** (Overpass API, keyless; limits per download from about 25 km
  square for roads to 220 km square for localities and peaks). Each kind
  is kept in `~/Library/Application Support/SimpleMap/` (`rivers.geojson`,
  `roads.geojson`, …), each download adds to it, and it's a layer like any
  other (styled, toggled). Its right-click menu downloads more, removes the
  names in view, or forgets them all. Data © OpenStreetMap contributors
  (ODbL), credited on the map while shown.
- **Everything is kept:** every change (layers, styles, order, groups,
  visibility, basemap, the view) is saved a second after it settles, to
  `session.smap` beside the downloaded names, and to the project file when one
  is open, so the app reopens as it was left. `SIMPLEMAP_DATA` points the
  app at another folder (the smoke test uses it). **Edit → Undo** (Cmd+Z)
  and **Redo** step back and forth through changes to the map (the last 40).
- **Map (right):** pan, zoom, fit, scale bar, optional legend and north
  arrow; a place search (OpenStreetMap Nominatim) above it.
- **Files:** GeoJSON, Shapefile, GeoPackage, KML, KMZ, GPX, WKT, GeoTIFF,
  ASCII grid, SRTM — from Add Layers…, or dropped on the window. A layer's
  **Export…** writes GeoJSON, Shapefile, GeoPackage, CSV (longitude and
  latitude), KML, GPX or WKT, with its made Ids and labels as columns.
- **CSV points:** Import CSV… reads a CSV of name, lon, lat (and any other
  columns; the columns are guessed and can be changed) into **a new layer
  or an existing point layer**.
- **Styles:** one color, by value, or by range (natural breaks, equal
  intervals, quantiles, pretty breaks) with color ramps; outline, width,
  size, marker, opacity. Rasters: gray, ramp or hillshade.
- **Labels** (the style popover's Labels tab): a field, a generated **Id**
  (1, 2, 3… in the layer's order, from any start; shown as "Id" when a
  feature is clicked) or **custom text** mixing them (`{#}. {name}`);
  size, color, bold, halo and its color, a box behind, placement around
  points, offset, wrapping, turning along lines (and bending with them), only-if-it-fits for
  areas, and the scale they show from.
- **Attribute table** (a layer's right-click menu): its features under the
  map, sorted by any column's title; rows picked are selected on the map, a
  double-click zooms to one, a double-click on a cell edits its value
  (numbers are checked); zoom to or delete the selected rows.
- **Filters** (Filter…): show only the features whose field passes a test
  (=, ≠, <, ≤, >, ≥, contains, is empty, is not empty); the layer's row
  shows a funnel, and the table lists only what shows.
- **Measure** (the Measure button or Cmd+M): click along a way for its
  distance, or switch to Area for an area and its perimeter, on the WGS 84
  ellipsoid (geodesics, from the geodesy package).
- **Points by hand:** Layer → New Point Layer, or Edit Points on a point
  layer: click the map to add points (named in the table), or switch to
  Move or Delete. A layer's own lon and lat columns (from a CSV) follow its
  points as they're added and moved.
- **Tiles of your own** (File → Add Tiles, or View → Basemap → Add Your
  Own…): an XYZ address (`https://…/{z}/{x}/{y}.png`) or a WMS service
  (its layers are asked of it), added as a layer or kept as a basemap of
  your own in `basemaps.json` (a project carries it to another Mac).
- **Projects:** `.smap` (JSON), kept up to date automatically once saved. Layers from files are saved by path;
  layers made in the app (CSV, search results) or changed are saved inside.
- Export the map as a PNG.

## Packages

```sh
tessel run tools/make_icon.tsl                      # icon.png
tessel build . --bundle -o build/dist/simplemap      # build/dist/SimpleMap.app
tessel build . --windows --bundle -o build/dist/simplemap   # build/dist/SimpleMap Setup.exe
```

## Build and test

```sh
tessel build . -o build/simplemap   # Tessel 0.25.0 (tessel.toml pins it)
tessel test tests                   # core: order, groups, CSV, search, projects
tools/smoke.sh                      # the app driven headless (snapshots in build/smoke)
```

`core/` holds everything that isn't a view (workspace, CSV import, place
search, project file, colors); the root files are the window
(`main.tsl`, `panel.tsl`, `styling.tsl`, `csvsheet.tsl`). `samples/` has
Natural Earth countries and rivers (public domain) and two CSVs of
Philippine cities; `data/` has the offline place names (Natural Earth,
public domain).
