---
name: rune-ui
description: Build, run and debug Rust Rune UI apps with the rune CLI (new, dev hot reload, check pins, doctor, preview, capture, replay, inspect). Use when the user works on a Rune app, asks for Rust hot reload, a .runecap bundle, or to inspect a running Rune app over MCP.
---

# rune-ui

`rune` is installed by the claude-config installer when Rust (cargo) exists, pinned in `tools/cargo-git.txt`.

## Commands
- `rune new <path>`: scaffold an app with pinned dependencies and hot reload.
- `rune dev`: run with guarded hot patching, or watch-and-restart fallback.
- `rune check`: verify Rune git and `[patch.crates-io]` pins, then `cargo check`. Run it first when a build breaks.
- `rune doctor`: toolchain, `dx` 0.7.10, platform libraries, project config.
- `rune preview`: build or verify an offline story preview bundle.
- `rune capture` / `rune replay`: privacy-safe `.runecap` diagnostics; validate a fixture replay plan.
- `rune inspect --socket S mcp`: MCP bridge to a live app.

## Live inspection
Start the app with `--inspect-socket S`. Set `RUNE_INSPECT_SOCKET=S` and the `rune` MCP server (`bin/rune-mcp`, folded into mcptoon) reaches it. Without a live app the server lists its 9 tools and calls fail until the app is up. Default: `\.\pipe\rune-inspect` on Windows, `$TMPDIR/rune-inspect.sock` elsewhere.

## Rules
- Do not edit Rune pins by hand; use `rune check` output.
- Capture bundles may hold app data: do not commit `.runecap` files.
