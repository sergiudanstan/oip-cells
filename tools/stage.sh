#!/bin/zsh
# Assemble one cell into a self-contained OIP project folder (the cell's own files plus the shared OIP parts).
#   tools/stage.sh <cell> [outDir]      default _build/projects/<cell>
# OIP's folder reader does not follow symlinks, so the shared parts are copied in rather than linked. Every check,
# test and build runs on this staged folder; it is also what you open in the OIP desktop app.
set -e
R=${0:A:h}/..
cell=${1:?usage: stage.sh <cell> [outDir]}
[[ -d $R/cells/$cell ]] || { echo "no such cell: $cell" >&2; exit 2; }
out=${2:-$R/_build/projects/$cell}
rm -rf $out; mkdir -p $out
cp -R $R/cells/$cell/. $out/
cp -R $R/shared/parts/. $out/parts/
echo $out
