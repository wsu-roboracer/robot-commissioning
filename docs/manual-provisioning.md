# Manual Provisioning

## Installing OS

- Install NVIDIA SDK Manager on Ubuntu host
- https://docs.nvidia.com/jetson/orin-nano-devkit/user-guide/latest/setup_bsp.html#option-2-nvidia-sdk-manager
- Create NVIDIA developer account
- Login to the SDK Manager
- Connect the Jetson to the machine with the USB C port and turn on the Jetson
  in recovery mode by bridging pin 9 and pin 10
- Select "Jetson Orin Nano \[8GB developer kit version\]"
- Unselect "Host Machine" so only the Jetson is selected
- Select SDK version JetPack 6.2.3 for ROS Humble Hawksbill
- Make sure no additional SDKs are selected
    - If you get an signature key error when selecting continue, see [this
      page](https://discourse.openrobotics.org/t/ros-signing-key-migration-guide/43937)
      for a possible solution.
- On the next page, unselect "Jetson Runtime Components" and "Jetson SDK
  Components"
- Accept the terms and continue
- When asked, set "OEM Configuration" to "Runtime" and "Storage Device" to
  NVMe

> **Resources**:
>
> https://www.youtube.com/watch?v=q4fGac-nrTI and
> https://docs.nvidia.com/jetson/orin-nano-devkit/user-guide/latest/setup_bsp.html

### Network

In the GUI, select and enter the password for the network. To set the static
IP, run (replacing `XX` with your robot number):

```sh
sudo nmcli c mod turtlebot_network ipv4.method manual
sudo nmcli c mod turtlebot_network ipv4.addresses 192.168.1.2XX/24
sudo nmcli c mod turtlebot_network ipv4.gateway 192.168.1.1
sudo nmcli c mod turtlebot_network ipv4.dns 192.168.1.1
```

## VESC:

### 1. udev Rules Setup

When you connect the VESC to the Jetson, the operating system will assign it a
device name of the form `/dev/ttyACMx`, where `x` is a number that depends on
the order in which devices were plugged in. For example, if you plug in the
lidar before the VESC, the lidar will be assigned `/dev/ttyACM0` and the VESC
will be assigned `/dev/ttyACM1`.

This is a problem because the car’s configuration needs to know the device
name for the VESC, and it can change every time the Jetson reboots depending
on initialization order.

Fortunately, Linux has a utility named udev that allows us to assign each
device a “virtual” name based on its vendor and product IDs. For example, we
can configure udev so the VESC is always accessible as `/dev/sensors/vesc`,
regardless of initialization order.

#### Setting Up the VESC udev Rule

```sh
sudo nano /etc/udev/rules.d/99-vesc.rules
```

```
KERNEL=="ttyACM[0-9]*", ACTION=="add", ATTRS{idVendor}=="0483", ATTRS{idProduct}=="5740", MODE="0666", GROUP="dialout", SYMLINK+="sensors/vesc"
```

> **Note**:
>
> This rule matches any device that connects on a `/dev/ttyACMx` port with the
> VESC vendor ID (`0483`) and product ID (`5740`), and creates a persistent
> symlink at `/dev/sensors/vesc`.

#### Activating the Rules

After saving the file, trigger (activate) the new rules by running:

```sh
sudo udevadm control --reload-rules
sudo udevadm trigger
```

#### Verifying the Setup

Reboot your system, then verify the VESC device is correctly mapped by running:

```sh
ls /dev/sensors
```

You should see `vesc` listed in the output.

> **Tip**:
>
> If you don’t know the vendor or product ID of a device, you can find it by
> running `lsusb` after plugging in the device. Look for the entry matching
> your device — the ID is shown in the format `XXXX:YYYY` where `XXXX` is the
> vendor ID and `YYYY` is the product ID.

## LIDAR:

### 1️⃣ Create a New Network Connection

Run the following command to create a connection named `Hokuyo` for the
`enP8p1s0` interface:

```sh
sudo nmcli connection add type ethernet con-name Hokuyo ifname enP8p1s0 ipv4.addresses 192.168.0.15/24 ipv4.gateway 192.168.0.10 ipv4.method manual
```

This sets:

- IP address: `192.168.0.15`
- Subnet mask: `/24` (equivalent to `255.255.255.0`)
- Gateway: `192.168.0.10`
- Manual IP configuration (not DHCP)

### 2️⃣ Verify the Connection

List all available connections to confirm the `Hokuyo` connection was created:

```sh
nmcli connection show
```

You should see an entry for `Hokuyo`.

### 3️⃣ Activate the Connection

Activate the newly created `Hokuyo` connection:

```sh
sudo nmcli connection up Hokuyo
```

This enables the configuration for the `enP8p1s0` interface.

### 4️⃣ Verify the Network Configuration

Check that the `enP8p1s0` interface has the correct settings:

```sh
ip addr show enP8p1s0
```

You should see the IP address `192.168.0.15` assigned to the interface.

### 5️⃣ Test the Connection

Ping the Hokuyo LiDAR at `192.168.0.10` to confirm connectivity:

```sh
ping 192.168.0.10
```

### 6️⃣ Create an Alias for Quick Lidar Ping

Add the following alias to your `~/.bashrc` for a quick shortcut to ping the
LiDAR:

```bash
alias lidar="ping 192.168.0.10"
```

Then reload your shell configuration:

```sh
source ~/.bashrc
```

Now you can test the LiDAR connection anytime by simply typing `lidar` in the
terminal.

## Driver Stack:

### Install ROS

#### Setup Sources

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

#### Install ROS 2 Packages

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

### Install rosdep

https://docs.ros.org/en/humble/Installation/Alternatives/Ubuntu-Install-Binary.html#installing-and-initializing-rosdep

```
sudo apt install -y python3-rosdep
rosdep update
```

### Setup F1TENTH Driver Stack

https://f1tenth.readthedocs.io/en/main/getting_started/firmware/drive_workspace.html#installing-the-f1tenth-driver-stack

#### Create a workspace

```sh
cd ~
mkdir -p f1tenth_ws/src
```

#### Move to workspace

```sh
cd f1tenth_ws
colcon build
```

#### Clone the repo

```sh
cd src
git clone --branch humble-devel --recurse-submodules --remote-submodules https://github.com/Weber-AGV/f1tenth_system
```

#### Install dependencies

```sh
cd $HOME/f1tenth_ws
sudo rosdep init
rosdep update
```

#### Install missing dependencies

Ensure the missing asio_cmake_module dependency is installed. Use rosdep to install all necessary dependencies for the vesc_driver package:

```sh
rosdep install --from-paths src --ignore-src -r -y
```

#### Check your ROS 2 installation

Verify that the required ROS 2 packages (io_context and asio_cmake_module) are installed:

```sh
sudo apt update && sudo apt install ros-humble-io-context ros-humble-asio-cmake-module cuda-toolkit
```

#### Build

```sh
colcon build --symlink-install
source ~/.bashrc
```

### .bashrc

Add these to `~/.bashrc`:

```bash
source ~/f1tenth_ws/install/setup.bash

alias bringup='ros2 launch f1tenth_stack bringup_launch.py'
```

## Calibration:

The user needs to be added to the `input` group in order to use a controller:
```sh
sudo usermod -aG input "$USER"
```

Instructions for calibrating can be found [at the official RoboRacer
documentation](https://f1tenth.readthedocs.io/en/main/getting_started/driving/drive_calib_odom.html#)

Manual calibration is necessary to ensure motor and wheel performance is
within acceptable parameters.

Some manual calibration is stored on the VESC hardware itself in the form of
XML files. Separate calibrations are stored for Motor and App configurations
respectively. Default configurations are stored as XML files in the assets
directory of this repository.

Other calibration is stored in the vesc.yaml file located at the following
filepath:

```
~/f1tenth_ws/src/f1tenth_system/f1tenth_stack/config/vesc.yaml
```

Successful calibrations for a number of parameters are as follows:

```
steering_angle_to_servo_offset = 0.49.04
```

This ensures that the car can drive straight.

## Remote Desktop

### NoMachine (Deprecated):

NoMachine server 10 and later require a license. We can use an older version
of NoMachine server to continue using a free version. Older versions are not
hosted by NoMachine, but you can find an older, free version in this repo at
`assets/nomachine.deb`. Install it with `sudo dpkg -i nomachine.deb`.

### TODO: FIND ALTERNATIVE

## Realsense D435i

### 1. Jetson Orin Kernel Builder

[jetson-orin-kernel-builder](https://github.com/jetsonhacks/jetson-orin-kernel-builder)

Tools to build the Linux kernel and modules on board the Jetson AGX Orin, Orin
Nano, or Orin NX. This tool is designed for beginning to intermediate users.
Be sure to read the entire document in the repository before proceeding.

```sh
git clone https://github.com/jetsonhacks/jetson-orin-kernel-builder.git
cd jetson-orin-kernel-builder
```

### Getting Kernel and Module Sources

Run the following from the repository root to fetch the kernel and module
sources:

```sh
./scripts/get_kernel_sources.sh
```

### Editing the Kernel Configuration

Edit the kernel-builder configuration using the provided script:

```sh
./scripts/edit_config_gui.sh
```

You can use the GUI to set device and kernel options:

![Kernel configuration GUI](https://weber-agv.github.io/f1tenth_coursekit/_images/kernel_config_gui.png)

Use **Ctrl+F** to search for `CH341`.

![Search for CH341](https://weber-agv.github.io/f1tenth_coursekit/_images/search_ch341.png)

Next, click the letter **N** to change it to **M** for the *CH341 Single Port
Driver* so it is built as a module.

![Set CH341 to Module (M)](https://weber-agv.github.io/f1tenth_coursekit/_images/ch341_to_module.png)

Use **Ctrl+F** to search for `HID_SENSOR_HUB`.

![Search for HID_SENSOR_HUB](https://weber-agv.github.io/f1tenth_coursekit/_images/hid_sensor_hub_to_m.png)

Next, click the letter **N** to change it to **M** for the *HID Sensors framework support* so it is built as a module.

Use **Ctrl+F** to search for `ACCEL_3D`.

![Search for ACCEL_3D](https://weber-agv.github.io/f1tenth_coursekit/_images/accel_3d_to_m.png)

Next, click the letter **N** to change it to **M** for the *HID Accelerometers 3D* so it is built as a module.

Use **Ctrl+F** to search for `GYRO_3D`.

![Search for GYRO_3D](https://weber-agv.github.io/f1tenth_coursekit/_images/gyro_3d_to_m.png)

Next, click the letter **N** to change it to **M** for the *HID Gyroscope 3D* so it is built as a module.

When finished, save and quit the configuration editor to apply the change.

### Building the Kernel Image

Run the kernel build and module installation scripts from the repository. This
step may take up to **30 minutes**.

```sh
./scripts/make_kernel.sh
```

Copy the path to the generated kernel image. You will need it later.

![Kernel build output path](https://weber-agv.github.io/f1tenth_coursekit/_images/path_to_image.png)

Next, you will edit the build_info.txt file.

```sh
gedit build_info.txt
```

Edit the document to include the path to the kernel image you copied earlier.

![gedit build info](https://weber-agv.github.io/f1tenth_coursekit/_images/gedit_build_info.png)

### Building the Kernel Modules

Build the kernel modules using the provided script.

```sh
./scripts/make_kernel_modules.sh
```

When prompted "Do you want to install the modules?" Type **N** and press Enter.

### Installing New Modules

Run this script to get Module information.

```sh
./scripts/module_info.sh -s CH34
```

Look for the module name `ch341` and see if it is in the right location:

![CH341 module name](https://weber-agv.github.io/f1tenth_coursekit/_images/CH341_module_name.png)

Using the module location make sure it is in there:

```sh
ls /usr/src/kernel/kernel-jammy-src/drivers/usb/serial/ch341.ko
```

Output should be something like this:

![CH341 module.ko found](https://weber-agv.github.io/f1tenth_coursekit/_images/ch341_module_ko_found.png)

More detailed information about the module by running:

```sh
./scripts/module_info.sh CONFIG_USB_SERIAL_CH341
```

![CH341 module deep](https://weber-agv.github.io/f1tenth_coursekit/_images/ch341_module_deep.png)

Copy the ch341 module to the current directory: (Make sure to use the correct
path you found when you located the module earlier)

```sh
cp /usr/src/kernel/kernel-jammy-src/drivers/usb/serial/ch341.ko .
```

Create an install module script:

```sh
./scripts/install_module_author.sh ch341 drivers/usb/serial
```

Use the script to install the module (type 'y' when prompted):

```sh
./install_module_ch341.sh
```

Output should be something like this:

![Install output](https://weber-agv.github.io/f1tenth_coursekit/_images/install_output.png)

Verify the module is installed:

```sh
lsmod | grep ch341
```

Output should be something like this:

![Verify install](https://weber-agv.github.io/f1tenth_coursekit/_images/verify_install.png)

### Installing the Kernel Image

Run the following script to install the kernel image:

Make a backup of your current kernel image:

```sh
cd /boot/extlinux/
sudo cp extlinux.conf extlinux.conf.original
```

Edit the file:

```sh
sudo gedit extlinux.conf
```

Make a backup copy of the Image (use a new terminal window):

```sh
cd /boot
sudo cp Image Image.backup
```

Go back to the extlinux.conf file and unccomment the Label Backup lines:

Pre-Edit

![Config pre-edit](https://weber-agv.github.io/f1tenth_coursekit/_images/config_pre_edit.png)

Post-Edit

![Config post-edit](https://weber-agv.github.io/f1tenth_coursekit/_images/config_post_edit.png)

Copy line 10 and replace line 29 like the image below :

![Config append change](https://weber-agv.github.io/f1tenth_coursekit/_images/config_append_change.png)

When complete Save and close the file.

Go back to jetson-orin-kernel-builder directory:

```sh
cd ~/jetson-orin-kernel-builder
```

Copy the kernel image:

```
sudo cp /usr/src/kernel/kernel-jammy-src/arch/arm64/boot/Image /boot/Image
```

Reboot your Jetson.

### RealSense kernel modules

The RealSense camera requires certain patches on some kernel modules to work
correctly. Clone the JetsonHacks helper repository:

```sh
git clone https://github.com/jetsonhacks/jetson-orin-librealsense.git
cd jetson-orin-librealsense
```

Our kernel doesn't match the version of the pre-built modules, so we need to
patch and build them ourselves. Go to the build directory:

```sh
cd build
```

Run this script to patch the kernel modules:

```sh
./patch-for-realsense.sh
```

#### Build the Modules:

Switch over to the kernel building directory:

```sh
cd ~/jetson-orin-kernel-builder/
```

Run the script to install the modules:

```sh
./scripts/make_kernel_modules.sh
```

When prompted Do you want to install the modules? Type **N** and press Enter.

To install the modules, run:

```sh
sudo cp /usr/src/kernel/kernel-jammy-src/drivers/media/usb/uvc/uvcvideo.ko "/lib/modules/$(uname -r)/kernel/drivers/media/usb/uvc/uvcvideo.ko"
sudo cp /usr/src/kernel/kernel-jammy-src/drivers/iio/accel/hid-sensor-accel-3d.ko "/lib/modules/$(uname" -r)/kernel/drivers/iio/accel/hid-sensor-accel-3d.ko
sudo cp /usr/src/kernel/kernel-jammy-src/drivers/iio/common/hid-sensors/hid-sensor-iio-common.ko "/lib/modules/$(uname" -r)/kernel/drivers/iio/common/hid-sensors/hid-sensor-iio-common.ko
sudo cp /usr/src/kernel/kernel-jammy-src/drivers/hid/hid-sensor-hub.ko /lib/modules/$(uname "-r)/kernel/drivers/hid/hid-sensor-hub.ko"
sudo cp /usr/src/kernel/kernel-jammy-src/drivers/iio/common/hid-sensors/hid-sensor-trigger.ko "/lib/modules/$(uname" -r)/kernel/drivers/iio/common/hid-sensors/hid-sensor-trigger.ko
sudo cp /usr/src/kernel/kernel-jammy-src/drivers/iio/gyro/hid-sensor-gyro-3d.ko "/lib/modules/$(uname" -r)/kernel/drivers/iio/gyro/hid-sensor-gyro-3d.ko
```

then depmod:

```sh
sudo depmod -a
```

### Install librealsense

Register the server's public key:

```sh
# Ensure the directory exists
sudo mkdir -p /etc/apt/keyrings

# Download and dearmor
curl -sSf https://librealsense.realsenseai.com/Debian/librealsenseai.asc | \
gpg --dearmor | sudo tee /etc/apt/keyrings/librealsenseai.gpg > /dev/null
```

- Add the server to the list of repositories:

```sh
echo "deb [signed-by=/etc/apt/keyrings/librealsenseai.gpg] https://librealsense.realsenseai.com/Debian/apt-repo `lsb_release -cs` main" | \
sudo tee /etc/apt/sources.list.d/librealsense.list
sudo apt-get update
```

Install the RealSense SDK 2.0:

```sh
sudo apt-get install librealsense2-utils
sudo apt-get install librealsense2-dev
```

With the installation complete, reconnect the RealSense device:

```sh
realsense-viewer
```

Update the camera firmware to the latest version:
![Update firmware](https://weber-agv.github.io/f1tenth_coursekit/_images/update_firmware.png)

### Other Resources

- Installing Intel RealSense SDK 2.0: [Jetson Hacks install Intel
  RealSense](https://jetsonhacks.com/2025/03/20/jetson-orin-realsense-in-5-minutes/)
- Product page: [Intel RealSense
  D435i](https://www.realsenseai.com/products/depth-camera-d435i/)
- Getting started: [RealSense developer
  docs](https://dev.realsenseai.com/docs/docs-get-started)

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

Run the bringup launch file.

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
