# Realsense ROS

For these instructions we will use the [realsense-ros repository on
GitHub](https://github.com/realsenseai/realsense-ros).

Navigate to the f1tenth_ws

```sh
cd ~/f1tenth_ws/src
```

Clone the realsense-ros repository

```sh
git clone https://github.com/realsenseai/realsense-ros.git -b ros2-master
cd ~/f1tenth_ws
```

Install dependencies:

```
rosdep update
rosdep install -i --from-path src --rosdistro $ROS_DISTRO --skip-keys=librealsense2 -y
```

Build the workspace:

```sh
colcon build --symlink-install
```

> If you get an error like:
> ```
> The imported target "opencv_core" references the file
>    "/usr/lib/libopencv_core.so.4.8.0"
> but this file does not exist.  Possible reasons include:"CMake Error at /usr/lib/cmake/opencv4/OpenCVModules.cmake:172 (message):"
> ...
> ```
> Try running
> ```sh
> sudo apt install libopencv-dev=4.5.4+dfsg-9ubuntu4
> ```
> And run `colcon build --symlink-install` again. More information can be
> found at [this GitHub
> issue](https://github.com/realsenseai/realsense-ros/issues/3203)

Source the workspace:

```sh
source ~/f1tenth_ws/install/setup.bash
```

Start the Camera Node with Run or Launch:

- Run the realsense node:

  ```sh
  ros2 run realsense2_camera realsense2_camera_node
  ## or, with parameters, for example - temporal and spatial filters are enabled:
  #ros2 run realsense2_camera realsense2_camera_node --ros-args -p enable_color:=false -p spatial_filter.enable:=true -p temporal_filter.enable:=true
  ```

- Launch the realsense node:

  ```sh
  ros2 launch realsense2_camera rs_launch.py
  ros2 launch realsense2_camera rs_launch.py depth_module.depth_profile:=1280x720x30 pointcloud.enable:=true
  ```

ROS2(Robot) vs Optical(Camera) Coordination Systems:

Point Of View: - Imagine we are standing behind of the camera, and looking
forward. - Always use this point of view when talking about coordinates, left
vs right IRs, position of sensor, etc..

![realsense ros coordinate system](https://weber-agv.github.io/f1tenth_coursekit/_images/coordinates_camera.png)

- ROS2 Coordinate System: (X: Forward, Y:Left, Z: Up)
- Camera Optical Coordinate System: (X: Right, Y: Down, Z: Forward)
- References: REP-0103, REP-0105
- All data published in our wrapper topics is optical data taken directly from
  our camera sensors.
- static and dynamic TF topics publish optical CS and ROS CS to give the user
  the ability to move from one CS to other CS.

Add the following lines at the end of `~/.bashrc`.

```sh
#These are for the realsense camera
alias cam='ros2 launch realsense2_camera rs_launch.py camera_name:=rs'

#This is an example of the pointcloud
alias point_cloud='ros2 launch realsense2_camera rs_pointcloud_launch.py'
```

Save and close the file.

Run the bringup launch file.
