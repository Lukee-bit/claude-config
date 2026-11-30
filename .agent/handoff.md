# Handoff

<!-- handoff:narrative:begin -->
## Where I stopped
- Stack tools now auto-refresh from upstream: `tools/stack-sources.json`, `bin/update-stack-tools`, and `.github/workflows/update-stack-tools.yml` (daily commit to `main` via `COMET_SYNC_KEY`; `sync-comet` merges into `comet`). Pins and vendored skills were refreshed on branch `Lukee-bit/update-stack-tools-from`.
- `main` is the shared config; `comet` is main plus personal/Comet-only settings (Comet fallback browser, `"model": "opusplan"` in `claude/settings.json`).
- Project memory, context and notes stay committed for harness handoff. Excluded on purpose: `.env`, `.obsidian/plugins/`, `.codegraph/`, `.claude/settings.local.json`, `.serena/project.local.yml`, caches and `.agent/.buffer/`.

## Next steps
1. Merge the stack-tools PR into `main` (comet follows via sync-comet).
2. Fresh clone: read this file, then `.agent/memory/MEMORY.md`, then `AGENTS.md`.
3. `.agent/mcp-servers.json` lists MCP servers; import with `mcptoon import --file .agent/mcp-servers.json --write` and fix paths (`$HOME`).
4. Rebuild the code index with `codegraph init -y`. Re-create `.env` (`OBSIDIAN_VAULT_PATH`) locally.
5. After pull: `config-sync apply` (or re-run installer); for Caveman 5.x run `caveman setup` so the proxy matches.

## Open decisions
- The ruleset requires a status check named `check` that no workflow produces; PRs need an admin bypass merge. Add a `check` job or drop the requirement.
- `mcptoon select` ranks weakly; the CLAUDE.md role map covers it.
<!-- handoff:narrative:end -->

<!-- handoff:auto:begin -->
## Auto status (2026-11-21 21:37)
- branch: `feat/lukes-skills-tools`
- uncommitted files: 18
- recent commits:
  - 7f8f986 agent-handoff now comes from Luke's skills (#22)
  - 6cea39d Docs: rebrand to Luke's claude-config and refresh the README (#21)
  - 811700e One-click installer (Install.cmd / Install.command) + install fixes (#20)
  - 5764073 Windows: match user mcptoon entry to project scope; link obsidian-skills from new upstream path (#19)
  - c88e4fa install.ps1: fix regex that wrote config-repo (invalid '\' pattern aborted the final step) (#18)
- OpenSpec active changes: none
<!-- handoff:auto:end -->
