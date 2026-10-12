#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(realpath "$(dirname -- "${BASH_SOURCE[0]}")/..")
source "$ROOT_DIR/lib/env.bash"

main() {
    echo -e '\nInstall librealsense'
    echo -e '--------------------\n'

    ## Install RealSense SDK
    echo 'Adding RealSense apt repository...' >&2
    # Install librealsense gpg key
    sudo mkdir -p /etc/apt/keyrings
    curl -sSf https://librealsense.realsenseai.com/Debian/librealsenseai.asc |
        gpg --dearmor | sudo tee /etc/apt/keyrings/librealsenseai.gpg > /dev/null

    # Add librealsense repo
    echo "deb [signed-by=/etc/apt/keyrings/librealsenseai.gpg] https://librealsense.realsenseai.com/Debian/apt-repo $(lsb_release -cs) main" |
        sudo tee /etc/apt/sources.list.d/librealsense.list > /dev/null
    apt_update

    # Install librealsense packages
    echo 'Installing RealSense SDK...' >&2
    apt_install librealsense2-utils librealsense2-dev

    echo 'Installed RealSense SDK successfully!' >&2
    echo "You may need to run 'realsense-viewer' to update the camera's firmware." >&2
}

main
