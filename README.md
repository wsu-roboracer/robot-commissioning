# Robot Commissioning

## Use Case

Single-command software provisioning for use in robotics systems using [ROS2](https://www.ros.org/), namely [F1Tenth / RoboRacer](https://roboracer.ai/).

For usage [click here](./docs/web/usage.md) or run `./install.bash --help`.

## Repository Structure with Descriptions

```
/root
    /assets <-------------------------------------- Contains additional files used in provisioning
    /docs <---------------------------------------- Documentation, often with helpful code snippets
        /adr <------------------------------------- Architectural Decision Records
        /inventory <------------------------------- Outlines hardware inventory for Weber State University's current F1Tenth / RoboRacer build
        /manual-provisioning <--------------------- Outlines software installation steps required for the current F1Tenth / RoboRacer build
        /reboot-test <----------------------------- Compares methods for handling a mid-install reboot if necessary
        /web <------------------------------------- Markdown files for use on the course website
    /lib <----------------------------------------- Contains library and environment files used in other scripts
        /build <----------------------------------- Contains build scripts
        /helpers <--------------------------------- Contains utility functions for use in other scripts
    /scripts <------------------------------------- Scripts which directly handle provisioning steps, details can be found in docs/web/manual-provisioning/
    .editorconfig <-------------------------------- Ensures consistent style formatting between editors for shell scripts
    .gitignore <----------------------------------- You know what this is
    install.bash <--------------------------------- The script you run, usage is explained above
    bootstrap.sh <--------------------------------- Script that copies this repository to a remote machine and runs install.bash
    README.md <------------------------------------ You are here
```
