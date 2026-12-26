#!/bin/bash
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd -P)"
manager="$here/../manage.sh"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
profile="$tmp/profile with spaces"
mkdir -p "$profile/mods/DefiladeSE/core" "$tmp/source/ja_mod"
printf '{"messages":{"Example":"例"}}\n' > "$tmp/source/ja_mod/ja.json"
src="$tmp/source/ja_mod/ja.json"
hash="$( { printf 'blob %s\0' "$(wc -c < "$src" | tr -d ' ')"; cat "$src"; } | shasum -a 1 | awk '{print $1}')"
(cd "$tmp"; zip -q -r source.zip source)
dest="$profile/mods/defilade_ja_mac"
expect_fail() { if "$@" > /dev/null 2>&1; then echo "FAIL expected rejection"; exit 1; fi; }
bash "$manager" install "$profile" "$tmp/source.zip" "$hash"
cmp "$src" "$dest/ja.json"
echo 'PASS: safe ZIP member import + exact bytes'
expect_fail bash "$manager" install "$profile" "$tmp/source.zip" "$hash"
echo 'PASS: collision rejected'
bash "$manager" remove "$profile"
test ! -e "$dest"
echo 'PASS: removal moves only owned folder'
bash "$manager" remove "$profile"
echo 'PASS: repeated removal'
expect_fail bash "$manager" install "$profile" "$src" 0000000000000000000000000000000000000000
test ! -e "$dest"
echo 'PASS: hash mismatch rejected'
mkdir "$dest"
touch "$dest/other-mod"
expect_fail bash "$manager" remove "$profile"
test -f "$dest/other-mod"
rmdir "$dest" 2>/dev/null || { rm "$dest/other-mod"; rmdir "$dest"; }
echo 'PASS: unowned folder preserved'
bash "$manager" install "$profile" "$src" "$hash"
cmp "$src" "$dest/ja.json"
echo 'PASS: direct JSON import'
bash "$manager" remove "$profile"
mkdir "$tmp/no-loader"
expect_fail bash "$manager" install "$tmp/no-loader" "$src" "$hash"
echo 'PASS: missing loader rejected'
