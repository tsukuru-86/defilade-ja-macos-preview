#!/bin/bash
# Private local installer helper. No network, native binary or game-file changes.
set -euo pipefail
umask 077
here="$(cd "$(dirname "$0")" && pwd -P)"
fail() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
[ "$#" -ge 2 ] || fail "manage.sh install|remove PROFILE [SOURCE HASH]"
action=$1
profile=$2
mods="$profile/mods"
dest="$mods/defilade_ja_mac"
marker="defilade-ja-mac-preview-v1"
[ -d "$profile" ] && [ ! -L "$mods" ] || fail "Invalid game profile or symlinked mods folder."
if [ "$action" = install ]; then
    [ "$#" -eq 4 ] || fail "Source and expected hash required."
    src=$3
    expected=$4
    [ -d "$mods/DefiladeSE/core" ] || fail "Install macOS DefiladeSE and confirm F9 first."
    [ ! -e "$dest" ] && [ ! -L "$dest" ] || fail "Destination exists; remove this preview first or resolve manually."
    [ -f "$src" ] || fail "Select a local file."
    stage="$(mktemp -d "$profile/.ja-mac-stage.XXXXXXXX")"
    created=0
    cleanup() {
        if [ "$created" = 1 ]; then
            rm -f -- "$dest/main.gd" "$dest/mod.json" "$dest/ja.json" "$dest/LICENSE.upstream" "$dest/.ja-mac-owner"
            rmdir -- "$dest" 2>/dev/null || true
        fi
        rm -f -- "$stage/ja.json" "$stage/entries" "$stage/matches"
        rmdir -- "$stage" 2>/dev/null || true
    }
    trap cleanup EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    case "$src" in
        *.zip|*.ZIP)
            unzip -Z1 "$src" > "$stage/entries" || fail "Cannot read ZIP."
            # Only a single exact safe path; no archive extraction or script execution.
            awk '/^([A-Za-z0-9_.-]+\/)*ja_mod\/ja\.json$/ {print}' "$stage/entries" > "$stage/matches"
            [ "$(wc -l < "$stage/matches" | tr -d ' ')" = 1 ] || fail "ZIP must contain one ja_mod/ja.json."
            IFS= read -r entry < "$stage/matches"
            case "/$entry/" in *"/../"*|*"/./"*) fail "Unsafe ZIP entry.";; esac
            # Limit extracted bytes to 16 MiB to prevent a large archive from exhausting storage.
            unzip -p "$src" "$entry" | head -c 16777217 > "$stage/ja.json" || fail "Cannot read translation (or too large)."
            ;;
        *.json) cp -- "$src" "$stage/ja.json";;
        *) fail "Use the v1.1.1 source ZIP or ja.json.";;
    esac
    size="$(wc -c < "$stage/ja.json" | tr -d ' ')"
    [ "$size" -gt 0 ] && [ "$size" -le 16777216 ] || fail "Unexpected translation file size."
    actual="$( { printf 'blob %s\0' "$size"; cat "$stage/ja.json"; } | shasum -a 1 | awk '{print $1}')"
    [ "$actual" = "$expected" ] || fail "Translation differs from pinned v1.1.1. Use the source ZIP (not a modified translation)."
    mkdir -- "$dest" || fail "Cannot create destination."
    created=1
    cp -- "$here/mod/main.gd" "$here/mod/mod.json" "$here/mod/LICENSE.upstream" "$stage/ja.json" "$dest/"
    printf '%s\n' "$marker" > "$dest/.ja-mac-owner"
    created=0
    printf 'Installed: %s\n' "$dest"
elif [ "$action" = remove ]; then
    [ "$#" -eq 2 ] || fail "Unexpected arguments."
    if [ ! -e "$dest" ] && [ ! -L "$dest" ]; then printf 'Already removed.\n'; exit 0; fi
    [ -d "$dest" ] && [ ! -L "$dest" ] && [ -f "$dest/.ja-mac-owner" ] && [ ! -L "$dest/.ja-mac-owner" ] || fail "Not owned by this installer; refusing to remove."
    [ "$(cat "$dest/.ja-mac-owner")" = "$marker" ] || fail "Unknown installation; refusing to remove."
    backup="$(mktemp -d "$profile/ja-mac-removed.XXXXXXXX")"
    mv -- "$dest" "$backup/"
    printf 'Removed from mods. Backup: %s\n' "$backup"
else
    fail "Unknown action."
fi
