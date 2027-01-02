# Changelog

## 2026-12-22 One branch: `main`
- `main` is now the only branch and Chrome the only fallback browser. The second branch, its sync workflow and every reference to them are removed.
- Action: a clone on any other branch must run `git switch main`, then `config-sync apply`. Machines already on `main`: none.

## 2026-12-18 Every tool listed, jCodeMunch indexes new workspaces
- `bin/index-bootstrap` now also builds the jCodeMunch index (`jcodemunch-mcp index --no-ai-summaries`, incremental). Its own SessionStart hook only fires on compact, resume and fork, so a new workspace stayed unindexed until an agent asked. Claude Code, Cursor and OpenCode all call this script.
- README: `Source repositories` and `Skill sources` now list every tool the repo installs (fast-anything, CLI-Anything hub, 100x, icm-architect, rune, mcpfs and mcpfs-export, lightpanda-windows-port, ScanCode, agent-desktop, agent-device, Expo skills, react-native-best-practices, karpathy-guidelines). `What happens in a new project` is now a table that also says which tools are deliberately not auto-initialized and why.

## 2026-12-17 mcpfs-export on Windows, updater gated by the static check
- `mcpfs-export` now resolves a bare program name through PATH and PATHEXT, so `-- fast-anything mcp` works against npm `.cmd` shims on Windows. `mcpfs.yml` tests it with a demo shim on all three OSes.
- `update-stack-tools` writes full 40-char shas for cargo git pins (the 7-char one turned `check` red on main).
- The daily updater workflow now runs `windows/check-render.py`, `bash -n install.sh` and `py_compile` before it commits, so a bad pin never lands on main.
- README and `windows/README.md` list fast-anything, cli-hub, 100x, rune, mcpfs-export and icm-architect, with the Windows gotchas.

## 2026-12-10 Six new tools: fast-anything, rune, mcpfs, CLI-Anything hub, 100x, icm-architect
- MCP servers behind mcptoon: 19 to 21 (`fast-anything`, `rune` via `bin/rune-mcp`). The gateway keeps schemas out of context.
- Installed from pins: `@el4cteo/fast-anything` (npm), `cli-anything-hub` (uv; `CLI_HUB_NO_ANALYTICS=1` set in Claude env), `100x` CLI (npm from a pinned clone, needs Node 22+; the installer never runs `100x install`), `rune` (cargo, `tools/cargo-git.txt`, only if Rust is present).
- mcpfs: upstream mounts via FUSE (Linux only), so `tools/mcpfs-export` exports the same tree as real files on Windows and macOS. Built only if cargo exists; `.github/workflows/mcpfs.yml` tests it on all three OSes.
- Skills vendored from upstream: 100x (13), cli-hub-meta-skill, fast-anything, icm-architect. Local: `rune-ui`, `mcpfs-export`.
- `update-stack-tools` also pins cargo git sources.

## 2026-12-10 Installer hardening, background Ollama pull, daily updater that survives upstream failures
- Claude Code no longer ships a baked-in `ANTHROPIC_BASE_URL`. The installers set it only after the caveman proxy answers its port, so a failed proxy cannot block every request.
- Ollama: the server and model pull start first in the background (`bin/ollama-setup`) and the installer waits for them at the end; nothing aborts if Ollama is slow or missing.
- macOS: no fatal abort on launchctl, git, npm or download errors; semgrep installed; obsidian-wiki pinned to Python 3.12 (matches its hook paths); Kwipu dependency retry; figcraft unzip fixed; `bili-mcp`, `strip-direct-bili-mcp` and `Update.command` executable. Linux exits early with a clear message (macOS and Windows only).
- Windows: Git Bash found from git's own location (per-user installs too); optional downloads and the lukes-skills clone warn instead of aborting; one failed step no longer skips the Cursor and OpenCode installs; home folders with spaces work; `~/.local/bin` and the npm prefix go on the user PATH; `~/.claude.json` is backed up and written atomically.
- `update-stack-tools`: one failed upstream lookup keeps that pin and the rest still update (exit 3, run turns red after committing). Only real version changes are reported. `.agent/mcp-servers.json` follows the npx pins.
- CI `check` now parses every shell, Python and PowerShell script and JSON config, runs a Windows render check, and fails on any tracked `_raw/` or `_meta/` file that is not allowlisted (this repo is public).
- Action: re-run the installer (`config-sync apply` or `Install.cmd` / `Install.command`).

## 2026-11-30 Billion-context (all harnesses) + Claude opusplan/advisor
- Added [billion-context](https://github.com/ranxianglei/billion-context) (`bili` @0.1.218) to `tools/npm-global.txt` / `tools/stack-sources.json`.
- MCP face folded into mcptoon (`bili` via `bin/bili-mcp`); installers strip any direct `~/.claude.json` entry so schemas stay behind the gateway. Shared by Claude Code, Cursor, and OpenCode.
- Claude Code: marketplace plugin enabled; installer runs `BILI_CLAUDE_UPSTREAM=<caveman> bili plugin install claude` so traffic is Claude → bili → caveman → API. Default model `opusplan`, `advisorModel: opus`.
- OpenCode: `bili plugin install opencode` from base and `install-opencode.*` (native plugin owns compression; no direct mcp.bili).
- Cursor: bili tools reachable through mcptoon (same gateway). Optional Override Base URL nesting is documented in upstream bili docs, not forced here.
- Action: re-run the installer (`config-sync apply` or `Install.cmd` / `Install.command`), then restart each harness. For Claude Code specifically: `config-sync apply --harnesses claude`.

Newest first. `config-sync` shows these lines to Claude when the repo moves ahead of what is installed; `/config-update` applies them.
Each entry says what changed and whether anything needs doing beyond the re-run installer (`config-sync apply` does the re-run).

## 2027-01-02 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli 0.7.36 -> 0.7.37; npm @el4cteo/fast-anything 4.5.0 -> 4.5.1; git 100x-engineer-skill 9b1c8be -> a8d0e5f; release lightpanda-macos -> 1.0.12
- Skills synced: 5 (design, design-system, ui-styling, agent-device, fast-anything)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2027-01-01 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm agent-device 0.22.21 -> 0.22.23; npm context-mode 2.2.25 -> 2.2.26; npm @el4cteo/fast-anything 4.0.1 -> 4.5.0
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-31 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npx @upstash/context7-mcp -> 4.9.22
- Skills synced: 1 (fast-anything)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-30 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: git 100x-engineer-skill 34b7ad3 -> 9b1c8be
- Skills synced: 14 (wiki-query, 100x, 100x-adhd, 100x-bakeoff, 100x-continue, 100x-grind, 100x-judge, 100x-mockup, 100x-overnight, 100x-report, 100x-setup, 100x-solo…)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-29 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @fission-ai/openspec 2.4.2 -> 2.5.0; uv mcptoon 0.8.61 -> 0.8.65; git Kwipu 4fe6a1f -> cfbd235; npx @upstash/context7-mcp -> 4.9.21
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-28 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm agent-device 0.22.16 -> 0.22.21; uv jcodemunch-mcp 1.108.571 -> 1.108.572; uv mcptoon 0.8.58 -> 0.8.61; uv obsidian-wiki 2026.12.5 -> 2026.12.6
- Skills synced: 5 (ui-ux-pro-max, mcptoon, llm-wiki, wiki-capture, wiki-query)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-27 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm agent-device 0.22.15 -> 0.22.16; uv jcodemunch-mcp 1.108.567 -> 1.108.571; brew ollama 0.40.25 -> 0.40.26; brew pnpm 12.30.1 -> 12.31.0; git 100x-engineer-skill 37ee2d6 -> 34b7ad3
- Skills synced: 4 (ui-styling, unslop, agent-device, 100x)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-26 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli 0.7.35 -> 0.7.36; npm agent-device 0.22.14 -> 0.22.15; npm context-mode 2.2.24 -> 2.2.25; uv jcodemunch-mcp 1.108.562 -> 1.108.567; uv mcptoon 0.8.57 -> 0.8.58; git 100x-engineer-skill 07480ef -> 37ee2d6; release lightpanda-macos -> 1.0.11
- Skills synced: 2 (design, ui-ux-pro-max)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-25 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli 0.7.34 -> 0.7.35; npm agent-device 0.22.12 -> 0.22.14; npm @el4cteo/fast-anything 3.5.0 -> 4.0.1; git 100x-engineer-skill dee4cc9 -> 07480ef; npx @upstash/context7-mcp -> 4.9.20
- Skills synced: 15 (design, ui-ux-pro-max, 100x, 100x-adhd, 100x-bakeoff, 100x-continue, 100x-grind, 100x-judge, 100x-mockup, 100x-overnight, 100x-report, 100x-setup…)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-24 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli 0.7.33 -> 0.7.34; npm agent-device 0.22.10 -> 0.22.12; npm @el4cteo/fast-anything 3.2.0 -> 3.5.0; uv jcodemunch-mcp 1.108.561 -> 1.108.562; git Kwipu e5af01f -> 4fe6a1f; git 100x-engineer-skill 2740a3c -> dee4cc9
- Skills synced: 3 (design, ui-ux-pro-max, fast-anything)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-23 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: git 100x-engineer-skill 9e4dcf8 -> 2740a3c
- Skills synced: 14 (ui-ux-pro-max, 100x, 100x-adhd, 100x-bakeoff, 100x-continue, 100x-grind, 100x-judge, 100x-mockup, 100x-overnight, 100x-report, 100x-setup, 100x-solo…)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-23 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli 0.7.32 -> 0.7.33; npm agent-device 0.22.9 -> 0.22.10; npm context-mode 2.2.23 -> 2.2.24; uv jcodemunch-mcp 1.108.560 -> 1.108.561; git Kwipu 953aba1 -> e5af01f; npx @upstash/context7-mcp -> 4.9.19
- Skills synced: 2 (design-system, llm-wiki)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-22 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli 0.7.31 -> 0.7.32; npm @fission-ai/openspec 2.4.1 -> 2.4.2; npm agent-device 0.22.8 -> 0.22.9; git 100x-engineer-skill da712c6 -> 9e4dcf8; npx @upstash/context7-mcp -> 4.9.17
- Skills synced: 16 (design, design-system, ui-ux-pro-max, 100x, 100x-adhd, 100x-bakeoff, 100x-continue, 100x-grind, 100x-judge, 100x-mockup, 100x-overnight, 100x-report…)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-21 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli 0.7.30 -> 0.7.31; npm agent-device 0.22.7 -> 0.22.8; npm context-mode 2.2.22 -> 2.2.23; npm @el4cteo/fast-anything 3.1.1 -> 3.2.0; uv jcodemunch-mcp 1.108.559 -> 1.108.560; uv mcptoon 0.8.54 -> 0.8.57
- Skills synced: 3 (design, design-system, ui-ux-pro-max)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-20 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli 0.7.29 -> 0.7.30; npm @el4cteo/fast-anything 3.1.0 -> 3.1.1; uv jcodemunch-mcp 1.108.558 -> 1.108.559; uv mcptoon 0.8.53 -> 0.8.54; brew ollama 0.40.24 -> 0.40.25
- Skills synced: 4 (brand, design-system, ui-styling, agent-device)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-19 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli 0.7.28 -> 0.7.29; npm agent-device 0.22.6 -> 0.22.7; npm context-mode 2.2.21 -> 2.2.22; npm @el4cteo/fast-anything 3.0.0 -> 3.1.0; brew ollama 0.40.23 -> 0.40.24; brew pnpm 12.29.0 -> 12.30.1; git 100x-engineer-skill b0a2278 -> da712c6; npx @upstash/context7-mcp -> 4.9.15
- Skills synced: 16 (brand, design-system, unslop, 100x, 100x-adhd, 100x-bakeoff, 100x-continue, 100x-grind, 100x-judge, 100x-mockup, 100x-overnight, 100x-report…)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-18 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: uv jcodemunch-mcp 1.108.557 -> 1.108.558; brew node 26.15.0 -> 26.15.1; release lightpanda-macos -> 1.0.10
- Skills synced: 1 (design)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-17 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npx @playwright/mcp -> 0.0.88
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-17 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-17 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli 0.7.27 -> 0.7.28; npm agent-device 0.22.5 -> 0.22.6; npm @el4cteo/fast-anything 1.8.1 -> 3.0.0; uv jcodemunch-mcp 1.108.554 -> 1.108.557; uv semgrep 1.189.0 -> 1.190.0; git 100x-engineer-skill 56e6b1f -> b0a2278; npx @upstash/context7-mcp -> 4.9.14; npx @playwright/mcp -> 0.0.87; npx chrome-devtools-mcp -> 1.17.0
- Skills synced: 3 (100x, 100x-setup, fast-anything)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-17 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli 0.7.26 -> 0.7.27; uv jcodemunch-mcp 1.108.546 -> 1.108.554; brew gh 2.107.0 -> 2.108.0; brew ollama 0.40.22 -> 0.40.23; npx @upstash/context7-mcp -> 4.9.14
- Skills synced: 2 (brand, ui-ux-pro-max)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-16 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm agent-device 0.22.4 -> 0.22.5; npm context-mode 2.2.20 -> 2.2.21; uv jcodemunch-mcp 1.108.544 -> 1.108.546; brew rtk 1.3.0 -> 1.4.0; npx @upstash/context7-mcp -> 4.9.13
- Skills synced: 3 (ui-ux-pro-max, agent-desktop, agent-device)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-16 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli 0.7.25 -> 0.7.26; uv jcodemunch-mcp 1.108.541 -> 1.108.544; uv mcptoon 0.8.52 -> 0.8.53; uv specify-cli 1.5.0 -> 1.5.1; git Kwipu 9fee13a -> 953aba1; npx @upstash/context7-mcp -> 4.9.11
- Skills synced: 2 (design, ui-ux-pro-max)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-15 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli 0.7.24 -> 0.7.25; npm context-mode 2.2.19 -> 2.2.20; uv jcodemunch-mcp 1.108.538 -> 1.108.541; release lightpanda-macos -> 1.0.9
- Skills synced: 2 (ui-ux-pro-max, llm-wiki)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-13 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli 0.7.23 -> 0.7.24; npm context-mode 2.2.17 -> 2.2.19; uv jcodemunch-mcp 1.108.536 -> 1.108.538; brew ollama 0.40.21 -> 0.40.22
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-12 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @fission-ai/openspec 2.4.0 -> 2.4.1; npm agent-device 0.22.1 -> 0.22.4; npm context-mode 2.2.14 -> 2.2.17; uv mcptoon 0.8.51 -> 0.8.52
- Skills synced: 5 (brand, ui-ux-pro-max, mcptoon, agent-desktop, agent-device)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-11 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli 0.7.22 -> 0.7.23; npm @fission-ai/openspec 2.3.0 -> 2.4.0; npm agent-device 0.22.0 -> 0.22.1; npm context-mode 2.2.12 -> 2.2.14; uv obsidian-wiki 2026.12.4 -> 2026.12.5; brew gh 2.106.1 -> 2.107.0; brew pnpm 12.28.0 -> 12.29.0; npx @playwright/mcp -> 0.0.87; release lightpanda-macos -> 1.0.8
- Skills synced: 5 (composition-patterns, react-best-practices, react-native-skills, react-view-transitions, vercel-optimize)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-10 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm agent-device 0.21.48 -> 0.22.0; npm context-mode 2.2.11 -> 2.2.12; uv jcodemunch-mcp 1.108.535 -> 1.108.536; uv mcptoon 0.8.49 -> 0.8.51; npx @upstash/context7-mcp -> 4.9.9
- Skills synced: 2 (ui-ux-pro-max, agent-device)
- Skipped (upstream lookup failed, old pin kept): git lukes-skills: HTTP Error 503: Service Unavailable
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-10 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm agent-desktop 1.4.0 -> 1.4.1; uv mcptoon 0.8.48 -> 0.8.49; uv semgrep 1.188.0 -> 1.189.0; uv specify-cli 1.4.9 -> 1.5.0; npx @upstash/context7-mcp -> 4.9.8; npx @playwright/mcp -> 0.0.86; npx chrome-devtools-mcp -> 1.16.0
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-09 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli@0.7.22; npm @bilalba/fig-mcp@1.1.5; npm @caveman-ai/cli@5.1.0; npm @colbymchenry/codegraph@1.6.7; npm @fission-ai/openspec@2.3.0; npm agent-desktop@1.4.0; npm agent-device@0.21.48; npm billion-context@0.1.219; npm context-mode@2.2.11; npm npm@12.2.3; npm ui-ux-pro-max-cli@2.15.0; uv jcodemunch-mcp v1.108.535; uv mcp-obsidian v0.2.3; uv mcptoon v0.8.48; uv obsidian-wiki v2026.12.4; uv scancode-toolkit v33.0.0; uv semgrep v1.188.0; uv serena-agent v2.1.0; uv specify-cli v1.4.9; brew gh 2.106.1…
- Skills synced: 5 (design-system, ui-ux-pro-max, mcptoon, agent-desktop, agent-device)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-08 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli@0.7.20; npm @bilalba/fig-mcp@1.1.5; npm @caveman-ai/cli@5.1.0; npm @colbymchenry/codegraph@1.6.7; npm @fission-ai/openspec@2.3.0; npm agent-desktop@1.4.0; npm agent-device@0.21.47; npm billion-context@0.1.219; npm context-mode@2.2.11; npm npm@12.2.3; npm ui-ux-pro-max-cli@2.15.0; uv jcodemunch-mcp v1.108.533; uv mcp-obsidian v0.2.3; uv mcptoon v0.8.45; uv obsidian-wiki v2026.12.4; uv scancode-toolkit v33.0.0; uv semgrep v1.188.0; uv serena-agent v2.1.0; uv specify-cli v1.4.9; brew gh 2.106.1…
- Skills synced: 7 (design-system, ui-styling, ui-ux-pro-max, shadcn, agent-desktop, llm-wiki, wiki-capture)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-06 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli@0.7.19; npm @bilalba/fig-mcp@1.1.5; npm @caveman-ai/cli@5.1.0; npm @colbymchenry/codegraph@1.6.7; npm @fission-ai/openspec@2.3.0; npm agent-desktop@1.4.0; npm agent-device@0.21.46; npm billion-context@0.1.219; npm context-mode@2.2.7; npm npm@12.2.3; npm ui-ux-pro-max-cli@2.15.0; uv jcodemunch-mcp v1.108.532; uv mcp-obsidian v0.2.3; uv mcptoon v0.8.45; uv obsidian-wiki v2026.12.2; uv scancode-toolkit v33.0.0; uv semgrep v1.188.0; uv serena-agent v2.1.0; uv specify-cli v1.4.8; brew gh 2.106.1…
- Skills synced: 1 (ui-ux-pro-max)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-05 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli@0.7.19; npm @bilalba/fig-mcp@1.1.5; npm @caveman-ai/cli@5.1.0; npm @colbymchenry/codegraph@1.6.7; npm @fission-ai/openspec@2.3.0; npm agent-desktop@1.4.0; npm agent-device@0.21.46; npm billion-context@0.1.218; npm context-mode@2.2.7; npm npm@12.2.3; npm ui-ux-pro-max-cli@2.15.0; uv jcodemunch-mcp v1.108.529; uv mcp-obsidian v0.2.3; uv mcptoon v0.8.44; uv obsidian-wiki v2026.12.1; uv scancode-toolkit v33.0.0; uv semgrep v1.188.0; uv serena-agent v2.1.0; uv specify-cli v1.4.8; brew gh 2.106.1…
- Skills synced: 4 (ui-ux-pro-max, unslop, agent-desktop, llm-wiki)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-04 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli@0.7.18; npm @bilalba/fig-mcp@1.1.5; npm @caveman-ai/cli@5.1.0; npm @colbymchenry/codegraph@1.6.7; npm @fission-ai/openspec@2.3.0; npm agent-desktop@1.4.0; npm agent-device@0.21.46; npm billion-context@0.1.218; npm context-mode@2.2.7; npm npm@12.2.3; npm ui-ux-pro-max-cli@2.15.0; uv jcodemunch-mcp v1.108.528; uv mcp-obsidian v0.2.3; uv mcptoon v0.8.44; uv obsidian-wiki v2026.12.1; uv scancode-toolkit v33.0.0; uv semgrep v1.188.0; uv serena-agent v2.1.0; uv specify-cli v1.4.7; brew gh 2.106.1…
- Skills synced: 3 (ui-ux-pro-max, shadcn, wiki-capture)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-03 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli@0.7.17; npm @bilalba/fig-mcp@1.1.5; npm @caveman-ai/cli@5.1.0; npm @colbymchenry/codegraph@1.6.7; npm @fission-ai/openspec@2.3.0; npm agent-desktop@1.4.0; npm agent-device@0.21.46; npm billion-context@0.1.218; npm context-mode@2.2.4; npm npm@12.2.3; npm ui-ux-pro-max-cli@2.15.0; uv jcodemunch-mcp v1.108.524; uv mcp-obsidian v0.2.3; uv mcptoon v0.8.44; uv obsidian-wiki v2026.11.9; uv scancode-toolkit v33.0.0; uv semgrep v1.188.0; uv serena-agent v2.1.0; uv specify-cli v1.4.7; brew gh 2.106.0…
- Skills synced: 2 (ui-ux-pro-max, agent-desktop)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-12-02 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli@0.7.17; npm @bilalba/fig-mcp@1.1.5; npm @caveman-ai/cli@5.1.0; npm @colbymchenry/codegraph@1.6.7; npm @fission-ai/openspec@2.2.0; npm agent-desktop@1.4.0; npm agent-device@0.21.46; npm billion-context@0.1.218; npm context-mode@2.2.4; npm npm@12.2.3; npm ui-ux-pro-max-cli@2.15.0; uv jcodemunch-mcp v1.108.520; uv mcp-obsidian v0.2.3; uv mcptoon v0.8.42; uv obsidian-wiki v2026.11.9; uv scancode-toolkit v33.0.0; uv semgrep v1.187.0; uv serena-agent v2.1.0; uv specify-cli v1.4.6; brew gh 2.106.0…
- Skills synced: 3 (design-system, ui-ux-pro-max, agent-desktop)
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-11-30 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli@0.7.17; npm @bilalba/fig-mcp@1.1.5; npm @caveman-ai/cli@5.1.0; npm @colbymchenry/codegraph@1.6.7; npm @fission-ai/openspec@2.2.0; npm agent-desktop@1.3.1; npm agent-device@0.21.45; npm billion-context@0.1.218; npm context-mode@2.2.4; npm npm@12.2.3; npm ui-ux-pro-max-cli@2.15.0; uv jcodemunch-mcp v1.108.513; uv mcp-obsidian v0.2.3; uv mcptoon v0.8.41; uv obsidian-wiki v2026.11.9; uv scancode-toolkit v32.5.0; uv semgrep v1.187.0; uv serena-agent v2.1.0; uv specify-cli v1.4.5; brew gh 2.106.0…
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-11-30 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli@0.7.17; npm @bilalba/fig-mcp@1.1.5; npm @caveman-ai/cli@5.1.0; npm @colbymchenry/codegraph@1.6.6; npm @fission-ai/openspec@2.2.0; npm agent-desktop@1.3.1; npm agent-device@0.21.44; npm billion-context@0.1.218; npm context-mode@2.2.4; npm npm@12.2.3; npm ui-ux-pro-max-cli@2.15.0; uv jcodemunch-mcp v1.108.510; uv mcp-obsidian v0.2.3; uv mcptoon v0.8.41; uv obsidian-wiki v2026.11.9; uv scancode-toolkit v32.5.0; uv semgrep v1.187.0; uv serena-agent v2.1.0; uv specify-cli v1.4.5; brew gh 2.106.0…
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-11-30 Seamless update for existing installs
- `config-sync apply` (alias `update`) now pulls the recorded clone, refreshes pinned tools, and re-runs setup for the harnesses this machine uses (saved in `~/.claude-tools/harnesses`). Options: `--no-tools`, `--harnesses cursor,opencode`.
- Double-click `Update.cmd` / `Update.command`, or re-run `Install.cmd` / `Install.command` / `setup.ps1 -Update -Yes` — existing checkouts pull first, then refresh.
- Action: `config-sync apply`, or double-click Update. Restart each harness afterward. Skip Claude with `config-sync apply --harnesses cursor,opencode` when Claude Code is busy.

## 2026-11-30 Stack tools refreshed from upstream
- Pins and vendored skills updated by `bin/update-stack-tools` from `tools/stack-sources.json`.
- Version bumps: npm @astryxdesign/cli@0.7.17; npm @bilalba/fig-mcp@1.1.5; npm @caveman-ai/cli@5.1.0; npm @colbymchenry/codegraph@1.6.6; npm @fission-ai/openspec@2.2.0; npm agent-desktop@1.3.1; npm agent-device@0.21.44; npm context-mode@2.2.4; npm npm@12.2.3; npm ui-ux-pro-max-cli@2.15.0; uv jcodemunch-mcp v1.108.510; uv mcp-obsidian v0.2.3; uv mcptoon v0.8.41; uv obsidian-wiki v2026.11.9; uv scancode-toolkit v32.5.0; uv semgrep v1.187.0; uv serena-agent v2.1.0; uv specify-cli v1.4.5; brew gh 2.106.0; brew node 26.13.1…
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`.

## 2026-11-30 Stack tools track upstream automatically
- Added `tools/stack-sources.json` (upstream map for every pin and vendored skill) and `bin/update-stack-tools` (refreshes npm/uv/brew/git/npx pins, binary release tags, and `skills/` from each source repo). `.github/workflows/update-stack-tools.yml` runs daily and on changes to that map, commits to `main` with the ruleset-bypass deploy key.
- Installers now install uv tools at the versions pinned in `tools/uv-tools.txt` (`name==ver`), matching how npm globals are pinned.
- One-shot refresh applied: Caveman CLI 5.1.0, OpenSpec 2.2.0, context-mode 2.2.4, mcptoon 0.8.41, jCodeMunch 1.108.510, Lightpanda 1.0.6, Context7/Playwright/Chrome DevTools MCP bumps, and vendored skills synced from their upstreams (Orca stubs, astryx, google-maps-scraper left local).
- Action: re-run the installer (`config-sync apply`), or `Install.cmd` / `Install.command`. On an existing Caveman install, re-run `caveman setup` after the CLI bump so the proxy matches 5.x.


## 2026-11-21 vault-bootstrap, /ask and /modularize move to Luke's skills
- `vault-bootstrap` (now Python, plus `obsidian_trust.py` beside it), `/ask` and `/modularize` come from https://github.com/Lukee-bit/lukes-skills at the pinned commit in `tools/git-sources.txt`. Same install path (`~/.claude-tools/bin/vault-bootstrap`); `~/.config/vault-bootstrap/config.json` turns the Local REST API plugin setup on, so the vault files are unchanged. `/ask` and `/modularize` lose the named code-search tools (wording is generic). `bin/vault-bootstrap`, `bin/obsidian-trust-vault.py` and the repo copies of the two commands are removed. The OpenCode adapter still lives here; it now runs `vault-bootstrap` with Python.
- Action: re-run the installer (`config-sync apply`). On Windows the Claude SessionStart hook now runs it with `python`.

## 2026-11-21 agent-handoff moves to Luke's skills
- `agent-handoff` is now its own tool, in https://github.com/Lukee-bit/lukes-skills (a Claude Code plugin, an Agent Skill and a command). The installers clone it at the pinned commit in `tools/git-sources.txt`, install it to the same path (`~/.claude-tools/bin/agent-handoff`) and write `~/.config/agent-handoff/config.json` with the mcptoon, obsidian and codegraph outputs on, so its output is unchanged. `bin/agent-handoff` is removed from this repo.
- Action: re-run the installer (`config-sync apply`).
## 2026-11-21 Docs: Luke's claude-config
- The project is now named Luke's claude-config. The README opens with what the project is and why (one double-click install, three harnesses from one source, token savings, repo-resident memory, guardrails, auto-update) and its numbers are corrected (18 MCP servers, 280 tools). Headings of the Windows, Cursor and OpenCode READMEs follow. The repository URL, folder name and install paths are unchanged.
- Action: none.
## 2026-11-21 One-click installer
- `Install.cmd` (Windows) and `Install.command` (macOS) detect the OS and which of Claude Code, Cursor and OpenCode are installed, install missing prerequisites and (on request) missing harnesses, run the installers for the harnesses you pick and verify the result. `setup/setup.ps1` / `setup/setup.sh` hold the logic and take `-All -Yes` / `--all --yes` for agents. A ZIP download becomes a git checkout of the branch in `.config-branch`.
- Installers no longer need `gh login` (plain HTTPS downloads), install rtk (Windows), lumen, Kwipu, the Obsidian REST plugin and Caveman's proxy service on both OSes, take `-Harnesses` / `--harnesses`, reload the OpenCode service and approve mcptoon in the Cursor CLI.
- Action: none. Re-run `Install.cmd` / `Install.command` to pick this up; `config-sync apply` works too.
## 2026-11-21 Windows: mcptoon scope, obsidian-skills catalog link
- `windows/render.py` writes the user-scope `mcptoon` entry as `mcptoon serve`, the same endpoint as the repo's project-scope MCP file, so Claude no longer warns "defined in multiple scopes". The installers link the `obsidian-skills` catalog from its new upstream path `plugins/obsidian/skills` (old path still works).
- Action: re-run `pwsh ./install.ps1`, or set `mcpServers.mcptoon` in `~/.claude.json` to `{"command":"mcptoon","args":["serve"]}`. Then `mcptoon skills index ~/.local/share/harness-master-controller/skills ~/.claude-tools/skill-catalog`.
## 2026-11-21 Windows: JDK dropped; Cursor and OpenCode get GSD core
- `windows/tools/winget.txt` no longer lists Temurin 21 (only Agent-Fusion used it, and Agent-Fusion is gone). `install-cursor.*` and `install-opencode.*` now install GSD in the `core` profile, matching Claude, so the full GSD set is not duplicated next to `~/.claude/skills`.
- Action: `winget uninstall -e --id EclipseAdoptium.Temurin.21.JDK` if you installed it for Agent-Fusion; re-run `install-cursor` and `install-opencode`.

## 2026-11-21 Project memory, context and notes are in the repo
- Committed for harness handoff: `.agent/` (handoff, memory, MCP server list), the Obsidian vault files (`AGENTS.md`, `CLAUDE.md`, `Home.md`, `Notes.md`, `index.md`, `hot.md`, `_meta/`, `_raw/`, `.obsidian/` config), `.specify/`, `openspec/`, `.serena/project.yml`, `.mcp.json` and the project `.claude/` commands and skills. A fork's agent starts at `.agent/handoff.md`.
- Still ignored: `.env`, `.obsidian/plugins/` (API key), `.codegraph/` (rebuild with `codegraph init -y`), `.claude/settings.local.json`, `.serena/project.local.yml`, caches. `.agent/mcp-servers.json` uses `$HOME` in paths.
- Action: none. In a new clone, import the server list with `mcptoon import --file .agent/mcp-servers.json --write` and fix paths.

## 2026-11-17 Standard Chrome fallback
- The fallback browser (when Lightpanda cannot do the job) is now Chrome through `playwright-fallback` and `chrome-devtools-fallback`: stock Playwright MCP and Chrome DevTools MCP, each launching its own Chrome with its own profile. Needs only Chrome installed.
- Action: re-run `./install.sh`, and update `~/.claude/CLAUDE.md` browser policy from `claude/CLAUDE.md`. Restart Claude Code.

## 2026-11-17 OpenPencil replaced by FigCraft
- Removed the `open-pencil` gateway server, its skill and the `@open-pencil/*` npm packages. Design work goes through `figcraft` (CLI + MCP, updated to 0.18.1) and the existing `fig-mcp` / `fig-parser` for Figma `.fig` files. `install.sh` now fetches `figcraft-cli` into `~/.artcraft/bin`.
- Action: `mcptoon remove open-pencil`; `npm uninstall -g @open-pencil/cli @open-pencil/mcp`; delete `~/.claude/skills/open-pencil`; drop `open-pencil` from `skillOverrides` in your Claude settings.

## 2026-11-16 Final fold: lightpanda, task skills, obsidian-skills; tool roles
- Lightpanda is reached only through mcptoon (the direct MCP entry is gone from `~/.claude.json`, `claude/mcpServers.json` and the OpenCode render). The 36 task-specific user skills in `tools/folded-skills.txt` are `name-only` in `skillOverrides` and indexed from `~/.claude-tools/skill-catalog/user`. The `obsidian-skills` plugin is disabled (its skills are in the catalog).
- `CLAUDE.md` now carries a tool-role map and the real `mcptoon_call {name, arguments}` form; README has a tool-roles table.
- Action: `./install.sh`, then disable `obsidian@obsidian-skills`, remove `mcpServers.lightpanda` from `~/.claude.json` and copy the `skillOverrides` block from `claude/settings.json` if your settings are not managed by the installer; restart Claude Code. Never run `obsidian-wiki setup` or a bare `mcptoon skills index`.

## 2026-11-16 Skills folded into the mcptoon catalog, project memory switched on
- GSD runs in the `core` profile (8 skills); the full set is snapshotted to `~/.claude-tools/skill-catalog/gsd`. The Candor and obsidian-wiki plugins are disabled (`install.sh` no longer installs them); their skills are indexed from `~/.claude-tools/skill-catalog/{candor,obsidian-wiki}`. `wiki-capture`, `wiki-query` and `llm-wiki` are symlinked into `~/.claude/skills`. Agents find the rest with `mcptoon skills resolve`.
- obsidian-wiki `SessionStart` recap and `UserPromptSubmit` recall hooks are registered next to the existing `Stop` capture. `CLAUDE.md` has a new block telling agents to use Serena, codegraph or jCodeMunch for code relationships and to keep per-project memory (handoff, `obsidian-wiki memory`, `wiki-capture`).
- Removed the context-mode v1 `cache-heal` hook and its data dir.
- Action: `./install.sh` (re-runs the GSD profile, relinks the catalog, registers the hooks). A machine that has Candor or obsidian-wiki enabled: disable both plugins with `claude plugin disable`, then restart Claude Code. Roll GSD back with `npx @opengsd/gsd-core@latest --claude --global --profile=full`.

## 2026-11-16 Stack trimmed
- Removed: free-search, github-direct, the `github` plugin, GitKraken, claude-guardrails, wcag-accessibility, rea, bla, craft-anything, skillspector, reverse-api-engineer, egm, cli-anything, sessionbridge (and `/migrate-session`), Agent-Fusion (and `openjdk@21`). OpenSpec and spec-kit stay.
- mcptoon footer is off (`mcptoon config set footer off`); the jCodeMunch block in `CLAUDE.md` now uses the real `mcptoon_call` path (`route` takes `task`; `index_folder` needs `allow_state_change`).
- Action on a machine that has these: uninstall the plugins (`claude-guardrails`, `egm`, `cli-anything`, `sessionbridge`) and their marketplaces, `npm uninstall -g rea-agents bla-agents`, `uv tool uninstall skillspector reverse-api-engineer`, delete the matching skills and `~/.claude-tools/{agent-fusion,craft-anything,src/Agent-Fusion}`, the per-project `.agent/fusion/` folders, remove their entries from `~/.mcptoon/config.json` and `~/.claude.json`, then `./install.sh` and `mcptoon doctor`.

## 2026-11-15 Cursor / Cursor Code port
- New `cursor/` (`mcp.json` gateway template, `rules/claude-config.mdc`, `render.py`, Windows `wrap-claude-sh-hooks.py`), `install-cursor.sh` (macOS) and `install-cursor.ps1` (Windows 11). Wires Cursor IDE + Cursor Code CLI to the same mcptoon gateway and `~/.claude/skills` from the base install. On Windows, wraps Claude `.sh` hooks that Cursor also loads so Open-with dialogs stop.
- Action: run the base installer for your OS once (if not installed), then `./install-cursor.sh` or `pwsh ./install-cursor.ps1`, fully quit and restart Cursor / Cursor Code. Verify with `mcptoon doctor` and MCP list showing `mcptoon` — details in `cursor/README.md`.

## 2026-11-15 OpenCode V2 port
- New `opencode/` (global `AGENTS.md`, five commands, the `claude-config.js` bridge plugin, `render.py`), `install-opencode.sh` (macOS) and `install-opencode.ps1` (Windows 11): the same templates rendered for OpenCode V2. `~/.claude` is untouched; GSD/RTK/Caveman are wired by their own OpenCode installers.
- Action: run the base installer for your OS once (if not installed), then `./install-opencode.sh` or `pwsh ./install-opencode.ps1` and restart OpenCode. Verify with `opencode mcp list` (caveman, gsd, lightpanda, mcptoon) — details and gotchas in `opencode/README.md`.

## 2026-11-16 more tools
- Added plugins `frontend-design`, `playwright`; skills for agent-desktop, agent-device, Expo and React Native, Orca, google-maps-scraper and karpathy-guidelines; npm `agent-desktop`, `agent-device`.
- Action: re-run the installer.

## 2026-11-15 config-sync: startup hook removed
- The SessionStart `config-sync check` hook is gone; updates are on demand via `/config-update` or `config-sync status`.
- Action: delete the `config-sync check` SessionStart entry from your Claude Code settings if you already have it.

## 2026-11-15 config-sync: update detection
- New `bin/config-sync` and a SessionStart hook. Claude is told when newer commits exist and offers `/config-update`.
- Action: none beyond `./install.sh` (macOS) or `pwsh ./install.ps1` once, so the hook and `config-sync` exist.

## 2026-11-15 Windows 11 port
- `install.ps1`, `windows/`, `bin/_platform.sh` and OS-gated branches in `bin/*`. macOS code paths are unchanged.
- Re-run `./install.sh` on macOS so `bin/_platform.sh` sits next to the scripts that now source it.
- Shared source-build pins: `tools/git-sources.txt`.
- Large Kwipu vaults: build once outside MCP with `python ~/.claude-tools/bin/kwipu-build.py <vault>`.
