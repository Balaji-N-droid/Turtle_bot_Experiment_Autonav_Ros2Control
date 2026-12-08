#!/usr/bin/env bash
set -eo pipefail

workspace="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source /opt/ros/humble/setup.bash
source "$workspace/install/local_setup.bash"

pids=()

cleanup() {
  for pid in "${pids[@]}"; do
    kill -INT "$pid" 2>/dev/null || true
  done
  wait || true
}

trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

ros2 launch bumperbot_description gazebo.launch.py &
gazebo_pid=$!
pids+=("$gazebo_pid")

ros2 launch bumperbot_controller controller.launch.py &
controller_pid=$!
pids+=("$controller_pid")
wait "$controller_pid"

ros2 launch slam_toolbox online_async_launch.py use_sim_time:=true &
slam_pid=$!
pids+=("$slam_pid")

rviz2 --ros-args -p use_sim_time:=true &
rviz_pid=$!
pids+=("$rviz_pid")

wait -n "$gazebo_pid" "$slam_pid"
