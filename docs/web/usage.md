# Usage

## Typical Usage

For typical usage for commissioning a RoboRacer / F1Tenth robot, run the following from the root directory of this repository after the motherboard has been flashed and the OS has been installed:

```
./install.bash --roboracer -y
```

This will run through the following scripts in order contained in the scripts directory without interruption:

1. [vesc.bash](./scripts/vesc.bash)
2. [lidar.bash](./scripts/lidar.bash)
3. [ros.bash](./scripts/ros.bash)
4. [driver-stack.bash](./scripts/driver-stack.bash)
5. [realsense-patch-modules.bash](./scripts/realsense-patch-modules.bash)
6. [realsense.bash](./scripts/realsense.bash)
7. [opencv.bash](./scripts/opencv.bash)
8. [realsense-ros.bash](./scripts/realsense-ros.bash)
9. [slam.bash](./scripts/slam.bash)

### Formal Usage from the Terminal

Run

```
./install.bash -h
```

or

```
./install.bash --help
```

to see the full usage / help message in your terminal

```
usage: install.bash [options]
       install.bash [builds] --from=<step>

builds:
    --f1tenth, --roboracer          Runs through the entire F1Tenth / RoboRacer install and setup process starting with VESC and ending with SLAM
    --turtlebot                     EXPERIMENTAL: Will run through the entire TurtleBot install and setup process
                                    NOTE:         The steps given are currently just an example, the precise steps will almost certainly vary somewhat in the final implementation

options:
    utilities:
        -h, --help                  show this help message and exit, supercedes all other options
        -y, --yes                   silences the prompt to the user to run subsequent steps, set automatically with multiple step flags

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

                                        NOTE: These flags run in the sequence in which the user enters them,
                                              so './install.bash --slam --opencv --ros' will run the slam script,
                                              then the opencv script, then the ros script

        --from=<step>               run <step> and every step after it;
                                    <step> is a name or a number starting with 1;
                                    thus,
                                        './install.bash --f1tenth --from=vesc' and
                                        './install.bash --roboracer --from=1'
                                    are equivalent to both each other and to
                                        './install.bash --f1tenth'

steps (execution order):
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

    Turtlebot (EXPERIMENTAL):
        1) ros
        2) driver-stack
        3) slam
```

**NOTE:** The help

## Special Uses

To run a particular set of scripts in a particular order _step flags_ matching the script name may be added like so

```
./install.bash --slam --realsense-ros --opencv
```

which will run the last three scripts in reverse order, fun, but not exactly useful.

The user can also run

```
./install.bash --driver-stack
```

to run a single script. This is highly useful if the user encounters an error within a single script and wishes to test it repeatedly until the error is resolved.

If you do encounter an error, please document it. If you resolve it, please submit a pull request so that we can replicate it and improve the install utility.

To run a series of steps in the proscribed order without interruption, run

```
./install.bash --roboracer --from=opencv -y
```

or

```
./install.bash --roboracer --from=7 -y
```

This will run the last 3 scripts for this build in order. This is useful in the event that an error occurs in one of the previous scripts, is addressed, and the user wishes to complete the subsequent steps of the installation process without starting over at the beginning.
