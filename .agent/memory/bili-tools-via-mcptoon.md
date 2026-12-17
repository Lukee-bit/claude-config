---
name: bili-tools-via-mcptoon
description: bili tools (compress, decompress, search_context, acp_status) are not direct tools; call them through the mcptoon gateway
metadata:
  type: feedback
---

bili is folded behind mcptoon (`mcptoon/config.json` server `bili`, `bin/bili-mcp`), so no plain `compress`, `decompress`, `search_context` or `acp_status` tool exists in a session. Calling `compress` directly fails with "No such tool available: compress".

**Why:** the gateway withholds upstream schemas to save tokens. A session once burned many turns retrying the plain tool.

**How to apply:** load schemas once with `ToolSearch select:mcp__mcptoon__mcptoon_call,mcp__mcptoon__mcptoon_manifest`, then call `mcp__mcptoon__mcptoon_call` with `name: "bili_compress"` and `arguments: {content: "..."}` (same pattern for `bili_decompress`, `bili_search_context`, `bili_acp_status`). Never retry the plain name. Do not register a direct `bili` MCP server to "fix" this: it re-adds the schema cost and `bin/strip-direct-bili-mcp` removes it. Never reinstall a running uv tool (mcptoon) from inside a session; the installers skip a pinned tool that is already present. See [[billion-context-mcptoon]].

**Repair if mcptoon shows `ModuleNotFoundError: No module named 'mcptoon'`:** close every harness, delete `~/AppData/Roaming/uv/tools/mcptoon`, run `uv tool install --force mcptoon==<pin from tools/uv-tools.txt>`, then `mcptoon doctor`, then restart the harness. `install.ps1` now skips mcptoon while it is running and warns if it ends up broken.
