# Bumperbot point-to-point navigation

A ROS 2 Humble workspace for a simulated differential-drive AMR. Gazebo runs the robot and room, ros2_control drives the wheels, and Nav2 uses AMCL and the included occupancy map to navigate to goals.

## Build

With ROS 2 Humble and rosdep configured, run these commands from the repository root.

```bash
source /opt/ros/humble/setup.bash
rosdep install --from-paths src --ignore-src -r -y
sudo apt install ros-humble-diff-drive-controller ros-humble-joint-state-broadcaster ros-humble-nav2-bringup ros-humble-topic-tools ros-humble-slam-toolbox
colcon build --symlink-install
```

## Navigate

```bash
bash start_navigation_turtle_bot_exp.sh
```

In RViz, use **2D Pose Estimate** if AMCL needs an initial pose. Then use **Nav2 Goal** to select a destination and heading on the map.

## Map the room

```bash
bash start_mapping_turtle_bot_exp.sh
```

This starts SLAM Toolbox and RViz. The navigation script loads the bundled map from `bumperbot_room.yaml` and the Nav2 parameters from `bumperbot_nav2.yaml`.
