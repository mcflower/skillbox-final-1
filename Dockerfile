FROM ros:noetic-robot-focal

ENV DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8 LC_ALL=C.UTF-8

# --- Слой 1: ОС и библиотеки ---
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        software-properties-common \
        python3-rosdep \
        python3-catkin-tools \
        python3-vcstool \
        locales \
        iproute2 iputils-ping net-tools gnupg2 lsb-release \
        ca-certificates \
        git \
        v4l-utils \
        ffmpeg \
        libavcodec-dev \
        libavformat-dev \
        libavutil-dev \
        libswscale-dev \
        python3-pydantic \
        python3-tqdm \
        openssh-server \
        python3-requests && \
    locale-gen en_US en_US.UTF-8 && \
    rm -rf /var/lib/apt/lists/*



ARG USERNAME=developer
ARG USER_UID=1000
ARG USER_GID=$USER_UID
RUN groupadd --gid $USER_GID $USERNAME \
    && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME \
    && echo "$USERNAME:$USERNAME" | chpasswd \
    && adduser $USERNAME sudo \
    && mkdir -p /var/run/sshd

WORKDIR /home/$USERNAME/ws/src

# --- Слой 2: Подготовка исходников ---
COPY sfera_ws/src/sfera_bringup ./sfera_bringup
COPY --chmod=0755 entrypoint.sh /entrypoint.sh
COPY sfera_ws/src/.rosinstall ./

# Скачиваем ПРАВИЛЬНУЮ ветку для ROS 1
RUN vcs import . < .rosinstall

WORKDIR /home/$USERNAME/ws

# --- Слой 3: Сборка ---
RUN rm -f /etc/ros/rosdep/sources.list.d/20-default.list && \
    apt-get update && \
    if [ ! -f /etc/ros/rosdep/sources.list.d/20-default.list ]; then rosdep init; fi && \
    rosdep fix-permissions && \
    rosdep update && \
    apt-get install -y --no-install-recommends \
        libv4l-dev \
        libopencv-dev \
        python3-opencv \
        ros-noetic-cv-bridge \
        ros-noetic-image-transport \
        ros-noetic-camera-info-manager \
        ros-noetic-dynamic-reconfigure && \
    rosdep install --from-paths src --ignore-src -r -y \
        --skip-keys="python3-catkin-pkg python3-rospkg diagnostic_updater rclcpp_components sensor_msgs rviz" && \
    rm -rf /var/lib/apt/lists/* && \
    /bin/bash -c "source /opt/ros/noetic/setup.bash && catkin build"

RUN chown -R $USERNAME:$USERNAME /home/$USERNAME/ws && \
    echo "source /home/$USERNAME/ws/devel/setup.bash" >> /home/$USERNAME/.bashrc

EXPOSE 22
ENTRYPOINT ["/entrypoint.sh"]
CMD ["/usr/sbin/sshd", "-D"]