#!/usr/bin/env bash

# 检测是否是 ROOT 用户
if [ "$UID" != "0" ]; then
    echo "Error: This script must be run as root !"
    exit 0
fi

# 支持 sudo
# debian only
apt install sudo

# 支持 https
# debian only
apt install apt-transport-https ca-certificates -y

# 更新软件源
apt update && apt upgrade -y && apt autoremove -y

# 设置系统时区为 亚洲/上海
# dpkg-reconfigure tzdata
timedatectl set-timezone Asia/Shanghai

# 设置系统语言为 en_US.UTF-8
# dpkg-reconfigure locales
# locale-gen zh_CN.UTF-8
locale-gen en_US.UTF-8
localectl set-locale en_US.UTF-8
echo -e "LANG=en_US.UTF-8\nLC_ALL=en_US.UTF-8" > /etc/default/locale

# Other
apt install -y htop tmux # screen
apt install -y fastfetch
