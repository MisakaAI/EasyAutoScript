#!/usr/bin/env bash

set -euo pipefail

# Debian 13，使用 systemd 日志监控 SSH。
sudo apt install -y fail2ban iptables

jail=/etc/fail2ban/jail.d/sshd.local
if sudo test -e "$jail" || sudo test -L "$jail"; then
    echo "保留已有配置：$jail"
    exit 0
fi

sudo tee "$jail" >/dev/null <<'EOF'
[sshd]
enabled = true
backend = systemd
port = ssh
bantime = 1d
findtime = 3600
maxretry = 3
banaction = iptables
# 如需白名单，请替换为自己的管理地址。
# ignoreip = 127.0.0.1/8 ::1 192.0.2.10
EOF

sudo fail2ban-client -t
sudo systemctl try-restart fail2ban.service

# 按需启用或停用：
# sudo systemctl enable --now fail2ban.service
# sudo systemctl disable --now fail2ban.service
