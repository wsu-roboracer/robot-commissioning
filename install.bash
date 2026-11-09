#!/usr/bin/env bash
set -euo pipefail
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/lib/env.bash"

usage() {
    cat << EOF
usage: $(basename "$0") [options]

options:
    --f1tenth, --roboracer          Runs through the entire install and setup process starting with VESC and ending with SLAM

    -h, --help                      show this help message and exit
        --vesc                      creates and activates udev rules for the VESC
        --lidar                     establishes a network connection with the Hokuyo LiDAR
        --ros                       downloads the ROS2 repository and installs ROS2 on the robot
        --driver-stack              downloads and installs the F1Tenth / RoboRacer driver stack
        --realsense-patch-modules   patches RealSense Modules
        --realsense                 installs librealsense SDK
        --realsense-ros             installs the ROS2 interface for the RealSense camera
        --opencv                    installs OpenCV dependencies
        --slam                      installs and sets up the ROS2 SLAM toolbox
EOF
}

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

if [[ $# -eq 0 ]]; then
    echo "install.bash - robot-commissioning utility"
    echo "run './install.bash --f1tenth' or './install.bash --roboracer' to run the full install and setup for the F1Tenth / RoboRacer cars"
    echo "run './install.bash -h' or './install.bash' --help to see full usage"
fi

vesc=false
lidar=false
ros=false
driver_stack=false
realsense_patch_modules=false
realsense=false
opencv=false
realsense_ros=false
slam=false

for arg in "$@"; do
    case "$arg" in
        -h | --help)
            if [[ $# -ne 1 ]]; then
                echo "Error: $arg cannot be combined with other arguments" >&2
                exit 2
            fi
            usage
            exit 0
            ;;
        --f1tenth | --roboracer)
            if [[ $# -ne 1 ]]; then
                echo "Error: $arg cannot be combined with other arguments" >&2
                usage >&2
                exit 2
            fi

            echo "Running full F1Tenth / RoboRacer install and setup..."
            echo "-----------------------------------------------------"
            vesc=true
            lidar=true
            ros=true
            driver_stack=true
            realsense_patch_modules=true
            realsense=true
            realsense_ros=true
            opencv=true
            slam=true
            break
            ;;
        --vesc) vesc=true ;;
        --lidar) lidar=true ;;
        --ros) ros=true ;;
        --driver-stack) driver_stack=true ;;
        --realsense-patch-modules) realsense_patch_modules=true ;;
        --realsense) realsense=true ;;
        --realsense-ros) realsense_ros=true ;;
        --opencv) opencv=true ;;
        --slam)
            slam=true
            break
            ;;
        --*)
            echo "Unknown flag: $arg" >&2
            usage >&2
            exit 2
            ;;
        *)
            echo "Unexpected argument: $arg" >&2
            usage >&2
            exit 2
            ;;
    esac
done

$vesc && ./scripts/vesc.bash
$lidar && ./scripts/lidar.bash
$ros && ./scripts/ros.bash
$driver_stack && ./scripts/driver-stack.bash

if $realsense_patch_modules; then
    ./scripts/realsense-patch-modules.bash || { [ $? -eq 10 ] && warn_not_patch=1 || exit 1; }
fi

$realsense && ./scripts/realsense.bash
$opencv && ./scripts/opencv.bash
$realsense_ros && ./scripts/realsense-ros.bash
$slam && ./scripts/slam.bash
