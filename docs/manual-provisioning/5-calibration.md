# Calibration:

The user needs to be added to the `input` group in order to use a controller:

```sh
sudo usermod -aG input "$USER"
```

And then reboot.

In-depth instructions for calibrating can be found [at the official RoboRacer
documentation](https://f1tenth.readthedocs.io/en/main/getting_started/driving/drive_calib_odom.html#)

Manual calibration is necessary to ensure motor and wheel performance is
within acceptable parameters.

Some manual calibration is stored on the VESC hardware itself in the form of
XML files. Separate calibrations are stored for Motor and App configurations
respectively. Default configurations are stored as XML files in the assets
directory of this repository.

In order to test these, the use of a remote control with a deadman switch is
necessary. With the current setup, running the following should allow the user
to run the car and diagnostics.

In one terminal window run

```
bringup
```

From another:

```
ros2 topic echo /odom
```

If the user wishes to run the car at a consistent speed, this bash command can
be run from the shell. Wheel speed is measured in m/s:

```sh
ros2 topic pub /drive ackermann_msgs/msg/AckermannDriveStamped "{
    drive: {
        speed: 0.2,
        steering_angle: 0
    }
}" -r 10
```

If the above does not work, `steering_angle` may need to be changed to `steering_offset`. The following command should show available params.

```
ros2 interface show ackermann_msgs/msg/AckermannDriveStamped
```

A sample output would be like so.

```
## Time stamped drive command for robots with Ackermann steering.
#  $Id$

std_msgs/Header header
	builtin_interfaces/Time stamp
		int32 sec
		uint32 nanosec
	string frame_id
AckermannDrive  drive
	float32 steering_angle          #
	float32 steering_angle_velocity #
	float32 speed                   #
	float32 acceleration            #
	float32 jerk                    #
```

In this case `steering_angle` is shown to be preferred.

In order for the car to run, the user must be holding the deadman switch.

Other calibration is stored in the vesc.yaml file located at the following
filepath:

```
~/f1tenth_ws/src/f1tenth_system/f1tenth_stack/config/vesc.yaml
```

Successful calibrations for a number of parameters are as follows:

```
steering_angle_to_servo_offset: 0.4904
```

This ensures that the car can drive straight.

```
speed_to_erpm_gain: 4000
```

This will calibrate the odometer itself.

For the latter, it is useful to keep the car running at a consistent speed.
