#!/usr/bin/env bash

set -euo pipefail

# 以 root 身份为 Nginx 安装 acme.sh，安装程序会添加自动续期任务。
# https://github.com/acmesh-official/acme.sh/wiki/Install-in-China
if (( EUID != 0 )); then
    echo '请以 root 身份运行。' >&2
    exit 1
fi

apt install -y git cron openssl curl
if [[ ! -x ~/.acme.sh/acme.sh ]]; then
    read -rp 'ACME 联系邮箱：' email
    src=$(mktemp -d)
    trap 'rm -rf -- "$src"' EXIT
    git clone --depth=1 https://github.com/acmesh-official/acme.sh.git "$src"
    (cd "$src" && ./acme.sh --install -m "${email:?请填写联系邮箱}")
fi

# DNS 验证示例（二选一）。acme.sh 会在 ~/.acme.sh 下保存续期所需的凭据。
# https://dash.cloudflare.com/profile/api-tokens
# read -rsp 'Cloudflare API Token: ' CF_Token; echo
# read -rp 'Cloudflare Account ID: ' CF_Account_ID
# export CF_Token CF_Account_ID
# ~/.acme.sh/acme.sh --issue --dns dns_cf -d example.com -d '*.example.com' --server letsencrypt
# unset CF_Token CF_Account_ID

# https://console.dnspod.cn/account/token/token
# read -rp 'DNSPod ID: ' DP_Id
# read -rsp 'DNSPod Key: ' DP_Key; echo
# export DP_Id DP_Key
# ~/.acme.sh/acme.sh --issue --dns dns_dp -d example.com -d '*.example.com' --server letsencrypt
# unset DP_Id DP_Key

# 安装证书，续期后自动重载 Nginx：
# install -d -m 700 /etc/ssl/example.com
# ~/.acme.sh/acme.sh --install-cert -d example.com \
#     --key-file /etc/ssl/example.com/privkey.pem \
#     --fullchain-file /etc/ssl/example.com/fullchain.pem \
#     --reloadcmd 'nginx -t && systemctl reload nginx.service'
