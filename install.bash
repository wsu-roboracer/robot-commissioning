#!/usr/bin/env bash
set -euo pipefail
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/lib/env.bash"

usage() {
    cat << EOF

usage: $(basename "$0") [options]

options:
    builds:
        -i, --interactive               Prompts the user with each step to determine which steps to run prior to running any of the install steps
        --f1tenth, --roboracer          Runs through the entire F1Tenth / RoboRacer install and setup process starting with VESC and ending with SLAM
        --turtlebot                     Yet to be implemented. Run the script in interactive and select the appropriate steps

    utilities:
        -h, --help                      show this help message and exit, supercedes all other options

    step flags:
        --xrdp                      installs and configures xrdp for remote desktop
        --vesc                      creates and activates udev rules for the VESC
        --lidar                     establishes a network connection with the Hokuyo LiDAR
        --ros                       downloads the ROS2 repository and installs ROS2 on the robot
        --driver-stack              downloads and installs the F1Tenth / RoboRacer driver stack
        --realsense-patch-modules   patches RealSense Modules
        --realsense                 installs librealsense SDK
        --opencv                    installs OpenCV dependencies
        --realsense-ros             installs the ROS2 interface for the RealSense camera
        --slam                      installs and sets up the ROS2 SLAM toolbox

                                    NOTE: step flags cannot be used with a build or interactive mode, and only one step flag can be used at a time

steps:
    F1Tenth / RoboRacer:
        1) xrdp
        2) vesc
        3) lidar
        4) ros
        5) driver-stack
        6) realsense-patch-modules
        7) realsense
        8) opencv
        9) realsense-ros
        10) slam

EOF
}

help_message() {
    echo "run './install.bash -h' or './install.bash' --help to see full usage"
}

if [[ $# -eq 0 ]]; then
    echo "install.bash - robot-commissioning utility"
    echo "run './install.bash --f1tenth' or './install.bash --roboracer' to run the full install and setup for the F1Tenth / RoboRacer cars"
    echo "or run './install.bash -i' or './install.bash --interactive' to select install steps manually"
    help_message >&2
    exit 0
fi

for arg in "$@"; do
    if [[ $arg == "-h" || $arg == "--help" ]]; then
        usage
        exit 0
    fi
done

xrdp=false
vesc=false
lidar=false
ros=false
driver_stack=false
realsense_patch_modules=false
realsense=false
opencv=false
realsense_ros=false
slam=false

interactive=false
build=""
step_flag=false

# Read Install Step Prompt
risp() {
    local step_name=$1
    local -n step=$2
    local reply
    read -r -p "Would you like to run the $step_name install step? [y/N] " reply || return 1 # EOF / Ctrl-D -> decline
    case ${reply,,} in
        y | yes)
            step=true
            return 0
            ;;
        '' | n | no) return 0 ;;
        *) printf 'Please confirm y or N:\n' >&2 ;;
    esac
}

# Prompt for All Install Steps
pais() {
    echo "Please select which steps you wish to run"
    printf "%s\n" "-----------------------------------------"

    risp "xrdp" xrdp
    risp "VESC" vesc
    risp "LiDAR" lidar
    risp "ROS2" ros
    risp "Driver Stack" driver_stack
    risp "RealSense Patch Modules" realsense_patch_modules
    risp "librealsense" realsense
    risp "OpenCV" opencv
    risp "RealSense ROS" realsense_ros
    risp "SLAM" slam
}

set_build() {
    if [[ $interactive == true ]]; then
        echo "A full build (--f1tenth | --roboracer | --turtlebot) cannot be selected with interactive mode" >&2
        help_message >&2
        exit 2
    fi

    local s=$1
    build="$s"
    if [[ $build == "f1tenth" ]]; then
        xrdp=true
        vesc=true
        lidar=true
        ros=true
        driver_stack=true
        realsense_patch_modules=true
        realsense=true
        opencv=true
        realsense_ros=true
        slam=true
    elif [[ $build == "turtlebot" ]]; then
        echo "An automated Turtlebot setup has yet to be implemented" >&2
        echo "Please run './install.bash -i' or './install.bash --interactive' to enter interactive mode to select and run those installation processes needed for Turtlebot."
        exit 0
    else
        printf "Unrecognized build '%s'\n" "$build" >&2
        help_message >&2
        exit 2
    fi
}

# Check for Previous Flags
cpf() {
    if [[ $interactive == true ]]; then
        echo "Step flags cannot be used with interactive mode set" >&2
        help_message >&2
        exit 2
    elif [[ -n "$build" ]]; then
        echo "Step flags cannot be used with a build set" >&2
        help_message >&2
        exit 2
    elif [[ $step_flag == true ]]; then
        echo "Only a single step flag can be set each time the program is run" >&2
        help_message >&2
        exit 2
    fi

    step_flag=true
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

run_step() {
    local s=$1
    if [[ $s == realsense-patch-modules ]]; then
        ./scripts/realsense-patch-modules.bash || { [ $? -eq 10 ] && warn_not_patch=1 || exit 1; }
    else
        ./scripts/"$s".bash
    fi
}

run_scripts() {
    $xrdp && run_step xrdp
    $vesc && run_step vesc
    $lidar && run_step lidar
    $ros && run_step ros
    $driver_stack && run_step driver-stack
    $realsense_patch_modules && run_step realsense-patch-modules
    $realsense && run_step realsense
    $opencv && run_step opencv
    $realsense_ros && run_step realsense-ros
    $slam && run_step slam
    echo -e '\nInstall script completed successfully!' >&2
    return 0
}

while [[ $# -gt 0 ]]; do
    arg=$1
    shift
    case "$arg" in
        # builds
        -i | --interactive)
            interactive=true
            pais
            ;;
        --f1tenth | --roboracer)
            set_build "f1tenth"
            ;;
        --turtlebot)
            set_build "turtlebot"
            ;;
        # step flags
        --xrdp)
            cpf
            xrdp=true
            ;;
        --vesc)
            cpf
            vesc=true
            ;;
        --lidar)
            cpf
            lidar=true
            ;;
        --ros)
            cpf
            ros=true
            ;;
        --driver-stack)
            cpf
            driver_stack=true
            ;;
        --realsense-patch-modules)
            cpf
            realsense_patch_modules=true
            ;;
        --realsense)
            cpf
            realsense=true
            ;;
        --opencv)
            cpf
            opencv=true
            ;;
        --realsense-ros)
            cpf
            realsense_ros=true
            ;;
        --slam)
            cpf
            slam=true
            ;;
        *)
            echo "Unexpected argument, mode, or flag: $arg" >&2
            help_message >&2
            exit 2
            ;;
    esac
done

run_scripts
