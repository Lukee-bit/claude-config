#!/usr/bin/env bash
# Double-click on macOS: pull latest and refresh tools + previously chosen harnesses.
cd "$(dirname "$0")" || exit 1
if [ -x "$HOME/.claude-tools/bin/config-sync" ]; then
  "$HOME/.claude-tools/bin/config-sync" apply "$@"
  rc=$?
else
  bash setup/setup.sh --update --yes "$@"
  rc=$?
fi
[ $# -eq 0 ] && { echo; read -r -p "Press Enter to close. " _; }
exit $rc
