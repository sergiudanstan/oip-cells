#!/bin/zsh
# Run every headless check of one cell in OIP's own tooling, on the staged project folder.
#   OIP=<checkout at the pinned commit> tools/check_cell.sh <cell>
# Exits non-zero on the first failing check. perturb.sh must see the tests FAIL on mutated PLC programs.
set -eu
R=${0:A:h}/..
cell=${1:?usage: check_cell.sh <cell>}
OIP=${OIP:?set OIP to an Open Industry Project checkout}
P=$($R/tools/stage.sh $cell $R/_build/projects/$cell)
robot=(${P}/parts/*.transfer-robot(/))
(( $#robot == 1 )) || { echo "expected exactly one *.transfer-robot part in $cell" >&2; exit 2; }
cd $OIP
npm run -s check-part -- $robot[1]
npm run -s validate-project -- $P --strict
npm run -s check-st -- $P/plc
npm run -s check-wiring -- $P --strict
npm run -s check-layout -- $P
[[ ! -f $P/tools/check_kin.mjs ]] || node $P/tools/check_kin.mjs
npm run -s test-project -- $P
# the committed one-file scene must be what the cell folder builds today
OIP=$OIP node $P/tools/scene_file.mjs $P/dist/$cell-cell.scene.json
cmp $P/dist/$cell-cell.scene.json $R/cells/$cell/dist/$cell-cell.scene.json || { echo "✗ dist/$cell-cell.scene.json is stale: run tools/stage.sh and tools/scene_file.mjs, commit the result" >&2; exit 1; }
OIP=$OIP zsh $P/tools/perturb.sh
