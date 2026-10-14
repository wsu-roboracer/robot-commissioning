#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." &> /dev/null && pwd)
source "$ROOT_DIR/lib/env.bash"

main() {
    echo -e "\nROS Install and Setup"
    echo -e "---------------------\n"

    apt_install software-properties-common

    sudo add-apt-repository -y universe

    apt_update

    apt_install curl

    ROS_APT_SOURCE_VERSION=$(curl -s https://api.github.com/repos/ros-infrastructure/ros-apt-source/releases/latest | grep -F "tag_name" | awk -F'"' '{print $4}')

    if [[ -z "$ROS_APT_SOURCE_VERSION" ]]; then
        echo "Failed to fetch ROS_APT_SOURCE_VERSION, intall process terminating" >&2
        exit 1
    fi

    if
        ! curl -L -o /tmp/ros2-apt-source.deb \
            "https://github.com/ros-infrastructure/ros-apt-source/releases/download/${ROS_APT_SOURCE_VERSION}/ros2-apt-source_${ROS_APT_SOURCE_VERSION}.$(. /etc/os-release && echo ${UBUNTU_CODENAME:-${VERSION_CODENAME}})_all.deb"
    then
        echo "curl failed (possible network or HTTP error)"
        echo "/tmp/ros2-apt-source.deb not downloaded properly, removing residual files"
        echo "intall process terminating" >&2
        rm -f /tmp/ros2-apt-source.deb
        exit 1
    fi

    if ! dpkg-deb --info /tmp/ros2-apt-source.deb > /dev/null 2>&1; then
        echo "/tmp/ros2-apt-source.deb is an invalid Debian package, removing residual files"
        echo "install process terminating"
        rm -f /tmp/ros2-apt-source.deb
        exit 1
    fi

    if ! sudo dpkg -i /tmp/ros2-apt-source.deb; then
        echo "dpkg -i /tmp/ros2-apt-source.deb failed"
        echo "install process terminating" >&2
        exit 1
    fi

    apt_update

    apt_upgrade

    apt_install ros-humble-ros-base ros-dev-tools

    SOURCE_SETUP="source /opt/ros/humble/setup.bash"
    grep -qxF "$SOURCE_SETUP" ~/.bashrc || echo "$SOURCE_SETUP" >> ~/.bashrc

    apt_install python3-pip

    apt_install python3-rosdep
}

main
