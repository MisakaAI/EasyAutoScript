#!/usr/bin/env bash

set -euo pipefail

# 安装操作系统默认的版本
# apt install postgresql

# https://www.postgresql.org/download/linux/ubuntu/
# https://www.postgresql.org/download/linux/debian/

# 使用 PostgreSQL Apt 仓库
sudo apt install -y postgresql-common
sudo /usr/share/postgresql-common/pgdg/apt.postgresql.org.sh

sudo apt update
sudo apt install postgresql-18