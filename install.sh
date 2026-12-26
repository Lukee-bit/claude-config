#!/usr/bin/env bash
# Restore this Claude Code stack on a Mac. Safe to re-run: existing files are backed up (*.bak-YYYYmmdd) before they are replaced.
#   ./install.sh --dry-run    print what would happen
#   ./install.sh              apply
#   ./install.sh --no-tools   config only (skip brew/uv/npm/ollama installs)
#   ./install.sh --harnesses opencode,cursor   leave Claude Code's own config alone (Install.command passes your choice)
# Most people should double-click Install.command instead: it installs the prerequisites and asks which harnesses to set up.
set -euo pipefail
cd "$(dirname "$0")"
[ "$(uname -s)" = Darwin ] || { echo "install.sh supports macOS only (Windows: install.ps1). Linux is not supported."; exit 1; }
DRY=0; TOOLS=1; HARNESSES=claude,cursor,opencode
while [ $# -gt 0 ]; do case "$1" in
  --dry-run) DRY=1;; --no-tools) TOOLS=0;;
  --harnesses) HARNESSES="${2:?--harnesses needs a list}"; shift;; --harnesses=*) HARNESSES="${1#*=}";;
  *) echo "unknown flag $1"; exit 2;; esac; shift; done
case ",$HARNESSES," in *,claude,*) WITH_CLAUDE=1;; *) WITH_CLAUDE=0;; esac
STAMP=$(date +%Y%m%d)
OD=""; [ $DRY -eq 1 ] && OD="--dry-run"
run() { if [ $DRY -eq 1 ]; then echo "  would: $*"; else "$@"; fi; }
say() { printf '\n== %s\n' "$*"; }

BP=/opt/homebrew; command -v brew >/dev/null && BP="$(brew --prefix)"
# Plain HTTPS download: needs no gh login (a fresh Mac has none).
fetch() { curl -fsSL --retry 3 -o "$2" "$1"; }

# Copy a file with __HOME__ replaced by $HOME (and /opt/homebrew by this Mac's Homebrew prefix); back up what it replaces.
place() {
  local src="$1" dst="$2"
  if [ $DRY -eq 1 ]; then echo "  would place $src -> $dst"; return; fi
  mkdir -p "$(dirname "$dst")"
  [ -e "$dst" ] && cp "$dst" "$dst.bak-$STAMP"
  sed -e "s#__HOME__#$HOME#g" -e "s#/opt/homebrew#$BP#g" "$src" > "$dst"
  [ -x "$src" ] && chmod +x "$dst" || true
}

say "Prerequisites"
export PATH="$HOME/.local/bin:$HOME/.caveman/bin:$PATH"
for c in brew uv npm node git python3 curl; do command -v $c >/dev/null || { echo "missing: $c (install it first)"; exit 1; }; done
command -v claude >/dev/null || echo "note: 'claude' CLI not found; plugin steps will be skipped"

if [ $TOOLS -eq 1 ]; then
  say "Homebrew packages"
  run brew install rtk ollama node pnpm gh || echo "  warning: some Homebrew packages failed; re-run to retry"
  # The model pull is the slowest step: start it now, keep installing, and wait for it at the end.
  say "Ollama (server and model pull start now in the background; the install waits for them at the end)"
  python3 ./bin/ollama-setup start $OD || true
  say "uv tools (pinned in tools/uv-tools.txt)"
  uv_spec() { # name -> name==ver from tools/uv-tools.txt (latest pin), else name
    local n="$1" ver
    ver=$(awk -v n="$n" '$1==n { v=$2; sub(/^v/,"",v); print v; exit }' tools/uv-tools.txt)
    if [ -n "$ver" ]; then echo "${n}==${ver}"; else echo "$n"; fi
  }
  # A running tool (the mcptoon gateway) locks its own files: skip a reinstall when the pin is already there.
  for t in jcodemunch-mcp mcp-obsidian mcptoon specify-cli semgrep cli-anything-hub; do
    spec="$(uv_spec "$t")"
    if [ "$spec" != "$t" ] && uv tool list 2>/dev/null | grep -qx "$t v${spec#*==}"; then echo "  present: $spec"; continue; fi
    run uv tool install --force "$spec" || true
  done
  # claude/settings.json hardcodes obsidian-wiki's python3.12 site-packages path in its hooks.
  run uv tool install --force -p 3.12 "$(uv_spec obsidian-wiki)" || true
  run uv tool install --force -p 3.13 "$(uv_spec serena-agent)" || true
  say "npm globals"
  while read -r pkg || [ -n "$pkg" ]; do
    if [ -n "$pkg" ] && [ "${pkg%%@*}" != "npm" ]; then run npm install -g "$pkg" || echo "  warning: npm install -g $pkg failed; re-run to retry"; fi
  done < tools/npm-global.txt
  say "lumen (single binary)"
  if ! command -v lumen >/dev/null; then
    case "$(uname -m)" in arm64) LU=arm64;; *) LU=amd64;; esac
    if [ $DRY -eq 1 ]; then echo "  would download lumen 0.0.42"; else mkdir -p "$HOME/.local/bin" && fetch "https://github.com/ory/lumen/releases/download/v0.0.42/lumen-0.0.42-darwin-$LU" "$HOME/.local/bin/lumen" && chmod +x "$HOME/.local/bin/lumen" && { xattr -d com.apple.quarantine "$HOME/.local/bin/lumen" 2>/dev/null || true; }; fi
  fi
fi

say "Claude Code config"
if [ $WITH_CLAUDE -eq 1 ]; then
place claude/CLAUDE.md "$HOME/.claude/CLAUDE.md"
place claude/RTK.md "$HOME/.claude/RTK.md"
place claude/settings.json "$HOME/.claude/settings.json"
# Caveman owns its hooks (paths differ per Mac and per Homebrew prefix): drop the copied ones; `caveman setup` below writes them natively.
if [ $DRY -eq 0 ]; then python3 - <<'PY'
import json, os
p = os.path.expanduser("~/.claude/settings.json"); s = json.load(open(p))
own = ("caveman-proxy' native-hook", "caveman' shrink-hook", "caveman-blocks")
for ev, groups in list(s.get("hooks", {}).items()):
    for g in groups:
        g["hooks"] = [h for h in g.get("hooks", []) if not any(m in h.get("command", "") for m in own)]
    s["hooks"][ev] = [g for g in groups if g["hooks"]]
    if not s["hooks"][ev]: del s["hooks"][ev]
# Claude Code must keep talking to Anthropic until the caveman proxy is up: the caveman step below sets the proxy URL once it listens.
for k in ("ANTHROPIC_BASE_URL", "_CLAUDE_CODE_ASSUME_FIRST_PARTY_BASE_URL"): s.get("env", {}).pop(k, None)
json.dump(s, open(p + ".tmp", "w"), indent=2); os.replace(p + ".tmp", p)
PY
fi
for f in claude/commands/* claude/hooks/*; do place "$f" "$HOME/.claude/${f#claude/}"; done
else echo "  skipped: Claude Code is not in --harnesses"; fi
if [ $DRY -eq 0 ]; then mkdir -p "$HOME/.claude/skills"; cp -R skills/. "$HOME/.claude/skills/"; else echo "  would copy skills/ -> ~/.claude/skills"; fi

say "GSD Core (full install is snapshotted into the mcptoon skill catalog, then trimmed to the core profile)"
run npx -y @opengsd/gsd-core@latest --claude --global --profile=full || true
if [ $DRY -eq 0 ]; then
  mkdir -p "$HOME/.claude-tools/skill-catalog/gsd"
  for d in "$HOME"/.claude/skills/gsd-*/; do [ -d "$d" ] && { rm -rf "$HOME/.claude-tools/skill-catalog/gsd/$(basename "$d")"; cp -R "$d" "$HOME/.claude-tools/skill-catalog/gsd/$(basename "$d")"; }; done
fi
run npx -y @opengsd/gsd-core@latest --claude --global --profile=core || true

say "Helper scripts and mcptoon"
for f in bin/*; do place "$f" "$HOME/.claude-tools/bin/$(basename "$f")"; done
place mcptoon/config.json "$HOME/.mcptoon/config.json"

say "MCP servers in ~/.claude.json (mcptoon, caveman)"
if [ $WITH_CLAUDE -eq 0 ]; then echo "  skipped: Claude Code is not in --harnesses"
elif [ $DRY -eq 0 ]; then
python3 - <<'PY'
import json, os, shutil, time
home = os.path.expanduser("~")
p = os.path.join(home, ".claude.json")
c = json.load(open(p)) if os.path.exists(p) else {}
if os.path.exists(p): shutil.copy2(p, p + ".bak-" + time.strftime("%Y%m%d"))
new = json.loads(open("claude/mcpServers.json").read().replace("__HOME__", home))
c.setdefault("mcpServers", {}).update(new)
json.dump(c, open(p + ".tmp", "w"), indent=2); os.replace(p + ".tmp", p)
print("  merged:", ", ".join(new))
PY
else echo "  would merge claude/mcpServers.json into ~/.claude.json"; fi

say "Lightpanda (primary browser, Chrome is the fallback)"
if [ $DRY -eq 0 ] && [ ! -x "$HOME/.local/bin/lightpanda" ]; then
  case "$(uname -m)" in arm64) LP=lightpanda-aarch64-macos;; *) LP=lightpanda-x86_64-macos;; esac
  mkdir -p "$HOME/.local/share/lightpanda" "$HOME/.local/bin"
  fetch "https://github.com/lightpanda-io/browser/releases/download/1.0.11/$LP" "$HOME/.local/share/lightpanda/$LP"
  chmod +x "$HOME/.local/share/lightpanda/$LP"; xattr -d com.apple.quarantine "$HOME/.local/share/lightpanda/$LP" 2>/dev/null || true
  ln -sf "$HOME/.local/share/lightpanda/$LP" "$HOME/.local/bin/lightpanda"
else echo "  would install lightpanda 1.0.11 from GitHub releases (or already present)"; fi
say "FigCraft CLI + MCP server (design; the app itself is a manual download from the figcraft releases page)"
if [ $DRY -eq 0 ] && [ ! -x "$HOME/.artcraft/bin/figcraft-cli" ]; then
  FT=$(mktemp -d); mkdir -p "$HOME/.artcraft/bin"
  FU=$(curl -fsSL https://api.github.com/repos/storytold/figcraft/releases/latest | python3 -c "import sys,json;print(next(a['browser_download_url'] for a in json.load(sys.stdin)['assets'] if a['name'].startswith('figcraft-cli-') and a['name'].endswith('macos-universal.zip')))") \
    && fetch "$FU" "$FT/figcraft-cli.zip" \
    && unzip -oq "$FT/figcraft-cli.zip" -d "$FT" \
    && cp "$(find "$FT" -name figcraft-cli -type f | head -1)" "$HOME/.artcraft/bin/figcraft-cli" \
    && chmod 755 "$HOME/.artcraft/bin/figcraft-cli" && xattr -dr com.apple.quarantine "$HOME/.artcraft/bin/figcraft-cli" 2>/dev/null || true
  rm -rf "$FT"
else echo "  would install figcraft-cli (latest release) to ~/.artcraft/bin (or already present)"; fi
place launchd/io.lightpanda.serve.plist "$HOME/Library/LaunchAgents/io.lightpanda.serve.plist"
# bootout first so a re-run reloads instead of failing on "already loaded"
# bootstrap right after bootout can fail with "Input/output error": retry once, then warn instead of aborting the install
load_agent() {
  local pl="$HOME/Library/LaunchAgents/$1.plist" i
  [ $DRY -eq 1 ] && { echo "  would load $1"; return 0; }
  launchctl bootout "gui/$(id -u)/$1" 2>/dev/null || true
  for i in 1 2; do
    if launchctl bootstrap "gui/$(id -u)" "$pl" 2>/dev/null; then echo "  loaded: $1"; return 0; fi
    sleep 2
  done
  echo "  warning: could not load $1; run: launchctl bootstrap gui/$(id -u) \"$pl\""
  return 0
}
load_agent io.lightpanda.serve
D="$HOME/Library/Application Support/Claude/claude_desktop_config.json"
if [ $DRY -eq 0 ] && [ -f "$D" ]; then python3 - "$D" <<'PY'
import json, os, sys
p = sys.argv[1]; d = json.load(open(p))
d.setdefault("mcpServers", {})["lightpanda"] = {"command": os.path.expanduser("~/.local/bin/lightpanda"), "args": ["mcp"]}
json.dump(d, open(p, "w"), indent=2)
PY
else echo "  would add lightpanda to Claude Desktop config"; fi

say "External repos (tools/git-sources.txt)"
while read -r name url rev; do
  [ -z "$name" ] && continue; case "$name" in \#*) continue;; esac
  if [ "$name" = Kwipu ]; then dir="$HOME/.claude-tools/Kwipu"; else dir="$HOME/.claude-tools/src/$name"; fi
  if [ -d "$dir" ]; then
    if [ "$name" = lukes-skills ] || [ "$name" = 100x-engineer-skill ] || [ "$name" = mcpfs ]; then
      if [ $DRY -eq 1 ]; then echo "  would update $name @ $rev"
      else
        git -C "$dir" fetch -q origin 2>/dev/null || echo "  warning: could not fetch $name (offline?), using the local copy"
        git -C "$dir" checkout -q "$rev" || echo "  warning: could not check out $name @ $rev"
      fi
    else echo "  $name present"; fi
    continue
  fi
  if [ $DRY -eq 1 ]; then echo "  would clone $name @ $rev"; continue; fi
  mkdir -p "$(dirname "$dir")"
  if git clone -q "$url" "$dir"; then git -C "$dir" checkout -q "$rev" || echo "  warning: could not check out $name @ $rev"
  else echo "  warning: could not clone $name; re-run to retry"; fi
done < tools/git-sources.txt
# 100x CLI: global npm link to the pinned clone. Never run `100x install`: it writes ~/.agents/skills, ~/.100x and ~/.local/bin.
X100="$HOME/.claude-tools/src/100x-engineer-skill"
if [ $DRY -eq 1 ]; then echo "  would npm install -g $X100 (needs Node >= 22)"
elif [ -d "$X100" ]; then
  if [ "$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0)" -ge 22 ]; then npm install -g "$X100" || echo "  warning: 100x CLI install failed; re-run to retry"
  else echo "  skipped 100x CLI: needs Node >= 22"; fi
fi
say "cargo git tools (tools/cargo-git.txt; skipped without Rust)"
if command -v cargo >/dev/null; then
  while read -r name url rev crate; do
    [ -z "$name" ] && continue; case "$name" in \#*) continue;; esac
    if [ $DRY -eq 1 ]; then echo "  would cargo install $name @ $rev"; continue; fi
    if command -v "$name" >/dev/null && [ "$("$name" --version 2>/dev/null | grep -c "${rev:0:12}")" -gt 0 ]; then echo "  $name present @ ${rev:0:12}"; continue; fi
    cargo install --git "$url" --rev "$rev" "$crate" --locked || echo "  warning: cargo install $name failed; re-run to retry"
  done < tools/cargo-git.txt
  # mcpfs: upstream mounts through FUSE (Linux only); our overlay crate exports the same tree as plain files everywhere.
  MCPFS="$HOME/.claude-tools/src/mcpfs"
  if [ $DRY -eq 1 ]; then echo "  would build mcpfs-export from tools/mcpfs-export"
  elif [ -d "$MCPFS" ]; then
    rm -rf "$MCPFS/mcpfs-export" && mkdir -p "$MCPFS/mcpfs-export" && cp -R tools/mcpfs-export/. "$MCPFS/mcpfs-export/"
    grep -q '"mcpfs-export"' "$MCPFS/Cargo.toml" || sed -i.bak 's/members = \[/members = ["mcpfs-export", /' "$MCPFS/Cargo.toml"
    (cd "$MCPFS" && cargo install --path mcpfs-export) || echo "  warning: mcpfs-export build failed; re-run to retry"
  fi
else echo "  cargo not found: rune and mcpfs skipped (install Rust via https://rustup.rs to enable)"; fi
# The marker file (not the venv's python) says the dependencies finished, so a failed pip install is retried on re-run.
KV="$HOME/.claude-tools/Kwipu/.venv"
if [ $DRY -eq 0 ] && [ -d "$HOME/.claude-tools/Kwipu" ] && [ ! -f "$KV/.deps-ok" ]; then
  if UV_LINK_MODE=copy uv venv "$KV" --python 3.13 --allow-existing && UV_LINK_MODE=copy uv pip install --python "$KV/bin/python" -r "$HOME/.claude-tools/Kwipu/requirements.txt"; then touch "$KV/.deps-ok"
  else echo "  warning: Kwipu dependencies failed to install; re-run to retry"; fi
fi
say "agent-handoff (Luke's skills) with the mcptoon, obsidian and codegraph outputs on"
AH="$HOME/.claude-tools/src/lukes-skills/plugins/agent-handoff/bin/agent_handoff.py"
if [ $DRY -eq 1 ]; then echo "  would place agent-handoff from lukes-skills and write its config"
elif [ -f "$AH" ]; then
  place "$AH" "$HOME/.claude-tools/bin/agent-handoff"; chmod +x "$HOME/.claude-tools/bin/agent-handoff"
  AHCFG="$(mktemp)"
  cat > "$AHCFG" <<'JSON'
{
  "integrations": { "mcptoon": true, "obsidian": true, "codegraph": true },
  "claudeMemoryLink": true,
  "summary": { "enabled": true, "model": "haiku" },
  "backupDir": "~/.claude-tools/backups",
  "obsidian": { "profileSeed": "~/.claude-tools/default-vault/_meta/profile.md" }
}
JSON
  place "$AHCFG" "$HOME/.config/agent-handoff/config.json"; rm -f "$AHCFG"
elif [ -x "$HOME/.claude-tools/bin/agent-handoff" ]; then echo "  warning: lukes-skills clone missing, keeping the installed agent-handoff"
else echo "  warning: lukes-skills clone missing: agent-handoff not installed (re-run once the clone works)"; fi

say "vault-bootstrap, ask and modularize (Luke's skills) with the Local REST API plugin setup on"
LS="$HOME/.claude-tools/src/lukes-skills/plugins"
if [ $DRY -eq 1 ]; then echo "  would place vault-bootstrap, ask and modularize from lukes-skills"
elif [ -f "$LS/vault-bootstrap/bin/vault_bootstrap.py" ]; then
  place "$LS/vault-bootstrap/bin/vault_bootstrap.py" "$HOME/.claude-tools/bin/vault-bootstrap"; chmod +x "$HOME/.claude-tools/bin/vault-bootstrap"
  place "$LS/vault-bootstrap/bin/obsidian_trust.py" "$HOME/.claude-tools/bin/obsidian_trust.py"
  VBCFG="$(mktemp)"
  cat > "$VBCFG" <<'JSON'
{
  "integrations": { "localRestApi": true },
  "localRestApi": { "pluginDir": "~/.claude-tools/obsidian-plugins", "keyFile": "~/.claude-tools/obsidian.env", "trust": true }
}
JSON
  place "$VBCFG" "$HOME/.config/vault-bootstrap/config.json"; rm -f "$VBCFG"
  for t in ask modularize; do place "$LS/$t/commands/$t.md" "$HOME/.claude/commands/$t.md"; done
elif [ -x "$HOME/.claude-tools/bin/vault-bootstrap" ]; then echo "  warning: lukes-skills clone missing, keeping the installed vault-bootstrap"
else echo "  warning: lukes-skills clone missing: vault-bootstrap not installed (re-run once the clone works)"; fi

say "Obsidian Local REST API plugin (copied into each vault by bin/vault-bootstrap)"
PLG="$HOME/.claude-tools/obsidian-plugins/obsidian-local-rest-api"
if [ $DRY -eq 0 ] && [ ! -f "$PLG/main.js" ]; then
  mkdir -p "$PLG"; for a in main.js manifest.json styles.css; do fetch "https://github.com/coddingtonbear/obsidian-local-rest-api/releases/latest/download/$a" "$PLG/$a" || echo "  warning: could not download $a; re-run to retry"; done
else echo "  would download the plugin (or already present)"; fi
say "Plugins"
if command -v claude >/dev/null; then
python3 - <<'PY' | while read -r repo; do run claude plugin marketplace add "$repo" || true; done
import json
for n, s in json.load(open("claude/plugins.json"))["marketplaces"].items(): print(s["repo"])
PY
python3 - <<'PY' | while read -r p; do run claude plugin install "$p" || true; done
import json
print("\n".join(json.load(open("claude/plugins.json"))["enabled"]))
PY
fi

say "Skill catalog (mcptoon) and project memory (obsidian-wiki)"
if [ $DRY -eq 0 ]; then
  C="$HOME/.claude-tools/skill-catalog"; mkdir -p "$C"
  CS="$HOME/.claude/plugins/marketplaces/candor/plugins/candor/skills"; [ -d "$CS" ] && ln -sfn "$CS" "$C/candor"
  OS="$HOME/.claude/plugins/marketplaces/obsidian-skills/plugins/obsidian/skills"; [ -d "$OS" ] || OS="$HOME/.claude/plugins/marketplaces/obsidian-skills/skills"; [ -d "$OS" ] && ln -sfn "$OS" "$C/obsidian-skills"
  mkdir -p "$C/user"; while read -r s; do [ -n "$s" ] && [ -d "$HOME/.claude/skills/$s" ] && [ ! -d "$HOME/.local/share/harness-master-controller/skills/$s" ] && ln -sfn "$HOME/.claude/skills/$s" "$C/user/$s"; done < tools/folded-skills.txt
  OW="$(ls -d "$HOME"/.local/share/uv/tools/obsidian-wiki/lib/python*/site-packages/obsidian_wiki/_data/skills 2>/dev/null | head -1)"
  if [ -n "$OW" ]; then
    ln -sfn "$OW" "$C/obsidian-wiki"
    for s in llm-wiki wiki-capture wiki-query; do ln -sfn "$OW/$s" "$HOME/.claude/skills/$s"; done
  fi
  roots="$C"; [ -d "$HOME/.local/share/harness-master-controller/skills" ] && roots="$HOME/.local/share/harness-master-controller/skills $C"
  command -v mcptoon >/dev/null && { mcptoon skills index $roots || true; }
  if command -v obsidian-wiki >/dev/null; then
    obsidian-wiki hooks install || true; obsidian-wiki hooks install --only UserPromptSubmit || true
  fi
else echo "  would link candor + obsidian-wiki skills into ~/.claude-tools/skill-catalog, index them, register the obsidian-wiki recap/recall hooks"; fi

say "Caveman proxy (launchd)"
# Caveman records the proxy route it wired into each agent; the proxy must listen on exactly that route.
CM=""; [ $WITH_CLAUDE -eq 1 ] && CM="claude"
case ",$HARNESSES," in *,opencode,*) CM="${CM:+$CM,}opencode";; esac
wait_port() { local h="${1%%:*}" p="${1##*:}" i; for i in 1 2 3 4 5 6 7 8 9 10; do nc -z "$h" "$p" 2>/dev/null && return 0; sleep 1; done; return 1; }
if [ -z "$CM" ]; then echo "  caveman: neither Claude Code nor OpenCode selected, skipped"
elif [ $DRY -eq 1 ]; then echo "  would run caveman setup --yes --agents $CM and load the proxy on the route it records"
elif command -v caveman >/dev/null; then
  place launchd/com.caveman.proxy.plist "$HOME/Library/LaunchAgents/com.caveman.proxy.plist"
  caveman setup --yes --agents "$CM" || true
  ROUTE=$(python3 - "$CM" <<'PY'
import json, os, sys
for a in sys.argv[1].split(","):
    f = os.path.expanduser(f"~/.caveman/integrations/{a}.json")
    if os.path.exists(f):
        for op in json.load(open(f)).get("operations", []):
            r = (op.get("owned") or {}).get("route")
            if r: print(r.split("//", 1)[-1].split("/", 1)[0]); raise SystemExit
PY
)
  if [ -n "$ROUTE" ]; then
    PL="$HOME/Library/LaunchAgents/com.caveman.proxy.plist"
    sed -i '' "s#<string>127\.0\.0\.1:[0-9]*</string>#<string>$ROUTE</string>#" "$PL"
    load_agent com.caveman.proxy
    if [ $WITH_CLAUDE -eq 1 ]; then
      # Point Claude Code at the proxy only once it answers; a dead proxy URL would block every request.
      if wait_port "$ROUTE"; then
        python3 - "$ROUTE" <<'PY'
import json, os, sys
p = os.path.expanduser("~/.claude/settings.json"); s = json.load(open(p))
env = s.setdefault("env", {})
env["ANTHROPIC_BASE_URL"] = "http://%s/w/claude" % sys.argv[1]
env["_CLAUDE_CODE_ASSUME_FIRST_PARTY_BASE_URL"] = "1"
json.dump(s, open(p + ".tmp", "w"), indent=2); os.replace(p + ".tmp", p)
PY
        caveman doctor claude --fix || true
      else echo "  warning: the caveman proxy is not listening on $ROUTE; Claude Code keeps talking to Anthropic directly. Re-run once it is up."; fi
    fi
  fi
else echo "  @caveman-ai/cli is missing: re-run the installer once its npm install has succeeded"; fi

say "Billion-context (bili) — Claude nest via caveman; OpenCode native plugin; MCP via mcptoon"
if [ $DRY -eq 1 ]; then
  echo "  would: bili plugin install claude/opencode (per harness) and strip direct bili MCP from ~/.claude.json"
elif command -v bili >/dev/null; then
  if [ $WITH_CLAUDE -eq 1 ]; then
    UPSTREAM=$(python3 - <<'PY'
import json, os
p = os.path.expanduser("~/.claude/settings.json")
if os.path.exists(p):
    u = (json.load(open(p)).get("env") or {}).get("ANTHROPIC_BASE_URL") or ""
    print(u)
PY
)
    if [ -n "$UPSTREAM" ] && [[ "$UPSTREAM" != *"/bili/"* ]]; then
      export BILI_CLAUDE_UPSTREAM="$UPSTREAM"
    fi
    run bili plugin install claude || true
    unset BILI_CLAUDE_UPSTREAM
  fi
  case ",$HARNESSES," in *,opencode,*) run bili plugin install opencode || true;; esac
  run python3 ./bin/strip-direct-bili-mcp || true
else
  echo "  billion-context missing: re-run once its npm install has succeeded"
fi

if [ $TOOLS -eq 1 ] && [ -z "${CLAUDE_CONFIG_DEFER_OLLAMA_WAIT:-}" ]; then   # setup/setup.sh waits once at the very end instead
  say "Ollama models (waiting for the background pull started earlier)"
  python3 ./bin/ollama-setup wait $OD || true
fi

mkdir -p "$HOME/.claude-tools"
if [ $DRY -eq 0 ]; then pwd > "$HOME/.claude-tools/config-repo"; git rev-parse HEAD > "$HOME/.claude-tools/.config-rev" 2>/dev/null || true; fi

say "Done. Remaining by hand: figcraft app, open Obsidian once per vault, restart Claude Code. See README.md."
