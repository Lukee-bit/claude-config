---
description: Update this machine to the latest claude-config (reads CHANGELOG, applies tools + harnesses, verifies)
---
Bring this machine up to date with its Luke's claude-config repo.

1. Run `~/.claude-tools/bin/config-sync status`. If it says up to date, stop and say so.
2. Show the user the pending CHANGELOG lines and wait for their OK. Anything marked as manual or destructive needs an explicit yes.
3. Run `~/.claude-tools/bin/config-sync apply` (pulls the recorded clone, refreshes pinned tools, re-runs setup for the harnesses this machine uses, keeps `*.bak-*` backups). Equivalents: double-click `Update.cmd` / `Update.command`, or re-run `Install.cmd` / `Install.command`.
   - Skip packages only when the user asks: `config-sync apply --no-tools`.
   - Limit harnesses when needed: `config-sync apply --harnesses cursor,opencode` (does not touch Claude Code).
4. Do every manual action the CHANGELOG entries list (for example restarting a server or re-running a tool's own setup such as `caveman setup`). Do not guess: if an entry is unclear, ask.
5. Verify: `mcptoon doctor` (all servers OK) and anything the entries name. Report what changed, what you verified, and what still needs the user.

Never edit the repo's templates as part of an update; report problems instead.
