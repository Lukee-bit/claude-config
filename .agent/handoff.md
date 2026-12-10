# Handoff

<!-- handoff:narrative:begin -->
## Where I stopped
- billion-context (bili) shipped repo-wide (PR #30 on main, comet synced). Claude: nested bili URL through caveman, `model: opusplan`, `advisorModel: opus`, no direct bili MCP, mcptoon has bili.
- mcptoon venv was once empty after a locked uv reinstall; repaired by installing mcptoon==0.8.41 into the existing venv.
- Repo cleaned 2026-12-10: local reset to origin/main, Orca worktree removed, all merged feature branches deleted. Only `main` and `comet` remain (plus workflow branches if re-created by sync).

## Next steps
1. Fully quit/reopen Claude Code so SessionStart brings up the bili lane on 18787.
2. Optionally refresh Cursor/OpenCode with config-sync so they pick up mcptoon bili / the OpenCode native plugin.
3. `mcptoon doctor` may flag bili until a lane is running; expected offline.
4. Do not commit machine-specific rewrites of `.agent/mcp-servers.json` (absolute Windows paths, `npx.cmd`); it is the portable export.

## Open decisions
- Cursor IDE model traffic stays on the Cursor channel (MCP tools via gateway unless Override Base URL is set by hand).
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
