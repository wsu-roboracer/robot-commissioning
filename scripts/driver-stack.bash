#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." &> /dev/null && pwd)
source "$ROOT_DIR/lib/env.bash"

main() {
    echo -e "\nDriver Stack Install and Setup"
    echo -e "------------------------------\n"

    cd ~
    mkdir -p f1tenth_ws/src

    cd ./f1tenth_ws
    colcon build

    cd src

    sudo rm -rf ./f1tenth_system

    if ! git clone --branch humble-devel --recurse-submodules --remote-submodules https://github.com/Weber-AGV/f1tenth_system; then
        echo "git clone failed"
        echo "Install process terminating" >&2
        exit 1
    fi

    cd "$HOME/f1tenth_ws"

    sudo rm -f "/etc/ros/rosdep/sources.list.d/20-default.list"

    sudo rosdep init
    rosdep update

    rosdep install --from-paths src --ignore-src -r -y

    apt_update && apt_install ros-humble-io-context ros-humble-asio-cmake-module

    apt_install cuda-toolkit
    colcon build --symlink-install

    SOURCE_SETUP="source ~/f1tenth_ws/install/setup.bash"
    ALIAS_BRINGUP="alias bringup='ros2 launch f1tenth_stack bringup_launch.py'"

    grep -qxF "$SOURCE_SETUP" ~/.bashrc || echo "$SOURCE_SETUP" >> ~/.bashrc
    grep -qxF "$ALIAS_BRINGUP" ~/.bashrc || echo "$ALIAS_BRINGUP" >> ~/.bashrc

    sudo usermod -aG input "$USER"
}

main
