#!/bin/bash
set -e

# Настройка локали UTF-8
sudo locale-gen en_US en_US.UTF-8
sudo update-locale LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8
export LANG=en_US.UTF-8

# Добавление репозитория ROS 1 (если не добавлен)
if ! grep -q "ros.list" /etc/apt/sources.list.d/ros.list; then
    sudo apt update && sudo apt install -y curl gnupg lsb-release
    sudo sh -c 'echo "deb http://packages.ros.org/ros/ubuntu $(lsb_release -cs) main" > /etc/apt/sources.list.d/ros.list'
    curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.asc | sudo apt-key add -
fi

# Обновление пакетов
sudo apt update

# Установка базовых пакетов ROS 1 и инструментов
sudo apt install -y ros-noetic-desktop-full python3-catkin-tools python3-rosdep git

# Инициализация rosdep
sudo rosdep init
rosdep update

# Установка драйверов железа
sudo apt install -y \
    ros-noetic-velodyne \
    ros-noetic-rplidar-ros \
    librealsense2-dkms librealsense2-utils \
    ros-noetic-realsense2-camera \
    ros-noetic-xsens-mti-driver \
    can-utils \
    openssh-server

echo "Установка зависимостей завершена."
echo "Не забудьте выполнить 'source /opt/ros/noetic/setup.bash'"