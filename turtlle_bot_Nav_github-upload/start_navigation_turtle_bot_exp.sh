#!/usr/bin/env bash
set -eo pipefail

workspace="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source /opt/ros/humble/setup.bash
source "$workspace/install/local_setup.bash"

pids=()

cleanup() {
  for pid in "${pids[@]}"; do
    kill -TERM "$pid" 2>/dev/null || true
  done
  wait || true
}

trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# Start Gazebo and spawn Bumperbot in the room.
ros2 launch bumperbot_description gazebo.launch.py &
gazebo_pid=$!
pids+=("$gazebo_pid")

# Activate the wheel controller and joint-state broadcaster.
ros2 launch bumperbot_controller controller.launch.py &
controller_pid=$!
pids+=("$controller_pid")
wait "$controller_pid"

# Load the saved map and start AMCL and Nav2.
ros2 launch nav2_bringup bringup_launch.py \
  slam:=False \
  use_sim_time:=True \
  autostart:=True \
  map:="$workspace/bumperbot_room.yaml" \
  params_file:="$workspace/bumperbot_nav2.yaml" &
nav2_pid=$!
pids+=("$nav2_pid")

# Forward Nav2's velocity output to the differential-drive controller.
ros2 run topic_tools relay \
  /cmd_vel /diff_drive_controller/cmd_vel_unstamped &
relay_pid=$!
pids+=("$relay_pid")

# Open RViz with the Nav2 panel and goal tool.
nav2_share="$(ros2 pkg prefix --share nav2_bringup)"
rviz2 -d "$nav2_share/rviz/nav2_default_view.rviz" \
  --ros-args -p use_sim_time:=true &
pids+=("$!")

wait -n "$gazebo_pid" "$nav2_pid" "$relay_pid"
