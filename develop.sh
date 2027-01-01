#!/usr/bin/env bash

set -euo pipefail

# C & C++
apt install -y build-essential cmake

# Python3
apt install -y python3 python3-dev
update-alternatives --install /usr/bin/python python /usr/bin/python3 1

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
