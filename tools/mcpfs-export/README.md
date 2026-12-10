# mcpfs-export

Overlay crate for the pinned `openai/mcpfs` clone (see `tools/git-sources.txt`). Upstream mounts MCP servers with FUSE, which is Linux only. This crate reuses the portable `mcpfs-vfs` core and writes the same tree as real files, so it works on Windows and macOS too.

- `mcpfs-export export SERVER_URI OUTDIR -- PROGRAM ARG...` writes the tree (resources, skills, tool scripts, search).
- Tool scripts call `mcpfs-export invoke FILE ...`, which reconnects and runs the tool. Each call restarts the server, so servers that keep state between calls do not fit.

The installers copy this folder into `~/.claude-tools/src/mcpfs/mcpfs-export`, add it to the workspace members and run `cargo install --path mcpfs-export` when Rust is present. `.github/workflows/mcpfs.yml` builds and tests it on Linux, macOS and Windows against the upstream fixture server.
