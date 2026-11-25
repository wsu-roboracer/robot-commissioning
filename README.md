# Robot Commissioning

## Use Case

Single-command software provisioning for use in robtics systems using ROS2, namely F1Tenth / RoboRacer.

For usage [click here](./docs/web/usage.md)

## Repository Structure with Descriptions

```
/root
    /assets <-------------------------------------- Contains additional files used in provisioning
        vesc_appconf_f1-wsu-6.xml <---------------- Default app configuration for use in the VESC tool
        vesc_mcconf_f1-wsu-6.xml <----------------- Default manual configuration for use in the VESC tool
        vesc6_upenn_foc.xml <---------------------- A sample configuration file from University of Pennsylvania for use in the VESC tool
    /docs <---------------------------------------- Documentation, often with helpful code snippets
        /adr <------------------------------------- Architectural Decision Records
            0001-use-scripts-for-provisioning.md <- ADR outlining the choice to use pure bash scripting against Ansible, Docker, or a USB as an alternative
        /inventory <------------------------------- Outlines hardware inventory for Weber State University's current F1Tenth / RoboRacer build
            README.md
        /manual-provisioning <--------------------- Outlines software installation steps required for the current F1Tenth / RoboRacer build
            1-install-os.md <---------------------- Outlines flashing the motherboard and installing an NVIDIA stack and operating system on the car
            2-vesc.md <---------------------------- Outlines adding a udev rule for subsequent softare to interface with the VESC
            3-lidar.md <--------------------------- Outlines connecting to the Hokuyo LiDAR
            4-driver-stack.md <-------------------- Outlines installing ROS2 and the core F1Tenth / RoboRacer driver stack
            5-calibration.md <--------------------- Outlines the mostly manual calibration of the VESC
            6-realsense-d4351.md <----------------- Outlines building the Linux kernel and installing the modules needed to use the RealSense D435i (or RealSense D435f in some cases)
            7-opencv.md <-------------------------- Outlines installation of OpenCV and related dependencies
            8-realsense-ros.md <------------------- Outlines installing the ROS2 dependencies needed to use the RealSense hardware
            9-slam.md <---------------------------- Outlines installing the ROS2 Simultaneous Localization and Mapping
            most-annoying-step.md <---------------- Contains a table outlining which step contained the most steps and complexity
            README.md <---------------------------- Contains links to all of the above numbered steps
        /reboot-test <----------------------------- Compares methods for handling a mid-install reboot if necessary
        /web <------------------------------------- Markdown files for use on the course website
            instructions.md <---------------------- Basic instrutions for using the installation utility in the context of the entire commissioning process
            usage.md <----------------------------- Full usage of the application in Markdown format
    /lib <----------------------------------------- Contains library and environment files used in other scripts
        /build <----------------------------------- Contains build scripts
            range_libc.bash <---------------------- Addresses an error others have found during SLAM installation
        /helpers <--------------------------------- Contains utility functions for use in other scripts
            apt.bash <----------------------------- Functions for streamlining apt-get scripts and their error handling
            atf.bash <----------------------------- Function for dynamically adding new content to a file
        env.bash <--------------------------------- Environment script for other scripts to use library files
    /scripts <------------------------------------- Scripts which directly handle provisioning steps listed in the order they are typically run
        vesc.bash <-------------------------------- Adds udev rule for vesc
        lidar.bash <------------------------------- Ensures that the Hokuyo LiDAR is connected
        ros.bash <--------------------------------- Installs ROS2
        driver-stack.bash <------------------------ Installs the core F1Tenth / RoboRacer driver stack
        realsense-patch-modules.bash <------------- Patches the RealSense kernel modules
        realsense.bash <--------------------------- Installs the librealsense SDK
        opencv.bash <------------------------------ Installs OpenCV and related dependencies
        realsense-ros.bash <----------------------- Installs ROS2 interface for the RealSense camera
        slam.bash <-------------------------------- Installs dependencies necessary for ROS2 Simultaneous Localization and Mapping
    .editorconfig <-------------------------------- Ensures consistent style formatting between editors for shell scripts
    .gitignore <----------------------------------- You know what this is
    install.bash <--------------------------------- The script you run, usage is explained above
    README.md <------------------------------------ You are here
```
