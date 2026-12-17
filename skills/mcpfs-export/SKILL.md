---
name: mcpfs-export
description: Turn an MCP server into a plain file tree (resources, tools as scripts, skills, search) that shell tools can read, on Windows, macOS or Linux without FUSE. Use when the user wants to browse or script an MCP server's tools and resources with ls, cat and bash instead of loading its schemas.
---

# mcpfs-export

Overlay on `openai/mcpfs`: upstream mounts through FUSE (Linux only); `mcpfs-export` reuses its portable VFS and writes real files instead. Built by the installer when cargo exists (`tools/mcpfs-export/`).

## Use
```
mcpfs-export export OUTDIR <mcpfs mount args>     # e.g. stdio:// OUTDIR -- python server.py
bash OUTDIR/search --tools 'keyword'               # find tools
cat OUTDIR/resources/<...>                         # read resources
bash OUTDIR/tools/<name> --arg value               # call a tool, prints JSON
```
`OUTDIR/.mcpfs-export.json` is the manifest.

## Limits
- Every tool call restarts the server: stateful servers do not fit.
- Unreadable resources are skipped with a warning.
- Export to a fresh directory; never into a repo you commit.
