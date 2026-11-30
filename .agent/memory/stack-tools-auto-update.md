# Stack tools auto-update

- `tools/stack-sources.json` maps every pin and vendored skill to its upstream.
- `bin/update-stack-tools` refreshes npm/uv/brew/git/npx pins, binary release tags in the installers, and `skills/` from those upstreams. Local-only: `astryx`, `google-maps-scraper`, `orca-cli`, `orca-computer-use`, `orchestration`.
- `.github/workflows/update-stack-tools.yml` runs daily (and when the map/script changes), commits to `main` with `COMET_SYNC_KEY`; `sync-comet` merges into `comet`.
- Installers install uv tools as `name==ver` from `tools/uv-tools.txt`. Do not float uv/npm at install time.
