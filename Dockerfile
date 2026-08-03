FROM ros:noetic-robot-focal

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC

# Объединяем установку всех системных пакетов в один RUN для экономии слоев
# Инициализацию rosdep убираем, она выполнена в entrypoint базового образа ROS
RUN apt-get update && apt-get install -y --no-install-recommends \
    openssh-server \
    dbus-x11 \
    x11-apps \
    mesa-utils \
    iputils-ping \
    net-tools \
    iproute2 \
    wget \
    gnupg2 \
    lsb-release \
    locales \
    # Устанавливаем python3-rosdep, если его вдруг нет в минимальном билде noetic-robot
    python3-rosdep \
    && rm -rf /var/lib/apt/lists/*

# Генерация локали вынесена отдельно от установки GUI-библиотек,
# но списки apt обновлять второй раз не нужно благодаря объединению выше
RUN locale-gen en_US en_US.UTF-8
ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8

ARG USERNAME=developer
ARG USER_UID=1000
ARG USER_GID=$USER_UID
RUN groupadd --gid $USER_GID $USERNAME \
    && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME \
    && echo "$USERNAME:$USERNAME" | chpasswd \
    && adduser $USERNAME sudo \
    && mkdir -p /var/run/sshd

WORKDIR /home/$USERNAME/ws
COPY sfera_ws ./src/sfera_ws
COPY --chmod=0755 entrypoint.sh /entrypoint.sh

# Ключевые изменения здесь:
# 1. Убран "rosdep init"
# 2. Добавлен флаг --skip-keys="python3-catkin-pkg python3-rospkg" на случай конфликтов версий питона внутри Ubuntu Focal
# 3. Флаг --simulate заменен на реальное выполнение (-y)
# 4. source добавлен перед вызовом catkin_make через bash -c
RUN chmod +x /entrypoint.sh \
    && rosdep update \
    && rosdep install --from-paths src --ignore-src -r -y --skip-keys="python3-catkin-pkg python3-rospkg" \
    && /bin/bash -c "source /opt/ros/noetic/setup.bash && catkin_make" \
    && echo "source /home/$USERNAME/ws/devel/setup.bash" >> /home/$USERNAME/.bashrc \
    && chown -R $USERNAME:$USERNAME /home/$USERNAME/ws

EXPOSE 22

ENTRYPOINT ["/entrypoint.sh"]
CMD ["/usr/sbin/sshd", "-D"]