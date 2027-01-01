#!/usr/bin/env bash

set -euo pipefail

# BBR是Google开源的TCP拥堵控制算法，于2016年9月开源。
# Linux kernel 4.9+ 已支持 tcp_bbr

if (( EUID != 0 )); then
    echo '请以 root 身份运行。' >&2
    exit 1
fi

# TCP 缓冲区、连接队列和并发上限
if [[ ! -e /etc/sysctl.d/99-tcp-buffers.conf && ! -L /etc/sysctl.d/99-tcp-buffers.conf ]]; then
    cat > /etc/sysctl.d/99-tcp-buffers.conf <<'EOF'
# 应用程序可设置的套接字接收、发送缓冲区上限（各 32 MiB）
net.core.rmem_max = 33554432
net.core.wmem_max = 33554432

# TCP 接收、发送缓冲区：最小值、默认值、自动调节上限（字节）
net.ipv4.tcp_rmem = 4096 87380 33554432
net.ipv4.tcp_wmem = 4096 65536 33554432

# 内核来不及处理接收的数据包时，输入队列最多可缓存的包数
net.core.netdev_max_backlog = 8192

# 监听套接字中已建立、等待应用程序接收的连接队列长度上限
net.core.somaxconn = 2048
EOF
    sysctl -p /etc/sysctl.d/99-tcp-buffers.conf
fi

# 启用 BBR，保留已有配置。
if [[ ! -e /etc/sysctl.d/99-bbr.conf && ! -L /etc/sysctl.d/99-bbr.conf ]]; then
    cat > /etc/sysctl.d/99-bbr.conf <<'EOF'
# 默认使用公平队列（fq），按流调度出站数据包
net.core.default_qdisc = fq

# 将 BBR 设为默认的 TCP 拥塞控制算法
net.ipv4.tcp_congestion_control = bbr
EOF
fi
sysctl -p /etc/sysctl.d/99-bbr.conf

# 查看是否编译了tcp_bbr 模块
lsmod | awk '/bbr/'

# 查看是否启用成功
sysctl net.ipv4.tcp_available_congestion_control
# net.ipv4.tcp_available_congestion_control = bbr cubic reno

sysctl net.ipv4.tcp_congestion_control
# net.ipv4.tcp_congestion_control = bbr
