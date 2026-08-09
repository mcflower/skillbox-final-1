FROM ros:noetic-robot-focal

ENV DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8 LC_ALL=C.UTF-8

# --- Слой 1: Настройка ОС и установка ВСЕХ нужных библиотек ---
RUN apt-get update && \
    # Включаем universe/repository для python3-pydantic и ffmpeg
    apt-get install -y --no-install-recommends software-properties-common && \
    add-apt-repository universe && \
    apt-get update && \

    # Устанавливаем инструменты сборки и мультимедиа-библиотеки
    apt-get install -y --no-install-recommends \
        python3-rosdep \
        python3-catkin-tools \
        git \
        v4l-utils \
        ffmpeg \
        libavcodec-dev \
        libavformat-dev \
        libavutil-dev \
        libswscale-dev \
        python3-pydantic \
        python3-tqdm \
        python3-requests \
        locales \
        iproute2 iputils-ping net-tools gnupg2 lsb-release && \
    locale-gen en_US en_US.UTF-8 && \
    rm -rf /var/lib/apt/lists/*

COPY --chmod=0755 entrypoint.sh /entrypoint.sh

ARG USERNAME=developer
WORKDIR /home/$USERNAME/ws

# --- Слой 2: Установка только через rosdep (системные зависимости из package.xml) ---
# Копируем ТОЛЬКО манифесты для кэширования слоя
COPY sfera_ws/src/sfera_bringup/package.xml ./src/sfera_bringup/
COPY sfera_ws/src/usb_cam/package.xml ./src/usb_cam/
# Если есть realsense, копируем и его manifest тоже

RUN rm -f /etc/ros/rosdep/sources.list.d/20-default.list && \
    apt-get update && \
    rosdep init && \
    rosdep fix-permissions && \
    rosdep update && \
    # Ключевое исправление: пропускаем ключи, которых нет в базе Noetic (они нужны для ROS2 кода)
    rosdep install --from-paths src --ignore-src -r -y \
        --skip-keys="python3-catkin-pkg python3-rospkg image_transport_plugins diagnostic_updater rclcpp_components sensor_msgs rviz" && \
    rm -rf /var/lib/apt/lists/*

# --- Слой 3: Копирование остального кода и сборка Catkin ---
COPY sfera_ws/src/ ./src/

RUN /bin/bash -c "source /opt/ros/noetic/setup.bash && catkin_make"

# Права выставляем ПОСЛЕ того, как root собрал проект
RUN chown -R developer:developer /home/developer/ws && \
    echo "source /home/developer/ws/devel/setup.bash" >> /home/developer/.bashrc

EXPOSE 22
ENTRYPOINT ["/entrypoint.sh"]
CMD ["/usr/sbin/sshd", "-D"]