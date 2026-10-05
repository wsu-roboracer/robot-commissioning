#!/usr/bin/env bash

sudo apt install software-properties-common
sudo add-apt-repository universe

sudo apt update
sudo apt install curl -y

ROS_APT_SOURCE_VERSION=$(curl -s https://api.github.com/repos/ros-infrastructure/ros-apt-source/releases/latest | grep -F "tag_name" | awk -F'"' '{print $4}')

if [[ -z "$ROS_APT_SOURCE_VERSION"]]; then
    echo "Failed to fetch ROS_APT_SOURCE_VERSION" >&2
    exit 1
fi 

# curl -L -o /tmp/ros2-apt-source.deb "https://github.com/ros-infrastructure/ros-apt-source/releases/download/${ROS_APT_SOURCE_VERSION}/ros2-apt-source_${ROS_APT_SOURCE_VERSION}.$(. /etc/os-release && echo ${UBUNTU_CODENAME:-${VERSION_CODENAME}})_all.deb"

if ! curl -L -o /tmp/ros2-apt-source.deb 
    \ "https://github.com/ros-infrastructure/ros-apt-source/releases/download/${ROS_APT_SOURCE_VERSION}/ros2-apt-source_${ROS_APT_SOURCE_VERSION}.$(. /etc/os-release && echo ${UBUNTU_CODENAME:-${VERSION_CODENAME}})_all.deb"
    then 
    echo "curl failed (possible network or HTTP error)" 
    echo "/tmp/ros2-apt-source.deb not downloaded properly, removing residual files" >&2
    rm -f /tmp/ros2-apt-source.deb
    exit 1
fi

if [[! dpkg-deb --info /tmp/ros2-apt-source.deb > /dev/null 2>&1 ]]; then 
    echo "/tmp/ros2-apt-source.deb is an invalid Debian package, removing residual files"
    rm -f /tmp/ros2-apt-source.deb
    exit 1

fi 

sudo dpkg -i /tmp/ros2-apt-source.deb

sudo apt update
sudo apt upgrade

sudo apt install ros-humble-ros-base ros-dev-tools

source /opt/ros/humble/setup.bash

sudo apt install -y python3-pip
sudo apt install -y python3-rosdep

