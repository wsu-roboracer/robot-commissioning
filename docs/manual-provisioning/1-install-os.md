# Installing OS

Requirements: RoboRacer robot w/ NVIDIA Jetson Orin Nano, an external
PC/laptop running Ubuntu, and a USB C to USB A cable.

- Install NVIDIA SDK Manager on the Ubuntu machine
    - https://docs.nvidia.com/jetson/orin-nano-devkit/user-guide/latest/setup_bsp.html#option-2-nvidia-sdk-manager
- Create NVIDIA developer account
- Login to the SDK Manager
- Connect the Jetson to the Ubuntu machine with the USB C port on the Jetson
  and turn it on in recovery mode by bridging pin 9 and pin 10
- Select "Jetson Orin Nano \[8GB developer kit version\]"
- Unselect "Host Machine" so only the Jetson is selected
- Select SDK version JetPack 6.2 (rev. 2) for ROS Humble Hawksbill
    - You may have to scroll to the bottom and select "show all versions" to
      see JetPack 6.2 (rev. 2)
- Make sure no additional SDKs are selected
    - If you get an signature key error when selecting continue, see [this
      page](https://discourse.openrobotics.org/t/ros-signing-key-migration-guide/43937)
      for a possible solution.
- On the next page, unselect "Jetson Runtime Components" and "Jetson SDK
  Components"
- Accept the terms and continue
- When asked, set "OEM Configuration" to "Runtime" and "Storage Device" to
  NVMe
- Once the flashing is finished, plug the Jetson into a display and follow the
  on-display instructions.

> **Resources**:
>
> https://www.youtube.com/watch?v=q4fGac-nrTI and
> https://docs.nvidia.com/jetson/orin-nano-devkit/user-guide/latest/setup_bsp.html

## Network

In the GUI, select and enter the password for the network. To set the static
IP, run (replacing `XX` with your robot number; for example, `192.168.1.212`
for robot 12.):

```sh
sudo nmcli c mod turtlebot_network ipv4.addresses 192.168.1.2XX/24 ipv4.gateway 192.168.1.1 ipv4.dns 192.168.1.1 ipv4.method manual
```

Then restart the network connection:

```sh
nmcli c down turtlebot_network && nmcli c up turtlebot_network
```

## Remote Desktop

### xrdp:

xrdp provides a headless remote desktop over
[RDP](https://en.wikipedia.org/wiki/Remote_Desktop_Protocol), which can be
accessed using a client such as *Remote Desktop Connection* (included with
Windows), *Windows App* (available for Windows, macOS, iOS, and Android), or
*Remmina* (available for Linux). A major limitation with xrdp is that only one
graphical session can exist per user, so multiple people can't remote into the
same machine unless they log on as different users.

Run `sudo apt install xrdp` to install it on Ubuntu. You may need to edit the
file `/etc/xrdp/startwm.sh`, replacing the lines

```sh
test -x /etc/X11/Xsession && exec /etc/X11/Xsession
exec /bin/sh /etc/X11/Xsession
```

with

```sh
export GNOME_SHELL_SESSION_MODE=ubuntu
export XDG_CURRENT_DESKTOP=ubuntu:GNOME
export XDG_SESSION_DESKTOP=ubuntu
export XDG_SESSION_TYPE=x11
exec gnome-session
```

Start and enable the service with the command

```sh
systemctl enable --now xrdp
```

### NoMachine:

NoMachine server 10 and later require a license. We can use an older version
of NoMachine server to continue using a free version. Older versions are not
hosted by NoMachine, but you can find an older, free version in this repo at
`assets/nomachine.deb`. Install it with `sudo dpkg -i nomachine.deb`.
