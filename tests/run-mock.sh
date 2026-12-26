#!/bin/bash
# Linux development smoke test, not a Mac/Defilade integration test.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd -P)"
[ -f /usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc ] || { echo 'Linux Noto CJK font required'; exit 1; }
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cp -R "$here/mock" "$tmp/project"
cp "$here/../mod/main.gd" "$tmp/project/mod.gd"
export XDG_DATA_HOME="$tmp/data"
godot --headless --editor --path "$tmp/project" --import --quit
godot --headless --path "$tmp/project" --script res://test.gd
