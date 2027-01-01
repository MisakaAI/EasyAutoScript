#!/usr/bin/env bash

set -euo pipefail

# https://nginx.org/en/linux_packages.html
# Linux Mint 使用对应的 Ubuntu 基础版本代号。
. /etc/os-release
case "${ID:-unknown}" in
    ubuntu|linuxmint)
        distro=ubuntu
        suite=${UBUNTU_CODENAME:-}
        if [[ "$ID" == ubuntu ]]; then
            suite=${suite:-${VERSION_CODENAME:-}}
        fi
        keyring=ubuntu-keyring
        ;;
    debian)
        distro=debian
        suite=${VERSION_CODENAME:-}
        keyring=debian-archive-keyring
        ;;
    *)
        echo "本脚本不支持当前系统：${ID:-unknown}" >&2
        exit 1
        ;;
esac

if [[ -z "$suite" ]]; then
    echo "无法确定 $distro 仓库所需的版本代号，已停止安装。" >&2
    exit 1
fi
echo "当前系统是 $ID，使用 Nginx 的 $distro 仓库（$suite）"

sudo apt install curl gnupg2 ca-certificates "$keyring"

# 导入一个官方的 nginx 签名密钥，以便 apt 验证软件包的真实性。
curl https://nginx.org/keys/nginx_signing.key | gpg --dearmor \
    | sudo tee /usr/share/keyrings/nginx-archive-keyring.gpg >/dev/null

# 确认下载的文件包含正确的密钥
# 8540A6F18833A80E9C1653A42FD21310B49F6B46
# 573BFD6B3D8FBC641079A6ABABF5BD827BD9BF62
# 9E9BE90EACBCDE69FE9B204CBCDCD8A38D88A2B3
gpg --dry-run --quiet --no-keyring --import --import-options import-show /usr/share/keyrings/nginx-archive-keyring.gpg

# 稳定的 nginx 软件包
echo "deb [signed-by=/usr/share/keyrings/nginx-archive-keyring.gpg] \
https://nginx.org/packages/$distro $suite nginx" \
    | sudo tee /etc/apt/sources.list.d/nginx.list

# 设置仓库钉顶
echo -e "Package: *\nPin: origin nginx.org\nPin: release o=nginx\nPin-Priority: 900\n" \
    | sudo tee /etc/apt/preferences.d/99nginx

# 安装 nginx
sudo apt update
sudo apt install nginx
sudo systemctl enable --now nginx

# 官方包在 http 块中加载 conf.d；已有 gzip 配置时手动合并。
gzip_conf=/etc/nginx/conf.d/gzip.conf
if [[ ! -e $gzip_conf && ! -L $gzip_conf ]] && ! sudo grep -E '^[[:blank:]]*gzip(_[a-z_]+)?[[:blank:]]' \
    /etc/nginx/nginx.conf /etc/nginx/conf.d/*.conf >/dev/null; then
    sudo tee "$gzip_conf" >/dev/null <<'EOF'
gzip on;
gzip_vary on;
gzip_min_length 256;
gzip_comp_level 6;
gzip_http_version 1.1;
gzip_proxied expired no-cache no-store private no_last_modified no_etag auth;
gzip_types text/plain text/css application/json application/javascript text/xml application/xml application/xml+rss text/javascript image/svg+xml font/ttf font/opentype;
EOF
    sudo nginx -t
    sudo systemctl reload nginx
fi

# /etc/nginx/nginx.conf：使用下方各脚本的 www-data 套接字时，手动调整主配置：
# user www-data;
# 可选：http 块内仅允许 TLS 1.3
# ssl_protocols TLSv1.3;
# ssl_ecdh_curve X25519:prime256v1:secp384r1;
# ssl_prefer_server_ciphers off;

# /etc/nginx/conf.d/default.conf 示例：拒绝未匹配的请求。
# server {
#     listen 80 default_server;
#     listen [::]:80 default_server;
#     server_name _;
#     return 444;
# }
# server {
#     listen 443 ssl default_server;
#     listen [::]:443 ssl default_server;
#     ssl_reject_handshake on;
#     return 444;
# }

# 可选：交互式创建或更新用户，不用 -c，以免清空已有用户。
# sudo apt install apache2-utils
# sudo touch /etc/nginx/.htpasswd
# sudo chown root:www-data /etc/nginx/.htpasswd  # 组名与 worker 一致
# sudo chmod 640 /etc/nginx/.htpasswd
# sudo htpasswd -B /etc/nginx/.htpasswd webuser

# /etc/nginx/conf.d/example.com.conf
# server {
#     listen 443 ssl;
#     listen [::]:443 ssl;
#     http2 on;
#     server_name example.com;
#     ssl_certificate /etc/ssl/example.com/fullchain.pem;
#     ssl_certificate_key /etc/ssl/example.com/privkey.pem;
#     add_header Strict-Transport-Security "max-age=63072000" always;
#     root /var/www/html;
#     auth_basic "Restricted";
#     auth_basic_user_file /etc/nginx/.htpasswd;
# }
# 修改后：sudo nginx -t && sudo systemctl reload nginx

