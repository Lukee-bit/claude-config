# Billion-context is repo-wide via mcptoon

billion-context (`bili`) is pinned in npm-global and folded into mcptoon as server `bili` (`bin/bili-mcp`). Claude Code nests the API path through caveman (`BILI_CLAUDE_UPSTREAM`); OpenCode uses `bili plugin install opencode`; Cursor reaches the same tools through the gateway. Never leave a direct user-scope `bili` MCP entry in `~/.claude.json` — `bin/strip-direct-bili-mcp` removes it after native install.
