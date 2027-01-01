#!/usr/bin/env zsh
# Set pkgver in PKGBUILD from a release zip in this folder.
# Usage: ./set_PKGBUILD_ver.zsh [VERSION]
emulate -L zsh
setopt err_exit no_unset pipe_fail extended_glob

die() { print -ru2 -- "Error: $*"; exit 1 }

here=${0:A:h}
(( $# <= 1 )) || die "usage: $0 [VERSION]"

# (n) sorts numerically, so the newest is last
zips=($here/grandMA3_stick_v<->.<->.<->.<->.zip(N.n))
versions=(${${zips#$here/grandMA3_stick_v}%.zip})
(( $#versions )) || die "no grandMA3_stick_v<version>.zip in $here"

if (( $# )); then
    version=$1
    (( ${versions[(Ie)$version]} )) || die "no release zip for $version; found: $versions"
elif (( $#versions == 1 )); then
    version=$versions[1]
else
    [[ -t 0 ]] || die "several versions found ($versions); name one"
    for i in {1..$#versions}; do print -ru2 -- "  $i) $versions[i]"; done
    while true; do
        read -r "answer?Version [$#versions]: " || exit 1
        answer=${answer:-$#versions}
        [[ $answer == [1-9][0-9]# ]] && (( answer <= $#versions )) && break
    done
    version=$versions[answer]
fi

pkgbuild=$here/PKGBUILD
lines=("${(@f)$(<$pkgbuild)}")
old=${${lines[(r)pkgver=*]#pkgver=}%% *}
[[ -n $old ]] || die "no pkgver line in $pkgbuild"
if [[ $old == $version ]]; then
    print -r -- "PKGBUILD already at $version"
    exit 0
fi
sed -i -e "s/^pkgver=[0-9.]*/pkgver=$version/" -e 's/^pkgrel=.*/pkgrel=1/' $pkgbuild
print -r -- "PKGBUILD: $old -> $version"
