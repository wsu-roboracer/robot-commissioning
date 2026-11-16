#!/usr/bin/env bash
set -euo pipefail
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/lib/env.bash"

usage() {
    cat << EOF
usage: $(basename "$0") [options]
       $(basename "$0") --f1tenth|--roboracer --from=<step>

options:
    --f1tenth, --roboracer          Runs through the entire F1Tenth / RoboRacer install and setup process starting with
                                    VESC and ending with SLAM

    -h, --help                      show this help message and exit
        --vesc                      creates and activates udev rules for the VESC
        --lidar                     establishes a network connection with the Hokuyo LiDAR
        --ros                       downloads the ROS2 repository and installs ROS2 on the robot
        --driver-stack              downloads and installs the F1Tenth / RoboRacer driver stack
        --realsense-patch-modules   patches RealSense Modules
        --realsense                 installs librealsense SDK
        --opencv                    installs OpenCV dependencies
        --realsense-ros             installs the ROS2 interface for the RealSense camera
        --slam                      installs and sets up the ROS2 SLAM toolbox
        --from=<step>               run <step> and every step after it;
                                    <step> is a name or a number starting with 1;
                                    thus,
                                        './install.bash --f1tenth --from=vesc' and
                                        './install.bash --roboracer --from=1'
                                    are equivalent to both each other and to
                                        './install.bash --f1tenth'

steps (execution order):
    F1Tenth / RoboRacer:
        1) vesc
        2) lidar
        3) ros
        4) driver-stack
        5) realsense-patch-modules
        6) realsense
        7) opencv
        8) realsense-ros
        9) slam
EOF
}

if [[ $# -eq 0 ]]; then
    echo "install.bash - robot-commissioning utility"
    echo "run './install.bash --f1tenth' or './install.bash --roboracer' to run the full install and setup for the F1Tenth / RoboRacer cars"
    echo "run './install.bash -h' or './install.bash' --help to see full usage"
    exit 0
fi

# May be refactored to STEPS with the --f1tenth|--roboracer flag setting these as the steps based on a conditional
# This way --turtlebot could be supported with different steps
F1RR_STEPS=(
    vesc
    lidar
    ros
    driver-stack
    realsense-patch-modules
    realsense
    opencv
    realsense-ros
    slam
)

# Handles standard sequence for F1Tenth RoboRacer build
declare -A step_on=()
for s in "${F1RR_STEPS[@]}"; do
    step_on[$s]=false
done

# Stores sequence of step flags
declare -a selected_steps=()

mark_step() {
    local s=$1
    [[ ${step_on[$s]:-false} == true ]] && return 0
    step_on[$s]=true
    selected_steps+=("$s")
}

all=false
help=false
from_ref=""
from_set=false
step_flags=0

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

resolve_step_index() {
    local ref=$1 n i
    if [[ $ref =~ ^[0-9]+$ ]]; then
        n=$((10#$ref))
        ((n >= 1 && n <= ${#F1RR_STEPS[@]})) && {
            echo $((n - 1))
            return 0
        }
        return 1
    fi

    for i in "${!F1RR_STEPS[@]}"; do
        [[ ${F1RR_STEPS[$i]} == "$ref" ]] && {
            echo "$i"
            return 0
        }
    done
    return 1
}

while [[ $# -gt 0 ]]; do
    arg=$1
    shift
    case "$arg" in
        -h | --help) help=true ;;
        --f1tenth | --roboracer) all=true ;;
        --from=*)
            from_ref=${arg#--from=}
            if [[ -z $from_ref ]]; then
                echo "Error: '--from=' requires a step name or number" >&2
                echo "Valid steps (in standard execution order): ${F1RR_STEPS[*]}" >&2
                exit 2
            fi
            from_set=true
            ;;
        --from)
            echo "Error --from requries =<step> form e.g. ('--from=ros' or '--from=3')" >&2
            echo "Valid steps (in standard execution order): ${F1RR_STEPS[*]}" >&2
            usage >&2
            exit 2
            ;;
        --vesc) mark_step vesc ;;
        --lidar) mark_step lidar ;;
        --ros) mark_step ros ;;
        --driver-stack) mark_step driver-stack ;;
        --realsense-patch-modules) mark_step realsense-patch-modules ;;
        --realsense) mark_step realsense ;;
        --opencv) mark_step opencv ;;
        --realsense-ros) mark_step realsense-ros ;;
        --slam) mark_step slam ;;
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

selectors=0
$help && selectors=$((selectors + 1))
$all && selectors=$((selectors + 1))

if $help; then
    usage
    exit 0
fi

if [[ -n $from_ref ]]; then
    if ! $all; then
        echo "Error: --from=<step> needs to be proceeded by --f1tenth or --roboracer" >&2
        usage >&2
        exit 2
    fi

    any_step=false
    for k in "${!step_on[@]}"; do
        [[ ${step_on[$k]} == true ]] && {
            any_step=true
            break
        }
    done
    if $any_step; then
        echo "Error: --from=<step> cannot be combined with step flags" >&2
        usage >&2
        exit 2
    fi

    if ! start_idx=$(resolve_step_index "$from_ref"); then
        echo "Error: unknown step '$from_ref'" >&2
        echo "Valid steps (in standard execution order): ${F1RR_STEPS[*]}" >&2
        echo "Or use a number 1-${#F1RR_STEPS[@]}" >&2
        exit 2
    fi
    for ((i = start_idx; i < ${#F1RR_STEPS[@]}; i++)); do
        run_step "${F1RR_STEPS[$i]}"
    done
fi

if $all; then
    echo "Running full F1Tenth / RoboRacer install and setup..."
    echo -e "-----------------------------------------------------\n"
    for s in "${F1RR_STEPS[@]}"; do
        run_step "$s"
    done
    exit 0
fi

for s in "${selected_steps[@]}"; do
    run_step "$s"
done
