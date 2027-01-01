#!/usr/bin/env bash
# Remove an install made by routmoute/grandMA3-linux-installer (or this fork's
# earlier /root scripts). Shows and settings are archived to your home first.
# Usage: ./remove-legacy.sh [--dry-run] [--root DIR]
set -euo pipefail
shopt -s nullglob

die() { echo "Error: $*" >&2; exit 1; }

root='' dry_run=0
while (( $# )); do
    case $1 in
        --dry-run) dry_run=1; shift ;;
        --root) root=${2:?--root needs a folder}; shift 2 ;;
        *) die "unknown option: $1" ;;
    esac
done

# Run as your own user: the archive then belongs to you. --root is for testing.
as_root=()
if [[ -z $root ]] && (( EUID != 0 )); then as_root=(sudo); fi

data=$root/root/MALightingTechnology
found=()
for path in "$root"/usr/bin/gma3_[0-9]* "$root"/usr/share/applications/gma3_[0-9]*.desktop "$root/usr/share/gma3"; do
    if [[ -e $path || -L $path ]]; then found+=("$path"); fi
done
has_data=0
if "${as_root[@]}" test -d "$data"; then has_data=1; found+=("$data"); fi

(( ${#found[@]} > 0 )) || { echo "No old install found"; exit 0; }
echo "Will remove:"
printf '  %s\n' "${found[@]}"
backup=$HOME/gma3-legacy-backup-$(date +%Y%m%d-%H%M%S).tar.gz
if (( has_data )); then echo "Shows and settings will first be archived to $backup"; fi
if (( dry_run )); then exit 0; fi

read -r -p "Continue? (y/n) " answer
[[ $answer == y ]] || { echo "Nothing removed"; exit 0; }

if (( has_data )); then
    # Program files are left out; all of them come back from MA's release zip
    umask 077
    "${as_root[@]}" tar -C "$root/root" -czf - \
        --exclude='MALightingTechnology/gma3_*/console/bin' \
        --exclude='MALightingTechnology/gma3_*/pu/bin' \
        --exclude='MALightingTechnology/gma3_*/shared/third_party' \
        --exclude='MALightingTechnology/gma3_*/shared/language' \
        --exclude='MALightingTechnology/gma3_*/shared/lib_fixture_types' \
        MALightingTechnology > "$backup"
    tar -tzf "$backup" >/dev/null || die "the archive is unreadable; nothing removed"
    echo "Archived to $backup"
fi

"${as_root[@]}" rm -rf -- "${found[@]}"
echo "Removed"
