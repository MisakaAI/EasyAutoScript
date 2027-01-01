#!/usr/bin/env bash

set -euo pipefail

sudo apt install redis-server
sudo systemctl enable --now redis-server

# 已有套接字配置时不改动。
conf=/etc/redis/redis.conf
if ! sudo grep -Eq '^[[:blank:]]*unixsocket(perm)?[[:blank:]]' "$conf"; then
    sudo tee -a "$conf" >/dev/null <<'EOF'

unixsocket /run/redis/redis-server.sock
unixsocketperm 770
EOF
    sudo systemctl restart redis-server
fi

# 如需本机 PHP-FPM 访问 Redis，按实际运行用户授权并重启：
# sudo usermod -aG redis www-data
# sudo systemctl restart php8.4-fpm
# 仅用作缓存时可考虑 maxmemory-policy allkeys-lru；文件锁不应被淘汰。
