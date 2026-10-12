_LIB_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &> /dev/null && pwd)

source "$_LIB_DIR/helpers/apt.bash"
source "$_LIB_DIR/helpers/bashrc.bash"

ROS_SETUP_FILE="/opt/ros/humble/setup.bash"

if [ -f "$ROS_SETUP_FILE" ]; then
    set +u
    source "$ROS_SETUP_FILE"
    set -u
fi

unset _LIB_DIR
unset ROS_SETUP_FILE
