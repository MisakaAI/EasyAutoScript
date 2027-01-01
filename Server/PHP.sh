#!/usr/bin/env bash

set -euo pipefail

# 安装 PHP
# sudo apt install php-common php-cli

# FastCGI Process Manager
sudo apt install php-fpm

# 支持 MySQL
sudo apt install php-mysql

# 支持 PostgreSQL
sudo apt install php-pgsql

# Nextcloud 常用扩展
sudo apt install php-curl php-xml php-gd php-json php-mbstring php-zip php-bz2 php-intl php-gmp php-apcu php-imagick php-bcmath php-redis

# 确认实际的 FPM 套接字路径。
grep -H '^listen[[:blank:]]*=' /etc/php/*/fpm/pool.d/www.conf

# /etc/nginx/conf.d/php.conf 示例（普通 PHP 站点，Nextcloud 使用其官方配置）。
# server {
#     listen 80;
#     server_name php.example.org;
#     root /var/www/html;
#     index index.html index.php;
#
#     location ~ \.(php|phar)(/|$) {
#         fastcgi_split_path_info ^(.+\.(?:php|phar))(/.*)$;
#         set $path_info $fastcgi_path_info;
#         try_files $fastcgi_script_name =404;
#         include fastcgi_params;
#         fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
#         fastcgi_param PATH_INFO $path_info;
#         fastcgi_pass unix:/run/php/php8.4-fpm.sock;
#     }
# }
