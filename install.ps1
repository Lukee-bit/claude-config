# Restore this Claude Code stack on Windows 11. Safe to re-run: files it replaces are backed up (*.bak-YYYYMMDD).
# Counterpart of install.sh. The repo's templates stay the single source; windows/render.py maps them to Windows.
#   pwsh ./install.ps1 -DryRun     print what would happen
#   pwsh ./install.ps1             apply
#   pwsh ./install.ps1 -NoTools    config only (skip winget/uv/npm/ollama installs)
#   pwsh ./install.ps1 -Harnesses opencode,cursor   leave Claude Code's own config alone (setup/ passes the harnesses you chose)
# Most people should double-click Install.cmd instead: it installs the prerequisites and asks which harnesses to set up.
# Needs: PowerShell 7, Git for Windows (Git Bash runs the helper scripts and hooks), Node, uv, Python 3.
param([switch]$DryRun, [switch]$NoTools, [string]$Harnesses = 'claude,cursor,opencode')
$SkipClaudeConfig = $Harnesses -notmatch 'claude'
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$Stamp = Get-Date -Format yyyyMMdd
$Home_ = ($HOME -replace '\\', '/')
$Tmp = Join-Path ([IO.Path]::GetTempPath()) "claude-config-render"
New-Item -ItemType Directory -Force $Tmp | Out-Null
$od = @(if ($DryRun) { '--dry-run' })

function Say($m) { Write-Host "`n== $m" }
function Run([scriptblock]$b, $what) { if ($DryRun) { Write-Host "  would: $what" } else { & $b } }
function Place($src, $dst) {
  if ($DryRun) { Write-Host "  would place $src -> $dst"; return }
  New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
  if (Test-Path $dst) { Copy-Item $dst "$dst.bak-$Stamp" -Force }
  (Get-Content $src -Raw) -replace '__HOME__', $Home_ | Set-Content $dst -NoNewline -Encoding utf8
}
function Render($what, $out, [string[]]$extra = @()) { python windows/render.py $what --home $Home_ --bash $Bash --out $out @extra; if ($LASTEXITCODE) { throw "render $what failed" } }
function Sync-Path { $env:Path = ([Environment]::GetEnvironmentVariable('Path', 'Machine'), [Environment]::GetEnvironmentVariable('Path', 'User') | Where-Object { $_ }) -join ';'; foreach ($d in "$HOME/.local/bin", "$HOME/AppData/Roaming/npm") { if ((Test-Path $d) -and ($env:Path -notlike "*$d*")) { $env:Path += ";$d" } } }
# Plain HTTPS download: needs no gh login (a fresh machine has none).
function Fetch($url, $out) { New-Item -ItemType Directory -Force (Split-Path $out) | Out-Null; Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $out }
function Lines($f) { Get-Content $f | Where-Object { $_ -and $_ -notmatch '^\s*#' } }
# Optional steps must not abort the whole install: report and carry on.
function Soft([scriptblock]$b, $what) { if ($DryRun) { Write-Host "  would: $what" } else { try { & $b } catch { Write-Host "  warning: $what failed: $($_.Exception.Message). Re-run to retry." } } }
function Warn-Exit($what) { if (-not $DryRun -and $LASTEXITCODE) { Write-Host "  warning: $what exited with $LASTEXITCODE. Re-run to retry." } }

Say 'Prerequisites'
Sync-Path
foreach ($c in 'git', 'node', 'npm', 'uv', 'python') { if (-not (Get-Command $c -ErrorAction SilentlyContinue)) { throw "missing: $c (install it first; see windows/tools/winget.txt)" } }
python -c "import sys" 2>$null; if ($LASTEXITCODE) { throw "'python' is the Microsoft Store stub, not Python: run  winget install -e --id Python.Python.3.13  and open a new window" }
# Git's root, found three ways (exec-path is <root>/mingw64/libexec/git-core; git.exe is <root>/cmd/git.exe), then the usual install folders.
$gitRoots = @(
  (Split-Path (Split-Path (Split-Path (git --exec-path) -Parent) -Parent) -Parent),
  (Split-Path (Split-Path (Get-Command git).Source -Parent) -Parent),
  'C:/Program Files/Git', (Join-Path $env:LOCALAPPDATA 'Programs/Git'))
$Bash = $gitRoots | ForEach-Object { ($_ -replace '\\', '/') + '/bin/bash.exe' } | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $Bash) { throw 'Git Bash not found (install Git for Windows)' }
Write-Host "  git bash: $Bash"
$HaveClaude = [bool](Get-Command claude -ErrorAction SilentlyContinue)
if (-not $HaveClaude) { Write-Host "  note: 'claude' CLI not found; plugin steps will be skipped" }
$env:UV_LINK_MODE = 'copy'   # hardlinked venv files trip Kwipu's path-security check

if (-not $NoTools) {
  Say 'winget packages'
  # Skip what is present: PowerShell cannot reinstall itself while running in it, and re-running winget on installed packages only adds noise.
  foreach ($p in Lines windows/tools/winget.txt) {
    if ($p -eq 'Microsoft.PowerShell') { continue }
    winget list -e --id $p --accept-source-agreements *> $null; if ($LASTEXITCODE -eq 0) { Write-Host "  present: $p"; continue }
    Run { winget install -e --id $p --accept-source-agreements --accept-package-agreements --silent } "winget install $p"
  }
  Sync-Path
  # The model pull is the slowest step: start it now, keep installing, and wait for it at the end.
  Say 'Ollama (server and model pull start now in the background; the install waits for them at the end)'
  python bin/ollama-setup start @od
  Say 'uv tools (pinned in tools/uv-tools.txt)'
  $uvPin = @{}
  foreach ($l in Lines tools/uv-tools.txt) {
    $parts = $l -split '\s+', 2
    if ($parts.Count -ge 2) { $uvPin[$parts[0]] = ($parts[1] -replace '^v', '') }
  }
  function Uv-Spec([string]$Name) { if ($uvPin.ContainsKey($Name)) { "$Name==$($uvPin[$Name])" } else { $Name } }
  foreach ($t in 'jcodemunch-mcp', 'mcp-obsidian', 'mcptoon', 'obsidian-wiki', 'specify-cli', 'semgrep', 'cli-anything-hub') {
    $spec = Uv-Spec $t
    # A running tool (the mcptoon gateway) locks its own files: reinstalling it mid-session breaks it. Skip when the pin is already there.
    if ($uvPin.ContainsKey($t) -and ((uv tool list 2>$null) -match "^$([regex]::Escape($t)) v$([regex]::Escape($uvPin[$t]))\s*$")) { Write-Host "  present: $spec"; continue }
    # Windows locks the files of a running tool; uv then fails after half-removing it. Skip and say how to finish.
    if ($t -eq 'mcptoon' -and (Get-Process mcptoon -ErrorAction SilentlyContinue)) { Write-Host "  skipped: mcptoon is running. Close Claude Code, Cursor and OpenCode, then re-run to move to $spec."; continue }
    Run { uv tool install --force $spec } "uv tool install $spec"; Warn-Exit "uv tool install $spec"
    if ($t -eq 'mcptoon') {
      mcptoon --version *> $null
      if ($LASTEXITCODE -ne 0) { Write-Host "  warning: mcptoon is broken after the install. Close every harness, then: uv tool install --force $spec" }
    }
  }
  $serena = Uv-Spec serena-agent
  Run { uv tool install --force -p 3.13 $serena } "uv tool install -p 3.13 $serena"; Warn-Exit "uv tool install $serena"
  Sync-Path
  Say 'npm globals (tools/npm-global.txt, with windows/tools/npm-overrides.txt)'
  $ov = @{}; foreach ($l in Lines windows/tools/npm-overrides.txt) { $ov[$l.Substring(0, $l.LastIndexOf('@'))] = $l }
  foreach ($pkg in Lines tools/npm-global.txt) {
    $name = $pkg.Substring(0, $pkg.LastIndexOf('@'))
    if ($name -eq 'npm') { continue }
    $want = if ($ov.ContainsKey($name)) { $ov[$name] } else { $pkg }
    Run { npm install -g $want } "npm install -g $want"; Warn-Exit "npm install -g $want"
  }
  Sync-Path
  Say 'lumen, rtk (single binaries)'
  if (-not (Get-Command lumen -ErrorAction SilentlyContinue)) {
    Soft { Fetch 'https://github.com/ory/lumen/releases/download/v0.0.42/lumen-0.0.42-windows-amd64.exe' "$HOME/.local/bin/lumen.exe" } 'download lumen 0.0.42'
  }
  if (-not (Get-Command rtk -ErrorAction SilentlyContinue)) {
    $rv = ((Lines tools/brew.txt) | Where-Object { $_ -match '^rtk\s+(\S+)' } | ForEach-Object { $Matches[1] } | Select-Object -First 1)
    Soft { $z = Join-Path $Tmp 'rtk.zip'; Fetch "https://github.com/rtk-ai/rtk/releases/download/v$rv/rtk-x86_64-pc-windows-msvc.zip" $z; Expand-Archive $z "$Tmp/rtk" -Force; New-Item -ItemType Directory -Force "$HOME/.local/bin" | Out-Null; Copy-Item (Get-ChildItem "$Tmp/rtk" -Recurse -Filter 'rtk.exe' | Select-Object -First 1).FullName "$HOME/.local/bin/rtk.exe" -Force } "download rtk $rv"
  }
  Sync-Path
}
# GUI-launched apps (Claude Code, Cursor) only see the persistent user PATH, so the tool folders must be on it.
Run {
  $up = [Environment]::GetEnvironmentVariable('Path', 'User'); $changed = $false
  foreach ($d in "$HOME\.local\bin", "$HOME\AppData\Roaming\npm") {
    if ((Test-Path $d) -and (($up -split ';') -notcontains $d)) { $up = $up.TrimEnd(';') + ";$d"; $changed = $true }
  }
  if ($changed) { [Environment]::SetEnvironmentVariable('Path', $up, 'User'); Write-Host '  added tool folders to the user PATH (restart open apps to pick it up)' }
} 'make sure ~/.local/bin and the npm prefix are on the user PATH'

Say 'Claude Code config'
if ($SkipClaudeConfig) { Write-Host '  skipped: Claude Code is not in -Harnesses' }
if (-not $SkipClaudeConfig) {
Place claude/CLAUDE.md "$HOME/.claude/CLAUDE.md"
Place claude/RTK.md "$HOME/.claude/RTK.md"
}
if (-not $DryRun -and -not $SkipClaudeConfig) {
  Render settings "$Tmp/settings.json"
  $dst = "$HOME/.claude/settings.json"
  if (Test-Path $dst) { Copy-Item $dst "$dst.bak-$Stamp" -Force }
  Copy-Item "$Tmp/settings.json" "$dst.tmp" -Force; Move-Item "$dst.tmp" $dst -Force
} else { Write-Host '  would render claude/settings.json -> ~/.claude/settings.json (Caveman hooks come from `caveman setup`)' }
if (-not $SkipClaudeConfig) { foreach ($f in (Get-ChildItem claude/commands, claude/hooks -File)) { Place $f.FullName "$HOME/.claude/$($f.Directory.Name)/$($f.Name)" } }
Run { New-Item -ItemType Directory -Force "$HOME/.claude/skills" | Out-Null; Copy-Item skills/* "$HOME/.claude/skills/" -Recurse -Force } 'copy skills/ -> ~/.claude/skills'

Say 'GSD Core (full install is snapshotted into the mcptoon skill catalog, then trimmed to the core profile)'
Run { npx -y '@opengsd/gsd-core@latest' --claude --global --profile=full } 'npx @opengsd/gsd-core --claude --global --profile=full'
Run {
  $gc = "$HOME/.claude-tools/skill-catalog/gsd"; New-Item -ItemType Directory -Force $gc | Out-Null
  foreach ($d in (Get-ChildItem "$HOME/.claude/skills" -Directory -Filter 'gsd-*')) { Copy-Item $d.FullName "$gc/$($d.Name)" -Recurse -Force }
} 'snapshot ~/.claude/skills/gsd-* -> ~/.claude-tools/skill-catalog/gsd'
Run { npx -y '@opengsd/gsd-core@latest' --claude --global --profile=core } 'npx @opengsd/gsd-core --claude --global --profile=core'

Say 'Helper scripts and mcptoon'
foreach ($f in (Get-ChildItem bin -File)) { Place $f.FullName "$HOME/.claude-tools/bin/$($f.Name)" }
if (-not $DryRun) {
  Render mcptoon "$Tmp/mcptoon.json"
  New-Item -ItemType Directory -Force "$HOME/.mcptoon" | Out-Null
  if (Test-Path "$HOME/.mcptoon/config.json") { Copy-Item "$HOME/.mcptoon/config.json" "$HOME/.mcptoon/config.json.bak-$Stamp" -Force }
  Copy-Item "$Tmp/mcptoon.json" "$HOME/.mcptoon/config.json" -Force
}

Say 'MCP servers in ~/.claude.json (mcptoon, caveman)'
if ($SkipClaudeConfig) { Write-Host '  skipped: Claude Code is not in -Harnesses' }
elseif (-not $DryRun) {
  Render mcpservers "$Tmp/mcps.json"
  python -c "import json,os,sys,shutil,time; p=os.path.expanduser('~/.claude.json'); c=json.load(open(p,encoding='utf-8')) if os.path.exists(p) else {}; os.path.exists(p) and shutil.copy2(p,p+'.bak-'+time.strftime('%Y%m%d')); n=json.load(open(sys.argv[1],encoding='utf-8')); c.setdefault('mcpServers',{}).update(n); json.dump(c,open(p+'.tmp','w',encoding='utf-8'),indent=2); os.replace(p+'.tmp',p); print('  merged:',', '.join(n))" "$Tmp/mcps.json"
}

Say 'External repos (tools/git-sources.txt)'
foreach ($l in Lines tools/git-sources.txt) {
  $name, $url, $rev = $l -split '\s+'
  $dir = if ($name -eq 'Kwipu') { "$HOME/.claude-tools/Kwipu" } else { "$HOME/.claude-tools/src/$name" }
  if (Test-Path $dir) {
    if ($name -in 'lukes-skills', '100x-engineer-skill', 'mcpfs') { Soft { git -C $dir fetch -q origin 2>$null; git -C $dir checkout -q $rev } "update $name @ $rev" } else { Write-Host "  $name present" }
    continue
  }
  Soft { New-Item -ItemType Directory -Force (Split-Path $dir) | Out-Null; git clone $url $dir; git -C $dir checkout $rev } "clone $name @ $rev"
}
# 100x CLI: global npm link to the pinned clone. Never run `100x install`: it writes ~/.agents/skills, ~/.100x and ~/.local/bin.
$x100 = "$HOME/.claude-tools/src/100x-engineer-skill"
if ($DryRun) { Write-Host "  would: npm install -g $x100 (needs Node >= 22)" }
elseif (Test-Path $x100) {
  $nodeMajor = 0; try { $nodeMajor = [int](node -p 'process.versions.node.split(".")[0]') } catch {}
  if ($nodeMajor -ge 22) { Soft { npm install -g $x100 } "npm install -g 100x" } else { Write-Host '  skipped 100x CLI: needs Node >= 22' }
}
Say 'cargo git tools (tools/cargo-git.txt; skipped without Rust)'
if (Get-Command cargo -ErrorAction SilentlyContinue) {
  foreach ($l in Lines tools/cargo-git.txt) {
    $name, $url, $rev, $crate = $l -split '\s+'
    if ($DryRun) { Write-Host "  would: cargo install $name @ $rev"; continue }
    $have = Get-Command $name -ErrorAction SilentlyContinue
    if ($have -and ((& $name --version 2>$null) -match $rev.Substring(0, 12))) { Write-Host "  $name present @ $($rev.Substring(0,12))"; continue }
    Soft { cargo install --git $url --rev $rev $crate --locked } "cargo install $name @ $rev"
  }
  # mcpfs: upstream mounts through FUSE (Linux only); our overlay crate exports the same tree as plain files everywhere.
  $mcpfs = "$HOME/.claude-tools/src/mcpfs"
  if ($DryRun) { Write-Host '  would: build mcpfs-export from tools/mcpfs-export' }
  elseif (Test-Path $mcpfs) {
    Soft {
      if (Test-Path "$mcpfs/mcpfs-export") { Remove-Item -Recurse -Force "$mcpfs/mcpfs-export" }
      Copy-Item -Recurse tools/mcpfs-export "$mcpfs/mcpfs-export"
      $ct = Get-Content "$mcpfs/Cargo.toml" -Raw
      if ($ct -notmatch '"mcpfs-export"') { Set-Content "$mcpfs/Cargo.toml" ($ct -replace 'members = \[', 'members = ["mcpfs-export", ') -NoNewline }
      Push-Location $mcpfs; try { cargo install --path mcpfs-export; if ($LASTEXITCODE -ne 0) { throw 'cargo install failed' } } finally { Pop-Location }
    } 'build mcpfs-export'
  }
} else { Write-Host '  cargo not found: rune and mcpfs skipped (install Rust via https://rustup.rs to enable)' }
if (-not $DryRun) {
  $kw = "$HOME/.claude-tools/Kwipu"
  # The marker file (not the venv's python) says the dependencies finished, so a failed install is retried on re-run.
  $kv = "$kw/.venv"
  if ((Test-Path $kw) -and -not (Test-Path "$kv/.deps-ok")) {
    uv venv $kv --python 3.13 --allow-existing
    if ($LASTEXITCODE -eq 0) { uv pip install --python "$kv/Scripts/python.exe" -r "$kw/requirements.txt" }
    if ($LASTEXITCODE -eq 0) { New-Item -ItemType File "$kv/.deps-ok" -Force | Out-Null } else { Write-Host '  warning: Kwipu dependencies failed to install. Re-run to retry.' }
  }
}

Say 'agent-handoff (Luke''s skills) with the mcptoon, obsidian and codegraph outputs on'
$ah = "$HOME/.claude-tools/src/lukes-skills/plugins/agent-handoff/bin/agent_handoff.py"
if (Test-Path $ah) {
  Place $ah "$HOME/.claude-tools/bin/agent-handoff"
  $ahcfg = Join-Path $Tmp 'agent-handoff.json'
  if (-not $DryRun) {
    New-Item -ItemType Directory -Force $Tmp | Out-Null
    Set-Content $ahcfg -Encoding utf8 -Value @'
{
  "integrations": { "mcptoon": true, "obsidian": true, "codegraph": true },
  "claudeMemoryLink": true,
  "summary": { "enabled": true, "model": "haiku" },
  "backupDir": "~/.claude-tools/backups",
  "obsidian": { "profileSeed": "~/.claude-tools/default-vault/_meta/profile.md" }
}
'@
  }
  Place $ahcfg "$HOME/.config/agent-handoff/config.json"
} elseif ($DryRun) { Write-Host '  would place agent-handoff from lukes-skills' }
elseif (Test-Path "$HOME/.claude-tools/bin/agent-handoff") { Write-Warning 'lukes-skills clone missing: keeping the installed agent-handoff' }
else { Write-Warning 'lukes-skills clone missing: agent-handoff not installed (re-run once the clone works)' }

Say 'vault-bootstrap, ask and modularize (Luke''s skills) with the Local REST API plugin setup on'
$ls = "$HOME/.claude-tools/src/lukes-skills/plugins"
if (Test-Path "$ls/vault-bootstrap/bin/vault_bootstrap.py") {
  Place "$ls/vault-bootstrap/bin/vault_bootstrap.py" "$HOME/.claude-tools/bin/vault-bootstrap"
  Place "$ls/vault-bootstrap/bin/obsidian_trust.py" "$HOME/.claude-tools/bin/obsidian_trust.py"
  $vbcfg = Join-Path $Tmp 'vault-bootstrap.json'
  if (-not $DryRun) {
    New-Item -ItemType Directory -Force $Tmp | Out-Null
    Set-Content $vbcfg -Encoding utf8 -Value @'
{
  "integrations": { "localRestApi": true },
  "localRestApi": { "pluginDir": "~/.claude-tools/obsidian-plugins", "keyFile": "~/.claude-tools/obsidian.env", "trust": true }
}
'@
  }
  Place $vbcfg "$HOME/.config/vault-bootstrap/config.json"
  if (-not $SkipClaudeConfig) { foreach ($t in 'ask', 'modularize') { Place "$ls/$t/commands/$t.md" "$HOME/.claude/commands/$t.md" } }
} elseif ($DryRun) { Write-Host '  would place vault-bootstrap, ask and modularize from lukes-skills' }
elseif (Test-Path "$HOME/.claude-tools/bin/vault-bootstrap") { Write-Warning 'lukes-skills clone missing: keeping the installed vault-bootstrap' }
else { Write-Warning 'lukes-skills clone missing: vault-bootstrap not installed (re-run once the clone works)' }

Say 'Obsidian Local REST API plugin (copied into each vault by bin/vault-bootstrap)'
$pl = "$HOME/.claude-tools/obsidian-plugins/obsidian-local-rest-api"
if (-not (Test-Path "$pl/main.js")) {
  Soft { New-Item -ItemType Directory -Force $pl | Out-Null; foreach ($a in 'main.js', 'manifest.json', 'styles.css') { Fetch "https://github.com/coddingtonbear/obsidian-local-rest-api/releases/latest/download/$a" "$pl/$a" } } 'download obsidian-local-rest-api release assets'
}

Say 'Lightpanda (primary browser; unsigned community Windows port, Comet is the fallback)'
if (-not (Test-Path "$HOME/.local/bin/lightpanda.exe")) {
  Soft { $z = Join-Path $Tmp 'lp.zip'; Fetch 'https://github.com/qidiai/lightpanda-windows-port/releases/download/portable-v0.2.5/lightpanda-portable-windows-x64.zip' $z; Expand-Archive $z "$Tmp/lp" -Force; New-Item -ItemType Directory -Force "$HOME/.local/bin" | Out-Null; Copy-Item (Get-ChildItem "$Tmp/lp" -Recurse -Filter 'lightpanda*.exe' | Select-Object -First 1).FullName "$HOME/.local/bin/lightpanda.exe" -Force } 'download lightpanda portable-v0.2.5'
}

Say 'Plugins (claude/plugins.json)'
if ($HaveClaude) {
  $pj = Get-Content claude/plugins.json -Raw | ConvertFrom-Json
  foreach ($m in $pj.marketplaces.PSObject.Properties) { Run { claude plugin marketplace add $m.Value.repo } "claude plugin marketplace add $($m.Value.repo)" }
  foreach ($p in $pj.enabled) { Run { claude plugin install $p } "claude plugin install $p" }
}

Say 'Skill catalog (mcptoon) and project memory (obsidian-wiki)'
Run {
  $C = "$HOME/.claude-tools/skill-catalog"; New-Item -ItemType Directory -Force "$C/user" | Out-Null
  function Link($link, $target) { if ((Test-Path $target) -and -not (Test-Path $link)) { New-Item -ItemType Junction -Path $link -Target $target | Out-Null } }
  Link "$C/candor" "$HOME/.claude/plugins/marketplaces/candor/plugins/candor/skills"
  $os = "$HOME/.claude/plugins/marketplaces/obsidian-skills"; Link "$C/obsidian-skills" $(if (Test-Path "$os/plugins/obsidian/skills") { "$os/plugins/obsidian/skills" } else { "$os/skills" })
  # uv keeps tools under AppData/Roaming on Windows (XDG-style ~/.local/share when UV_TOOL_DIR or XDG is set).
  $owDir = @("$HOME/AppData/Roaming/uv/tools", "$HOME/.local/share/uv/tools") | ForEach-Object { "$_/obsidian-wiki/Lib/site-packages/obsidian_wiki/_data/skills" } | Where-Object { Test-Path $_ } | Select-Object -First 1
  if ($owDir) { Link "$C/obsidian-wiki" $owDir; foreach ($s in 'llm-wiki', 'wiki-capture', 'wiki-query') { Link "$HOME/.claude/skills/$s" "$owDir/$s" } }
  $root = "$HOME/.local/share/harness-master-controller/skills"
  foreach ($s in (Get-Content tools/folded-skills.txt | Where-Object { $_ })) { if (-not (Test-Path "$root/$s")) { Link "$C/user/$s" "$HOME/.claude/skills/$s" } }
  $roots = @($C); if (Test-Path $root) { $roots = @($root, $C) }
  if (Get-Command mcptoon -ErrorAction SilentlyContinue) { mcptoon skills index @roots }
  if (Get-Command obsidian-wiki -ErrorAction SilentlyContinue) { obsidian-wiki hooks install; obsidian-wiki hooks install --only UserPromptSubmit }
} 'link candor, obsidian-wiki and folded user skills into ~/.claude-tools/skill-catalog, index them, register the obsidian-wiki hooks'

Say 'Services (scheduled tasks, rendered from launchd/*.plist)'
function Register-Service($plist, $listen) {
  $spec = "$HOME/.claude-tools/services/$([IO.Path]::GetFileNameWithoutExtension($plist)).json"
  if ($DryRun) { Write-Host "  would register scheduled task from $plist"; return }
  New-Item -ItemType Directory -Force (Split-Path $spec) | Out-Null
  $x = @(); if ($listen) { $x = @('--listen', $listen) }
  Render service $spec (@('--plist', $plist) + $x)
  $name = (Get-Content $spec -Raw | ConvertFrom-Json).name
  $act = New-ScheduledTaskAction -Execute 'pwsh.exe' -Argument "-NoProfile -WindowStyle Hidden -File `"$PSScriptRoot\windows\run-service.ps1`" -Spec `"$spec`""
  Register-ScheduledTask -TaskName $name -Action $act -Trigger (New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME) -Settings (New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit 0) -Force | Out-Null
  Start-ScheduledTask -TaskName $name
  Write-Host "  registered and started: $name"
}
Register-Service launchd/io.lightpanda.serve.plist ''
# Caveman records the proxy route it wired into each agent; the proxy must listen on exactly that route.
$cmAgents = @('claude', 'opencode') | Where-Object { $Harnesses -match $_ }
if ((Get-Command caveman -ErrorAction SilentlyContinue) -and -not $DryRun -and $cmAgents) {
  caveman setup --yes --agents ($cmAgents -join ',')
  $route = $null
  foreach ($a in $cmAgents) {
    $f = "$HOME/.caveman/integrations/$a.json"
    if (-not $route -and (Test-Path $f)) { $route = (Get-Content $f -Raw | ConvertFrom-Json).operations | ForEach-Object { $_.owned.route } | Where-Object { $_ } | Select-Object -First 1 }
  }
  if ($route) {
    $listen = ([uri]$route).Authority
    Register-Service launchd/com.caveman.proxy.plist $listen
    if (-not $SkipClaudeConfig) {
      # Point Claude Code at the proxy only once it answers; a dead proxy URL would block every request.
      $up = $false; $h, $pt = $listen -split ':'
      foreach ($i in 1..10) {
        $tc = [Net.Sockets.TcpClient]::new()
        try { $tc.Connect($h, [int]$pt); $up = $true } catch { } finally { $tc.Dispose() }
        if ($up) { break }; Start-Sleep 1
      }
      if ($up) {
        python -c "import json,os,sys; p=os.path.expanduser('~/.claude/settings.json'); s=json.load(open(p,encoding='utf-8')); e=s.setdefault('env',{}); e['ANTHROPIC_BASE_URL']=sys.argv[1]; e['_CLAUDE_CODE_ASSUME_FIRST_PARTY_BASE_URL']='1'; json.dump(s,open(p+'.tmp','w',encoding='utf-8'),indent=2); os.replace(p+'.tmp',p)" $route
        caveman doctor claude --fix
      } else { Write-Host "  warning: the caveman proxy is not listening on $listen; Claude Code keeps talking to Anthropic directly. Re-run once it is up." }
    }
  }
} elseif (-not $cmAgents) { Write-Host '  caveman: neither Claude Code nor OpenCode selected, skipped' }
elseif ($DryRun) { Write-Host "  would: caveman setup --yes --agents $($cmAgents -join ',') and register the proxy on the route Caveman records" }
else { Write-Host '  @caveman-ai/cli is missing: re-run the installer once its npm install has succeeded' }

# Billion-context (all harnesses share the mcptoon MCP face). Claude native nests
# through caveman via BILI_CLAUDE_UPSTREAM; OpenCode gets the native plugin.
# Direct user-scope bili MCP is stripped so schemas stay behind mcptoon.
Say 'Billion-context (bili) — Claude nest via caveman; OpenCode native plugin; MCP via mcptoon'
if ($DryRun) {
  Write-Host '  would: bili plugin install claude/opencode (per harness) and strip direct bili MCP from ~/.claude.json'
} elseif (Get-Command bili -ErrorAction SilentlyContinue) {
  if (-not $SkipClaudeConfig) {
    $upstream = $null
    if (Test-Path "$HOME/.claude/settings.json") {
      $upstream = (Get-Content "$HOME/.claude/settings.json" -Raw | ConvertFrom-Json).env.ANTHROPIC_BASE_URL
    }
    if ($upstream -and ($upstream -notmatch '/bili/')) { $env:BILI_CLAUDE_UPSTREAM = $upstream }
    Run { bili plugin install claude } 'bili plugin install claude (upstream=caveman)'
    Remove-Item Env:BILI_CLAUDE_UPSTREAM -ErrorAction SilentlyContinue
  }
  if ($Harnesses -match 'opencode') {
    Run { bili plugin install opencode } 'bili plugin install opencode'
  }
  Run { python "$PSScriptRoot\bin\strip-direct-bili-mcp" } 'strip direct bili MCP (mcptoon owns the face)'
} else {
  Write-Host '  billion-context missing: re-run once its npm install has succeeded'
}

if (-not $NoTools -and -not $env:CLAUDE_CONFIG_DEFER_OLLAMA_WAIT) {   # setup/setup.ps1 waits once at the very end instead
  Say 'Ollama models (waiting for the background pull started earlier)'
  python bin/ollama-setup wait @od
}

if (-not $DryRun) {
  New-Item -ItemType Directory -Force "$HOME/.claude-tools" | Out-Null
  (Get-Location).Path -replace '\\', '/' | Set-Content "$HOME/.claude-tools/config-repo" -Encoding ascii
  (git rev-parse HEAD 2>$null) | Set-Content "$HOME/.claude-tools/.config-rev" -Encoding ascii
}
Say 'Done. Remaining by hand: Comet (debug port via bin/comet-cdp), figcraft app, open Obsidian once per vault, restart Claude Code, run `mcptoon doctor`. See windows/README.md.'

