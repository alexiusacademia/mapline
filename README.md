# Mapline

A map viewer and editor for macOS, Windows and Linux (SimpleMap before 0.5.0), written in [Tessel](https://tessel.syncster.dev)
on the [cartography](https://cartography-package.syncster.dev) package.
Website: https://mapline.syncster.dev (`website/`, deployed by Netlify on
every push to main).

- **Toolbar:** the place search, Add Layers…, Import CSV…, Draw (new
  point, line or polygon layer, or edit the selected one), Measure
  (highlighted while on), zoom to all, the guide. An empty map shows a
  **Start your map** card. The status bar has the file, the latitude and
  longitude and elevation under the mouse, and the scale.
- **Layers pane (left):** basemap picker (OpenStreetMap, OpenTopoMap, Esri,
  USGS, or none); layers top-first, each with show/hide, a swatch, a style
  button and a right-click menu (zoom to, style, rename, move up/down, move
  to group, remove); groups (folders) that fold, hide and move as one;
  an opacity slider under the selected layer; drag rows to reorder (a layer dropped on a group goes into it, below the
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
  is kept in `~/Library/Application Support/Mapline/` (`rivers.geojson`,
  `roads.geojson`, …), each download adds to it, and it's a layer like any
  other (styled, toggled). Its right-click menu downloads more, removes the
  names in view, or forgets them all. Data © OpenStreetMap contributors
  (ODbL), credited on the map while shown.
- **Everything is kept:** every change (layers, styles, order, groups,
  visibility, basemap, the view) is saved a second after it settles, to
  `session.mapline` beside the downloaded names, and to the project file when one
  is open, so the app reopens as it was left. `MAPLINE_DATA` points the
  app at another folder (the smoke test uses it). The first run copies
  what SimpleMap kept in `~/Library/Application Support/SimpleMap/`. **Edit → Undo** (Cmd+Z)
  and **Redo** step back and forth through changes to the map (the last 40).
- **Map (right):** pan, zoom, fit, scale bar, optional legend and north
  arrow; a place search (OpenStreetMap Nominatim) above it. The status bar
  shows the latitude, longitude and **elevation** under the mouse
  (Terrain Tiles on AWS, Terrarium PNGs read with `readImage`, kept in
  the data folder's `elevation/`; View menu turns it off).
- **Files:** GeoJSON, Shapefile, GeoPackage, KML, KMZ, GPX, WKT, GeoTIFF,
  ASCII grid, SRTM — from Add Layers…, or dropped on the window. A layer's
  **Export…** writes GeoJSON, Shapefile, GeoPackage, CSV (longitude and
  latitude), KML, GPX or WKT, with its made Ids and labels as columns.
- **CSV points:** Import CSV… reads a CSV of name, lon, lat (and any other
  columns; the columns are guessed and can be changed) into **a new layer
  or an existing point layer**. Its longitude and latitude columns become
  decimal degrees (numbers), however they were written.
- **Styles:** one color, by value, or by range (natural breaks, equal
  intervals, quantiles, pretty breaks) with color ramps; outline, width,
  size, marker, opacity. Rasters: gray, ramp or hillshade.
- **Labels** (the style popover's Labels tab): a field, a generated **Id**
  (1, 2, 3… in the layer's order, from any start; shown as "Id" when a
  feature is clicked) or **custom text** mixing them (`{#}. {name}`);
  size, color, bold, halo and its color and width, a box behind, placement around
  points, offset, wrapping, turning along lines (and bending with them), only-if-it-fits for
  areas, and the scale they show from.
- **Attribute table** (a layer's right-click menu): its features under the
  map, sorted by any column's title; rows picked are selected on the map; a
  double-click opens the feature's values in a sheet (text in boxes of
  several lines, Return starting a new line, shown as ↵ in the table and
  as a line break in labels), and a double-click on a number edits it in
  its cell (numbers are checked); zoom to or delete the selected rows.
  Text columns are as wide as their text (up to a limit, then it wraps),
  and rows as tall as the tallest text needs (up to 6 lines; all rows
  share one height). A double click on a layer opens its table.
  Coordinates (Add Row…, a point's lon and lat) can be typed as decimal
  degrees or as degrees, minutes and seconds, in boxes of their own with
  N/S or E/W. **Columns…**
  (also in the layer's right-click menu) renames columns (a style, labels
  or filter going by one follow it), changes their kind (text, whole or
  decimal numbers; values are converted, longitudes and latitudes from
  degrees, minutes and seconds too), puts them in another order and adds
  new ones. A `\n` typed in a text value
  (or a custom label) is a line break in labels and the clicked feature's
  attributes.
- **Filters** (Filter…): show only the features whose field passes a test
  (=, ≠, <, ≤, >, ≥, contains, is empty, is not empty); the layer's row
  shows a funnel, and the table lists only what shows.
- **Measure** (the Measure button or Cmd+M): click along a way for its
  distance, or switch to Area for an area and its perimeter, on the WGS 84
  ellipsoid (geodesics, from the geodesy package).
- **Points, lines and polygons by hand:** Layer → New Point Layer, New
  Line Layer or New Polygon Layer, or Edit Points (Lines, Polygons) on a
  layer, or the table's Add on Map / Draw on Map: click the map to add
  points; for a line or polygon click corner after corner and Finish (Undo
  and Cancel on the way). Name them in the table. Selected points (clicked,
  or picked in the table) are dragged on the map, together, and so is any
  point while moving them; Move also moves a point, or a corner, by a click
  on it and then where it goes; Delete removes what's clicked. A drag is
  one step to undo. A point layer's lon and lat (longitude, lat…) columns belong
  to its points: decimal degrees read from them (new point layers have
  them; a CSV's become them), filled in as points are added and moved;
  typing one in the table moves the point, and they can't be renamed or
  made another kind (adding one fills it in).
  A polygon layer's right-click menu adds **area** (m², ha, km², acres)
  and **perimeter** (m, km, ft, mi) columns, geodesic on WGS 84 (holes
  subtract), worked out again whenever its shapes change, locked like lon
  and lat, and kept in projects.
- **Tiles of your own** (File → Add Tiles, or View → Basemap → Add Your
  Own…): an XYZ address (`https://…/{z}/{x}/{y}.png`) or a WMS service
  (its layers are asked of it), added as a layer or kept as a basemap of
  your own in `basemaps.json` (a project carries it to another Mac).
- **Projects:** `.mapline` (JSON; SimpleMap's `.smap` projects open too), kept up to date automatically once saved. Layers from files are saved by path;
  layers made in the app (CSV, search results) or changed are saved inside.
- Export the map as a PNG.
- **Plot layouts** (Plot, File > Plot Layouts…, Cmd+P; `core/plot.tsl`,
  `plotwindow.tsl`): the map on paper (A0–A4, Letter, Legal, Tabloid,
  ARCH A–E, either way round) at 1:N, with a title block (logo,
  revisions), index map, legend, north arrow, scale bar and graticule;
  map books of numbered, overlapping sheets with a key map; a live
  preview; Export PDF… (basemap tiles fetched first). Saved in projects.
- **Geotagged photos** (`core/photos.tsl`): JPEG EXIF GPS → points of a
  Photos layer; a clicked one shows its photo. **KML/KMZ image overlays**
  (`core/overlays.tsl`): GroundOverlays kept in the data folder's
  `overlays/` with world files (turned ones drawn upright), opened as
  picture layers. Samples from `tools/make_sample_photos.py`.
- **Updates:** Mapline looks for a newer version as it starts (at most
  once an hour) and every six hours while open, downloads it quietly,
  checks its SHA-256 and that it's signed by the same developer, and puts
  it in when you quit. Mapline > Check for Updates… asks now; two menu
  items turn the looking and the quiet installing off (then a bar offers
  the update). Settings in `updates.json` beside the session;
  `MAPLINE_UPDATE_FEED` points at another feed (a `file://` one works).

## Packages

```sh
tessel run tools/make_icon.tsl                      # icon.png
tessel build . --bundle -o build/dist/mapline      # build/dist/Mapline.app
tessel build . --windows --bundle -o build/dist/mapline   # build/dist/Mapline Setup.exe
```

## Releases

```sh
tools/gcs-setup.sh                 # once: the public bucket gs://mapline-releases
tools/publish.sh                   # macOS (signed, notarized .dmg), Windows (.exe), Linux (AppImage + .deb, x86-64 + ARM64)
tools/publish.sh macos --dry-run   # one system; see what would happen
```

`tools/publish.sh` builds (`tools/package.sh`, `tools/package-windows.sh`,
`tools/package-linux.sh`),
uploads to `gs://mapline-releases/updates/<version>/`, writes the feed
`updates/latest.json` (which the updater and the website's download buttons
read) and commits and pushes `website/downloads.json`. Change the version in
`tessel.toml` first.

## Build and test

```sh
tessel build . -o build/mapline   # Tessel 0.25.0 (tessel.toml pins it)
tessel test tests                   # core: order, groups, CSV, search, projects
tools/smoke.sh                      # the app driven headless (snapshots in build/smoke)
```

`core/` holds everything that isn't a view (workspace, CSV import, place
search, project file, colors); the root files are the window
(`main.tsl`, `panel.tsl`, `styling.tsl`, `csvsheet.tsl`). `samples/` has
Natural Earth countries and rivers (public domain) and two CSVs of
Philippine cities; `data/` has the offline place names (Natural Earth,
public domain).

## License

MIT (see `LICENSE`). The Natural Earth data is public domain; names
downloaded from OpenStreetMap are © OpenStreetMap contributors (ODbL).
