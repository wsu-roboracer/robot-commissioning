#!/usr/bin/env bash
# /lib/helpers/apt.bash — reusable apt/dpkg helpers

apt_install() {
    if ! sudo DEBIAN_FRONTEND=noninteractive apt-get install -y "@"; then
        echo "apt install -y $* failed" >&2
        return 1
    fi
}

apt_update() {
    if ! sudo DEBIAN_FRONTEND=noninteractive apt-get update; then
    echo "apt update failed"
    fi 
}