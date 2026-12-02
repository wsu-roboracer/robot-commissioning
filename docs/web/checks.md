# Checks

Here are a list of checks the user can and should run after running the install script in order to ensure that the robot is working fine.

## XRDP

Look up how to connect to a device on the same network with one of the following depending on your OS

- _Remote Desktop Connection_ (Included with _Windows_),
- _Windows App_ (available for Windows, macOS, iOS, and Android), or
- _Remmina_ (available for Linux).

Note that a major limitation with xrdp is that only one graphical session can exist per user, so multiple people can't remote into the same machine unless they log on as different users.

## LiDAR

Test the lidar connection by simply running the command `lidar` from the terminal on your robot.

## Driver Stack

Using the command

```sh
bringup
```

with a controller connected will allow the user to ensure that _ROS2_ is functioning properly.

The user can also test the car in autonomous mode with a command such as

```sh
ros2 topic pub /drive ackermann_msgs/msg/AckermannDriveStamped "{
    drive: {
        speed: 0.2,
        steering_angle: 0
    }
}" -r 10
```

where _speed_ is measured in _m/s_.

**Note:** It is recommended for users to perform `bringup` checks after calibrating the _VESC_.

## RealSense D435i

Run the following from a graphical session

```sh
realsense-viewer
```

To get the _RealSense Viewer_ GUI:
![Update firmware](https://weber-agv.github.io/f1tenth_coursekit/_images/update_firmware.png)
