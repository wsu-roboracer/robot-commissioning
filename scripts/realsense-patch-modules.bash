#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(realpath "$(dirname -- "${BASH_SOURCE[0]}")/..")
source "$ROOT_DIR/lib/env.bash"

main() {
    echo -e '\nInstall Kernel Modules for RealSense'
    echo -e '----------------------------------\n'

    # Because we are using
    # https://github.com/jetsonhacks/jetson-orin-librealsense, we are limited
    # to the only kernel version we support.
    local supported_kernel_ver="5.15.148-tegra"
    local local_kernel_ver
    local_kernel_ver="$(uname -r)"

    # Check kernel version
    if [ "$local_kernel_ver" != "$supported_kernel_ver" ]; then
        echo "WARNING: This script can only patch kernel modules for version ${supported_kernel_ver}, found kernel version ${local_kernel_ver}!" >&2
        echo 'You may need to manually patch the kernel modules!' >&2
        echo 'See "https://github.com/realsenseai/librealsense/blob/master/doc/installation_jetson.md" for more information.' >&2
        exit 10 # This is an arbitrary exit code to indicate the modules can't be patched by this script
    fi

    rm -rf "$HOME/jetson-orin-librealsense"
    git clone 'https://github.com/jetsonhacks/jetson-orin-librealsense.git' "$HOME/jetson-orin-librealsense"
    cd "$HOME/jetson-orin-librealsense"
    if ! sha256sum -c install-modules.tar.gz.sha256; then
        echo 'SHA256 check failed for "install-modules.tar.gz"!'
        exit 1
    fi

    tar -xzf install-modules.tar.gz
    cd install-modules
    sudo ./install-realsense-modules.sh
}

main
