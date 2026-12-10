# Handoff

<!-- handoff:narrative:begin -->
## Where I stopped
- 2026-12-10: repo reset to main and cleaned (only `main` and `comet` branches). `comet` was rewritten as one commit on top of main to remove an unrelated project's note that had been published there; no other branch or PR ref ever contained it.
- Branch `fix/install-hardening` (one PR): installer/updater/CI hardening from a full audit. No dead proxy URL in the settings template, no fatal abort points, background Ollama pull with a final wait (`bin/ollama-setup`), Windows spaced-home and Git Bash fixes, updater survives upstream failures (exit 3), CI parses all scripts and guards `_raw/`/`_meta/`.
- Vault scope rule: only claude-config notes may live in this public repo (`.agent/memory/vault-scope-claude-config-only.md`). The global obsidian-wiki vault now points outside any repo; a gitignored `.env` here (not yet written, see below) sets it back for claude-config sessions.
- billion-context (bili) shipped repo-wide earlier (PR #30); mcptoon venv was once repaired with mcptoon==0.8.41.

## Next steps
1. Review and approve the PR (the main ruleset needs owner approval); after merge confirm Sync comet branch and check pass on both branches. (comet's xport.py already got its lost SKILL_SKIP definition back.)
2. Run `gh workflow run "Update stack tools"` once to confirm the new action versions and exit-3 handling.
3. Create the repo-local `.env` (guard-pack blocks the agent): `OBSIDIAN_VAULT_PATH="C:\Users\User\projects\claude-config"`.
4. Ask GitHub Support to purge cached views of the rewritten comet history (old commits stay reachable by URL until GitHub's GC; the SHAs are in the maintainer's notes, not in this repo).
5. Fully quit/reopen Claude Code; `mcptoon doctor` may flag bili until its lane runs.

## Open decisions
- Cursor IDE model traffic stays on the Cursor channel (MCP tools via gateway unless Override Base URL is set by hand).
- Not done on purpose: Linux support, unpinned `@latest`/winget installs, brew versions are not enforced at install.
<!-- handoff:narrative:end -->

<!-- handoff:auto:begin -->
## Auto status (2026-11-21 21:37)
- branch: `feat/lukes-skills-tools`
- uncommitted files: 18
- recent commits:
  - 7f8f986 agent-handoff now comes from Luke's skills (#22)
  - 6cea39d Docs: rebrand to Luke's claude-config and refresh the README (#21)
  - 811700e One-click installer (Install.cmd / Install.command) + install fixes (#20)
  - 5764073 Windows: match user mcptoon entry to project scope; link obsidian-skills from new upstream path (#19)
  - c88e4fa install.ps1: fix regex that wrote config-repo (invalid '\' pattern aborted the final step) (#18)
- OpenSpec active changes: none
<!-- handoff:auto:end -->
