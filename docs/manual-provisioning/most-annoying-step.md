# Most Annoying Step

## Quantitave Check

| Step                        | Estimated Verbosity | Known and Potential Errors<sup>\*</sup> | Reboot or Manual Check Required? |
| --------------------------- | ------------------- | --------------------------------------- | -------------------------------- |
| **Installing OS - Network** | 5 - 6               | 0                                       | N                                |
| **VESC - udev Rules Setup** | 5 - 6               | 0                                       | N                                |
| **LiDAR Setup**             | 7                   | 0                                       | N                                |
| **Driver Stack**            | **25 - 41**         | **9**                                   | **N**                            |
| **Calibration (Odometry)**  | 7                   | 2                                       | N                                |
| **Realsense D435i**         | 53 - 60             | 2+                                      | Y                                |
| **OpenCV**                  | 7 - 9               | 3                                       | Y                                |
| **Realsense ROS**           | 13                  | 1                                       | Y                                |
| **SLAM**                    | 14                  | 5                                       | N                                |

**\*** _Including potential missing dependencies_

## Evaluation

The **Driver Stack** step has been chosen for Issue #4 due to its high verbosity, potential for error, and no need at this stage to work around rebooting or manual (_i.e._ mechanical or visual) check.

The **Driver Stack** can be split into 2 steps:

1. **Install ROS and rosdep**
2. **Setup F1Tenth Driver Stack**
