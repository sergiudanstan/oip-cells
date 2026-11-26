# Contributing

Contributions are welcome. This is a single-maintainer project, so please open an issue
before starting anything substantial.

**Security problems do not belong in issues.** Follow [SECURITY.md](SECURITY.md).

## Branches, pull requests and releases

- `main` is the only long-lived branch and is protected: changes land through a pull
  request with the required checks green, commits on `main` are signed, and force-pushes
  are refused. Pull requests are squash-merged; GitHub deletes the branch on merge.
- Branch names: `<type>/<topic>` (`feat/`, `fix/`, `docs/`, `chore/`, `release/`);
  agents use `agent/<name>/<topic>`.
- The version lives in one place, `version` in the root `package.json`. A release is a pull request that bumps it and moves
  `[Unreleased]` in [CHANGELOG.md](CHANGELOG.md) to a dated version. After it merges, a signed `vX.Y.Z` tag on that
  commit triggers `release.yml`, which refuses to run if the tag, `package.json` and the changelog disagree. Tags are
  never moved or deleted.

## Running it locally

Each cell is an OIP project folder once staged with the shared parts, and its checks run in OIP's own headless tooling.
Use the pinned commit (`7ed2b7d`, see the README), or set `OIP=` to another checkout:

```bash
git clone https://github.com/Open-Industry-Project/Open-Industry-Project ../oip
git -C ../oip checkout 7ed2b7dbf01835365ba3432bbdd84d933a843dde
(cd ../oip && npm ci --ignore-scripts)

export OIP=$PWD/../oip
for c in delta scara duopod; do zsh tools/check_cell.sh $c; done   # checks, project tests, mutation check
```

The page smoke test needs Google Chrome (`PW_CHANNEL=chromium` for Playwright's own Chromium):

```bash
npm ci --ignore-scripts
zsh tools/build_pages.sh _build/site
node tests/site-smoke.mjs _build/site
```

A change to a cell's `plc/program.st`, a part or the scene must keep every project test passing, and that cell's
`tools/perturb.sh` must still fail on its mutants. `shared/parts/` is used by all cells, so a change there needs all
three to pass.
