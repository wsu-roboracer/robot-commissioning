#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." &> /dev/null && pwd)
source "$ROOT_DIR/lib/env.bash"

main() {
    echo "\nOpenCV Install and Setup"
    echo "------------------------\n"

    apt_install python3-pip

    # TODO: Create general command failure function
    if ! output=$(sudo python3 -m pip install -U jetson-stats 2>&1); then
        echo "sudo python3 -m pip install -U jetson-stats failed" >&2
        echo "$output" >&2
        echo "install process terminating" >&2
        exit 1
    fi
}

main
