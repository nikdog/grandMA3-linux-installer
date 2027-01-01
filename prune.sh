#!/usr/bin/env bash
# Remove older grandMA3 versions. Usage: ./prune.sh [number of newest versions to keep, default 1]
set -euo pipefail
shopt -s nullglob

self=$(readlink -f -- "${BASH_SOURCE[0]}")
(( EUID == 0 )) || exec sudo -- "$self" "$@"

keep=${1:-1}
[[ $keep =~ ^[1-9][0-9]*$ ]] || { echo "Usage: $0 [versions to keep, 1 or more]" >&2; exit 1; }

root=/root/MALightingTechnology
apps=/usr/share/applications
pattern='^[0-9]+\.[0-9]+\.[0-9]+$'

# Only folders named gma3_X.Y.Z count as versions; anything else is left alone
installed=()
for path in "$root"/gma3_*; do
    v=${path##*/gma3_}
    if [[ -d $path && ! -L $path && $v =~ $pattern ]]; then installed+=("$v"); fi
done
(( ${#installed[@]} > 0 )) || { echo "No versions found in $root"; exit 0; }

mapfile -t kept < <(printf '%s\n' "${installed[@]}" | sort -rV | head -n "$keep")

# Include launchers and menu entries whose folder is already gone
found=("${installed[@]}")
for path in /usr/bin/gma3_* "$apps"/gma3_*.desktop; do
    v=${path##*/gma3_}
    v=${v%.desktop}
    if [[ $v =~ $pattern ]]; then found+=("$v"); fi
done

doomed=()
while read -r v; do
    [[ " ${kept[*]} " == *" $v "* ]] && continue
    for path in "$root/gma3_$v" "/usr/bin/gma3_$v" "$apps/gma3_$v.desktop"; do
        if [[ -e $path || -L $path ]]; then doomed+=("$path"); fi
    done
done < <(printf '%s\n' "${found[@]}" | sort -uV)

echo "Keeping: ${kept[*]}"
(( ${#doomed[@]} > 0 )) || { echo "Nothing to remove"; exit 0; }
echo "Will delete:"
printf '  %s\n' "${doomed[@]}"
read -r -p "Continue? (y/n) " answer
[[ $answer == y ]] || { echo "Nothing deleted"; exit 0; }
rm -rf -- "${doomed[@]}"
echo "Done"
