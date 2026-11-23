#!/usr/bin/env bash
set -euo pipefail
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/lib/env.bash"

usage() {
    cat << EOF

usage: $(basename "$0") [options]
       $(basename "$0") [builds] --from=<step>

builds:
    --f1tenth, --roboracer          Runs through the entire F1Tenth / RoboRacer install and setup process starting with VESC and ending with SLAM
    --turtlebot                     EXPERIMENTAL: Will run through the entire TurtleBot install and setup process
                                    NOTE:         The steps given are currently just an example, the precise steps will almost certainly vary somewhat in the final implementation

options:
    utilities:
        -h, --help                  show this help message and exit, supercedes all other options
        -y, --yes                   silences the prompt to the user to run subsequent steps, set automatically with multiple step flags

    step flags:
        --vesc                      creates and activates udev rules for the VESC
        --lidar                     establishes a network connection with the Hokuyo LiDAR
        --ros                       downloads the ROS2 repository and installs ROS2 on the robot
        --driver-stack              downloads and installs the F1Tenth / RoboRacer driver stack
        --realsense-patch-modules   patches RealSense Modules
        --realsense                 installs librealsense SDK
        --opencv                    installs OpenCV dependencies
        --realsense-ros             installs the ROS2 interface for the RealSense camera
        --slam                      installs and sets up the ROS2 SLAM toolbox

                                        NOTE: These flags run in the sequence in which the user enters them,
                                              so './install.bash --slam --opencv --ros' will run the slam script,
                                              then the opencv script, then the ros script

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

    Turtlebot (EXPERIMENTAL):
        1) ros
        2) driver-stack
        3) slam

EOF
}

if [[ $# -eq 0 ]]; then
    echo "install.bash - robot-commissioning utility"
    echo "run './install.bash --f1tenth -y' or './install.bash --roboracer -y' to run the full install and setup for the F1Tenth / RoboRacer cars"
    echo "run './install.bash -h' or './install.bash' --help to see full usage"
    exit 0
fi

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

# The final TurtleBot Steps will mostl likely differ from this
TB_STEPS=(
    ros
    driver-stack
    slam
)

declare -A BUILD_STEPS=(
    [f1tenth]=F1RR_STEPS
    [turtlebot]=TB_STEPS
)

# Stores sequence of step flags
declare -a selected_steps=()

mark_step() {
    assume_yes=true
    local s=$1 existing
    for existing in "${selected_steps[@]}"; do
        [[ $existing == "$s" ]] && return 0
    done
    selected_steps+=("$s")
}

build=""
from_ref=""

assume_yes=false

confirm() {
    local prompt=$1 reply
    if $assume_yes || [[ ! -t 0 ]]; then
        return 0
    fi

    while :; do
        read -r -p "$prompt [y/N] " reply || return 1 # EOF / Ctrl-D -> decline
        case ${reply,,} in
            y | yes) return 0 ;;
            '' | n | no) return 1 ;;
            *) printf 'Please confirm y or N:\n' >&2 ;;
        esac
    done
}

run_sequence() {
    local s first=true
    for s in "$@"; do
        if $first; then
            first=false
        elif ! confirm "Run '$s'?"; then
            printf 'Stopped before step: %s\n' "$s"
            exit 0
        fi
        run_step "$s"
    done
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

resolve_step_index() {
    local ref=$1 n i
    if [[ $ref =~ ^[0-9]+$ ]]; then
        n=$((10#$ref))
        ((n >= 1 && n <= ${#STEPS[@]})) && {
            echo $((n - 1))
            return 0
        }
        return 1
    fi

    for i in "${!STEPS[@]}"; do
        [[ ${STEPS[$i]} == "$ref" ]] && {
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
        -h | --help)
            usage
            exit 0
            ;;
        -y | --yes) assume_yes=true ;;
        # builds
        --f1tenth | --roboracer) build="f1tenth" ;;
        --turtlebot) build="turtlebot" ;;
        # --from flag
        --from=*)
            from_ref=${arg#--from=}
            if [[ -z $from_ref ]]; then
                echo "Error: '--from=' requires a step name or number" >&2
                usage >&2
                exit 2
            fi
            ;;
        --from)
            echo "Error --from requries =<step> form e.g. ('--from=ros' or '--from=3')" >&2
            usage >&2
            exit 2
            ;;
        # step flags
        --vesc) mark_step vesc ;;
        --lidar) mark_step lidar ;;
        --ros) mark_step ros ;;
        --driver-stack) mark_step driver-stack ;;
        --realsense-patch-modules) mark_step realsense-patch-modules ;;
        --realsense) mark_step realsense ;;
        --opencv) mark_step opencv ;;
        --realsense-ros) mark_step realsense-ros ;;
        --slam) mark_step slam ;;
        *)
            echo "Unexpected argument or flag: $arg" >&2
            usage >&2
            exit 2
            ;;
    esac
done

if [[ -n $build ]]; then
    if [[ -z ${BUILD_STEPS[$build]:-} ]]; then
        echo "Error: internal — no step list registered for build '$build'" >&2
        exit 2
    fi
    declare -n STEPS="${BUILD_STEPS[$build]}"
fi

if [[ -n $build && ${#selected_steps[@]} -gt 0 ]]; then
    echo "Error: build flags (--f1tenth | --roboracer | --turtlebot) cannot be paired with step flags" >&2
    usage >&2
    exit 2
fi

if [[ -n $from_ref ]]; then
    if [[ -z $build ]]; then
        echo "Error: --from=<step> needs to be preceeded by --f1tenth or --roboracer" >&2
        usage >&2
        exit 2
    fi

    if ! start_idx=$(resolve_step_index "$from_ref"); then
        echo "Error: unknown step '$from_ref'" >&2
        echo "Valid steps (in standard execution order): ${STEPS[*]}" >&2
        echo "Or use a number 1-${#STEPS[@]}" >&2
        exit 2
    fi

    run_sequence "${STEPS[@]:start_idx}"
    exit 0
fi

if [[ -n $build ]]; then
    echo "Running full $build install and setup..."
    echo -e "-----------------------------------------------------\n"
    run_sequence "${STEPS[@]}"
    exit 0
fi

run_sequence "${selected_steps[@]}"
