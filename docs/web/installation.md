# Installation

With the motherboard flashed, the OS installed, and the robot connected to the network, clone the Robot Commissioning repository.

This can be performed on the user's own computer or directly to the RoboRacer car from the home directory or to anywhere the user desires on their own computer:

```bash
git clone git@github.com:wsu-roboracer/robot-commissioning.git
```

If this is performed on the user's own computer, they can run

```bash
scp -r ./robot-commisioning f1-wsu-XX@192.168.1.2XX:~/
```

where XX is the robot's number set earlier from the directory containing the repository on the user's computer in order to copy it to the robot.

From the robot's terminal run

```bash
./install.bash --roboracer
```

This will perform the full RoboRacer software installation including the following steps:

1. Making the VESC udev rule
2. Ensuring that the Hokuyo LiDAR is connected
3. Installing ROS2
4. Installing the ROS2 and RoboRacer Driver Stack
5. Patching Linux kernel modules for librealsense
6. Installing librealsense
7. Installing OpenCV and related dependencies
8. Installing ROS2 dependencies for the RealSense camera
9. Setting up SLAM (Simultaneous Localisation and Mapping)

Alternatively, the user can run the `boostrap.sh` script from their own computer for a single-step setup and installation like so

```sh
./bootstrap.sh f1-wsu-XX@192.168.1.2XX --roboracer
```

for the full RoboRacer setup

or

```sh
./bootstrap.sh f1-wsu-XX@192.168.1.2XX --interactive
```

for interactive mode.
