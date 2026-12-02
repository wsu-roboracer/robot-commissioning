# Installation Utility

## Usage

### `install.bash`

To run through the full F1Tenth / RoboRacer software installation run

```bash
./install.bash --roboracer
```

To select which steps to perform from a list, run the utility in interactive mode with

```bash
./install.bash -i
```

or

```bash
./install.bash --interactive
```

You will be presented with options like so

```bash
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

```bash
./install.bash --ros
```

Only on step flag can be used at time, so

```bash
./install.bash --ros --slam
```

will result in an error.

To see the full usage message in the terminal run

```bash
./install.bash -h
```

or

```bash
./install.bash --help
```

and you will get a full help / usage message.

Using `-h` or `--help` with also supercede all other arguments, so if you were to run

```bash
./install.bash -i --turtlebot --realsense -h
```

it would output the same help message without performing any other operations.

### `bootstrap.sh`

This script copies the relevant files to the remote machine and then runs
`install.sh` on the remote machine. Usage looks like:

```sh
./bootstrap.sh [user@]hostname [./install.bash args ...]
```

For example, to run the RoboRacer sequence on the remote machine
"192.168.1.212" as user "f1-wsu-12", run:

```sh
./bootstrap.sh f1-wsu-12@192.168.1.212 --roboracer
```

For an interactive mode, run

```sh
./bootstrap.sh f1-wsu-12@192.168.1.212 --interactive
```
