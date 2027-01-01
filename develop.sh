#!/usr/bin/env bash

set -euo pipefail

# C & C++
apt install -y build-essential cmake

# Python3
apt install -y python3 python3-dev python3-pip python3-venv
update-alternatives --install /usr/bin/python python /usr/bin/python3 1
python3 -m pip config set global.index-url https://mirrors.tuna.tsinghua.edu.cn/pypi/web/simple

# Network Download
apt install -y wget curl

# Vim
apt install -y vim exuberant-ctags

# Git
apt install -y git

# Other
apt install -y htop
apt install -y tmux # screen
apt install -y fastfetch

# apt install nmap wakeonlan samba unzip
