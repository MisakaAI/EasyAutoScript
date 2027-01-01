#!/usr/bin/env bash

set -euo pipefail

# 以 root 身份运行。预先安装 /usr/local/bin/mihomo，自行准备 /etc/mihomo/config.yaml。
# https://wiki.metacubex.one/startup/service/
unit=/etc/systemd/system/mihomo.service
if [[ -e $unit || -L $unit || -e /usr/lib/systemd/system/mihomo.service ]]; then
    echo '已有 mihomo.service，保留现有配置。'
    exit 0
fi

mkdir -p /etc/mihomo
cat > "$unit" <<'EOF'
[Unit]
Description=mihomo
After=network-online.target
Wants=network-online.target

[Service]
LimitNOFILE=1000000
CapabilityBoundingSet=CAP_NET_ADMIN CAP_NET_RAW CAP_NET_BIND_SERVICE CAP_SYS_TIME CAP_SYS_PTRACE CAP_DAC_READ_SEARCH CAP_DAC_OVERRIDE
ExecStart=/usr/local/bin/mihomo -d /etc/mihomo
ExecReload=/bin/kill -HUP $MAINPID
Restart=always

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload

# 按个人配置检查并启用服务：
# /usr/local/bin/mihomo -t -d /etc/mihomo
# systemctl enable --now mihomo.service
# systemctl status mihomo.service
# curl -x http://127.0.0.1:7890 https://www.google.com/
