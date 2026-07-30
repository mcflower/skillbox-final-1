#!/bin/bash
set -e

# Экспорт путей ROS для всех сессий
echo "source /opt/ros/noetic/setup.bash" >> /etc/bash.bashrc
echo "source /home/developer/ws/devel/setup.bash" >> /etc/bash.bashrc

# Запуск DBUS (требуется для RViz/rqt)
mkdir -p /var/run/dbus
dbus-daemon --system &

exec "$@"