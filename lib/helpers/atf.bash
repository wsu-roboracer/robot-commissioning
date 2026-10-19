##!/usr/bin/env bash
# /lib/helpers/atf.bash — atf.bash, short for add to file, reusable helper for adding lines to the a file

atf() {
    local target="$1"
    shift

    if [[ -z "$target" || $# -eq 0 ]]; then
        echo "Usage: atf <target-file> <line> [<line> ...]" >&2
        return 1
    fi

    # Ensures that the target file exists
    [[ -e "$target" ]] || touch "$target"

    local line
    for line in "$@"; do
        grep -qxF -- "$line" "$target" || echo "$line" >> "$target"
    done
}
