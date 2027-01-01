#!/usr/bin/env bash
# System-wide install to /opt/grandma3 on any Linux distribution.
# Usage: ./install.sh [--zip FILE] [--root DIR]
#        ./install.sh --uninstall [--root DIR]
set -euo pipefail
shopt -s nullglob

here=$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")
die() { echo "Error: $*" >&2; exit 1; }

zip='' root='' uninstall=0
while (( $# )); do
    case $1 in
        --zip) zip=${2:?--zip needs a file}; shift 2 ;;
        --root) root=${2:?--root needs a folder}; shift 2 ;;
        --uninstall) uninstall=1; shift ;;
        *) die "unknown option: $1" ;;
    esac
done

# --root installs into a folder you own, so it needs no privileges
as_root=()
if [[ -z $root ]] && (( EUID != 0 )); then as_root=(sudo); fi

if command -v pacman >/dev/null && [[ -z $root ]] && pacman -Qq grandma3-onpc >/dev/null 2>&1; then
    die "the grandma3-onpc package is installed; manage it with your package manager"
fi

files=(/usr/bin/grandma3 /usr/share/applications/grandma3.desktop /usr/lib/udev/rules.d/70-grandma3.rules)
dirs=(/opt/grandma3 /usr/share/grandma3 /usr/share/licenses/grandma3-onpc)

if (( uninstall )); then
    for path in "${files[@]}" "${dirs[@]}"; do "${as_root[@]}" rm -rf -- "$root$path"; done
    echo "Removed. Your shows and settings stay in ~/MALightingTechnology"
    exit 0
fi

for tool in unzip xmllint sha256sum; do
    command -v "$tool" >/dev/null || die "$tool is required"
done
if [[ -z $zip ]]; then
    . "$here/packaging/release.sh"
    zip=$(find_release_zip "$here")
fi

stage=$(mktemp -d /var/tmp/gma3-install.XXXXXX)
trap 'rm -rf -- "$stage"' EXIT
"$here/packaging/stage.sh" "$zip" "$stage"

# Replace the program folder of this version; it holds no user data
for path in "$stage"/opt/grandma3/gma3_*; do
    "${as_root[@]}" rm -rf -- "$root/opt/grandma3/${path##*/}"
done
"${as_root[@]}" mkdir -p -- "${root:-/}"
# --no-overwrite-dir leaves the owner and mode of existing system folders alone
tar -C "$stage" -cf - opt usr | "${as_root[@]}" tar -C "${root:-/}" -xf - --no-same-owner --no-overwrite-dir

if [[ -z $root ]] && command -v udevadm >/dev/null; then
    "${as_root[@]}" udevadm control --reload
    "${as_root[@]}" udevadm trigger --subsystem-match=usb
fi
echo "Installed. Start it with: grandma3"
