#!/usr/bin/env python3
"""Regression check for windows/render.py (runs in CI, needs no Windows).

Renders settings, mcptoon and mcpservers for a home folder WITH A SPACE and asserts the output a user would get:
no __HOME__ placeholder left, every script path quoted, Git Bash PATH entries written as /c/..., no doubled
context-mode "server" argument, and no proxy URL baked into the settings template.
"""
import json, re, subprocess, sys, tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BASH = "C:/Program Files/Git/bin/bash.exe"


def render(what: str, home: str, out: Path, *extra: str) -> dict:
    subprocess.check_call([sys.executable, str(ROOT / "windows/render.py"), what, "--home", home, "--out", str(out), *extra])
    return json.loads(out.read_text(encoding="utf-8"))


def main() -> int:
    with tempfile.TemporaryDirectory() as d:
        tmp = Path(d)
        for home in ("C:/Users/John Doe", "C:/Users/User"):
            settings = render("settings", home, tmp / "s.json")
            cmds = [h["command"] for g in sum(settings["hooks"].values(), []) for h in g["hooks"] if h.get("command")]
            assert cmds, "no hook commands rendered"
            assert not any("__HOME__" in c for c in cmds), "placeholder left in a hook"
            if " " in home:
                bad = [c for c in cmds if re.search(r'(?<!["/])' + re.escape(home) + r"/\.(claude|local)", c)]
                assert not bad, f"unquoted path with a space: {bad[0]}"
            assert not any(re.search(r'PATH="[A-Za-z]:/', c) for c in cmds), "PATH entry still has a drive letter"
            assert "ANTHROPIC_BASE_URL" not in settings.get("env", {}), "proxy URL must only be set after the proxy answers"

            servers = render("mcptoon", home, tmp / "m.json", "--bash", BASH)["servers"]
            assert not any("__HOME__" in json.dumps(s) for s in servers.values()), "placeholder left in an MCP server"
            cm = servers.get("context-mode")
            if cm:
                assert (cm["command"] + cm.get("args", [])).count("server") <= 1, f"doubled server argument: {cm}"

            assert {"fast-anything", "rune"} <= set(servers), "fast-anything and rune must stay in the gateway"
            assert "100x install" not in json.dumps(servers), "never run 100x install"

            mcps = render("mcpservers", home, tmp / "p.json")
            assert not any("__HOME__" in json.dumps(s) for s in mcps.values()), "placeholder left in mcpServers"
            print(f"ok: {home!r}: {len(cmds)} hooks, {len(servers)} mcptoon servers")
    for line in (ROOT / "tools" / "cargo-git.txt").read_text().splitlines():
        if line.strip() and not line.startswith("#"):
            parts = line.split()
            assert len(parts) == 4 and re.fullmatch(r"[0-9a-f]{40}", parts[2]), f"bad cargo-git line: {line}"
    return 0


if __name__ == "__main__":
    sys.exit(main())
