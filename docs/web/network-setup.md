# Setting Up the Network

After installing the OS:

In the GUI, select and enter the password for the network. To set the static IP, run (replacing XX with your robot number):

```sh
sudo nmcli c mod <network_name> ipv4.addresses 192.168.1.2XX/24 ipv4.gateway 192.168.1.1 ipv4.dns 192.168.1.1 <network_name> ipv4.method manual
```

Then restart the network connection:

```sh
nmcli c down <network_name> && nmcli c up <network_name>
```
