#!/bin/zsh
# Build one cell's GitHub Pages site: OIP's editor (pinned checkout, MIT) with the cell opening on load.
#   tools/build_site.sh <cell> <outDir>      served by Pages at /oip-cells/<cell>/
# OIP fetches its shipped files at root paths; the cell's site/base-shim.js prefixes them with the Pages subpath.
set -e
R=${0:A:h}/..
cell=${1:?usage: build_site.sh <cell> <outDir>}
OUT=${2:?usage: build_site.sh <cell> <outDir>}
OIP=${OIP:-$HOME/code/_vendor/open-industry-project}
BASE=/oip-cells/$cell/
P=$($R/tools/stage.sh $cell $R/_build/projects/$cell)
node $P/tools/scene_file.mjs $P/dist/$cell-cell.scene.json
(cd $OIP && npx vite build --base $BASE --outDir $OUT --emptyOutDir --logLevel error)
# the marketing site, its videos and the Netlify files are not needed
rm -rf $OUT/{landing,sim-loop*,og-image.jpg,_headers,_redirects}
# everything the service worker precaches must stay, or its install fails
missing=$(grep -oE 'url:"[^"]+"' $OUT/sw.js | sed 's/url:"//;s/"//' | while read u; do [ -e "$OUT/$u" ] || echo "$u"; done)
[[ -z $missing ]] || { echo "✗ precached but missing: $missing"; exit 1; }
cp $P/site/index.html $OUT/index.html
cp $P/site/base-shim.js $P/site/autoload.js $OUT/app/
perl -0pi -e "s#<head>#<head>\n<script src=\"${BASE}app/base-shim.js\"></script>\n<script src=\"${BASE}app/autoload.js\"></script>#" $OUT/app/index.html
grep -q autoload.js $OUT/app/index.html
cp $P/dist/$cell-cell.scene.json $OUT/
cp $OIP/LICENSE $OUT/LICENSE-OIP.txt
find $OUT -size +100M | grep . && { echo "✗ a file over 100 MB"; exit 1; }
du -sh $OUT
