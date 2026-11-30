#!/usr/bin/env bash
# Double-click on macOS: pull latest and refresh tools + previously chosen harnesses.
cd "$(dirname "$0")" || exit 1
bash setup/setup.sh --update --yes "$@"
rc=$?
[ $# -eq 0 ] && { echo; read -r -p "Press Enter to close. " _; }
exit $rc
