#!/usr/bin/env bash

# C & C++
apt install -y build-essential cmake

# Python3
apt install -y python3 python3-dev python3-pip python3-venv
update-alternatives --install /usr/bin/python python /usr/bin/python3 1
pip config set global.index-url https://mirrors.tuna.tsinghua.edu.cn/pypi/web/simple

# UV
curl -LsSf https://astral.sh/uv/install.sh | sh

# 
apt install -y wget curl

# Git
apt install -y git

# Vim
apt install -y vim exuberant-ctags

# apt install nmap wakeonlan samba unzip