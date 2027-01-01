#!/usr/bin/env bash

set -euo pipefail

# https://pkg.cloudflare.com/
# https://one.dash.cloudflare.com/
sudo apt install -y curl ca-certificates
sudo install -d -m 0755 /usr/share/keyrings
key=/usr/share/keyrings/cloudflare-main.gpg
if [[ ! -e $key && ! -L $key ]]; then
    tmp_key=$(mktemp)
    trap 'rm -f -- "$tmp_key"' EXIT
    curl -fsSL https://pkg.cloudflare.com/cloudflare-main.gpg -o "$tmp_key"
    sudo install -m 644 "$tmp_key" "$key"
fi

repo=/etc/apt/sources.list.d/cloudflared.list
if [[ ! -e $repo && ! -L $repo ]]; then
    echo "deb [signed-by=$key] https://pkg.cloudflare.com/cloudflared any main" | sudo tee "$repo"
fi
sudo apt update
sudo apt install -y cloudflared

# 可选：注册已有隧道，不把令牌写入命令历史。
# read -rsp 'Tunnel Token: ' token; echo
# sudo cloudflared service install "$token"
# unset token
