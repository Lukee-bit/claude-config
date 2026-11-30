# Handoff

<!-- handoff:narrative:begin -->
## Where I stopped
- Integrated billion-context (bili) repo-wide: npm pin, mcptoon fold (`bin/bili-mcp`), Claude nest via caveman, OpenCode native plugin, Cursor via mcptoon. Claude defaults: `model: opusplan`, `advisorModel: opus`.
- Branch `feat/billion-context` ready to ship (PR → main → comet sync).

## Next steps
1. Merge PR; run `config-sync apply --harnesses claude` (or full apply) on this machine and restart Claude Code.
2. Optionally refresh Cursor/OpenCode the same way so they pick up the new mcptoon `bili` server.
3. Verify: `mcptoon doctor`; Claude settings show bili-wrapped `ANTHROPIC_BASE_URL`; no direct `mcpServers.bili` in `~/.claude.json`.

## Open decisions
- Cursor IDE model traffic is not auto-nested through bili (subscription channel); only MCP tools via gateway unless Override Base URL is set by hand.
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
