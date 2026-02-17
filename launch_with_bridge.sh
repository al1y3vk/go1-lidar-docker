#!/bin/bash
# Launch slamware + rosbridge inside the Docker container.
# Usage: docker exec -it slamware_dev bash /catkin_ws/src/launch_with_bridge.sh
#
# This starts the slamware_ros_sdk node (connects to lidar at 192.168.11.1)
# and rosbridge_websocket (exposes ROS1 topics on ws://localhost:9090).

set -e
source /opt/ros/melodic/setup.bash
source /catkin_ws/devel/setup.bash

echo "=== Starting slamware + rosbridge ==="
echo "  Lidar IP:   192.168.11.1"
echo "  WebSocket:  ws://0.0.0.0:9090"

# Launch both nodes together
roslaunch --wait slamware_ros_sdk slamware_ros_sdk_server_node.launch &
SLAM_PID=$!

sleep 2

roslaunch rosbridge_server rosbridge_websocket.launch port:=9090 &
BRIDGE_PID=$!

echo "=== Both running (slamware PID=$SLAM_PID, rosbridge PID=$BRIDGE_PID) ==="
echo "=== Press Ctrl+C to stop ==="

trap "kill $SLAM_PID $BRIDGE_PID 2>/dev/null; exit" INT TERM
wait
