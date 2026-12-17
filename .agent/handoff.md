# Handoff

<!-- handoff:narrative:begin -->
## Where I stopped
- Merged to main: PR #33 (fast-anything, rune, mcpfs via `tools/mcpfs-export`, CLI-Anything hub, 100x, icm-architect, skills `rune-ui` + `mcpfs-export`; mcptoon = 21 servers), #34 (updater writes full 40-char shas for cargo pins), #35 (mcpfs shim fix, updater gated by `windows/check-render.py`, docs). `check`, `mcpfs-export`, `Sync comet branch` and `Update stack tools` were green on main and comet after that.
- Open PR #36 (`docs/source-repos-and-bootstrap`, `check` green, no comet conflicts): README `Source repositories` and `Skill sources` now list every installed tool; new-project section is a table; `bin/index-bootstrap` also builds the jCodeMunch index (its own SessionStart hook only fires on compact|resume|fork). Waiting for the user to squash merge. This handoff refresh rides in the same PR.
- This PC: mcptoon 0.8.53 repaired and healthy (27 checks, 0 issues, 21 servers). All new CLIs run. Installed rune is f15e6e9; the pin is fe288ae, so the next `install.ps1` run rebuilds it.
- First-run policy: agent-handoff, vault-bootstrap, spec-bootstrap, index-bootstrap (codegraph + jCodeMunch) run automatically in Claude Code, Cursor and OpenCode. fast-anything, 100x, rune and Kwipu are deliberately manual (their init writes into the project or runs long); README explains.
- Skill folding not done by decision: `mcptoon skills resolve` does not rank the new skills 1st/2nd, so they stay always-listed.

## Next steps
1. After #36 merges: `gh run list` until `check` is green on main and comet synced, then `gh workflow run "Update stack tools"` and confirm it stays green.
2. Rerun `pwsh ./install-opencode.ps1 -NoTools` (it never finished on this PC) and restart Claude Code, Cursor, OpenCode; run `mcptoon doctor`.
3. Never close harnesses mid-install: `uv tool install --force mcptoon` fails while the gateway runs (install.ps1 now skips it and warns).
4. Optional: fold new skills only after a resolve probe ranks them 1st/2nd (`tools/folded-skills.txt` + `skillOverrides` in `claude/settings.json`).

## Open decisions
- None for the repo. Account-side todos remain in obsidian-wiki (t1 GitKraken/github plugins in claude.ai settings, t2 revoke github-direct token, t3 stale PR #8 note).
<!-- handoff:narrative:end -->

<!-- handoff:auto:begin -->
## Auto status (2026-12-17 18:17)
- branch: `main`
- uncommitted files: 3
- recent commits:
  - 46f28f9 chore(stack): refresh tools and skills from upstream
  - 4387d57 Add fast-anything, rune, mcpfs, CLI-Anything hub, 100x, icm-architect (#33)
  - 4393010 chore(stack): refresh tools and skills from upstream
  - 0ef7b66 chore(stack): refresh tools and skills from upstream
  - d907971 chore(stack): refresh tools and skills from upstream
- OpenSpec active changes: none
- edited last session (no summary): windows\render.py, _raw\2026-11-21-claude-config-audit-gotchas-2.md, .agent\handoff.md
<!-- handoff:auto:end -->
