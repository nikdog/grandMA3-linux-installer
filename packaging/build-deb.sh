#!/usr/bin/env bash
# Build a .deb from a release zip. UNTESTED on Debian.
# Usage: packaging/build-deb.sh [STICK_ZIP]
set -euo pipefail
umask 022

here=$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")
. "$here/../version"
zip=${1:-$here/../grandMA3_stick_v$FULLVERSION.zip}

stage=$(mktemp -d /var/tmp/gma3-deb.XXXXXX)
trap 'rm -rf -- "$stage"' EXIT
chmod 755 "$stage"
"$here/stage.sh" "$zip" "$stage"

full=$(cat "$stage"/opt/grandma3/gma3_*/.package-version)
mkdir "$stage/DEBIAN"
# libprocps8 is a Recommends: newer Debian releases no longer ship it
cat > "$stage/DEBIAN/control" <<CONTROL
Package: grandma3-onpc
Version: $full
Architecture: amd64
Maintainer: Nikolaus Lindberg
Depends: bash, libasound2 | libasound2t64, libatk1.0-0 | libatk1.0-0t64, libatk-bridge2.0-0 | libatk-bridge2.0-0t64, libatspi2.0-0 | libatspi2.0-0t64, libavahi-client3, libbz2-1.0, libdbus-1-3, libdrm2, libexpat1, libfontconfig1, libfreetype6, libgbm1, libgl1, libglib2.0-0 | libglib2.0-0t64, libgnutls30 | libgnutls30t64, libnspr4, libnss3, libsdl2-2.0-0, libstdc++6, libudev1, libuuid1, libva2, libva-drm2, libva-x11-2, libwayland-client0, libx11-6, libxcb1, libxcomposite1, libxcursor1, libxdamage1, libxext6, libxfixes3, libxi6, libxinerama1, libxkbcommon0, libxrandr2, libxv1, libxxf86vm1, wmctrl, zlib1g
Recommends: libprocps8, network-manager, ethtool, net-tools
Description: grandMA3 onPC, launched per user from /opt
 Contains MA Lighting's software. Do not redistribute.
CONTROL
dpkg-deb --root-owner-group --build "$stage" "$here/../grandma3-onpc_${full}_amd64.deb"
