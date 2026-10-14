#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." &> /dev/null && pwd)
source "$ROOT_DIR/lib/env.bash"

main() {
    atf ~/.bashrc "export PIP_INDEX_URL=https://pypi.jetson-ai-lab.io/jp6/cu126"
    source ~/.bashrc

    if ! output=$(sudo python3 -m pip install opencv-python 2>&1); then
        echo "sudo python3 -m pip install opencv-python failed" >&2
        echo "$output" >&2
        echo "install process terminating" >&2
        exit 1
    fi

    apt_install libhdf5-dev libtesseract-dev libatlas-base-dev
}

main
