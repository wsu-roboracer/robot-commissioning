# Robot Commissioning

## Use Case

Single-command software provisioning for use in robotics systems using [ROS2](https://www.ros.org/), namely [F1Tenth / RoboRacer](https://roboracer.ai/).

For usage [click here](./docs/web/usage.md) or run `./install.bash --help`.

## Repository Structure with Descriptions

```
/root
    /assets <-------------------------------------- Contains additional files used in provisioning
        vesc_appconf_f1-wsu-6.xml <---------------- Default app configuration for use in the VESC tool
        vesc_mcconf_f1-wsu-6.xml <----------------- Default manual configuration for use in the VESC tool
    /docs <---------------------------------------- Documentation, often with helpful code snippets
        /adr <------------------------------------- Architectural Decision Records
        /inventory <------------------------------- Outlines hardware inventory for Weber State University's current F1Tenth / RoboRacer build
            README.md
        /manual-provisioning <--------------------- Outlines software installation steps required for the current F1Tenth / RoboRacer build
        /reboot-test <----------------------------- Compares methods for handling a mid-install reboot if necessary
        /web <------------------------------------- Markdown files for use on the course website
    /lib <----------------------------------------- Contains library and environment files used in other scripts
        /build <----------------------------------- Contains build scripts
            range_libc.bash <---------------------- Addresses an error others have found during SLAM installation
        /helpers <--------------------------------- Contains utility functions for use in other scripts
            apt.bash <----------------------------- Functions for streamlining apt-get scripts and their error handling
            atf.bash <----------------------------- Add to File: function for dynamically adding new content to a file
        env.bash <--------------------------------- Environment script for other scripts to use library files
    /scripts <------------------------------------- Scripts which directly handle provisioning steps, details can be found in docs/web/manual-provisioning/
    .editorconfig <-------------------------------- Ensures consistent style formatting between editors for shell scripts
    .gitignore <----------------------------------- You know what this is
    install.bash <--------------------------------- The script you run, usage is explained above
    bootstrap.sh <--------------------------------- Script that copies this repository to a remote machine and runs install.bash
    README.md <------------------------------------ You are here
```
