#!/usr/bin/env bash
# Fetch NASA's Blue Marble monthly maps (both sizes) and the Black Marble night lights from NASA, and attach them
# to the `imagery` release of TidyBitz/livemap-data. Needs: curl, gh (signed in: gh auth login). Re-running
# replaces assets of the same name (--clobber). About 380 MB down, the same up.
set -euo pipefail
NASA="https://assets.science.nasa.gov/content/dam/science/esd/eo/images"
MONTHS=(january february march april may june july august september october november december)
REPO="TidyBitz/livemap-data"
TAG="imagery"
work="$(mktemp -d)"; trap 'rm -rf "$work"' EXIT
echo "Downloading into $work"
for i in $(seq -w 1 12); do
    m="${MONTHS[$((10#$i - 1))]}"
    for size in 5400x2700 21600x10800; do
        f="world.topo.bathy.2004${i}.3x${size}.jpg"
        curl -fsSL --retry 3 -o "$work/$f" "$NASA/bmng/bmng-topography-bathymetry/$m/$f"
        echo "  $f $(du -h "$work/$f" | cut -f1)"
    done
done
curl -fsSL --retry 3 -o "$work/BlackMarble_2016_3km.jpg" "$NASA/imagerecords/144000/144898/BlackMarble_2016_3km.jpg"
echo "  BlackMarble_2016_3km.jpg $(du -h "$work/BlackMarble_2016_3km.jpg" | cut -f1)"
# every file must be a JPEG; a NASA error page would otherwise be uploaded as one
for f in "$work"/*.jpg; do
    head -c 3 "$f" | od -An -tx1 | grep -q 'ff d8 ff' || { echo "not a JPEG: $f"; exit 1; }
done
if ! gh release view "$TAG" -R "$REPO" >/dev/null 2>&1; then
    gh release create "$TAG" -R "$REPO" --title "NASA imagery mirror" \
       --notes "NASA Blue Marble Next Generation (2004, topography and bathymetry) at 5 400 px and 21 600 px, and Black Marble 2016. Public domain, NASA Earth Observatory. Attached by tools/upload-imagery.sh; the SHA-256 of each file is in manifest.json."
fi
gh release upload "$TAG" -R "$REPO" --clobber "$work"/*.jpg
echo
echo "SHA-256 of what was uploaded (paste into manifest.json):"
(cd "$work" && sha256sum *.jpg)
