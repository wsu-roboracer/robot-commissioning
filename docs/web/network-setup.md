# Setting Up the Network

After installing the OS:

In the GUI, select and enter the password for the network. To set the static IP, run (replacing XX with your robot number):

```
sudo nmcli c mod turtlebot_network ipv4.addresses 192.168.1.2XX/24
sudo nmcli c mod turtlebot_network ipv4.gateway 192.168.1.1
sudo nmcli c mod turtlebot_network ipv4.dns 192.168.1.1
sudo nmcli c mod turtlebot_network ipv4.method manual
```

Then restart the network connection:

```
nmcli c down turtlebot_network && nmcli c up turtlebot_network
```
