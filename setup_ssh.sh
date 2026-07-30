#!/bin/bash
set -e

USERNAME="$1"
if [ -z "$USERNAME" ]; then
    echo "Usage: $0 <username>"
    exit 1
fi

sudo apt install -y openssh-server
sudo sed -i 's/#PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config
id -u "$USERNAME" &>/dev/null || sudo adduser --disabled-password --gecos "" "$USERNAME"
sudo usermod -aG dialout "$USERNAME"
sudo systemctl enable ssh
sudo systemctl restart ssh
echo "SSH настроен."