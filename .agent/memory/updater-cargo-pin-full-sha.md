---
name: updater-cargo-pin-full-sha
description: tools/cargo-git.txt must hold 40-char shas; updater must request full sha
metadata:
  type: project
---

`tools/cargo-git.txt` pins need a full 40-hex commit; `windows/check-render.py` fails `check` otherwise. `bin/update-stack-tools` `git_sha(..., full=True)` is used for cargo pins (git-sources.txt keeps 7-char).

**Why:** the daily run wrote `fe288ae` and turned `check` red on main and comet (fixed in PR #34).
**How to apply:** keep `full=True` on the cargo_git call; never hand-write short shas there.
