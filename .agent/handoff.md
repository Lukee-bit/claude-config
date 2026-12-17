# Handoff

<!-- handoff:narrative:begin -->
## Where I stopped
- PR #33 merged (squash 4387d57): fast-anything, rune, mcpfs (via `tools/mcpfs-export` overlay), CLI-Anything hub, 100x, icm-architect, skills `rune-ui` + `mcpfs-export`. mcptoon = 21 servers.
- mcptoon repaired on this PC (uv env deleted, `uv tool install --force mcptoon==0.8.53`); `mcptoon doctor` 27 checks, 0 issues. All new CLIs run; `fast-anything_fast_doctor` works via gateway; `rune_rune_windows` returns a clean "no inspect pipe" error (needs a running rune app, expected).
- Cursor and OpenCode installers re-run with `-NoTools`: Cursor mcp.json written; OpenCode has mcptoon + caveman + gsd and the billion-context plugin. Restart both to load.
- `check` went RED on main and comet: the daily updater wrote a 7-char sha to `tools/cargo-git.txt`, but `windows/check-render.py` needs 40 hex. Fix is PR #34 (`fix/cargo-full-sha`, `bin/update-stack-tools` git_sha full=True, file repinned to fe288ae75df8...). Its `check` passes; it is NOT merged yet.
- install.ps1 now skips mcptoon while it runs and warns if it ends up broken; install.sh only skips an already-present pin.
- Skill folding NOT done: `mcptoon skills resolve` does not rank the new skills 1st/2nd (they are not in the folded catalog index), so they stay always-listed by decision.

## Next steps
1. Merge PR #34, then `gh run list` until `check` is green on main, then `gh workflow run "Update stack tools"` and confirm it stays green and comet syncs (`Sync comet branch`).
2. Fully quit and restart Claude Code, Cursor, OpenCode; run `mcptoon doctor`.
3. Optional: fold new skills only after adding them to the catalog roots and a resolve probe ranks them 1st/2nd (`tools/folded-skills.txt` + `skillOverrides` in `claude/settings.json`).
4. Unmerged local edits: none besides stat-dirty `skills/*` EOL churn (ignore, do not commit).

## Open decisions
- Rune is pinned to upstream HEAD fe288ae; installed binary is f15e6e9. Next install rebuilds it. Recommend letting it.
- obsidian-wiki todo t4 can be marked done after PR #34 merges.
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
