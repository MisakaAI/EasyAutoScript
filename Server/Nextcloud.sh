#!/usr/bin/env bash

set -euo pipefail

# 先安装 Nginx、Redis、PHP 和数据库。仅首次解压，不用此脚本升级。
sudo apt install curl unzip imagemagick librsvg2-bin libmagickcore-dev libmagickwand-dev cron
if [[ ! -e /var/www/nextcloud && ! -L /var/www/nextcloud ]]; then
    sudo mkdir -p /var/www
    tmp_dir=$(sudo mktemp -d /var/www/.nextcloud.XXXXXXXX)
    trap 'sudo rm -rf -- "$tmp_dir"' EXIT
    curl -fL https://download.nextcloud.com/server/releases/latest.zip | sudo tee "$tmp_dir/latest.zip" >/dev/null
    sudo unzip -q "$tmp_dir/latest.zip" -d "$tmp_dir"
    sudo chown -R www-data:www-data "$tmp_dir/nextcloud"
    sudo mv -Tn "$tmp_dir/nextcloud" /var/www/nextcloud
fi

# occ 和 cron.php 也需要 APCu。使用系统默认 PHP CLI 版本。
version=$(php -r 'echo PHP_MAJOR_VERSION, ".", PHP_MINOR_VERSION;')
ini=/etc/php/$version/cli/conf.d/99-nextcloud.ini
if [[ ! -e $ini ]] && ! grep -Eiq '^[[:blank:]]*apc\.enable_cli[[:blank:]]*=' \
    /etc/php/"$version"/cli/{php.ini,conf.d/*.ini}; then
    echo 'apc.enable_cli=1' | sudo tee "$ini" >/dev/null
fi

# /etc/nginx/conf.d/nextcloud.conf：按官方示例调整域名、根目录及 FPM 套接字。
# https://docs.nextcloud.com/server/latest/admin_manual/installation/nginx.html
# 大文件上传需同时调整 Nginx 的 client_max_body_size 和 fastcgi_read_timeout。
# /etc/php/8.4/fpm/conf.d/99-nextcloud.ini 示例（按内存和上传需求调整）：
# memory_limit = 4G
# max_input_time = 3600
# max_execution_time = 3600
# upload_max_filesize = 16G
# post_max_size = 16G
# output_buffering = 0
# redis.session.locking_enabled = 1
# redis.session.lock_retries = -1
# redis.session.lock_wait_time = 10000
# apc.shm_size = 512M
# opcache.enable = 1
# opcache.memory_consumption = 256
# opcache.interned_strings_buffer = 32
# opcache.revalidate_freq = 60
# 如需 CLI OPcache，在 cli/conf.d/ 中设置 opcache.enable_cli = 1。
# 仅当需要继承服务环境变量时，在 fpm/pool.d/www.conf 中设置 clear_env = no。
# sudo systemctl restart php8.4-fpm

# PostgreSQL 示例：sudo -u postgres psql
# CREATE ROLE nextcloud LOGIN;
# \password nextcloud
# CREATE DATABASE nextcloud OWNER nextcloud;

# 使用 Redis 套接字前，按 Server/Redis.sh 末尾示例授权 PHP-FPM。
# 完成网页安装后合并到 /var/www/nextcloud/config/config.php 的 $CONFIG：
# 'memcache.local' => '\OC\Memcache\APCu',
# 'memcache.locking' => '\OC\Memcache\Redis',
# 'redis' => [
#     'host' => '/run/redis/redis-server.sock',
#     'port' => 0,
#     'timeout' => 0.0,
# ],
# 'proxy' => '127.0.0.1:7890', // 仅在已配置本地代理时使用
# 'default_phone_region' => 'CN',
# 'maintenance_window_start' => 1, // UTC 01:00–05:00
# 'allowed_admin_ranges' => ['192.168.1.0/24'], // 确认管理地址后再启用

# 后台任务选择 Cron，sudo crontab -u www-data -e：
# */5 * * * * /usr/bin/php -f /var/www/nextcloud/cron.php
# cd /var/www/nextcloud
# sudo -u www-data php occ status
# sudo -u www-data php occ maintenance:repair --include-expensive
# sudo -u www-data php occ db:add-missing-indices
