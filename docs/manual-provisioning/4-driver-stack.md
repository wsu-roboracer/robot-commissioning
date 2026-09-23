# Driver Stack:

## Install ROS

### Setup Sources

See [the official ROS
documentation](https://docs.ros.org/en/humble/Installation/Ubuntu-Install-Debs.html)
for more information.

You will need to add the ROS 2 apt repository to your system.

First ensure that the [Ubuntu Universe
repository](https://help.ubuntu.com/community/Repositories/Ubuntu) is enabled.

```sh
sudo apt install software-properties-common
sudo add-apt-repository universe
```

The [ros-apt-source](https://github.com/ros-infrastructure/ros-apt-source/)
packages provide keys and apt source configuration for the various ROS
repositories.

Installing the ros2-apt-source package will configure ROS 2 repositories for
your system. Updates to repository configuration will occur automatically when
new versions of this package are released to the ROS repositories.

```sh
sudo apt update && sudo apt install curl -y
export ROS_APT_SOURCE_VERSION=$(curl -s https://api.github.com/repos/ros-infrastructure/ros-apt-source/releases/latest | grep -F "tag_name" | awk -F'"' '{print $4}')
curl -L -o /tmp/ros2-apt-source.deb "https://github.com/ros-infrastructure/ros-apt-source/releases/download/${ROS_APT_SOURCE_VERSION}/ros2-apt-source_${ROS_APT_SOURCE_VERSION}.$(. /etc/os-release && echo ${UBUNTU_CODENAME:-${VERSION_CODENAME}})_all.deb"
sudo dpkg -i /tmp/ros2-apt-source.deb
```

### Install ROS 2 Packages

Update and upgrade your system:

```sh
sudo apt update && sudo apt upgrade
```

Install the ROS 2 packages:

```sh
sudo apt install ros-humble-ros-base ros-dev-tools
```

Add the following line to `~/.bashrc`:

```bash
source /opt/ros/humble/setup.bash
```

## Install rosdep

https://docs.ros.org/en/humble/Installation/Alternatives/Ubuntu-Install-Binary.html#installing-and-initializing-rosdep

```
sudo apt install -y python3-rosdep python3-pip
```

## Setup F1TENTH Driver Stack

https://f1tenth.readthedocs.io/en/main/getting_started/firmware/drive_workspace.html#installing-the-f1tenth-driver-stack

### Create a workspace

```sh
cd ~
mkdir -p f1tenth_ws/src
```

### Move to workspace

```sh
cd f1tenth_ws
colcon build
```

### Clone the repo

```sh
cd src
git clone --branch humble-devel --recurse-submodules --remote-submodules https://github.com/Weber-AGV/f1tenth_system
```

### Install dependencies

```sh
cd $HOME/f1tenth_ws
sudo rosdep init
rosdep update
```

### Install missing dependencies

Ensure the missing asio_cmake_module dependency is installed. Use rosdep to
install all necessary dependencies for the vesc_driver package:

```sh
rosdep install --from-paths src --ignore-src -r -y
```

### Check your ROS 2 installation

Verify that the required ROS 2 packages (io_context and asio_cmake_module) are installed:

```sh
sudo apt update && sudo apt install ros-humble-io-context ros-humble-asio-cmake-module
```

### Build

```sh
sudo apt install cuda-toolkit
colcon build --symlink-install
source ~/.bashrc
```

## .bashrc

Add these to `~/.bashrc`:

```bash
source ~/f1tenth_ws/install/setup.bash

alias bringup='ros2 launch f1tenth_stack bringup_launch.py'
```
