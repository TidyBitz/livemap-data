#!/usr/bin/env python3
"""derived/ne_10m_roads_major.geojson from Natural Earth's ne_10m_roads (50 MB): the major and secondary highways,
beltways and expressways only, coordinates rounded to a thousandth of a degree, four properties kept. About 7 MB.
Public domain, as the source. Run from the repository root; it fetches the source itself."""
import json
import urllib.request

SRC = "https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson/ne_10m_roads.geojson"
urllib.request.urlretrieve(SRC, "/tmp/ne_10m_roads.geojson")
d = json.load(open("/tmp/ne_10m_roads.geojson"))
keep = []
for f in d["features"]:
    pr = f["properties"]
    if pr.get("type") not in ("Major Highway", "Beltway", "Secondary Highway") and pr.get("expressway") != 1:
        continue
    g = f["geometry"]
    parts = g["coordinates"] if g["type"] == "MultiLineString" else [g["coordinates"]]
    keep.append({"type": "Feature",
                 "properties": {"type": pr.get("type"), "label": pr.get("label") or pr.get("name") or "", "scalerank": pr.get("scalerank"), "expressway": pr.get("expressway")},
                 "geometry": {"type": "MultiLineString", "coordinates": [[[round(x, 3), round(y, 3)] for x, y in p] for p in parts]}})
with open("derived/ne_10m_roads_major.geojson", "w") as out:
    json.dump({"type": "FeatureCollection", "name": "ne_10m_roads_major", "features": keep}, out, separators=(",", ":"))
print(len(keep), "roads kept")
