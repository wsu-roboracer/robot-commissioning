#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR=$(realpath "$(dirname -- "${BASH_SOURCE[0]}")/..")
source "$ROOT_DIR/lib/env.bash"

main() {
    echo -e '\nCreate VESC udev rule'
    echo -e '---------------------\n'

    echo 'Creating VESC udev rule...' >&2
    sudo mkdir -p /etc/udev/rules.d
    printf 'KERNEL=="ttyACM[0-9]*", ACTION=="add", ATTRS{idVendor}=="0483", ATTRS{idProduct}=="5740", MODE="0666", GROUP="dialout", SYMLINK+="sensors/vesc"' | sudo tee /etc/udev/rules.d/99-vesc.rules > /dev/null

    echo 'Activating VESC udev rule...' >&2
    sudo udevadm control --reload
    sudo udevadm trigger

    echo 'Finished! After a reboot, the VESC device should be located at "/dev/sensors/vesc".' >&2
}

main
