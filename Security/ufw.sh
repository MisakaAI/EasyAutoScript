#!/usr/bin/env bash

set -euo pipefail

if (( EUID != 0 )); then
    echo '请以 root 身份运行。' >&2
    exit 1
fi

apt install -y ufw

# 启用防火墙前先放行 SSH。
ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable
