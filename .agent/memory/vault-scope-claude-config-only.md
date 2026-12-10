---
name: vault-scope-claude-config-only
description: Only claude-config notes, memory and docs may be committed here; other projects' captures must never enter this public repo
metadata:
  type: feedback
---

This repo is public. Every note, memory, todo, handoff and doc in it must be about Luke's claude-config only. Content from any other project must never be committed, staged or stashed here.

**Why:** On 2026-11-30 a note from an unrelated private project landed in `_raw/` through a local merge on `comet`, because the obsidian-wiki vault path pointed at this repo. It was published and had to be purged from the `comet` history.

**How to apply:**
- The global vault (`~/.config/obsidian-wiki/config`) points at a private vault outside any repo. A gitignored `.env` here sets `OBSIDIAN_VAULT_PATH` to this repo only for claude-config sessions.
- `_raw/`, `_meta/` and `hot.md` are gitignored. A tracked file under `_raw/` or `_meta/` must be listed in `.agent/vault-allowlist.txt`; the `check` workflow fails otherwise.
- Before committing or merging, look at `git status` for stray `_raw/` or `_meta/` files. Do not run `git add -A` on a dirty vault.
- Related: [[guard-pack-blocks-config-edits]]
