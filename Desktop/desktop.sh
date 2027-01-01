#!/usr/bin/env bash

set -euo pipefail

# 用于控制 X11 下的数字键盘锁定状态
sudo apt install -y numlockx

# 办公软件
sudo apt install -y libreoffice

# 视频播放
sudo apt install -y vlc

# 图像编辑
sudo apt install -y gimp

# 矢量绘图
sudo apt install -y inkscape

# 数字绘画
sudo apt install -y krita

# 音视频转码和处理
sudo apt install -y ffmpeg

# 远程桌面
sudo apt install -y remmina
