#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR=$(realpath "$(dirname -- "${BASH_SOURCE[0]}")/..")
source "$ROOT_DIR/lib/env.bash"

main() {
    echo -e '\nCreate Hokuyo LIDAR connection'
    echo -e '------------------------------\n'

    echo 'Checking if Hokuyo connection exists...' >&2
    if nmcli connection show Hokuyo > /dev/null 2>&1; then
        echo 'Hokuyo connection already exists.' >&2
    else
        echo 'Hokuyo connection does not exist.' >&2
        echo 'Creating new Hokuyo connection...' >&2
        sudo nmcli connection add type ethernet con-name Hokuyo ifname enP8p1s0 ipv4.addresses 192.168.0.15/24 ipv4.gateway 192.168.0.10 ipv4.method manual
    fi

    echo 'Activating Hokuyo connection...' >&2
    if [ "$(nmcli --get-values GENERAL.STATE connection show Hokuyo)" = "activated" ]; then
        echo 'Hokuyo connection is already activated.' >&2
    else
        sudo nmcli connection up Hokuyo
    fi

    echo 'Testing Hokuyo connection...' >&2
    if ping -c 1 192.168.0.10 > /dev/null 2>&1; then
        echo 'Connection works!' >&2
    else
        echo 'Connection failed, check configuration.' >&2
        exit 1
    fi

    atf "$HOME/.bashrc" 'alias lidar="ping 192.168.0.10"'

    echo 'Finished! Run "lidar" to ping the Hokuyo LIDAR.' >&2
}

main
