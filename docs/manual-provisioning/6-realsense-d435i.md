# Realsense D435i

## 1. Jetson Orin Kernel Builder

[jetson-orin-kernel-builder](https://github.com/jetsonhacks/jetson-orin-kernel-builder)

Tools to build the Linux kernel and modules on board the Jetson AGX Orin, Orin
Nano, or Orin NX. This tool is designed for beginning to intermediate users.
Be sure to read the entire document in the repository before proceeding.

```sh
git clone https://github.com/jetsonhacks/jetson-orin-kernel-builder.git
cd jetson-orin-kernel-builder
```

## Getting Kernel and Module Sources

Run the following from the repository root to fetch the kernel and module
sources:

```sh
./scripts/get_kernel_sources.sh
```

## Editing the Kernel Configuration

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

## Building the Kernel Image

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

## Building the Kernel Modules

Build the kernel modules using the provided script.

```sh
./scripts/make_kernel_modules.sh
```

When prompted "Do you want to install the modules?" Type **N** and press Enter.

## Installing New Modules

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

## Installing the Kernel Image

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

## RealSense kernel modules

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

### Build the Modules:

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
sudo cp /usr/src/kernel/kernel-jammy-src/drivers/iio/accel/hid-sensor-accel-3d.ko "/lib/modules/$(uname -r)/kernel/drivers/iio/accel/hid-sensor-accel-3d.ko"
sudo mkdir -p "/lib/modules/$(uname -r)/kernel/drivers/iio/common/hid-sensors/"
sudo cp /usr/src/kernel/kernel-jammy-src/drivers/iio/common/hid-sensors/hid-sensor-iio-common.ko "/lib/modules/$(uname -r)/kernel/drivers/iio/common/hid-sensors/hid-sensor-iio-common.ko"
sudo cp /usr/src/kernel/kernel-jammy-src/drivers/hid/hid-sensor-hub.ko "/lib/modules/$(uname -r)/kernel/drivers/hid/hid-sensor-hub.ko"
sudo cp /usr/src/kernel/kernel-jammy-src/drivers/iio/common/hid-sensors/hid-sensor-trigger.ko "/lib/modules/$(uname -r)/kernel/drivers/iio/common/hid-sensors/hid-sensor-trigger.ko"
sudo cp /usr/src/kernel/kernel-jammy-src/drivers/iio/gyro/hid-sensor-gyro-3d.ko "/lib/modules/$(uname -r)/kernel/drivers/iio/gyro/hid-sensor-gyro-3d.ko"
```

then depmod:

```sh
sudo depmod -a
```

## Install librealsense

Register the server's public key:

```sh
# Ensure the directory exists
sudo mkdir -p /etc/apt/keyrings

# Download and dearmor
curl -sSf https://librealsense.realsenseai.com/Debian/librealsenseai.asc | \
gpg --dearmor | sudo tee /etc/apt/keyrings/librealsenseai.gpg > /dev/null
```

Add the server to the list of repositories:

```sh
echo "deb [signed-by=/etc/apt/keyrings/librealsenseai.gpg] https://librealsense.realsenseai.com/Debian/apt-repo `lsb_release -cs` main" | \
sudo tee /etc/apt/sources.list.d/librealsense.list
sudo apt update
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

## Other Resources

- Installing Intel RealSense SDK 2.0: [Jetson Hacks install Intel
  RealSense](https://jetsonhacks.com/2025/03/20/jetson-orin-realsense-in-5-minutes/)
- Product page: [Intel RealSense
  D435i](https://www.realsenseai.com/products/depth-camera-d435i/)
- Getting started: [RealSense developer
  docs](https://dev.realsenseai.com/docs/docs-get-started)
