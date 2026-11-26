#!/bin/zsh
# Build the whole Pages site: the landing page at the root and every cell under /<cell>/.
#   tools/build_pages.sh [outDir]      default _build/site; tests/site-smoke.mjs checks it
set -e
R=${0:A:h}/..
OUT=${1:-$R/_build/site}
rm -rf $OUT; mkdir -p $OUT
for d in $R/cells/*(/); do
        $R/tools/build_site.sh ${d:t} $OUT/${d:t}
done
cp $R/site/index.html $OUT/index.html
touch $OUT/.nojekyll
