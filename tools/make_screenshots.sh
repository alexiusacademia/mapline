#!/bin/sh
# Takes the website's screenshots: builds the app, makes the scenes
# (tools/shots), opens each headless and snapshots it into
# website/assets/screenshots as JPEGs. The river scene needs an Overpass
# answer saved beforehand (argument 1); tiles download as the app runs.
#
#   tools/make_screenshots.sh pampanga.json
#
# Author: Alexius Academia
# Date: 2026-11-30
set -e
cd "$(dirname "$0")/.."
TESSEL=${TESSEL:-$HOME/.tessel/versions/v0.25.0/tessel}
OUT=$PWD/build/shots
SHOTS=$PWD/website/assets/screenshots
mkdir -p "$OUT" "$SHOTS"
export MAPLINE_DATA="$OUT/data"
rm -rf "$MAPLINE_DATA"
"$TESSEL" build . -o build/mapline >/dev/null
"$TESSEL" run tools/shots "$OUT" "$1"
S=$PWD/samples

shot() { # shot <name> <script>
    rm -f "$MAPLINE_DATA/session.mapline"
    TESSEL_SCRIPT="size 1200 780; wait 0.5
$2
snapshot $OUT/$1.png" ./build/mapline > "$OUT/$1.log" 2>&1 || true
    sips -s format jpeg -s formatOptions 82 --resampleWidth 1600 "$OUT/$1.png" --out "$SHOTS/$1.jpg" >/dev/null
    echo "$SHOTS/$1.jpg"
}

shot cities "open \"$OUT/cities.mapline\"; wait 5
rightclick \"Cities\"; click \"Attribute Table\"; wait 1"
shot world "open \"$OUT/world.mapline\"; wait 1
menu \"View\" \"Legend\"; wait 1"
shot rivers "open \"$OUT/rivers.mapline\"; wait 8"
shot measure "open \"$OUT/measure.mapline\"; wait 6
click \"Measure\"; click \"Area\"
click 560 260; click 720 230; click 860 330; click 820 520; click 600 500; wait 1"
shot style "open \"$OUT/world.mapline\"; wait 1
rightclick \"Countries\"; click \"Style…\"; wait 0.5; click \"Labels\"; wait 0.5"
shot csv "open \"$OUT/measure.mapline\"; wait 4
answer \"$S/ph-cities.csv\"; click \"Import CSV…\"; wait 1"
