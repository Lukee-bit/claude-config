# Project memory index

_(one line per memory file: `- [Title](file.md) - hook`)_
- [Never run obsidian-wiki setup](never-run-obsidian-wiki-setup.md) - obsidian-wiki setup reinstalls all 40 skills into ~/.claude and undoes the mcptoon fold
- [Index mcptoon with explicit roots](mcptoon-index-explicit-roots.md) - A bare 'mcptoon skills index' rebuilds from the agent skill folders (347 skills, duplicates)
- [Guarded steps go in a user-run script](guard-pack-blocks-config-edits.md) - guard-pack blocks Bash edits to settings.json, ~/.claude.json, claude plugin/mcp CLI, and any command text containing .env
- [Folded skills list](folded-skills-list.md) - tools/folded-skills.txt names the user skills that are name-only natively and resolved through the mcptoon catalog
- [Stack tools auto-update](stack-tools-auto-update.md) - pins and skills refresh from tools/stack-sources.json via bin/update-stack-tools and the daily workflow

- [Vault scope is claude-config only](vault-scope-claude-config-only.md) - never commit other projects' notes to this public repo; _raw/ _meta/ are gitignored and allowlisted
- [Billion-context is repo-wide via mcptoon](billion-context-mcptoon.md) - bili MCP folded into mcptoon for Claude/Cursor/OpenCode; Claude nests through caveman

- [New tools install rules](new-tools-install-rules.md) - never run `100x install`; cli-hub telemetry off; rune/mcpfs-export are cargo-gated

- [Call bili tools through mcptoon](bili-tools-via-mcptoon.md) - no plain compress tool; use mcptoon_call bili_compress
- [Cargo pins use full sha](updater-cargo-pin-full-sha.md) - cargo-git.txt needs 40-hex; updater passes full=True
