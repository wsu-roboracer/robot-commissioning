# Default VESC Config

This requires the user to either download the _VESC Tool_ from the [official website](https://vesc-project.com/vesc_tool) for the appropriate OS and architechture on the Host / Pit Computer, _i.e. not the car itself_, or to use a USB provided by the instructor. The laptops provided have a recent version of Ubuntu installed on top of an _amd64_ / _x86_ architechture.

In addition to the _VESC Tool_, the USB contains the default configuration files also available in the _assets_ directory of the [_robot-commissioning_ repo](https://github.com/wsu-roboracer/robot-commissioning).

With the unzipped VESC Tool running, select the _Load Motor Configuration_ option:

!["Motor Config Option"](./screenshots/motor_config_option.png)

Then select the default file for the _Motor Configuration_ _(vesc_mcconf_default.xml)_:

!["Motor Config Select"](./screenshots/motor_config_select.png)

Then repeat the same with _Load App Configuration XML_ and the other file _(vesc_appconf_default.xml)_.

!["App Config Option"](./screenshots/app_config_option.png)

You may get a message saying that the default file is optimized for an older version of the firmware. This is okay.

The user should still test these default configurations as outlined in **Configuring the VESC** [here](https://roboracer.ai/build) (under _Installing the RoboRacer Driver Stack_), making adjustments as needed or recommended.
