# Writes data/places.csv: the offline place names (data/places.geojson, from
# tools/places) as CSV, which comes with the app as one of its assets
# (tessel.toml [app] assets) and is read from appFolder().
# Run from the project folder: python3 tools/places/make_csv.py
#
# Author: Alexius Academia
# Date: 2026-11-30
import json

d = json.load(open("data/places.geojson"))
rows = ["name,country,population,rank,lon,lat"]
for x in d["features"]:
    p = x["properties"]
    lon, lat = x["geometry"]["coordinates"]
    name = str(p["name"]).replace('"', '""')
    country = str(p.get("country", "")).replace('"', '""')
    pop = p.get("population")
    rank = p.get("rank")
    rows.append('"%s","%s",%s,%s,%s,%s' % (name, country, "" if pop is None else pop,
                                          "" if rank is None else rank, round(lon, 4), round(lat, 4)))
open("data/places.csv", "w", encoding="utf-8").write("\n".join(rows) + "\n")
print(len(rows) - 1, "places")
