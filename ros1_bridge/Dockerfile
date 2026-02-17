# Minimal ros1_bridge for bridging sensor_msgs/LaserScan between
# ROS1 Melodic/Noetic (slamware) and ROS2 Kilted (host).
#
# Based on: https://github.com/TommyChangUMD/ros-humble-ros1-bridge-builder
# Supports ARM64 (aarch64) natively.
#
# Build (~15 min on first run):
#   docker build . -t ros1-bridge --network host
#
# Run:
#   docker run --rm --network host ros1-bridge

FROM ros:humble-ros-base-jammy

SHELL ["/bin/bash", "-o", "pipefail", "-o", "errexit", "-c"]

###########################
# 1.) Install ROS2 Humble desktop (includes sensor_msgs, etc.)
###########################
RUN apt-get -y update && apt-get -y upgrade
RUN apt-get -y install ros-humble-desktop

###########################
# 2.) Temporarily remove ROS2 apt repo to install ROS1 packages
###########################
RUN mv /etc/apt/sources.list.d/ros2.sources /root/
RUN apt-get update

###########################
# 3.) Fix catkin conflict and force-install ROS1 Python packages
###########################
RUN sed -i -e 's|^Conflicts: catkin|#Conflicts: catkin|' /var/lib/dpkg/status
RUN apt-get install -f
RUN apt-get download python3-catkin-pkg python3-rospkg python3-rosdistro
RUN dpkg --force-overwrite -i python3-catkin-pkg*.deb \
                               python3-rospkg*.deb \
                               python3-rosdistro*.deb
RUN apt-get install -f

###########################
# 4.) Install ROS1 desktop dev (includes sensor_msgs, tf, etc.)
###########################
RUN apt-get -y install ros-desktop-dev

# Fix ARM64 pkgconfig path issue
RUN if [[ $(uname -m) = "arm64" || $(uname -m) = "aarch64" ]]; then \
      cp /usr/lib/x86_64-linux-gnu/pkgconfig/* /usr/lib/aarch64-linux-gnu/pkgconfig/ 2>/dev/null || true; \
    fi

###########################
# 5.) Restore ROS2 apt repo
###########################
RUN mv /root/ros2.sources /etc/apt/sources.list.d/
RUN apt-get -y update

###########################
# 6.) Build ros1_bridge (standard messages only — no extras)
###########################
RUN source /opt/ros/humble/setup.bash; \
    mkdir -p /ros1_bridge_ws/src; \
    cd /ros1_bridge_ws/src; \
    git clone -b action_bridge_humble --depth=1 https://github.com/smith-doug/ros1_bridge.git; \
    cd ..; \
    MEMG=$(printf "%.0f" $(free -g | awk '/^Mem:/{print $2}')); \
    NPROC=$(nproc); \
    JOBS=$((MEMG<NPROC ? MEMG : NPROC)); \
    JOBS=$((JOBS>1 ? JOBS : 1)); \
    echo "Building ros1_bridge with $JOBS parallel jobs..."; \
    time MAKEFLAGS="-j $JOBS" colcon build \
      --event-handlers console_direct+ \
      --cmake-args -DCMAKE_BUILD_TYPE=Release

###########################
# 7.) Bundle ROS1 runtime libraries alongside the bridge
###########################
RUN ROS1_LIBS="libxmlrpcpp.so librostime.so libroscpp.so \
     libroscpp_serialization.so librosconsole.so \
     librosconsole_log4cxx.so librosconsole_backend_interface.so \
     liblog4cxx.so libcpp_common.so libb64.so \
     libaprutil-1.so libapr-1.so libactionlib.so.1d"; \
    cd /ros1_bridge_ws/install/ros1_bridge/lib; \
    for soFile in $ROS1_LIBS; do \
      soFilePath=$(ldd libros1_bridge.so | grep $soFile | awk '{print $3;}' || true); \
      if [[ -n "$soFilePath" ]]; then cp "$soFilePath" ./; fi; \
    done

###########################
# 8.) Cleanup
###########################
RUN apt-get -y clean all && rm -rf /var/lib/apt/lists/*

###########################
# 9.) Entrypoint: run the dynamic bridge
###########################
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]
CMD ["dynamic_bridge", "--bridge-all-topics"]
