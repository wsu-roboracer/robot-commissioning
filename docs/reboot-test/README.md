# Reboot Test

Some provisioning steps outlined in the [manual-provisioning](../manual-provisioning/) directory involve rebooting. As a general policy, wherever rebooting is believed to be necessary, it has been left as a final step to be performed after _all_ of the install scripts have been run.

In the event, however, that rebooting at some earlier point in the install process becomes necessary, a number of solutions have been summarized below along with sample scripts which can be adapted to the appropriate install script.

## Solutions

1. [Manual](#manual)
2. [Graphical](#graphical)
3. [No Input](#no-input)

### Manual

This along with the next solution involve the creation and maintence of a state file stored at

```
$HOME/src/$PROC_METHOD/.reboot-state/reboot-check.step
```

with `PROC_METHOD` being equal to `manual` in this case or `graphical` in the case of the graphical solution.

**NOTE:** That `PROC_METHOD` in this documentation is used to communicate generalizablily. The actual script for this solution involves is hard coded and reads like reads like:

```
$HOME/src/manual/.reboot-state/reboot-check.step
```

A manual solution simply involves adding arguments to the end of the install script. The [manual reboot-test script](./manual/reboot-test.bash) shows an example of this following the pattern of:

```
./reboot-test.bash
```

for typical usage

```
./reboot-test.bash --resume
```

for resuming the test script after rebooting. This class of solution is arguably the most stable, but places the obligation on the programmer to help the user avoid undesired states. This and the next solution permit the user to respond to requests for user input, allowing for customization install process if necessary.

### Graphical

This solution along with the next involves the use of a [serivce file](./graphical/reboot-check.service) which is activated and deactivated by the [graphical reboot-test script](./graphical/reboot-test.bash) as needed.

The service file is placed at

```
~/.config/systemd/user/
```

**NOTE:** This directory is user specific, so the service will not run the desired script if another user logs in.

The service will resume the [reboot-test script](./graphical/reboot-test.bash) upon user login. The obvious disadvantage of this as the name suggests is that a graphical user session is required for this solution to work.

### No Input

This solution requires additional setup compared to the other two.

To begin with, the [test script](./no-input/reboot-test.bash) is installed like so

```
sudo install -m 0755 reboot-test.bash /usr/local/bin/reboot-test
```

**NOTE:** The _mode_ [-m] _0755_ sets permissions so that the script will work for all users.

The [service file](./no-input/reboot-check.service) is to be placed in the directory

```
/etc/systemd/system/
```

along with a number of other _service files_.

Once these two steps are complete, the test script can simply be run, like so,

```
/usr/local/bin/reboot-test
```

and the machine will restart as needed.

_Now, the real fun starts..._

Once the machine has been restarted, the process will resume, _but_... in order for the user to see what happened, a log needs to be retreived like so

```
sudo journalctl -u reboot-check.service -b
```

which will display the process output to the console.

Additionally, if the state file needs to be viewed at any point after the test script has been installed, the user can run

```
cat /var/lib/reboot-test/reboot-check.step
```

Unfortunately, _journalctl_ will show the test script as failing if any user input is expected, hence the name _No Input_.
