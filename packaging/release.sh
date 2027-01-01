# Sourced by the installers: find release zips and choose between versions.

# choose_version VERSION... prints one of them, and asks if there are several
choose_version() {
    local list answer i
    mapfile -t list < <(printf '%s\n' "$@" | sort -Vu)
    if (( ${#list[@]} == 1 )); then echo "${list[0]}"; return; fi
    if [[ ! -t 0 ]]; then
        echo "Error: several versions found (${list[*]}); run in a terminal or name one" >&2
        return 1
    fi
    for i in "${!list[@]}"; do echo "  $((i + 1))) ${list[i]}" >&2; done
    while true; do
        read -rp "Version [${#list[@]}]: " answer || return 1
        answer=${answer:-${#list[@]}}
        if [[ $answer =~ ^[1-9][0-9]*$ ]] && (( answer <= ${#list[@]} )); then
            echo "${list[answer - 1]}"
            return
        fi
    done
}

# find_release_zip DIR prints the path of a release zip in DIR
find_release_zip() {
    local dir=$1 path version found=()
    for path in "$dir"/grandMA3_stick_v*.zip; do
        [[ -f $path && ${path##*/} =~ ^grandMA3_stick_v([0-9]+(\.[0-9]+){3})\.zip$ ]] && found+=("${BASH_REMATCH[1]}")
    done
    if (( ${#found[@]} == 0 )); then
        echo "Error: no grandMA3_stick_v<version>.zip in $dir" >&2
        return 1
    fi
    version=$(choose_version "${found[@]}") || return 1
    echo "$dir/grandMA3_stick_v$version.zip"
}
