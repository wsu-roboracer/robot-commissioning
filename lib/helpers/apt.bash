#!/usr/bin/env bash
# /lib/helpers/apt.bash — reusable apt/dpkg helpers

apt_install() {
    local pkgs="$*"
    if ! sudo DEBIAN_FRONTEND=noninteractive apt-get install -y "@"; then
        echo "apt install -y $* failed" 
        echo "install process terminating" >&2
        return 1
    fi
}

apt_update() {
    if ! sudo DEBIAN_FRONTEND=noninteractive apt-get update; then
    echo "apt update failed" 
    echo "install process terminating" >&2
    return 1
    fi 
}

apt_upgrade() {
    if sudo DEBIAN_FRONTEND=noninteractive apt-get upgrade -y; then
        echo "Upgrade succeeded"
    else
        echo "Upgrade failed" 
        echo "Install process terminating" >&2
        exit 1
    fi
}
