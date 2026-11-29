# Writes core/placesdata.tsl: the offline place names (data/places.geojson,
# from tools/places) as CSV text compiled into the app, so they come with it
# on every system (app bundles and installers carry no loose data files).
# Run from the project folder: python3 tools/places/embed.py
#
# Author: Alexius Academia
# Date: 2026-11-29
import json

d = json.load(open("data/places.geojson"))
rows = []
for x in d["features"]:
    p = x["properties"]
    lon, lat = x["geometry"]["coordinates"]
    name = str(p["name"]).replace('"', '""')
    country = str(p.get("country", "")).replace('"', '""')
    pop = p.get("population")
    rank = p.get("rank")
    rows.append('"%s","%s",%s,%s,%s,%s' % (name, country, "" if pop is None else pop,
                                          "" if rank is None else rank, round(lon, 4), round(lat, 4)))

def lit(s):
    s = s.replace("\\", "\\\\").replace('"', '\\"').replace("{", "\\{").replace("\n", "\\n")
    return '"' + s + '"'

chunks = []
for k in range(0, len(rows), 400):
    chunks.append(lit("\n".join(rows[k:k + 400]) + "\n"))
out = ["// SimpleMap core: the offline place names, Natural Earth's populated",
       "// places (public domain), as CSV: name, country, population, rank,",
       "// lon, lat. Made by tools/places/embed.py from data/places.geojson;",
       "// don't edit.",
       "//",
       "// Author: Alexius Academia",
       "// Date: 2026-11-29",
       "",
       "/// The offline place names as CSV text.",
       "public fn placesCsv() -> String {",
       '    let parts = ["name,country,population,rank,lon,lat\\n",']
out += ["        " + c + "," for c in chunks]
out += ["    ]", '    parts.joined(separator: "")', "}", ""]
open("core/placesdata.tsl", "w").write("\n".join(out))
print(len(rows), "places")
