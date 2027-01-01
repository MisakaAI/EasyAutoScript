#!/usr/bin/env bash

set -euo pipefail

# Apache HTTP Server Version 2.4
# https://httpd.apache.org/docs/2.4/install.html

# 安装
sudo apt install apache2

# 开机后自动启动
sudo systemctl enable --now apache2.service
