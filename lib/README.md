# lib

## build

The [build](./build/) directory currently contains a script [range_libc.bash](./build/range_libc.bash) for addressing an error some users have found with the SLAM installation. More details can be found [here](../docs/manual-provisioning/9-slam.md).

## helpers

- [apt.bash](./helpers/apt.bash) - Streamlines error handling for _apt_ functions.

- [atf.bash](./helpers/atf.bash) - Add to File, adds new lines to a file, dynamically checks to see if these new lines are already there.
  - `Usage: atf <target-file> <line> [<line> ...]`
