# livemap-data

A mirror of the files [Live World Map](https://github.com/TidyBitz/livemap) downloads once and keeps: the border
and coastline data, the tectonic plate lines, and NASA's Blue Marble and Black Marble imagery. The wallpaper
fetches each file from its original source first and falls back to this repository when that source is down,
so a first start never stalls on an outage.

Nothing here is code. Every file is a verbatim copy of its source, listed in `manifest.json` with the URL it came
from and its SHA-256.

## Layout

| Folder | What | Where it lives |
|---|---|---|
| `borders/` | Natural Earth GeoJSON: coastlines, countries, states, time zones, populated places, rivers, lakes, seas | in git (23 MB) |
| `plates/` | PB2002 plate boundaries | in git |
| `derived/` | files made from a source by a script in `tools/`: the major roads thinned from Natural Earth's 50 MB roads file | in git |
| `imagery/` | NASA Blue Marble monthly maps (5 400 px and 21 600 px), Black Marble night lights | **release assets** (see below) - too large for git |

The imagery is attached to a GitHub release named `imagery` rather than committed: GitHub refuses files over
100 MB in a repository, and a clone should not have to pull 400 MB of pictures. `tools/upload-imagery.sh`
downloads every file from NASA and attaches it to the release; run it once, and again only if NASA publishes a
new edition.

## Sources and licences

- **Natural Earth** (naturalearthdata.com) - public domain. Files from the
  [nvkelso/natural-earth-vector](https://github.com/nvkelso/natural-earth-vector) GeoJSON folder.
- **PB2002 plate boundaries** - Peter Bird (2003), GeoJSON conversion by Hugo Ahlenius (Nordpil) at
  [fraxen/tectonicplates](https://github.com/fraxen/tectonicplates), Open Data Commons Attribution licence.
- **NASA Blue Marble Next Generation** (monthly, with topography and bathymetry) and **Black Marble 2016** -
  NASA Earth Observatory, public domain. Originals at assets.science.nasa.gov.

Credit lines, as the sources ask: "Made with Natural Earth"; "Plate boundaries: PB2002, Peter Bird";
"Imagery: NASA Earth Observatory".
