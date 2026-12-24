# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project uses
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.1] - 2026-12-24

### Changed
- Professional landing README with clickable screenshots of all three cells and a test/deployment overview.
- Updated pinned GitHub Actions setup-node to 7.2.0 and upload-pages-artifact to 5.0.1.
- Updated the browser smoke-test dependency playwright-core to 1.66.1.

### Verification
- Each dependency update passed its GitHub OIP cell matrix, browser smoke, security audit and CodeQL checks.
- No robot model, PLC program or physical hardware behavior was changed by this patch.

## [0.1.0] - 2026-11-26

First release of the combined repository. It replaces `delta-cell-oip`, `scara-cell-oip` and `duopod-cell-oip` (each
tagged v0.1.0 and now archived); the `main` history of each is preserved under `cells/<cell>/`.

### Added
- One folder per cell under `cells/`, the OIP built-in parts shared once under `shared/parts/`, and `tools/stage.sh`
  to assemble a cell into an OIP project folder.
- One CI that runs every cell's OIP checks, project tests and PLC mutation check (`tools/check_cell.sh`), plus the
  security audit, CodeQL, OpenSSF Scorecard, a tag-triggered release with build provenance and Dependabot.
- A `Pages` workflow that builds the three cells, smoke-tests them in headless Chrome and deploys them with
  `actions/deploy-pages` to `/delta/`, `/scara/` and `/duopod/`, with an index page. No `gh-pages` branch.

### Changed
- The cells' Pages base path is now `/oip-cells/<cell>/`.
- The README screenshots were recompressed losslessly (pixel-identical, about 10 % smaller).
