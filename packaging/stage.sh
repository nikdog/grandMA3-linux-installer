#!/usr/bin/env bash
# Verify a grandMA3 release zip and lay out the package tree.
# Usage: stage.sh grandMA3_stick_v<FULLVERSION>.zip DESTDIR
set -euo pipefail
umask 022

die() { echo "Error: $*" >&2; exit 1; }

(( $# == 2 )) || die "usage: $0 STICK_ZIP DESTDIR"
here=$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")
zip=$1
dest_root=$2
[[ -f $zip ]] || die "$zip not found"
[[ ${zip##*/} =~ ^grandMA3_stick_v([0-9]+\.[0-9]+\.[0-9]+)\.([0-9]+)\.zip$ ]] || die "unexpected release file name: ${zip##*/}"
version=${BASH_REMATCH[1]}
full=$version.${BASH_REMATCH[2]}

work=$(mktemp -d "${TMPDIR:-/var/tmp}/gma3-stage.XXXXXX")
trap 'rm -rf -- "$work"' EXIT
unzip -q "$zip" 'ma/*' -d "$work"

manifest=$work/ma/release_stick_v$full.xml
[[ -f $manifest ]] || die "no manifest for $full in $zip"
packet='//GMA3/ReleaseFile/MAPacket[not(contains(@Type, "sys")) and not(contains(@Type, "arm")) and not(contains(@Type, "gma2"))]'
attr() { xmllint --xpath "string(($packet)[$1]/@$2)" "$manifest"; }

count=$(xmllint --xpath "count($packet)" "$manifest")
(( count > 0 )) || die "no packets found in the manifest"

base=$dest_root/opt/grandma3
for (( i = 1; i <= count; i++ )); do
    name=$(attr "$i" Name)
    dest=$(attr "$i" Destination)
    sum=$(attr "$i" Sha256sum)

    [[ $name =~ ^[A-Za-z0-9._-]+\.zip$ ]] || die "unexpected packet name: $name"
    [[ $dest =~ ^/home/ma/MALightingTechnology/gma3_${version//./\\.}(/[A-Za-z0-9._-]+)*$ && $dest != *..* ]] \
        || die "unexpected destination for $name: $dest"
    while (( ${#sum} < 64 )); do sum=0$sum; done
    echo "$sum  $work/ma/$name" | sha256sum --check --quiet - || die "checksum mismatch: $name"

    target=$base/${dest#/home/ma/MALightingTechnology/}
    mkdir -p -- "$target"
    unzip -oq "$work/ma/$name" -d "$target"
done

program=$base/gma3_$version
cp -- "$manifest" "$program/"
echo "$full" > "$program/.package-version"
chmod -R u+rwX,go+rX,go-w -- "$program"

install -Dm755 "$here/grandma3" "$dest_root/usr/bin/grandma3"
install -Dm644 "$here/grandma3.desktop" "$dest_root/usr/share/applications/grandma3.desktop"
install -Dm644 "$here/../gma3.ico" "$dest_root/usr/share/grandma3/gma3.ico"
install -Dm644 "$here/70-grandma3.rules" "$dest_root/usr/lib/udev/rules.d/70-grandma3.rules"
install -Dm644 "$work"/ma/license_grandMA3_software_v*.txt "$dest_root/usr/share/licenses/grandma3-onpc/LICENSE.txt"
echo "Staged grandMA3 $full"
