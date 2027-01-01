#!/usr/bin/env bash

set -euo pipefail

# 先安装 Nginx、Redis、PHP-FPM（含 php-pgsql）和 PostgreSQL。
# 配置与重装注意事项见 nextcloud/README.md。
# 仅首次解压，不用此脚本升级。
cd "$(dirname -- "${BASH_SOURCE[0]}")/nextcloud"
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

# CLI 与 FPM 使用相同 PHP 版本。
# occ 和 cron.php 也需要 APCu。
# 这些设置影响同版本的其他 PHP 应用；保留已有同名文件。
version=$(php -r 'echo PHP_MAJOR_VERSION, ".", PHP_MINOR_VERSION;')
sudo cp --update=none 99-cache.ini 99-nextcloud.ini "/etc/php/$version/fpm/conf.d/"
sudo cp --update=none 99-cache.ini "/etc/php/$version/cli/conf.d/"

# 以下步骤按需手动执行，配置文件路径相对于 Server/nextcloud/。
# Redis.sh 配置套接字后，授权 www-data。仅需继承环境变量时才在
# /etc/php/8.4/fpm/pool.d/www.conf 的 [www] 中设置 clear_env = no。
# sudo usermod -aG redis www-data
# sudo php-fpm8.4 -t && sudo systemctl restart php8.4-fpm

# https://docs.nextcloud.com/server/latest/admin_manual/installation/nginx.html
# 在仓库外替换 example.com，核对证书、端口和根目录。
# 确认已定义 upstream php-fpm（见 README.md），大文件上传按需调整 fastcgi_read_timeout。
# work=$(mktemp -d)
# cp nextcloud.conf "$work/"
# vim "$work/nextcloud.conf"
# sudo cp --update=none "$work/nextcloud.conf" /etc/nginx/conf.d/
# 首次安装时限制公网访问，避免他人抢先创建管理员账户；完成初始化后再开放。
# sudo nginx -t && sudo systemctl reload nginx

# PostgreSQL 示例：sudo -u postgres psql
# CREATE ROLE nextcloud LOGIN;
# \password nextcloud
# CREATE DATABASE nextcloud OWNER nextcloud;

# 仅限新实例：完成网页安装后，另存模板并核对域名、管理网段、代理和 Redis。
# 模板使用整数 serverid = 0、loglevel = 2；不要更改已有实例的 serverid。
# cp custom.config.php.example "$work/custom.config.php"
# vim "$work/custom.config.php"
# php -l "$work/custom.config.php" && sudo install -o www-data -g www-data -m 0640 "$work/custom.config.php" /var/www/nextcloud/config/custom.config.php
# 在管理页面补填 SMTP 发件地址、主机和凭据，测试邮件发送。

# 后台任务选择 Cron，sudo crontab -u www-data -e：
# */5 * * * * /usr/bin/php -f /var/www/nextcloud/cron.php
# cd /var/www/nextcloud
# sudo -u www-data php occ status
# sudo -u www-data php occ maintenance:repair --include-expensive
# sudo -u www-data php occ db:add-missing-indices
