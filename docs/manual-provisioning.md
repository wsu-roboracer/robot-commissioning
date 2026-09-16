# Manual Provisioning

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

The user needs to be added to the `input` group:
```sh
sudo usermod -aG input "$USER"
```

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

Install pip

```sh
sudo apt install python3-pip
```

Install Jetson Stats Package

```sh
sudo pip install -U jetson-stats
```

Reboot the Jetson Nano

```sh
sudo reboot
```

Edit the .bashrc file to add the jeson-ai-lab file to the pip index, add the following line to the end of the file:

```
export PIP_INDEX_URL=https://pypi.jetson-ai-lab.io/jp6/cu126
```

Source the .bashrc file

```sh
source ~/.bashrc
```

Install opencv python

```sh
pip install opencv-python
```

Install dependencies

```sh
sudo apt install libhdf5-dev
sudo apt install libtesseract-dev
sudo apt install libatlas-base-dev
```


## Realsense ROS

For these instructions we will use the [realsense-ros repository on
GitHub](https://github.com/realsenseai/realsense-ros).

Navigate to the f1tenth_ws

```sh
cd ~/f1tenth_ws/src
```

Clone the realsense-ros repository

```sh
git clone https://github.com/realsenseai/realsense-ros.git -b ros2-master
cd ~/f1tenth_ws
```

Install dependencies:

```
rosdep update
rosdep install -i --from-path src --rosdistro $ROS_DISTRO --skip-keys=librealsense2 -y
```

Build the workspace:

```sh
colcon build --symlink-install
```

> If you get an error like:
> ```
> The imported target "opencv_core" references the file
>    "/usr/lib/libopencv_core.so.4.8.0"
> but this file does not exist.  Possible reasons include:"CMake Error at /usr/lib/cmake/opencv4/OpenCVModules.cmake:172 (message):"
> ...
> ```
> Try running
> ```sh
> sudo apt install libopencv-dev=4.5.4+dfsg-9ubuntu4
> ```
> And run `colcon build --symlink-install` again. More information can be
> found at [this GitHub
> issue](https://github.com/realsenseai/realsense-ros/issues/3203)

Source the workspace:

```sh
source ~/f1tenth_ws/install/setup.bash
```

Start the Camera Node with Run or Launch:

- Run the realsense node:

  ```sh
  ros2 run realsense2_camera realsense2_camera_node
  ## or, with parameters, for example - temporal and spatial filters are enabled:
  #ros2 run realsense2_camera realsense2_camera_node --ros-args -p enable_color:=false -p spatial_filter.enable:=true -p temporal_filter.enable:=true
  ```

- Launch the realsense node:

  ```sh
  ros2 launch realsense2_camera rs_launch.py
  ros2 launch realsense2_camera rs_launch.py depth_module.depth_profile:=1280x720x30 pointcloud.enable:=true
  ```

ROS2(Robot) vs Optical(Camera) Coordination Systems:

Point Of View: - Imagine we are standing behind of the camera, and looking
forward. - Always use this point of view when talking about coordinates, left
vs right IRs, position of sensor, etc..

![realsense ros coordinate system](https://weber-agv.github.io/f1tenth_coursekit/_images/coordinates_camera.png)

- ROS2 Coordinate System: (X: Forward, Y:Left, Z: Up)
- Camera Optical Coordinate System: (X: Right, Y: Down, Z: Forward)
- References: REP-0103, REP-0105
- All data published in our wrapper topics is optical data taken directly from
  our camera sensors.
- static and dynamic TF topics publish optical CS and ROS CS to give the user
  the ability to move from one CS to other CS.

Add the following lines at the end of `~/.bashrc`.

```sh
#These are for the realsense camera
alias cam='ros2 launch realsense2_camera rs_launch.py camera_name:=rs'

#This is an example of the pointcloud
alias point_cloud='ros2 launch realsense2_camera rs_pointcloud_launch.py'
```

Save and close the file.

Run the bringup launch file

ros2-image-view to test camera is working, if it doesn't detect, check camera
connections

## SLAM

### Install SLAM Toolbox

#### 1️⃣ Install the SLAM Toolbox package

```sh
sudo apt update
sudo apt install ros-humble-slam-toolbox
```

> Note:
>
> If you get an apt lock error mentioning packagekitd, stop it and try again:
>
> ```sh
> sudo systemctl stop packagekit
> sudo systemctl disable packagekit
> sudo apt update
> sudo apt install -y ros-humble-slam-toolbox
> ```

#### 2️⃣ Add an alias to your `~/.bashrc` to launch SLAM Toolbox

```bash
alias slam='ros2 launch slam_toolbox online_async_launch.py slam_params_file:=${HOME}/f1tenth_ws/src/f1tenth_system/f1tenth_stack/config/f1tenth_online_async.yaml'
```

After editing ~/.bashrc:

```sh
source ~/.bashrc
```

Open a new terminal to verify the alias works.

### Install pip (Required for rosdep)

Some dependencies require pip to be installed.

#### 1️⃣ Install pip

```sh
sudo apt update
sudo apt install -y python3-pip
```

#### 2️⃣ Verify pip installation

```sh
pip3 --version
```

### Install range_libc

#### 1️⃣ Install Cython (required)

```sh
sudo python3 -m pip install Cython
```

#### 2️⃣ Install range_libc with CUDA support

```sh
cd ~/f1tenth_ws/src/f1tenth_system/range_libc/pywrapper
sudo WITH_CUDA=ON python3 setup.py install
```

##### Fix: CUDA / range_libc Build Error

If you encounter a CUDA compilation error when building range_libc on a Jetson
Orin, use the following fix script.

###### 1️⃣ Create the Script

Create the file `~/f1tenth_ws/src/range_libc/fix_range_libc.sh`:

```sh
nano ~/f1tenth_ws/src/range_libc/fix_range_libc.sh
```

Paste in the following script:

```bash
#!/bin/bash
# Fix and build range_libc with CUDA for Jetson Orin (sm_87)
# Run from: ~/f1tenth_ws/src/range_libc/pywrapper/

set -e

if [ ! -f "setup.py" ]; then
    echo "ERROR: Run this script from range_libc/pywrapper/"
    echo "  cd ~/f1tenth_ws/src/range_libc/pywrapper && bash fix_range_libc.sh"
    exit 1
fi

echo "Patching setup.py..."

# 1. Remove -march=native (nvcc doesn't support it)
sed -i 's/"-march=native", //' setup.py

# 2. Remove bogus gcc-8 flags (gcc-8 is not installed on these systems)
sed -i '/gcc-8\|g++-8/d' setup.py

# 3. Update CUDA arch from sm_62 (TX2) to sm_87 (Orin NX / Orin Nano)
sed -i 's/-arch=sm_62/-arch=sm_87/' setup.py

# 4. Fix _compile so non-.cu files are explicitly routed to gcc (not nvcc)
python3 - <<'PYEOF'
with open('setup.py', 'r') as f:
    content = f.read()

old = (
    "        else:\n"
    "            postargs = extra_postargs['gcc']\n"
    "        # postargs = extra_postargs#['gcc']\n"
    "\n"
    "        super(obj, src, ext, cc_args, postargs, pp_opts)\n"
    "        # reset the default compiler_so, which we might have changed for cuda\n"
    "        self.compiler_so = default_compiler_so"
)
new = (
    "        else:\n"
    "            # explicitly reset to gcc for all non-.cu files\n"
    "            self.set_executable('compiler_so', default_compiler_so)\n"
    "            postargs = extra_postargs['gcc']\n"
    "\n"
    "        super(obj, src, ext, cc_args, postargs, pp_opts)\n"
    "        # reset the default compiler_so, which we might have changed for cuda\n"
    "        self.set_executable('compiler_so', default_compiler_so)"
)

if old in content:
    content = content.replace(old, new)
    with open('setup.py', 'w') as f:
        f.write(content)
    print("  [OK] Fixed _compile compiler routing")
elif "set_executable('compiler_so', default_compiler_so)" in content:
    print("  [SKIP] _compile routing already fixed")
else:
    print("  [WARN] Could not match _compile pattern - check setup.py manually")
PYEOF

echo "Building with CUDA (this takes a minute)..."
sudo rm -rf build/
sudo env WITH_CUDA=ON python3 setup.py install

echo "Done! range_libc installed with CUDA support."
```

###### 2️⃣ Make It Executable

```sh
chmod +x ~/f1tenth_ws/src/range_libc/fix_range_libc.sh
```

###### 3️⃣ Run the Script

Navigate to the pywrapper directory first, then run the script:

```sh
cd ~/f1tenth_ws/src/range_libc/pywrapper
bash ../fix_range_libc.sh
```

> Note
>
> The script must be run from inside the pywrapper/ directory — it checks for
> setup.py in the current folder and will exit with an error if not found.
