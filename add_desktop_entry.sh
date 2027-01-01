#!/usr/bin/env bash
set -euo pipefail

self=$(readlink -f -- "${BASH_SOURCE[0]}")
cd -- "$(dirname -- "$self")"
(( EUID == 0 )) || exec sudo -- "$self" "$@"

. ./version
[[ $VERSION =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Error: bad VERSION in ./version" >&2; exit 1; }

install -Dm644 gma3.ico /usr/share/gma3/gma3.ico
install -d /usr/share/applications

cat > "/usr/share/applications/gma3_$VERSION.desktop" <<ENTRY
[Desktop Entry]
Type=Application
Terminal=true
Name=GrandMA3_$VERSION
Icon=/usr/share/gma3/gma3.ico
Exec=/usr/bin/gma3_$VERSION
ENTRY
chmod 644 "/usr/share/applications/gma3_$VERSION.desktop"
