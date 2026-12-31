#!/usr/bin/env bash

# Gogh - Terminal Themes
# https://github.com/Gogh-Co/Gogh

# 预安装
sudo apt-get install dconf-cli uuid-runtime

# 安装
# bash -c "$(wget -qO- https://gogh.website/gogh)"

# 安装特定主题
bash -c "$(wget -qO- https://gogh.website/gogh)" -- "Kanagawa Wave"
