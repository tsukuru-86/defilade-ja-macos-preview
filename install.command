#!/bin/bash
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd -P)"
[ "$(uname -s)" = Darwin ] && [ "$(uname -m)" = arm64 ] || { echo 'Apple Silicon Mac / native Terminal required.'; exit 1; }
if pgrep -ix Defilade >/dev/null; then echo 'Quit Defilade first.'; exit 1; fi
profile="$HOME/Library/Application Support/Godot/app_userdata/Defilade"
[ "$#" -le 1 ] || { echo 'Usage: install.command [source.zip or ja.json]'; exit 1; }
if [ "$#" -eq 1 ]; then
    src=$1
else
    src="$(osascript -e 'POSIX path of (choose file with prompt "Defilade-ja v1.1.1 のソースZIPまたはja.jsonを選択してください")')"
fi
/bin/bash "$here/manage.sh" install "$profile" "$src" 52fb4e1e87672420a0722ed9a428edde4cbca1f8
echo 'Steamで起動 → fn+F9 → Japanese localization を確認してください。'
