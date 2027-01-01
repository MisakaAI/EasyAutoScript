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
sudo apt install php-curl php-xml php-gd php-json php-mbstring php-zip php-bz2 php-intl php-gmp php-apcu php-imagick
