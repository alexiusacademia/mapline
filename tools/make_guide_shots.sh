#!/bin/sh
# Takes the guide's screenshots: builds the app, makes the scenes
# (tools/shots, as the website's), opens each headless and snapshots it
# into guide-images/ as JPEGs, which the app carries (tessel.toml
# `assets`) and the guide (guide.tsl) shows. Basemap tiles download as
# the app runs, so it needs the internet. Run again after the window
# changes.
#
#   tools/make_guide_shots.sh
#
# Author: Alexius Academia
# Date: 2026-11-30
set -e
cd "$(dirname "$0")/.."
TESSEL=${TESSEL:-$HOME/.tessel/versions/v0.25.0/tessel}
OUT=$PWD/build/guide-shots
IMAGES=$PWD/guide-images
S=$PWD/samples
mkdir -p "$OUT" "$IMAGES"
export MAPLINE_DATA="$OUT/data"
rm -rf "$MAPLINE_DATA"
"$TESSEL" build . -o build/mapline >/dev/null
# (No river names: the scene that needs them isn't used here.)
"$TESSEL" run tools/shots "$OUT" "$OUT/no-rivers.json" >/dev/null

shot() { # shot <name> <script>
    rm -f "$MAPLINE_DATA/session.mapline"
    TESSEL_SCRIPT="size 1200 780; wait 0.5
$2
snapshot $OUT/$1.png" ./build/mapline > "$OUT/$1.log" 2>&1 || true
    if [ ! -f "$OUT/$1.png" ]; then
        echo "FAIL  $1 (see $OUT/$1.log)"
        exit 1
    fi
    sips -s format jpeg -s formatOptions 72 --resampleWidth 1200 "$OUT/$1.png" --out "$IMAGES/$1.jpg" >/dev/null
    rm -f "$OUT/$1.png"
    echo "$IMAGES/$1.jpg"
}

shot window "open \"$OUT/cities.mapline\"; wait 6"
shot table "open \"$OUT/cities.mapline\"; wait 5
rightclick \"Cities\"; click \"Attribute Table\"; wait 1"
shot columns "open \"$OUT/cities.mapline\"; wait 4
rightclick \"Cities\"; click \"Columns…\"; wait 0.5"
shot addrow "open \"$OUT/cities.mapline\"; wait 4
rightclick \"Cities\"; click \"Attribute Table\"; wait 0.5
click \"Add Row…\"; wait 0.3; click \"Degrees, minutes, seconds\"; wait 0.3"
shot style "open \"$OUT/world.mapline\"; wait 1
rightclick \"Countries\"; click \"Style…\"; wait 0.5"
shot labels "open \"$OUT/world.mapline\"; wait 1
rightclick \"Countries\"; click \"Style…\"; wait 0.5; click \"Labels\"; wait 0.5"
shot filter "open \"$OUT/world.mapline\"; wait 1
rightclick \"Countries\"; click \"Filter…\"; wait 0.5"
shot csv "open \"$OUT/measure.mapline\"; wait 4
answer \"$S/ph-cities.csv\"; click \"Import CSV…\"; wait 1"
shot measure "open \"$OUT/measure.mapline\"; wait 6
click \"Measure\"; click \"Area\"
click 560 260; click 720 230; click 860 330; click 820 520; click 600 500; wait 1"
shot drawing "open \"$OUT/measure.mapline\"; wait 5
menu \"Layer\" \"New Polygon Layer\"; wait 0.5
click 560 300; click 700 270; click 800 380; click 690 470; wait 1"
shot area "open \"$OUT/measure.mapline\"; wait 5
menu \"Layer\" \"New Polygon Layer\"; wait 0.5
click 560 300; click 700 270; click 800 380; click 690 470; wait 0.3
click \"Finish\"; wait 0.3; click \"Done\"; wait 0.5
rightclick \"Polygons\"; click \"Add Area or Perimeter Column\"; click \"Area in Hectares\"; wait 0.3
rightclick \"Polygons\"; click \"Add Area or Perimeter Column\"; click \"Perimeter in Kilometres\"; wait 1"
shot plot "open \"$OUT/cities.mapline\"; wait 4
click \"Plot\"; wait 0.5
window \"Plot Layouts\"
click \"New Layout\"; wait 6"
du -sh "$IMAGES"
