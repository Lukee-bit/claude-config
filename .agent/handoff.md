# Handoff

<!-- handoff:narrative:begin -->
## Where I stopped
- PR #33 (branch `feat/add-agent-tools`, awaiting user merge) adds fast-anything, rune, mcpfs (via `tools/mcpfs-export` overlay), CLI-Anything hub, 100x, icm-architect. mcptoon now 21 servers. comet merge-tree check: no conflicts.
- Installer ran on this PC: new CLIs present (rune, fast-anything, cli-hub, 100x, mcpfs-export). Ollama models ready.
- BROKEN on this machine: `uv tool install mcptoon==0.8.50` failed mid-run (running gateway locked the uv tools/mcptoon/Scripts dir), leaving mcptoon without its package. Installers now skip a pinned uv tool already present (in PR).
- Not done: folding new skills into the mcptoon catalog (`tools/folded-skills.txt` + `skillOverrides`), because it needs a working `mcptoon skills resolve` probe; Cursor/OpenCode installers not re-run; mcpfs.yml not yet run in CI.

## Next steps
1. Close Claude Code/Cursor/OpenCode, run `uv tool install --force mcptoon==0.8.50`, then `mcptoon doctor` (expect 21 servers, 0 issues).
2. Merge PR #33; watch `check`, `mcpfs`, `sync-comet`, `update-stack-tools` runs; then `gh workflow run "Update stack tools"`.
3. Run `mcptoon skills resolve "<query>" --k 4` for 100x, icm-architect, fast-anything, cli-hub-meta-skill, rune-ui; add only skills ranking 1st/2nd to `tools/folded-skills.txt` and `skillOverrides` in `claude/settings.json`.
4. Re-run the Cursor and OpenCode installers (`setup/setup.ps1`) so they pick up the 21-server config.

## Open decisions
- Fold the new skills (saves tokens) or leave them always-listed: recommend folding after the probe.
- `bin/check-vault-notes` + pre-commit hook were skipped as redundant with the `check.yml` allowlist guard.
<!-- handoff:narrative:end -->

<!-- handoff:auto:begin -->
## Auto status (2026-12-10 05:36)
- branch: `feat/add-agent-tools`
- uncommitted files: 67
- recent commits:
  - 026067c Add fast-anything, rune, mcpfs, CLI-Anything hub, 100x and icm-architect
  - 2452f13 chore(stack): refresh tools and skills from upstream
  - 4834a28 Harden installers, updater and CI; keep other projects out of this public repo (#32)
  - 5c3e4bf chore(stack): refresh tools and skills from upstream
  - ae7bc2a chore(stack): refresh tools and skills from upstream
- OpenSpec active changes: none
- edited last session (no summary): windows\render.py, _raw\2026-11-21-claude-config-audit-gotchas-2.md, .agent\handoff.md
<!-- handoff:auto:end -->
