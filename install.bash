#!/usr/bin/env bash
set -euo pipefail
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/lib/env.bash"

warn_not_patch=0 # 0 = false, 1 = true

exit_script() {
    if [ $warn_not_patch -eq 1 ]; then
        printf '\n' >&2
        printf "WARNING!\n" >&2
        printf 'The kernel modules for RealSense weren'\''t patched!\n'
        printf 'See https://github.com/realsenseai/librealsense/blob/master/doc/installation_jetson.md for more information.'
    fi
}
trap exit_script EXIT

./scripts/vesc.bash
./scripts/lidar.bash
./scripts/ros.bash
./scripts/driver-stack.bash
./scripts/realsense-patch-modules.bash || { [ $? -eq 10 ] && warn_not_patch=1 || exit 1; }
./scripts/realsense.bash
./scripts/opencv.bash
./scripts/realsense-ros.bash
./scripts/slam.bash
