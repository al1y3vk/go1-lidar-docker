#!/bin/bash
set -e

source /opt/ros/humble/setup.bash
source /ros1_bridge_ws/install/setup.bash

export ROS_MASTER_URI="${ROS_MASTER_URI:-http://localhost:11311}"

echo "=== ros1_bridge ==="
echo "  ROS_MASTER_URI: $ROS_MASTER_URI"
echo "  Waiting for ROS1 master..."

# Wait for the ROS1 master to be reachable
until python3 -c "
import socket, sys
host, port = '$ROS_MASTER_URI'.replace('http://','').split(':')
s = socket.socket()
s.settimeout(1)
try:
    s.connect((host, int(port)))
    s.close()
    sys.exit(0)
except:
    sys.exit(1)
" 2>/dev/null; do
  sleep 1
done

echo "  ROS1 master is up!"
echo "  Command: ros2 run ros1_bridge $*"
echo "==================="

exec ros2 run ros1_bridge "$@"
