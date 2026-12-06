#!/bin/sh
# Mapline smoke test: builds the app and drives it headless through
# adding files, importing CSVs (new layer and into a layer), groups,
# dragging, saving, reopening, identify and styling. Prints FAIL lines
# and exits 1 on a failure. Snapshots go to $OUT (default build/smoke).
#
# Author: Alexius Academia
# Date: 2026-11-24
set -e
cd "$(dirname "$0")/.."
TESSEL=${TESSEL:-$HOME/.tessel/versions/v0.25.0/tessel}
OUT=${OUT:-$PWD/build/smoke}
S=$PWD/samples
mkdir -p "$OUT"
rm -f "$OUT/t.mapline"
# The app's own files (the kept session, river names) go here, not into
# the user's Application Support.
export MAPLINE_DATA="$OUT/data"
rm -rf "$MAPLINE_DATA"
"$TESSEL" test tests
"$TESSEL" build . -o build/mapline >/dev/null
fail=0
check() { # check <log> <pattern> <what>
    if grep -q -- "$2" "$1"; then echo "ok    $3"; else echo "FAIL  $3"; fail=1; fi
}

TESSEL_SCRIPT="size 1200 780; wait 1
answer \"$S/countries.geojson|$S/rivers.geojson\"; click \"Add Layers…\"; wait 1
answer \"$S/ph-cities.csv\"; click \"Import CSV…\"; wait 0.5; click \"Import\"; wait 0.5
answer \"$S/more-cities.csv\"; click \"Import CSV…\"; wait 0.5
click \"A new layer\"; click \"ph-cities\"; click \"Import\"; wait 0.5
menu \"Layer\" \"New Group\"
dragto \"rivers\" \"Group\"
dragto \"countries\" \"Group\"
rightclick \"Group\"; click \"Rename…\"; key cmd+a; type Natural Earth; key enter
answer \"$OUT/t.mapline\"; menu \"File\" \"Save Project\"; wait 0.5
snapshot $OUT/1-built.png
tree" ./build/mapline > "$OUT/1.log" 2>&1 || true
check "$OUT/1.log" 'Text "Natural Earth"' "group made and renamed"
check "$OUT/1.log" 'MenuItem "Natural Earth" checked' "layers moved into the group"
check "$OUT/1.log" 'Text "ph-cities"' "CSV imported as a layer"
grep -q '"name": "Tacloban"\|Tacloban' "$OUT/t.mapline" && echo "ok    CSV points added to the layer and saved" || { echo "FAIL  appended points in the project"; fail=1; }

TESSEL_SCRIPT="size 1200 780; wait 0.5
open \"$OUT/t.mapline\"; wait 3
click 640 260; wait 0.3
click 272 141; wait 0.5
click \"One for all\"; click \"By value\"; wait 0.3
snapshot $OUT/2-reopened.png
tree" ./build/mapline > "$OUT/2.log" 2>&1 || true
check "$OUT/2.log" 'Text "Natural Earth"' "project reopened with its group"
check "$OUT/2.log" 'Text "Philippines"' "clicked feature listed"
check "$OUT/2.log" 'Text "CONTINENT"' "style editor offers fields"

# Changes are kept without saving: a fresh start shows them again.
rm -rf "$MAPLINE_DATA"
TESSEL_SCRIPT="size 1200 780; wait 0.5
answer \"$S/ph-cities.csv\"; click \"Import CSV…\"; wait 0.5; click \"Import\"; wait 0.5
menu \"Layer\" \"New Group\"
dragto \"ph-cities\" \"Group\"
click 40 138; wait 0.3
menu \"View\" \"Basemap\" \"Esri Light Gray (no names)\"; wait 2
quit" ./build/mapline > "$OUT/3.log" 2>&1 || true
TESSEL_SCRIPT="size 1200 780; wait 1; tree" ./build/mapline > "$OUT/4.log" 2>&1 || true
check "$OUT/4.log" 'Text "ph-cities"' "layers kept after a restart"
check "$OUT/4.log" 'Text "Group"' "groups kept after a restart"
check "$OUT/4.log" 'Esri Light Gray (no names)' "basemap kept after a restart"
check "$OUT/4.log" 'Icon eyeOff' "hidden layer kept hidden after a restart"

# Undo and redo whole map changes; a layer exported with its Ids; a KMZ.
rm -rf "$MAPLINE_DATA" "$OUT/cities.csv"
TESSEL_SCRIPT="size 1200 780; wait 0.5
answer \"$S/countries.geojson\"; click \"Add Layers…\"; wait 2
answer \"$S/rivers.geojson\"; click \"Add Layers…\"; wait 2
menu \"Edit\" \"Undo Map Change\"; wait 0.5
tree
menu \"Edit\" \"Redo Map Change\"; wait 0.5
answer \"$S/ph-cities.csv\"; click \"Import CSV…\"; wait 0.5; click \"Import\"; wait 0.5
answer \"$OUT/cities.csv\"; rightclick \"ph-cities\"; click \"Export…\"; wait 0.5
answer \"$S/points.kmz\"; click \"Add Layers…\"; wait 1
tree" ./build/mapline > "$OUT/5.log" 2>&1 || true
awk '/Text "rivers"/{r++} END{exit !(r==1)}' "$OUT/5.log" && echo "ok    undo takes the last layer off, redo puts it back" || { echo "FAIL  undo/redo"; fail=1; }
check "$OUT/5.log" 'Text "countries"' "undo keeps what came before"
check "$OUT/cities.csv" 'Manila' "layer exported as CSV"
check "$OUT/5.log" 'Text "points"' "KMZ opened as a layer"

# The attribute table, a filter, measuring, and points added by hand.
rm -rf "$MAPLINE_DATA"
TESSEL_SCRIPT="size 1200 780; wait 0.5
answer \"$S/ph-cities.csv\"; click \"Import CSV…\"; wait 0.5; click \"Import\"; wait 1
rightclick \"ph-cities\"; click \"Attribute Table\"; wait 0.5
rightclick \"ph-cities\"; click \"Filter…\"; wait 0.3
click \"value\"; type Manila; wait 0.3; click \"Filter\"; wait 0.5
click \"Measure\"; click 500 200; click 700 260; wait 0.3
tree
click \"Done\"
menu \"Layer\" \"New Point Layer\"; wait 0.3
click 600 300; click 650 250; wait 0.5
snapshot $OUT/6-edit.png
tree" ./build/mapline > "$OUT/6.log" 2>&1 || true
check "$OUT/6.log" 'Text "1 of 8 features (filtered)"' "attribute table lists what the filter shows"
check "$OUT/6.log" 'Text "Manila"' "attribute table lists the features"
check "$OUT/6.log" 'Icon filter' "filtered layer marked in the list"
check "$OUT/6.log" 'Text "Distance ' "distance measured"
check "$OUT/6.log" 'Text "Editing Points"' "point layer being edited"
check "$OUT/6.log" 'Text "2 features"' "points added by clicking"

# A basemap of your own, kept and offered after a restart.
rm -rf "$MAPLINE_DATA"
TESSEL_SCRIPT="size 1200 780; wait 0.5
menu \"File\" \"Add Tiles (XYZ or WMS)…\"; wait 0.3
click \"https://…/{z}/{x}/{y}.png\"; type https://tile.openstreetmap.org/{z}/{x}/{y}.png
click \"My tiles\"; type Mine
click \"Keep as a basemap of my own\"; click \"Add Basemap\"; wait 2
quit" ./build/mapline > "$OUT/7.log" 2>&1 || true
TESSEL_SCRIPT="size 1200 780; wait 1; tree" ./build/mapline > "$OUT/8.log" 2>&1 || true
check "$MAPLINE_DATA/basemaps.json" '"name": "Mine"' "basemap of my own kept"
check "$OUT/8.log" 'Text "Mine"' "basemap of my own chosen after a restart"

# Layer picked in the pane; points added from the table, typed and clicked.
rm -rf "$MAPLINE_DATA"
TESSEL_SCRIPT="size 1200 780; wait 0.5
answer \"$S/countries.geojson\"; click \"Add Layers…\"; wait 1
answer \"$S/ph-cities.csv\"; click \"Import CSV…\"; wait 0.5; click \"Import\"; wait 1
rightclick \"ph-cities\"; click \"Attribute Table\"; wait 0.5
click \"Add Row…\"; wait 0.3
snapshot $OUT/9-addrow.png
click \"120.98, or 120°58′E\"; type 122°30'00\"E; click \"14.60, or 14°36′N\"; type 12.6; key tab; type Test\\nTown
click \"Add Point\"; wait 0.5
click \"Add on Map\"; wait 0.2; click 600 300; wait 0.5
tree
click \"Stop Adding\"; wait 0.2
click \"countries\"; wait 0.5
snapshot $OUT/9-select.png
tree" ./build/mapline > "$OUT/9.log" 2>&1 || true
check "$OUT/9.log" 'Text "Test\\\\nTown"' "point added from the table with its name"
check "$OUT/9.log" 'Text "10 features"' "point added on the map from the table"
check "$OUT/9.log" 'Button "Stop Adding"' "table's Add on Map turns on adding"
check "$OUT/9.log" 'Text "177 features"' "picking a layer moves the table to it"

# Columns renamed and added from the table.
rm -rf "$MAPLINE_DATA"
TESSEL_SCRIPT="size 1200 780; wait 0.5
answer \"$S/ph-cities.csv\"; click \"Import CSV…\"; wait 0.5; click \"Import\"; wait 1
rightclick \"ph-cities\"; click \"Attribute Table\"; wait 0.5
click \"Columns…\"; wait 0.3
click \"Add Column\"; click \"new column\"; type elevation
snapshot $OUT/10-columns.png
click \"population\"; key cmd+a; type people
click \"Save\"; wait 0.5
snapshot $OUT/10-saved.png
tree" ./build/mapline > "$OUT/10.log" 2>&1 || true
check "$OUT/10.log" 'Table \["name", "lon", "lat", "people", "elevation"\]' "column renamed and one added"

# A line and a polygon drawn on new layers.
rm -rf "$MAPLINE_DATA"
TESSEL_SCRIPT="size 1200 780; wait 0.5
menu \"Layer\" \"New Line Layer\"; wait 0.3
click 500 200; click 600 260; click 700 220
click \"Finish\"; wait 0.3
tree
menu \"Layer\" \"New Polygon Layer\"; wait 0.3
click 800 150; click 950 150; click 950 300; click 800 300
snapshot $OUT/11-drawing.png
click \"Finish\"; wait 0.3
click \"Done\"; wait 0.3
snapshot $OUT/11-drawn.png
tree; wait 2" ./build/mapline > "$OUT/11.log" 2>&1 || true
check "$OUT/11.log" 'Text "Lines"' "line layer made"
check "$OUT/11.log" 'Text "Polygons"' "polygon layer made"
check "$OUT/11.log" 'Text "1 feature"' "line and polygon drawn"
check "$MAPLINE_DATA/session.mapline" 'Polygon\\"' "polygon kept in the session"

# A feature's text edited on two lines in its sheet.
rm -rf "$MAPLINE_DATA"
TESSEL_SCRIPT="size 1200 780; wait 0.5
answer \"$S/ph-cities.csv\"; click \"Import CSV…\"; wait 0.5; click \"Import\"; wait 1
rightclick \"ph-cities\"; click \"Attribute Table\"; wait 0.5
doubleclick \"Baguio\"; wait 0.3
click 605 355; key cmd+a; type Baguio; key enter; type City of Pines
snapshot $OUT/12-edit.png
click \"Save\"; wait 0.5
snapshot $OUT/12-saved.png
tree" ./build/mapline > "$OUT/12.log" 2>&1 || true
check "$OUT/12.log" 'Text "Baguio\\nCity of Pines"' "text edited on two lines"

# A point added in degrees, minutes and seconds, typed in boxes.
rm -rf "$MAPLINE_DATA"
TESSEL_SCRIPT="size 1200 780; wait 0.5
answer \"$S/ph-cities.csv\"; click \"Import CSV…\"; wait 0.5; click \"Import\"; wait 1
rightclick \"ph-cities\"; click \"Attribute Table\"; wait 0.5
click \"Add Row…\"; wait 0.3
click \"Degrees, minutes, seconds\"; wait 0.3
snapshot $OUT/13-dms.png
click 511 326; type 122; click 572 326; type 30
click 511 364; type 12; click 572 364; type 36
click 615 460; type DMS Town
click \"Add Point\"; wait 0.5
tree" ./build/mapline > "$OUT/13.log" 2>&1 || true
check "$OUT/13.log" 'Text "DMS Town"' "point added in degrees, minutes and seconds"
check "$OUT/13.log" 'Text "122.5"' "its longitude from 122° 30′ E"
check "$OUT/13.log" 'Text "12.6"' "its latitude from 12° 36′ N"

# A double click on a layer opens its table (a single click doesn't).
rm -rf "$MAPLINE_DATA"
TESSEL_SCRIPT="size 1200 780; wait 0.5
answer \"$S/ph-cities.csv\"; click \"Import CSV…\"; wait 0.5; click \"Import\"; wait 1
click \"ph-cities\"; wait 0.6
tree
click \"ph-cities\"; click \"ph-cities\"; wait 0.5
tree
rightclick \"ph-cities\"; click \"Style…\"; wait 0.3; click \"Labels\"; wait 0.3
snapshot $OUT/14-labels.png" ./build/mapline > "$OUT/14.log" 2>&1 || true
n=$(grep -c 'Text "8 features"' "$OUT/14.log" || true)
if [ "$n" = 1 ]; then echo "ok    double click on a layer opens its table"; else echo "FAIL  double click on a layer opens its table ($n)"; fail=1; fi

# Points dragged: the one just added (selected) follows the mouse instead of
# a point being added, and one Undo puts it back.
rm -rf "$MAPLINE_DATA"
TESSEL_SCRIPT="size 1200 780; wait 0.5
menu \"Layer\" \"New Point Layer\"; wait 0.3
click 600 300; click 650 250; wait 1.5
press 650 250; move 670 270; move 750 350; release; wait 1.5
snapshot $OUT/15-dragged.png
tree
menu \"Edit\" \"Undo Map Change\"; wait 0.5
tree" ./build/mapline > "$OUT/15.log" 2>&1 || true
check "$OUT/15.log" 'Text "1.881533"' "a selected point dragged, its lon following"
n=$(grep -c 'Text "2 features"' "$OUT/15.log" || true)
if [ "$n" = 2 ]; then echo "ok    a drag adds no point"; else echo "FAIL  a drag adds no point ($n)"; fail=1; fi
check "$OUT/15.log" 'Text "-39.930314"' "a drag undone in one step"

# Help > Mapline Guide opens the guide in its own window; topics change.
rm -rf "$MAPLINE_DATA"
TESSEL_SCRIPT="size 1200 780; wait 0.5
menu \"Help\" \"Mapline Guide\"; wait 0.5
window \"Mapline Guide\"
click \"Drawing and editing\"; wait 0.3
snapshot $OUT/16-guide.png
tree" ./build/mapline > "$OUT/16.log" 2>&1 || true
check "$OUT/16.log" 'Markdown "Drawing points, lines and polygons"' "the guide opens from Help and shows a topic"

# Area and perimeter columns of a drawn polygon, from its right-click menu.
rm -rf "$MAPLINE_DATA"
TESSEL_SCRIPT="size 1200 780; wait 0.5
menu \"Layer\" \"New Polygon Layer\"; wait 0.3
click 600 300; click 700 300; click 700 400; click 600 400; wait 0.2
click \"Finish\"; wait 0.3
click \"Done\"; wait 0.3
rightclick \"Polygons\"; click \"Add Area or Perimeter Column\"; click \"Area in Hectares\"; wait 0.3
rightclick \"Polygons\"; click \"Add Area or Perimeter Column\"; click \"Perimeter in Kilometres\"; wait 0.5
snapshot $OUT/17-area.png
tree" ./build/mapline > "$OUT/17.log" 2>&1 || true
check "$OUT/17.log" 'Table \["name", "area_ha", "perimeter_km"\]' "area and perimeter columns added to a polygon layer"
check "$OUT/17.log" 'Text "17746.1122"' "the perimeter worked out from the shape"

# An empty map shows how to begin; the toolbar's Draw menu starts a layer;
# the selected layer has an opacity slider.
rm -rf "$MAPLINE_DATA"
TESSEL_SCRIPT="size 1200 780; wait 0.5
tree
click \"Draw\"; wait 0.3; click \"New Polygon Layer\"; wait 0.3
click \"Polygons\"; wait 0.3
tree" ./build/mapline > "$OUT/18.log" 2>&1 || true
check "$OUT/18.log" 'Text "Start your map"' "an empty map shows the start card"
check "$OUT/18.log" 'Text "Editing Polygons"' "Draw > New Polygon Layer starts drawing"
check "$OUT/18.log" 'Text "Opacity"' "the selected layer has an opacity slider"

# A plot layout, made from the map and exported as a PDF.
rm -rf "$MAPLINE_DATA"
rm -f "$OUT/19-plot.pdf"
TESSEL_SCRIPT="size 1200 780; wait 0.5
answer \"$S/ph-cities.csv\"; click \"Import CSV…\"; wait 0.5; click \"Import\"; wait 1
click \"Plot\"; wait 0.5
window \"Plot Layouts\"
click \"New Layout\"; wait 1
snapshot $OUT/19-plot.png
answer \"$OUT/19-plot.pdf\"; click \"Export PDF…\"; wait 6
tree" ./build/mapline > "$OUT/19.log" 2>&1 || true
check "$OUT/19.log" 'Text "Plot 1"' "a plot layout made"
if [ -s "$OUT/19-plot.pdf" ]; then echo "ok    the plot exported as a PDF"; else echo "FAIL  the plot exported as a PDF"; fail=1; fi

# A KMZ's pictures laid over the map, with its placemark, in a group;
# geotagged photos dropped become points, and a clicked one shows.
rm -rf "$MAPLINE_DATA"
TESSEL_SCRIPT="size 1200 780; wait 0.5
drop \"$S/overlay.kmz\"; wait 2
tree" ./build/mapline > "$OUT/20.log" 2>&1 || true
check "$OUT/20.log" 'Text "Bay picture"' "a KMZ's ground overlay opened as a picture"
check "$OUT/20.log" 'Text "Turned picture"' "a turned ground overlay opened upright"
rm -rf "$MAPLINE_DATA"
TESSEL_SCRIPT="size 1200 780; wait 0.5
drop \"$S/photos/rizal-park.jpg\"; wait 1
drop \"$S/photos/intramuros.jpg\"; wait 1
drop \"$S/photos/no-place.jpg\"; wait 1
click 745 398; wait 1
snapshot $OUT/21-photo.png
tree" ./build/mapline > "$OUT/21.log" 2>&1 || true
check "$OUT/21.log" 'Text "Photos"' "geotagged photos made a Photos layer"
check "$OUT/21.log" 'Image ".*rizal-park.jpg"' "a clicked photo point shows its photo"

# The feature table undocks into a window of its own, docks back, and
# closing its window closes it; it opens undocked again.
rm -rf "$MAPLINE_DATA"
TESSEL_SCRIPT="size 1200 780; wait 0.5
answer \"$S/ph-cities.csv\"; click \"Import CSV…\"; wait 0.5; click \"Import\"; wait 0.5
rightclick \"ph-cities\"; click \"Attribute Table\"; wait 0.5
click 1145 490; wait 0.5
tree
window \"ph-cities — Features\"
click \"Manila\"; wait 0.3
tree
click 845 18; wait 0.5
window main
tree" ./build/mapline > "$OUT/22.log" 2>&1 || true
check "$OUT/22.log" '^Window "ph-cities — Features" 900x420' "the table undocked into its own window"
check "$OUT/22.log" 'Text "1 selected"' "a row picked in the undocked table"
n=$(grep -c "VSplit" "$OUT/22.log")
if [ "$n" = 1 ]; then echo "ok    the table docked back under the map"; else echo "FAIL  the table docked back under the map ($n)"; fail=1; fi
rm -rf "$MAPLINE_DATA"
TESSEL_SCRIPT="size 1200 780; wait 0.5
answer \"$S/ph-cities.csv\"; click \"Import CSV…\"; wait 0.5; click \"Import\"; wait 0.5
rightclick \"ph-cities\"; click \"Attribute Table\"; wait 0.5
click 1145 490; wait 0.5
window \"ph-cities — Features\"
close window; wait 0.5
window main
tree
rightclick \"ph-cities\"; click \"Attribute Table\"; wait 0.5
tree" ./build/mapline > "$OUT/23.log" 2>&1 || true
n=$(grep -c '^Window "ph-cities — Features"' "$OUT/23.log")
if [ "$n" = 1 ]; then echo "ok    closing the window closes the table; it opens undocked again"; else echo "FAIL  closing the window closes the table; it opens undocked again ($n)"; fail=1; fi

# The panes as they were left come back next run: the divider's place,
# the table undocked, its window's size.
rm -rf "$MAPLINE_DATA"
TESSEL_SCRIPT="size 1200 780; wait 0.5
answer \"$S/ph-cities.csv\"; click \"Import CSV…\"; wait 0.5; click \"Import\"; wait 0.5
rightclick \"ph-cities\"; click \"Attribute Table\"; wait 0.5
drag 900 473 0 -120; wait 2" ./build/mapline > "$OUT/24a.log" 2>&1 || true
TESSEL_SCRIPT="size 1200 780; wait 1
rightclick \"ph-cities\"; click \"Attribute Table\"; wait 0.5
tree
click 1145 370; wait 0.5
window \"ph-cities — Features\"
size 700 300; wait 2" ./build/mapline > "$OUT/24b.log" 2>&1 || true
TESSEL_SCRIPT="size 1200 780; wait 1
rightclick \"ph-cities\"; click \"Attribute Table\"; wait 0.5
tree" ./build/mapline > "$OUT/24c.log" 2>&1 || true
check "$OUT/24b.log" 'VSplit 310' "the divider's place kept for the next run"
check "$OUT/24c.log" '^Window "ph-cities — Features" 700x300' "the undocked table and its window's size kept for the next run"

[ $fail = 0 ] && echo "smoke: all passed" || { echo "smoke: failures"; exit 1; }
