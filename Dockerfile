FROM arm64v8/ros:melodic-ros-base-bionic

# The Acquire flag ignores the time-check that caused your error
RUN apt-get -o Acquire::Check-Valid-Until=false update && apt-get install -y \
    build-essential \
    python-catkin-tools \
    python-rosdep \
    python-rosinstall \
    ros-melodic-tf \
    ros-melodic-nav-msgs \
    ros-melodic-sensor-msgs \
    ros-melodic-geometry-msgs \
    ros-melodic-visualization-msgs \
    libboost-all-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /catkin_ws

# Initialize rosdep
RUN rosdep update

# Copy source and build it into the image (no more ephemeral builds)
COPY src/ /catkin_ws/src/
RUN /bin/bash -c "source /opt/ros/melodic/setup.bash && catkin_make"

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
CMD ["roslaunch", "slamware_ros_sdk", "slamware_ros_sdk_server_node.launch"]
