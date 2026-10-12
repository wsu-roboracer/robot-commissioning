#!/usr/bin/env bash
set -euo pipefail
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/lib/env.bash"

./scripts/vesc.bash
./scripts/lidar.bash
./scripts/ros.bash
./scripts/driver-stack.bash
./scripts/realsense-patch-modules.bash
./scripts/realsense.bash
./scripts/opencv.bash
./scripts/realsense-ros.bash
./scripts/slam.bash
