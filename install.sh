#!/usr/bin/env bash

set -euo pipefail

if (( EUID != 0 )); then
    echo '请以 root 身份运行。' >&2
    exit 1
fi

# 将镜像站参数传给换源脚本，默认使用清华大学 TUNA。
bash "$(dirname "$0")/mirror.sh" "$@"

# 仅在 Debian 上安装 sudo
. /etc/os-release
if [ "$ID" = "debian" ]; then
    apt install -y sudo
fi

# 设置系统时区为 亚洲/上海
# dpkg-reconfigure tzdata
timedatectl set-timezone Asia/Shanghai

# 设置系统语言为 en_US.UTF-8
# dpkg-reconfigure locales
# locale-gen zh_CN.UTF-8
apt install -y locales
sed -i 's/^# *en_US\.UTF-8 UTF-8$/en_US.UTF-8 UTF-8/' /etc/locale.gen
locale-gen
update-locale LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8

# 安装开发环境
bash "$(dirname "$0")/develop.sh"
