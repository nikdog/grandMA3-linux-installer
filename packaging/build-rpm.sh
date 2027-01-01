#!/usr/bin/env bash
# Build an .rpm from a release zip. UNTESTED on RPM distributions.
# Usage: packaging/build-rpm.sh [STICK_ZIP]
set -euo pipefail
umask 022

here=$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")
. "$here/../version"
zip=${1:-$here/../grandMA3_stick_v$FULLVERSION.zip}

work=$(mktemp -d /var/tmp/gma3-rpm.XXXXXX)
trap 'rm -rf -- "$work"' EXIT
"$here/stage.sh" "$zip" "$work/stage"
full=$(cat "$work"/stage/opt/grandma3/gma3_*/.package-version)

# Requirements are library names, which RPM distributions resolve to their own packages.
# libprocps.so.8 (web remote) is left out: current distributions do not ship it.
{
    cat <<SPEC
Name: grandma3-onpc
Version: $full
Release: 1
Summary: grandMA3 onPC, launched per user from /opt
License: LicenseRef-MA-Lighting-EULA
BuildArch: x86_64
AutoReqProv: no
Requires: bash
Requires: wmctrl
SPEC
    for lib in libasound.so.2 libatk-1.0.so.0 libatk-bridge-2.0.so.0 libatspi.so.0 libavahi-client.so.3 \
        libbz2.so.1 libdbus-1.so.3 libdrm.so.2 libexpat.so.1 libfontconfig.so.1 libfreetype.so.6 libgbm.so.1 \
        libGL.so.1 libgio-2.0.so.0 libgnutls.so.30 libnspr4.so libnss3.so libSDL2-2.0.so.0 libstdc++.so.6 \
        libudev.so.1 libuuid.so.1 libva.so.2 libva-drm.so.2 libva-x11.so.2 libwayland-client.so.0 libX11.so.6 \
        libxcb.so.1 libXcomposite.so.1 libXcursor.so.1 libXdamage.so.1 libXext.so.6 libXfixes.so.3 libXi.so.6 \
        libXinerama.so.1 libxkbcommon.so.0 libXrandr.so.2 libXv.so.1 libXxf86vm.so.1 libz.so.1; do
        echo "Requires: $lib()(64bit)"
    done
    cat <<'SPEC'

%global debug_package %{nil}
%global __os_install_post %{nil}
%global _build_id_links none

%description
Contains MA Lighting's software. Do not redistribute.

%install
cp -a %{stagedir}/. %{buildroot}/

%files
/opt/grandma3
/usr/bin/grandma3
/usr/share/applications/grandma3.desktop
/usr/share/grandma3
/usr/share/licenses/grandma3-onpc
/usr/lib/udev/rules.d/70-grandma3.rules
SPEC
} > "$work/grandma3.spec"

rpmbuild -bb --define "_topdir $work/rpm" --define "stagedir $work/stage" "$work/grandma3.spec"
cp -- "$work"/rpm/RPMS/x86_64/*.rpm "$here/../"
