#!/bin/bash
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd -P)"
[ "$(uname -s)" = Darwin ] && [ "$(uname -m)" = arm64 ] || { echo 'Apple Silicon Mac / native Terminal required.'; exit 1; }
if pgrep -ix Defilade >/dev/null; then echo 'Quit Defilade first.'; exit 1; fi
[ "$#" -eq 0 ] || { echo 'Usage: uninstall.command'; exit 1; }
/bin/bash "$here/manage.sh" remove "$HOME/Library/Application Support/Godot/app_userdata/Defilade"
