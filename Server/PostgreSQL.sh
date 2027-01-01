#!/usr/bin/env bash

set -euo pipefail

# 安装操作系统默认的版本
# apt install postgresql

# https://www.postgresql.org/download/linux/ubuntu/
# https://www.postgresql.org/download/linux/debian/

sudo apt install -y postgresql-common
sudo /usr/share/postgresql-common/pgdg/apt.postgresql.org.sh

# 将 PGDG 仓库切换到阿里云，保留发行版、组件和签名密钥等配置。
mirror=https://mirrors.aliyun.com/postgresql/repos/apt
pgdg=/etc/apt/sources.list.d/pgdg
if [[ -f $pgdg.sources ]]; then
    sudo sed -i "s|^URIs:.*|URIs: $mirror|I" "$pgdg.sources"
elif [[ -f $pgdg.list ]]; then
    sudo sed -Ei "s|^([[:blank:]]*deb(-src)?[[:blank:]]+(\\[[^]]*\\][[:blank:]]+)?)[^[:blank:]]+|\\1$mirror|" "$pgdg.list"
else
    echo '未找到 pgdg.sources 或 pgdg.list。' >&2
    exit 1
fi

sudo apt update
sudo apt install postgresql-18
