#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob

self=$(readlink -f -- "${BASH_SOURCE[0]}")
cd -- "$(dirname -- "$self")"
(( EUID == 0 )) || exec sudo -- "$self" "$@"

. ./version
[[ $VERSION =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Error: bad VERSION in ./version" >&2; exit 1; }

read -r -p "Delete grandMA3 v$VERSION? (y/n) " answer
if [[ $answer == y ]]; then
    rm -rf -- "/root/MALightingTechnology/gma3_$VERSION"
    rm -f -- "/usr/bin/gma3_$VERSION" "/usr/share/applications/gma3_$VERSION.desktop"
    echo "grandMA3 v$VERSION deleted"
fi

read -r -p "Delete ALL grandMA3 versions AND SAVES? (y/n) " answer
if [[ $answer == y ]]; then
    rm -rf -- /root/MALightingTechnology /usr/share/gma3
    rm -f -- /usr/bin/gma3_[0-9]* /usr/share/applications/gma3_[0-9]*.desktop
    echo "MALightingTechnology folder deleted"
fi
