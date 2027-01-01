#!/usr/bin/env bash

set -euo pipefail

# 在支持该 PPA 的 Ubuntu 系统上以有 sudo 权限的普通用户运行。
# https://obsproject.com/wiki/install-instructions#linux

sudo apt install ffmpeg -y

# 添加 OBS Studio 官方 PPA，后续通过 APT 接收更新。
sudo add-apt-repository ppa:obsproject/obs-studio
sudo apt update
sudo apt install obs-studio -y
