#!/usr/bin/env bash

# 以 root 身份运行，需已安装 sudo。
set -e

read -r -p '请输入用户名：' username
useradd -m -s /bin/bash -- "$username"
passwd -- "$username"

# 按用户名授权，避免 UID 被复用时其他用户继承免密 sudo 权限。
printf '"%s" ALL=(ALL:ALL) NOPASSWD:ALL\n' "$username" >> /etc/sudoers
