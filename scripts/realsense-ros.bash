#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." &> /dev/null && pwd)
source "$ROOT_DIR/lib/env.bash"

main() {
    echo "\nRealsense ROS Install and Setup"
    echo "-------------------------------\n"

    cd ~/f1tenth_ws/src
    rm -rf ~/f1tenth_ws/src/realsense-ros

    if ! git clone https://github.com/realsenseai/realsense-ros.git -b ros2-master; then
        echo "git clone failed"
        echo "install process terminating" >&2
        exit 1
    fi

    cd ~/f1tenth_ws

    rosdep update
    rosdep install -i --from-path src --rosdistro $ROS_DISTRO --skip-keys=librealsense2 -y

    if ! output=$(colcon build --symlink-install 2>&1); then
        echo "colcon build failed" >&2
        echo "$output" >&2

        if grep -qF -e 'imported target "opencv_core" references the file' \
            -e '"/usr/lib/libopencv_core.so' \
            -e '"CMake Error at /usr/lib/cmake/opencv4/OpenCVModules.cmake' <<< "$output"; then

            apt_install libopencv-dev=4.5.4+dfsg-9ubuntu4 --allow-downgrades
            colcon build --symlink-install

        fi
    fi

    set +u
    source ~/f1tenth_ws/install/setup.bash
    set -u

    atf ~/.bashrc "alias cam='ros2 launch realsense2_camera rs_launch.py camera_name:=rs'"
    atf ~/.bashrc "alias point_cloud='ros2 launch realsense2_camera rs_pointcloud_launch.py'"

    source ~/.bashrc
}

main
