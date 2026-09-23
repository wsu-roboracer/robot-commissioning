# Robot Commissioning Project

Setup instructions are currently at
[https://weber-agv.github.io/f1tenth_coursekit/setup/vesc_setup.html](https://weber-agv.github.io/f1tenth_coursekit/setup/vesc_setup.html)
[https://roboracer.ai/build](https://roboracer.ai/build). Instructions may be
scattered, possibly work w/ website team to clean up instructions.

Installing the OS and connecting it to the network will likely be (somewhat)
manual:

## Installing OS

https://www.youtube.com/watch?v=q4fGac-nrTI and
https://www.youtube.com/watch?v=q4fGac-nrTI and
https://docs.nvidia.com/jetson/orin-nano-devkit/user-guide/latest/setup_bsp.html

Potential to script flashing:
https://docs.nvidia.com/jetson/orin-nano-devkit/user-guide/latest/setup_bsp.html#option-3-flash-script

- Install NVIDIA SDK Manager on Ubuntu host
- https://docs.nvidia.com/jetson/orin-nano-devkit/user-guide/latest/setup_bsp.html#option-2-nvidia-sdk-manager
- Create NVIDIA developer account
- Login to the SDK Manager
- Connect the Jetson to the machine with the USB C port and turn on the Jetson
  in recovery mode by bridging pin 9 and pin 10
- Select "Jetson Orin Nano \[8GB developer kit version\]"
- Unselect "Host Machine" so only the Jetson is selected
- Select latest SDK version JetPack 6.x.x for ROS Humble Hawksbill
- Make sure no additional SDKs are selected
    - If you get an signature key error when selecting continue, see [this
      page](https://discourse.openrobotics.org/t/ros-signing-key-migration-guide/43937)
      for a possible solution.
- On the next page, unselect "Jetson Runtime Components" and "Jetson SDK
  Components"
- Accept the terms and continue
- When asked, set "OEM Configuration" to "Runtime" and "Storage Device" to
  NVMe

### Network

In the GUI, select and enter the password for the network. To set the static IP, run:

```sh
sudo nmcli c mod turtlebot_network ipv4.method manual
sudo nmcli c mod turtlebot_network ipv4.addresses 192.168.1.2XX/24
sudo nmcli c mod turtlebot_network ipv4.gateway 192.168.1.1
sudo nmcli c mod turtlebot_network ipv4.dns 192.168.1.1
```

Replace `XX` with the robot number.

## VESC:

VESC is through USB, udev rule to help linux create persistant symlink

```sh
printf 'KERNEL=="ttyACM[0-9]*", ACTION=="add", ATTRS{idVendor}=="0483", ATTRS{idProduct}=="5740", MODE="0666", GROUP="dialout", SYMLINK+="sensors/vesc"\n' | sudo tee /etc/udev/rules.d/99-vesc.rules >/dev/null
sudo udevadm control --reload-rules
sudo udevadm trigger
```

## LIDAR:

LIDAR connects over ethernet, create connection w/ NetworkManager

```sh
sudo nmcli connection add type ethernet con-name Hokuyo ifname enP8p1s0 ipv4.addresses 192.168.0.15/24 ipv4.gateway 192.168.0.10 ipv4.method manual
if ! grep -Fqx 'alias lidar="ping 192.168.0.10"' "$HOME/.bashrc"; then '"'echo 'alias lidar="ping 192.168.0.10"' >> "$HOME/.bashrc"; fi;
```

## Driver Stack:

### Install ROS

Follow https://docs.ros.org/en/humble/Installation/Ubuntu-Install-Debs.html
until "Install ROS 2 Packages":

```
sudo apt install software-properties-common
sudo add-apt-repository universe
sudo apt update && sudo apt install curl -y
export ROS_APT_SOURCE_VERSION=$(curl -s https://api.github.com/repos/ros-infrastructure/ros-apt-source/releases/latest | grep -F "tag_name" | awk -F'"' '{print $4}')
curl -L -o /tmp/ros2-apt-source.deb "https://github.com/ros-infrastructure/ros-apt-source/releases/download/${ROS_APT_SOURCE_VERSION}/ros2-apt-source_${ROS_APT_SOURCE_VERSION}.$(. /etc/os-release && echo ${UBUNTU_CODENAME:-${VERSION_CODENAME}})_all.deb"
sudo dpkg -i /tmp/ros2-apt-source.deb
sudo apt update
sudo apt upgrade
sudo apt install ros-humble-ros-base ros-dev-tools
if ! grep -Fqx 'source /opt/ros/humble/setup.bash' "$HOME/.bashrc"; then echo 'source /opt/ros/humble/setup.bash' >> "$HOME/.bashrc"; fi;
```

### Install rosdep

https://docs.ros.org/en/humble/Installation/Alternatives/Ubuntu-Install-Binary.html#installing-and-initializing-rosdep

```
sudo apt install -y python3-rosdep
rosdep update
```

### Setup F1TENTH Driver Stack

https://f1tenth.readthedocs.io/en/main/getting_started/firmware/drive_workspace.html#installing-the-f1tenth-driver-stack


```sh
mkdir -p "$HOME/f1tenth_ws/src"
cd "$HOME/f1tenth_ws/"
colcon build
cd "$HOME/f1tenth_ws/src"
git clone --branch humble-devel --recurse-submodules --remote-submodules https://github.com/Weber-AGV/f1tenth_system
cd "$HOME/f1tenth_ws"
sudo rosdep init
rosdep update
rosdep install --from-paths src --ignore-src -r -y
sudo apt update && sudo apt install ros-humble-io-context ros-humble-asio-cmake-module cuda-toolkit
colcon build --symlink-install
source ~/.bashrc
```

old:
```sh
# git submodule update --init --recursive --remote
rosdep update --include-eol --rosdistro=humble
rosdep install --include-eol --from-paths src -i -y --rosdistro=humble
rosdep install --from-paths src --ignore-src -r -y
sudo apt update && sudo apt install ros-humble-io-context ros-humble-asio-cmake-module
colcon build --symlink-install
```

TODO: Shorten these steps into what is strictly needed.

## Calibration:

Probably won't be able to do in script, but look into it.

Our documentation seems very incomplete, look at the official roboracer docs
for more info.

## Remote Desktop

### NoMachine (Deprecated):

NoMachine server 10 and later require a license. We can use an older version
of NoMachine server to continue using a free version. Older versions are not
hosted by NoMachine, but you can find an older, free version in this repo at
`assets/nomachine.deb`. Install it with `sudo dpkg -i nomachine.deb`.

### TODO: FIND ALTERNATIVE

## Realsense D435i

All of the steps at
https://weber-agv.github.io/f1tenth_coursekit/setup/info_realsense_d435i.html
appear to work up to "Build the Modules".

The "Build the Modules:" step fails, due to kernel version mismatch (script
expects 5.15.148-tegra, we're on 5.15.199-tegra). Instructions for manually
building is here:
https://github.com/jetsonhacks/jetson-orin-librealsense/blob/main/build/Build_librealsense.md.
Apply patches, run
`~/jetson-orin-kernel-builder/scripts/make_kernel_modules.sh`.

To install the modules:
```sh
sudo cp /usr/src/kernel/kernel-jammy-src/drivers/media/usb/uvc/uvcvideo.ko /lib/modules/5.15.199-tegra/kernel/drivers/media/usb/uvc/uvcvideo.ko
sudo cp /usr/src/kernel/kernel-jammy-src/drivers/iio/accel/hid-sensor-accel-3d.ko /lib/modules/5.15.199-tegra/kernel/drivers/iio/accel/hid-sensor-accel-3d.ko
sudo cp /usr/src/kernel/kernel-jammy-src/drivers/iio/common/hid-sensors/hid-sensor-iio-common.ko /lib/modules/5.15.199-tegra/kernel/drivers/iio/common/hid-sensors/hid-sensor-iio-common.ko
sudo cp /usr/src/kernel/kernel-jammy-src/drivers/hid/hid-sensor-hub.ko /lib/modules/5.15.199-tegra/kernel/drivers/hid/hid-sensor-hub.ko
sudo cp /usr/src/kernel/kernel-jammy-src/drivers/iio/common/hid-sensors/hid-sensor-trigger.ko /lib/modules/5.15.199-tegra/kernel/drivers/iio/common/hid-sensors/hid-sensor-trigger.ko
sudo cp /usr/src/kernel/kernel-jammy-src/drivers/iio/gyro/hid-sensor-gyro-3d.ko /lib/modules/5.15.199-tegra/kernel/drivers/iio/gyro/hid-sensor-gyro-3d.ko
```

"Install librealsense" needs updated: see
https://github.com/realsensai/librealsense/blob/master/doc/distribution_linux.md#installing-the-packages
for up-to-date instructions.

```sh
# Ensure the directory exists
sudo mkdir -p /etc/apt/keyrings

# Download and dearmor
curl -sSf https://librealsense.realsenseai.com/Debian/librealsenseai.asc | \
gpg --dearmor | sudo tee /etc/apt/keyrings/librealsenseai.gpg > /dev/null

# Add the server to the list of repositories:
echo "deb [signed-by=/etc/apt/keyrings/librealsenseai.gpg] https://librealsense.realsenseai.com/Debian/apt-repo `lsb_release -cs` main" | \
sudo tee /etc/apt/sources.list.d/librealsense.list
sudo apt-get update

# Install packages:
sudo aptt install librealsense2-utils
sudo apt install librealsense2-dev
```

Instead of rebuilding the kernel and kernel modules everytime, it may be worth
building it once and distributing that image to each machine.

## OpenCV

## Realsense ROS

ros2-image-view to test camera is working, if it doesn't detect, check camera
connections

## SLAM

## Nav2

Not using Nav2, don't use
