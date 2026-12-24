<div align="center">

# OIP Cells

**Three interactive industrial robot cells, with reproducible PLC and browser simulation tests.**

[Live demo gallery](https://sergiudanstan.github.io/oip-cells/) · [Releases](https://github.com/sergiudanstan/oip-cells/releases) · [Contributing](CONTRIBUTING.md) · [Security](SECURITY.md)

</div>

[![CI](https://github.com/sergiudanstan/oip-cells/actions/workflows/ci.yml/badge.svg)](https://github.com/sergiudanstan/oip-cells/actions/workflows/ci.yml)
[![Pages](https://github.com/sergiudanstan/oip-cells/actions/workflows/pages.yml/badge.svg)](https://github.com/sergiudanstan/oip-cells/actions/workflows/pages.yml)
[![CodeQL](https://github.com/sergiudanstan/oip-cells/actions/workflows/codeql.yml/badge.svg)](https://github.com/sergiudanstan/oip-cells/actions/workflows/codeql.yml)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/sergiudanstan/oip-cells/badge)](https://scorecard.dev/viewer/?uri=github.com/sergiudanstan/oip-cells)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Three carton-transfer cells built in [Open Industry Project](https://openindustryproject.org) (OIP), the free browser
simulator with Jolt physics and a built-in IEC 61131-3 PLC. Each cell has its own robot part, ST program and headless
project tests. This repository replaces `delta-cell-oip`, `scara-cell-oip` and `duopod-cell-oip`; their `main` history
is kept under `cells/<cell>/`.

| Cell | Live | What it is |
|---|---|---|
| [`cells/delta`](cells/delta/README.md) | [/oip-cells/delta/](https://sergiudanstan.github.io/oip-cells/delta/) | three-arm delta robot in a portal frame |
| [`cells/scara`](cells/scara/README.md) | [/oip-cells/scara/](https://sergiudanstan.github.io/oip-cells/scara/) | two floor-pedestal SCARA robots sharing an outfeed belt |
| [`cells/duopod`](cells/duopod/README.md) | [/oip-cells/duopod/](https://sergiudanstan.github.io/oip-cells/duopod/) | ceiling-mounted 2-axis parallel robot |

Index page: [sergiudanstan.github.io/oip-cells](https://sergiudanstan.github.io/oip-cells/).

## Cell gallery

| Delta | Dual SCARA | DuoPod |
|:---:|:---:|:---:|
| [![Delta cell](cells/delta/docs/cell.png)](https://sergiudanstan.github.io/oip-cells/delta/) | [![Dual-SCARA cell](cells/scara/docs/cell.png)](https://sergiudanstan.github.io/oip-cells/scara/) | [![DuoPod cell](cells/duopod/docs/cell.png)](https://sergiudanstan.github.io/oip-cells/duopod/) |
| [Open simulation](https://sergiudanstan.github.io/oip-cells/delta/) | [Open simulation](https://sergiudanstan.github.io/oip-cells/scara/) | [Open simulation](https://sergiudanstan.github.io/oip-cells/duopod/) |

## Architecture and verification

```mermaid
flowchart LR
   P["Cell manifest and scene"] --> STAGE["Staged project"]
   PLC["IEC 61131-3 ST"] --> STAGE
   PART["Shared OIP parts and robot models"] --> STAGE
   STAGE --> SIM["OIP simulation"]
   STAGE --> T["Headless project checks"]
   T --> M["PLC mutation tests"]
   SIM --> B["Browser smoke test"]
   B --> WEB["Published cell gallery"]
```

All cells are digital demonstrations. Their simulation results are not a physical robot validation or a safety certification.

## Layout

```
cells/<cell>/     project.json, scene.json, plc/, tests/, parts/<robot>, dist/ (one-file scene), docs/,
                  site/ (auto-load shim), tools/ (robot model, part and scene builders, perturb.sh)
shared/parts/     the OIP built-in parts every cell uses (oip.*) and their licence, kept once
tools/            stage.sh, check_cell.sh, build_site.sh, build_pages.sh   (shared by all cells)
tests/            site-smoke.mjs   (headless Chrome over the built site, every cell)
site/             landing page
```

OIP's folder reader does not follow symlinks, so `tools/stage.sh <cell>` copies a cell and the shared parts into
`_build/projects/<cell>`, a regular OIP project folder. Every check, test and site build runs on that staged folder.

## Run the checks

Needs Node 24, zsh, and an OIP checkout at the pinned commit
[`7ed2b7d`](https://github.com/Open-Industry-Project/Open-Industry-Project/commit/7ed2b7dbf01835365ba3432bbdd84d933a843dde)
(2026-11-19; OIP is an early release and its formats may change).

```sh
git clone https://github.com/Open-Industry-Project/Open-Industry-Project ../oip
git -C ../oip checkout 7ed2b7dbf01835365ba3432bbdd84d933a843dde
(cd ../oip && npm ci --ignore-scripts)
export OIP=$PWD/../oip

zsh tools/check_cell.sh delta     # or scara, duopod
```

`check_cell.sh` runs OIP's `check-part`, `validate-project --strict`, `check-st`, `check-wiring --strict`,
`check-layout`, the cell's `tools/check_kin.mjs` (delta, scara), the project tests (`transfer`, `escapement-interlock`,
`safety`) and the cell's `tools/perturb.sh`, which exits 0 only if the tests FAIL on mutated PLC programs.

The page smoke test needs Google Chrome (`PW_CHANNEL=chromium` for Playwright's own Chromium):

```sh
npm ci --ignore-scripts
zsh tools/build_pages.sh _build/site      # landing page + OIP editor with each cell
node tests/site-smoke.mjs _build/site     # every cell must load, run and pick a carton
```

## CI and deployment

- **CI** (`ci.yml`): `OIP checks and tests (<cell>)` for each cell, and a `security audit` job (`pip-audit` on the
  hash-pinned toolchain, `npm audit`, `zizmor` on the workflows).
- **Pages** (`pages.yml`): builds the OIP editor once per cell, runs the smoke test on the combined site and, on `main`,
  publishes it with `actions/deploy-pages`. There is no `gh-pages` branch.
- **CodeQL**, **OpenSSF Scorecard**, **release** (tag-triggered, with build provenance) and Dependabot, as in the
  other public repositories.

See [CONTRIBUTING.md](CONTRIBUTING.md), [SECURITY.md](SECURITY.md) and [CHANGELOG.md](CHANGELOG.md).

## Licences and disclaimer

MIT, see [LICENSE](LICENSE). `shared/parts/oip.*` are copies of OIP built-in parts, MIT © Automation Standard LLC and
Contributors ([`shared/parts/LICENSE-OIP`](shared/parts/LICENSE-OIP)). The robots and frames are our own procedural
models of generic machines; no vendor model or CAD is used. Nothing here is physically validated, and the project is
not affiliated with any robot maker or with Open Industry Project.
