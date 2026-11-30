#!/bin/sh
# SimpleMap smoke test: builds the app and drives it headless through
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
rm -f "$OUT/t.smap"
# The app's own files (the kept session, river names) go here, not into
# the user's Application Support.
export SIMPLEMAP_DATA="$OUT/data"
rm -rf "$SIMPLEMAP_DATA"
"$TESSEL" test tests
"$TESSEL" build . -o build/simplemap >/dev/null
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
answer \"$OUT/t.smap\"; menu \"File\" \"Save Project\"; wait 0.5
snapshot $OUT/1-built.png
tree" ./build/simplemap > "$OUT/1.log" 2>&1 || true
check "$OUT/1.log" 'Text "Natural Earth"' "group made and renamed"
check "$OUT/1.log" 'MenuItem "Natural Earth" checked' "layers moved into the group"
check "$OUT/1.log" 'Text "ph-cities"' "CSV imported as a layer"
grep -q '"name": "Tacloban"\|Tacloban' "$OUT/t.smap" && echo "ok    CSV points added to the layer and saved" || { echo "FAIL  appended points in the project"; fail=1; }

TESSEL_SCRIPT="size 1200 780; wait 0.5
open \"$OUT/t.smap\"; wait 3
click 640 260; wait 0.3
click 270 155; wait 0.5
click \"One for all\"; click \"By value\"; wait 0.3
snapshot $OUT/2-reopened.png
tree" ./build/simplemap > "$OUT/2.log" 2>&1 || true
check "$OUT/2.log" 'Text "Natural Earth"' "project reopened with its group"
check "$OUT/2.log" 'Text "Philippines"' "clicked feature listed"
check "$OUT/2.log" 'Text "CONTINENT"' "style editor offers fields"

# Changes are kept without saving: a fresh start shows them again.
rm -rf "$SIMPLEMAP_DATA"
TESSEL_SCRIPT="size 1200 780; wait 0.5
answer \"$S/ph-cities.csv\"; click \"Import CSV…\"; wait 0.5; click \"Import\"; wait 0.5
menu \"Layer\" \"New Group\"
dragto \"ph-cities\" \"Group\"
click 40 132; wait 0.3
menu \"View\" \"Basemap\" \"Esri Light Gray (no names)\"; wait 2
quit" ./build/simplemap > "$OUT/3.log" 2>&1 || true
TESSEL_SCRIPT="size 1200 780; wait 1; tree" ./build/simplemap > "$OUT/4.log" 2>&1 || true
check "$OUT/4.log" 'Text "ph-cities"' "layers kept after a restart"
check "$OUT/4.log" 'Text "Group"' "groups kept after a restart"
check "$OUT/4.log" 'Esri Light Gray (no names)' "basemap kept after a restart"
check "$OUT/4.log" 'Icon eyeOff' "hidden layer kept hidden after a restart"

# Undo and redo whole map changes; a layer exported with its Ids; a KMZ.
rm -rf "$SIMPLEMAP_DATA" "$OUT/cities.csv"
TESSEL_SCRIPT="size 1200 780; wait 0.5
answer \"$S/countries.geojson\"; click \"Add Layers…\"; wait 2
answer \"$S/rivers.geojson\"; click \"Add Layers…\"; wait 2
menu \"Edit\" \"Undo Map Change\"; wait 0.5
tree
menu \"Edit\" \"Redo Map Change\"; wait 0.5
answer \"$S/ph-cities.csv\"; click \"Import CSV…\"; wait 0.5; click \"Import\"; wait 0.5
answer \"$OUT/cities.csv\"; rightclick \"ph-cities\"; click \"Export…\"; wait 0.5
answer \"$S/points.kmz\"; click \"Add Layers…\"; wait 1
tree" ./build/simplemap > "$OUT/5.log" 2>&1 || true
awk '/Text "rivers"/{r++} END{exit !(r==1)}' "$OUT/5.log" && echo "ok    undo takes the last layer off, redo puts it back" || { echo "FAIL  undo/redo"; fail=1; }
check "$OUT/5.log" 'Text "countries"' "undo keeps what came before"
check "$OUT/cities.csv" 'Manila' "layer exported as CSV"
check "$OUT/5.log" 'Text "points"' "KMZ opened as a layer"

# The attribute table, a filter, measuring, and points added by hand.
rm -rf "$SIMPLEMAP_DATA"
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
tree" ./build/simplemap > "$OUT/6.log" 2>&1 || true
check "$OUT/6.log" 'Text "1 of 8 features (filtered)"' "attribute table lists what the filter shows"
check "$OUT/6.log" 'Text "Manila"' "attribute table lists the features"
check "$OUT/6.log" 'Icon filter' "filtered layer marked in the list"
check "$OUT/6.log" 'Text "Distance ' "distance measured"
check "$OUT/6.log" 'Text "Editing Points"' "point layer being edited"
check "$OUT/6.log" 'Text "2 features"' "points added by clicking"

# A basemap of your own, kept and offered after a restart.
rm -rf "$SIMPLEMAP_DATA"
TESSEL_SCRIPT="size 1200 780; wait 0.5
menu \"File\" \"Add Tiles (XYZ or WMS)…\"; wait 0.3
click \"https://…/{z}/{x}/{y}.png\"; type https://tile.openstreetmap.org/{z}/{x}/{y}.png
click \"My tiles\"; type Mine
click \"Keep as a basemap of my own\"; click \"Add Basemap\"; wait 2
quit" ./build/simplemap > "$OUT/7.log" 2>&1 || true
TESSEL_SCRIPT="size 1200 780; wait 1; tree" ./build/simplemap > "$OUT/8.log" 2>&1 || true
check "$SIMPLEMAP_DATA/basemaps.json" '"name": "Mine"' "basemap of my own kept"
check "$OUT/8.log" 'Text "Mine"' "basemap of my own chosen after a restart"

# Layer picked in the pane; points added from the table, typed and clicked.
rm -rf "$SIMPLEMAP_DATA"
TESSEL_SCRIPT="size 1200 780; wait 0.5
answer \"$S/countries.geojson\"; click \"Add Layers…\"; wait 1
answer \"$S/ph-cities.csv\"; click \"Import CSV…\"; wait 0.5; click \"Import\"; wait 1
rightclick \"ph-cities\"; click \"Attribute Table\"; wait 0.5
click \"Add Row…\"; wait 0.3
snapshot $OUT/9-addrow.png
click \"120.98\"; type 121°00'00\"E; click \"14.60\"; type 14.5; key tab; type Test Town
click \"Add Point\"; wait 0.5
click \"Add on Map\"; wait 0.2; click 600 300; wait 0.5
tree
click \"Stop Adding\"; wait 0.2
click \"countries\"; wait 0.5
snapshot $OUT/9-select.png
tree" ./build/simplemap > "$OUT/9.log" 2>&1 || true
check "$OUT/9.log" 'Text "Test Town"' "point added from the table with its name"
check "$OUT/9.log" 'Text "10 features"' "point added on the map from the table"
check "$OUT/9.log" 'Button "Stop Adding"' "table's Add on Map turns on adding"
check "$OUT/9.log" 'Text "177 features"' "picking a layer moves the table to it"

[ $fail = 0 ] && echo "smoke: all passed" || { echo "smoke: failures"; exit 1; }
