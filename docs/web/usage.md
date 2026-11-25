# Installation Utility

## Usage

To run through the full F1Tenth / RoboRacer software installation run

```
./install.bash --f1tenth
```

or

```
./install.bash --roboracer
```

To select which steps to perform from a list, run the utility in interactive mode with

```
./install.bash -i
```

or

```
./install.bash --interactive
```

You will be presented with options like so

```
Please select which steps you wish to run
-----------------------------------------
Would you like to run the VESC install step? [y/N] y
Would you like to run the LiDAR install step? [y/N] y
Would you like to run the ROS2 install step? [y/N] n
...
```

**NOTE:** Since a build flag like `--f1tenth` or `--roboracer` has not yet been implemented for Turtlebot software installations, the user will have run the utility in interactive mode when commissioning these robots. Attempting to run the program with a build flag in interactive mode will also result in an error.

To run a particular step, step flags can be used. Here is a list of the currently implemented steps, and their associated step flags.

1. `--vesc` Makese the VESC udev rule
2. `--lidar` Ensures that the Hokuyo LiDAR is connected
3. `--ros` Installs ROS2
4. `--driver-stack` Installs the ROS2 and RoboRacer Driver Stack
5. `--realsense-patch-modules` Patches the RealSense Modules
6. `--realsense` Installs librealsense dependencies
7. `--opencv` Installs OpenCV and related dependencies
8. `--realsense-ros` Installs ROS2 dependencies for the RealSense camera
9. `--slam` Sets up Simeltaneous Localisation and Mapping

These are run like so

```
./install.bash --ros
```

Only on step flag can be used at time, so

```
./install.bash --ros --slam
```

will result in an error.

To see the full usage message in the terminal run

```
./install.bash -h
```

or

```
./install.bash --help
```

and you will get

```

usage: install.bash [options]

options:
    builds:
        -i, --interactive               Prompts the user with each step to determine which steps to run prior to running any of the install steps
        --f1tenth, --roboracer          Runs through the entire F1Tenth / RoboRacer install and setup process starting with VESC and ending with SLAM
        --turtlebot                     Yet to be implemented. Run the script in interactive and select the appropriate steps

    utilities:
        -h, --help                  show this help message and exit, supercedes all other options

    step flags:
        --vesc                      creates and activates udev rules for the VESC
        --lidar                     establishes a network connection with the Hokuyo LiDAR
        --ros                       downloads the ROS2 repository and installs ROS2 on the robot
        --driver-stack              downloads and installs the F1Tenth / RoboRacer driver stack
        --realsense-patch-modules   patches RealSense Modules
        --realsense                 installs librealsense SDK
        --opencv                    installs OpenCV dependencies
        --realsense-ros             installs the ROS2 interface for the RealSense camera
        --slam                      installs and sets up the ROS2 SLAM toolbox

                                    NOTE: step flags cannot be used with a build or interactive mode, and only one step flag can be used at a time

steps:
    F1Tenth / RoboRacer:
        1) vesc
        2) lidar
        3) ros
        4) driver-stack
        5) realsense-patch-modules
        6) realsense
        7) opencv
        8) realsense-ros
        9) slam

```

Using `-h` or `--help` with also supercede all other arguments, so if you were to run

```
./install.bash -i --turtlebot --realsense -h
```

it would output the same help message.
