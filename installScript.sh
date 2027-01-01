#!/usr/bin/env bash
set -euo pipefail

self=$(readlink -f -- "${BASH_SOURCE[0]}")
cd -- "$(dirname -- "$self")"

# Extraction belongs to the calling user, so step back down if started with sudo
if (( EUID == 0 )) && [[ -n ${SUDO_USER:-} && $SUDO_USER != root ]]; then
    exec sudo -u "$SUDO_USER" -- "$self" "$@"
fi
as_root=()
(( EUID == 0 )) || as_root=(sudo)

die() { echo "Error: $*" >&2; exit 1; }

. ./version
[[ $VERSION =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "bad VERSION in ./version"
[[ $FULLVERSION =~ ^[0-9]+(\.[0-9]+){3}$ ]] || die "bad FULLVERSION in ./version"

stick=grandMA3_stick_v$FULLVERSION
[[ -f $stick.zip ]] || die "$stick.zip not found in $PWD"
unzip -oq "$stick.zip" -d "$stick" || die "cannot extract into $stick (if root owns it from an earlier run: sudo rm -rf $PWD/$stick)"

manifest=$stick/ma/release_stick_v$FULLVERSION.xml
packet='//GMA3/ReleaseFile/MAPacket[not(contains(@Type, "sys")) and not(contains(@Type, "arm")) and not(contains(@Type, "gma2"))]'
attr() { xmllint --xpath "string(($packet)[$1]/@$2)" "$manifest"; }

count=$(xmllint --xpath "count($packet)" "$manifest")
(( count > 0 )) || die "no packets found in $manifest"

# Check every packet before writing anything outside this folder
names=()
dests=()
for (( i = 1; i <= count; i++ )); do
    name=$(attr "$i" Name)
    dest=$(attr "$i" Destination)
    sum=$(attr "$i" Sha256sum)

    [[ $name =~ ^[A-Za-z0-9._-]+\.zip$ ]] || die "unexpected packet name: $name"
    [[ $dest =~ ^/home/ma/MALightingTechnology/gma3_${VERSION//./\\.}(/[A-Za-z0-9._-]+)*$ && $dest != *..* ]] \
        || die "unexpected destination for $name: $dest"

    while (( ${#sum} < 64 )); do sum=0$sum; done
    echo "$sum  $stick/ma/$name" | sha256sum --check --quiet - || die "checksum mismatch: $name"

    names+=("$name")
    dests+=("/root/${dest#/home/ma/}")
done

### Unzip MA files in /root/MALightingTechnology directory ###
for i in "${!names[@]}"; do
    "${as_root[@]}" sh -c 'umask 022; mkdir -p -- "$2" && unzip -oq "$1" -d "$2"' sh "$PWD/$stick/ma/${names[i]}" "${dests[i]}"
    echo "Installed ${names[i]}"
done

### Add gma3_version exec ###
base=/root/MALightingTechnology/gma3_$VERSION
"${as_root[@]}" tee "/usr/bin/gma3_$VERSION" >/dev/null <<LAUNCHER
#!/usr/bin/env bash
exec sudo LD_LIBRARY_PATH=$base/shared/third_party $base/console/bin/app_gma3 HOSTTYPE=onPC "\$@"
LAUNCHER
"${as_root[@]}" chmod 755 "/usr/bin/gma3_$VERSION"

echo "grandMA3 $VERSION installed. Start it with: gma3_$VERSION"
