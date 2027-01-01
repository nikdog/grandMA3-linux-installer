#!/usr/bin/env bash
# Remove the menu entry for the version in ./version. The installed version stays.
set -euo pipefail
shopt -s nullglob

self=$(readlink -f -- "${BASH_SOURCE[0]}")
cd -- "$(dirname -- "$self")"
(( EUID == 0 )) || exec sudo -- "$self" "$@"

. ./version
[[ $VERSION =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Error: bad VERSION in ./version" >&2; exit 1; }

rm -f -- "/usr/share/applications/gma3_$VERSION.desktop"

# The icon is shared, so it goes only with the last entry
entries=(/usr/share/applications/gma3_*.desktop)
if (( ${#entries[@]} == 0 )); then
    rm -rf -- /usr/share/gma3
fi
echo "Menu entry for grandMA3 $VERSION removed"
