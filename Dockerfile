FROM ros:noetic-robot-focal

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC

# Установка OpenSSH сервера и необходимых библиотек GUI (для RViz внутри контейнера)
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
    && rm -rf /var/lib/apt/lists/*

# Генерация русской локали (опционально)
RUN apt-get update && apt-get install -y locales && rm -rf /var/lib/apt/lists/* \
    && locale-gen en_US en_US.UTF-8
ENV LANG=en_US.UTF-8

# Создание пользователя developer
ARG USERNAME=developer
ARG USER_UID=1000
ARG USER_GID=$USER_UID
RUN groupadd --gid $USER_GID $USERNAME \
    && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME \
    && echo "$USERNAME:$USERNAME" | chpasswd \
    && adduser $USERNAME sudo \
    && mkdir -p /var/run/sshd

# Копирование workspace внутрь образа
WORKDIR /home/$USERNAME/ws
COPY sfera_ws ./src/sfera_ws
COPY entrypoint.sh /

# Права, инициализация rosdep и сборка
RUN chmod +x /entrypoint.sh \
    && apt-get update \
    && rosdep init \
    && rosdep update \
    && rosdep install --from-paths src --ignore-src -r -y \
    && /bin/bash -c "source /opt/ros/noetic/setup.bash && catkin build" \
    && echo "source /home/$USERNAME/ws/devel/setup.bash" >> /home/$USERNAME/.bashrc \
    && chown -R $USERNAME:$USERNAME /home/$USERNAME/ws

EXPOSE 22

ENTRYPOINT ["/entrypoint.sh"]
CMD ["/usr/sbin/sshd", "-D"]