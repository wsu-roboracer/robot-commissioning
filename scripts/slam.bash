#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." &> /dev/null && pwd)
source "$ROOT_DIR/lib/env.bash"

main() {
    echo -e "\nSLAM Install and Setup"
    echo -e "----------------------\n"

    apt_update

    if ! output=$(sudo apt install ros-humble-slam-toolbox 2>&1); then
        echo "apt install ros-humble-slam-toolbox failed" >&2
        echo "$output" >&2

        if grep -qF -e 'apt lock' -e 'error' -e 'packagekitid' <<< "$output"; then
            sudo systemctl stop packagekit
            sudo systemctl disable packagekit
            apt_update
            apt_install ros-humble-slam-toolbox
        fi
    fi

    atf ~/.bashrc \
        "alias slam='ros2 launch slam_toolbox online_async_launch.py slam_params_file:=${HOME}/f1tenth_ws/src/f1tenth_system/f1tenth_stack/config/f1tenth_online_async.yaml'"

    source ~/.bashrc

    apt_update
    # May depricate
    apt_install python3-pip

    if ! output=$(sudo python3 -m pip install Cython 2>&1); then
        echo "python3 -m pip install Cython failed" >&2
        echo "$output" >&2
        exit 1
    fi

    cd ~/f1tenth_ws/src/f1tenth_system/range_libc/pywrapper

    if ! output=$(sudo WITH_CUDA=ON python3 setup.py install); then
        if grep -qF -e 'range_libc' -e 'error' <<< "$output"; then
            FROM_FILEPATH="$ROOT_DIR/lib/build/range_libc.bash"
            TO_FILEPATH="$HOME/f1tenth_ws/src/range_libc/"
            mkdir -p "$(dirname $TO_FILEPATH)"

            cp "$FROM_FILEPATH" "$TO_FILEPATH"

            chmod +x "$TO_FILEPATH"

            cd ~/f1tenth_ws/src/range_libc/pywrapper
            ../fix_range_libc.sh
        fi
    fi
}

main
