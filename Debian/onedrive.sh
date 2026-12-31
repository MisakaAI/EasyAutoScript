#!/usr/bin/env bash

# onedrive
# https://github.com/abraunegg/onedrive/blob/master/docs/ubuntu-package-install.md

# 现代且功能丰富的 OneDrive Linux 桌面界面，用 Rust 写成
# https://github.com/sweatshopking/DriveDeck

# 移除由发行版创建的符号链接
sudo rm /etc/systemd/user/default.target.wants/onedrive.service

# 添加 OpenSuSE 构建服务仓库发布密钥
wget -qO - https://download.opensuse.org/repositories/home:/npreining:/debian-ubuntu-onedrive/xUbuntu_26.04/Release.key | gpg --dearmor | sudo tee /usr/share/keyrings/obs-onedrive.gpg > /dev/null

# 添加 OpenSuSE 构建服务存储库
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/obs-onedrive.gpg] https://download.opensuse.org/repositories/home:/npreining:/debian-ubuntu-onedrive/xUbuntu_26.04/ ./" | sudo tee /etc/apt/sources.list.d/onedrive.list

# 更新 apt 包缓存
sudo apt-get update

# 安装 onedrive
sudo apt install --no-install-recommends --no-install-suggests onedrive

# 作为系统服务运行
systemctl --user enable onedrive
systemctl --user start onedrive

# 以非root用户作为系统服务运行
systemctl enable onedrive@<username>.service
systemctl start onedrive@<username>.service
