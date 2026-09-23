# Calibration:

The user needs to be added to the `input` group in order to use a controller:

```sh
sudo usermod -aG input "$USER"
```

And then reboot.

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
