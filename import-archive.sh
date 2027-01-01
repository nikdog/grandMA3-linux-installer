#!/usr/bin/env bash
# Import shows and settings from a remove-legacy.sh archive into
# ~/MALightingTechnology. Existing files are never overwritten.
# Usage: ./import-archive.sh [--dry-run] [ARCHIVE]   (default: newest in $HOME)
set -euo pipefail
shopt -s nullglob

die() { echo "Error: $*" >&2; exit 1; }

here=$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")
(( EUID != 0 )) || die "run as your own user, not root"

dry_run=0
if [[ ${1:-} == --dry-run ]]; then dry_run=1; shift; fi
(( $# <= 1 )) || die "usage: $0 [--dry-run] [ARCHIVE]"

archive=${1:-}
if [[ -z $archive ]]; then
    all=("$HOME"/gma3-legacy-backup-*.tar.gz)   # names sort by date
    (( ${#all[@]} > 0 )) || die "no gma3-legacy-backup-*.tar.gz in $HOME"
    archive=${all[-1]}
fi
[[ -f $archive ]] || die "$archive not found"

data=$HOME/MALightingTechnology

# Import into GRANDMA3_VERSION, else an installed version, else that of a release zip
. "$here/packaging/release.sh"
VERSION=${GRANDMA3_VERSION:-}
if [[ -z $VERSION ]]; then
    installed=(/opt/grandma3/gma3_[0-9]*)
    if (( ${#installed[@]} > 0 )); then
        VERSION=$(choose_version "${installed[@]##*/gma3_}")
    else
        zip=$(find_release_zip "$here")
        full=${zip##*_v}
        full=${full%.zip}
        VERSION=${full%.*}
    fi
fi
[[ $VERSION =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "unexpected version: $VERSION"
echo "Importing into gma3_$VERSION"

work=$(mktemp -d /var/tmp/gma3-import.XXXXXX)
trap 'rm -rf -- "$work"' EXIT
tar -xzf "$archive" -C "$work" --no-same-owner MALightingTechnology
old=$work/MALightingTechnology
[[ -d $old ]] || die "no MALightingTechnology folder in $archive"

copied=0 same=0 kept=0
declare -A planned=()   # targets taken so far, so that --dry-run counts correctly

# import_tree SOURCE_DIR TARGET_DIR LABEL
import_tree() {
    local source=$1 target=$2 label=$3 file rel dest
    [[ -d $source ]] || return 0
    while IFS= read -r -d '' file; do
        rel=${file#"$source"/}
        dest=$target/$rel
        case ${rel##*/} in
            libcache.dat|fixture_cache.dat|metadatacache.dat) continue ;;   # the console rebuilds these
        esac
        local existing=${planned[$dest]:-}
        if [[ -z $existing && -e $dest ]]; then existing=$dest; fi
        if [[ -n $existing ]]; then
            if cmp -s -- "$file" "$existing"; then same=$((same + 1)); continue; fi
            # A different show of the same name is kept under a second name
            if [[ $rel == *.show ]]; then
                dest=${dest%.show}_from-$label.show
                existing=${planned[$dest]:-}
                if [[ -z $existing && -e $dest ]]; then existing=$dest; fi
                if [[ -n $existing ]]; then
                    if cmp -s -- "$file" "$existing"; then same=$((same + 1)); else kept=$((kept + 1)); fi
                    continue
                fi
            else
                kept=$((kept + 1))
                echo "Kept existing: ${dest#"$data"/}"
                continue
            fi
        fi
        planned[$dest]=$file
        copied=$((copied + 1))
        echo "${dest#"$data"/}"
        if (( ! dry_run )); then
            mkdir -p -- "${dest%/*}"
            cp -- "$file" "$dest"
        fi
    done < <(find "$source" -type f -print0 | sort -z)
}

# Newest old version first, so its settings win
mapfile -t versions < <(for path in "$old"/gma3_[0-9]*; do echo "${path##*/gma3_}"; done | sort -rV)

import_tree "$old/gma3_library" "$data/gma3_library" library
for v in "${versions[@]}"; do
    from=$old/gma3_$v
    to=$data/gma3_$VERSION
    import_tree "$from/gma3_library" "$data/gma3_library" "$v"
    for sub in shared/shows shared/backups shared/psr onpc/config; do
        import_tree "$from/$sub" "$to/$sub" "$v"
    done
done

if (( dry_run )); then verb="Would copy"; else verb="Copied"; fi
echo "$verb $copied, already present $same, kept existing $kept"
