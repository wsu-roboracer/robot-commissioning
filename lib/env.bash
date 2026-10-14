_LIB_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &> /dev/null && pwd)

source "$_LIB_DIR/helpers/apt.bash"
source "$_LIB_DIR/helpers/atf.bash"

ROS_SETUP_FILE="/opt/ros/humble/setup.bash"
COLCON_SETUP_FILE="$HOME/f1tenth_ws/install/setup.bash"

if [ -f "$ROS_SETUP_FILE" ]; then
    set +u
    source "$ROS_SETUP_FILE"
    set -u
fi

if [ -f "$COLCON_SETUP_FILE" ]; then
    set +u
    source "$COLCON_SETUP_FILE"
    set -u
fi

unset _LIB_DIR
unset ROS_SETUP_FILE
unset COLCON_SETUP_FILE
