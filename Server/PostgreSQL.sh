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
sudo systemctl enable --now postgresql@18-main.service

# 本地管理、修改密码和测试 TCP 连接：
# sudo -u postgres psql
# \password postgres
# psql -h 127.0.0.1 -U postgres -d postgres

# 可选：允许指定局域网访问（按实际地址、数据库和用户调整）。
# /etc/postgresql/18/main/postgresql.conf
# listen_addresses = 'localhost,192.168.1.10'
# /etc/postgresql/18/main/pg_hba.conf
# host    app    app_user    192.168.1.0/24    scram-sha-256
# sudo systemctl restart postgresql@18-main.service

# 定时备份：以执行备份的用户创建 ~/.pgpass，权限必须为 0600。
# touch ~/.pgpass && chmod 600 ~/.pgpass
# 格式：主机:端口:数据库:用户名:密码
# 127.0.0.1:5432:app:app_user:替换为实际密码
# mkdir -p ~/Backup
# crontab -e（每天 03:00，日期中的 % 必须转义）
# 0 3 * * * pg_dump -h 127.0.0.1 -U app_user -d app --no-owner --compress=zstd --create --clean > "$HOME/Backup/app_$(date +\%Y\%m\%d).sql.zst"
