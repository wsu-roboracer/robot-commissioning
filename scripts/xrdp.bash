#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(realpath "$(dirname -- "${BASH_SOURCE[0]}")/..")
source "$ROOT_DIR/lib/env.bash"

main() {
    echo -e '\nSetup xrdp (Remote Desktop)'
    echo -e '---------------------------\n'

    ## Install xrdp package
    echo 'Installing xrdp...' >&2
    apt_install xrdp

    ## Copy "startwm.sh" configuration
    echo 'Copying xrdp window manager configuration...' >&2
    sudo mkdir -p /etc/xrdp
    [ -f /etc/xrdp/startwm.sh ] && ! [ -f /etc/xrdp/startwm.sh.orig ] && sudo mv /etc/xrdp/startwm.sh /etc/xrdp/startwm.sh.orig
    sudo cp "$ROOT_DIR/assets/xrdp/startwm.sh" /etc/xrdp/startwm.sh

    ## Set polkit rule to prevent "Authentication is required to create a color profile" dialog
    ## https://unix.stackexchange.com/a/496519
    echo 'Updating polkit rules...' >&2
    sudo mkdir -p /etc/polkit-1/localauthority/50-local.d
    sudo cp "$ROOT_DIR/assets/xrdp/color.pkla" /etc/polkit-1/localauthority/50-local.d/color.pkla

    ## Enable xrdp service
    echo 'Enabling xrdp service...' >&2
    sudo systemctl enable --now xrdp

    echo 'Setup xrdp successfully!' >&2
    echo "Use any RDP client to connect to this robot's desktop!" >&2
}

main
