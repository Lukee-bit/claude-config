---
name: new-tools-install-rules
description: Rules for the six tools added 2026-12-10 (100x, cli-hub, fast-anything, rune, mcpfs-export, icm-architect)
metadata:
  type: project
---

- Never run `100x install`: it writes ~/.agents/skills, ~/.100x and ~/.local/bin. Install the CLI with npm -g from the pinned clone; needs Node 22+. Keep `100x browsers` off (Lightpanda first).
- cli-anything-hub sends PostHog telemetry; `CLI_HUB_NO_ANALYTICS=1` lives in claude/settings.json env.
- rune and mcpfs-export build only when cargo exists. rune is pinned in `tools/cargo-git.txt`; mcpfs is pinned in `tools/git-sources.txt`; the overlay source is `tools/mcpfs-export`.
- Upstream mcpfs is Linux-only (FUSE); the overlay replaces it. Each tool call restarts the MCP server.
- Fold a skill into the catalog (tools/folded-skills.txt + skillOverrides) only after `mcptoon skills resolve` ranks it 1st or 2nd, see [[folded-skills-list]].
- Stack pins refresh through [[stack-tools-auto-update]].
