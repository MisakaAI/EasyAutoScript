#!/usr/bin/env bash

set -euo pipefail

# BBR是Google开源的TCP拥堵控制算法，于2016年9月开源。
# Linux kernel 4.9+ 已支持 tcp_bbr

if (( EUID != 0 )); then
    echo '请以 root 身份运行。' >&2
    exit 1
fi

# 启用BBR
cat > /etc/sysctl.d/99-bbr.conf <<'EOF'
net.core.default_qdisc = fq
net.ipv4.tcp_congestion_control = bbr
EOF
sysctl -p /etc/sysctl.d/99-bbr.conf

# 查看是否编译了tcp_bbr 模块
lsmod | awk '/bbr/'

# 查看是否启用成功
sysctl net.ipv4.tcp_available_congestion_control
# net.ipv4.tcp_available_congestion_control = bbr cubic reno

sysctl net.ipv4.tcp_congestion_control
# net.ipv4.tcp_congestion_control = bbr
