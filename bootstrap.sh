#!/usr/bin/env sh

# This script will copy the repository to the given machine, and then run
# "./install.bash <args>" on the given machine.

set -eu

usage() {
    printf "Usage: ./%s [user@]hostname [./install.bash args ...]\n" "$(basename "$0")" >&2
}

if ! [ -d ../robot-commissioning/ ]; then
    printf 'Run this script from the "robot-commissioning" repository.\n' >&2
    exit 2
fi

if ! command -v ssh > /dev/null 2>&1; then
    printf 'This script requires "ssh" to be installed.\n' >&2
    exit 2
fi

# Use rsync if it's available
use_rsync='false'
if command -v rsync > /dev/null 2>&1; then
    use_rsync='true'
fi

if [ "$use_rsync" != 'true' ] && ! command -v ssh > /dev/null 2>&1; then
    printf 'This script requires "rsync" or "ssh" to be installed.\n' >&2
fi

if [ $# -lt 1 ]; then
    usage
    exit 2
fi

destination="$1"
shift

printf 'This script will copy this repository to "%s" and then execute "./install.bash %s" on "%s". Press enter to continue.\n' "$destination" "$*" "$destination"
read -r _null
printf "This script may ask for %s's password several times.\n" "$destination"

# Create a temporary working directory
working_dir=$(ssh "$destination" -- 'mktemp -d')

if [ "$use_rsync" = 'true' ]; then
    rsync --links --recursive --verbose --rsh=ssh ./* "${destination}:${working_dir}/"
else
    scp -r ./* "${destination}:${working_dir}/"
fi

ssh -t "$destination" -- "cd ${working_dir} && ./install.bash $* ; cd && rm -rf $working_dir"
