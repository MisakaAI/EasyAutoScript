# 全新安装 Nextcloud 时复用配置

这些模板不是实例备份。重装前检查 `/var/www/nextcloud` 及其软链接指向，避免覆盖旧实例。全新安装应使用独立空目录和新数据库。`../Nextcloud.sh` 遇到已有安装目录会跳过解压。

## 重装前核对

已依据 Nextcloud 34.0.7.2 的以下输出核对。重装前可再确认一次：

```sh
cd /var/www/nextcloud
sudo -u www-data php occ config:list system
sudo -u www-data php occ app:list --enabled
sudo crontab -u www-data -l
```

不要加 `--private` 或公开完整输出。确认同步文件已完整下载，另核对数据目录和加密状态。以下应用已启用，重装后按需恢复，不必固定旧版本：

- `calendar`、`deck`：如有日历或看板，先导出并验证能否恢复；文件同步不包含这些记录。
- `notes`、`files_lock`、`office`、`richdocuments`、`richdocumentscode`：确认笔记文件已同步，重装后检查编辑和锁定功能。
- `twofactor_totp`、`twofactor_backupcodes`：若账户使用两步验证，新实例需重新绑定并生成新恢复码。

## 已从系统文件核对（PHP 8.4）

- **PHP**：先按 `../PHP.sh` 安装扩展。`../Nextcloud.sh` 按 CLI 版本将 `99-nextcloud.ini` 安装到 FPM 的 `conf.d/`，将 `99-cache.ini` 安装到 FPM 和 CLI 的 `conf.d/`。已有同名文件不覆盖。配置影响同版本的其他 PHP 应用，不必再改 `php.ini` 或模块原文件。
- **FPM 池**：`/etc/php/8.4/fpm/pool.d/www.conf` 的 `[www]` 中有 `clear_env = no`。这会让工作进程继承环境变量，只有确实依赖时才恢复。套接字为 `/run/php/php8.4-fpm.sock`。PHP 版本变化时同步调整路径。
- **Redis**：`../Redis.sh` 对应 `unixsocket /run/redis/redis-server.sock`、`unixsocketperm 770`。记得执行脚本末尾注释中的 `www-data` 加组步骤并重启 FPM。现机还设置了 `maxmemory-policy allkeys-lru`，未显式设置 `maxmemory`；如用于文件锁，不要盲目沿用可能淘汰锁的策略。
- **Nginx**：`nextcloud.conf` 中的域名和端口均为示例。部署前替换 `example.com`，调整 HTTPS 跳转端口 `28317` 和主端口 `39624`，并同步修改 `custom.config.php.example` 中的域名和主端口。准备证书和私钥，核对 16G 上传限制和 HSTS（含子域、preload），再将站点配置放到 `/etc/nginx/conf.d/`。`client_body_timeout` 为 600s，未显式设置 `fastcgi_read_timeout`。
- **Nginx 全局**：`nginx.conf` 使用 `user www-data;`、TLS 1.3、gzip 和 `include /etc/nginx/conf.d/*.conf;`，参见 `../Nginx.sh`。站点的 `fastcgi_pass php-fpm;` 依赖现机 `conf.d/default.conf` 中以下定义。若不恢复该文件，在 `http` 内或独立 `conf.d/php-fpm.conf` 中定义一次即可，不要重复定义：

```nginx
upstream php-fpm {
    server unix:/run/php/php8.4-fpm.sock;
}
```

部署后先用 `sudo php-fpm8.4 -t` 和 `sudo nginx -t` 检查，再重启 FPM、重载 Nginx。

## Nextcloud 配置与后台任务

- 使用 PostgreSQL（5432，表前缀 `oc_`）。参考 `../Nextcloud.sh` 创建数据库和角色，另设新密码。
- 网页安装后，将 `custom.config.php.example` 的域名改成与 Nginx 一致的实际域名，核对管理来源 `192.168.0.0/16` 和本机代理 `127.0.0.1:7890`。Redis 主机已脱敏，套接字路径依据系统配置与历史记录。确认后放到 `/var/www/nextcloud/config/custom.config.php`，属主 `www-data:www-data`，权限 `0640`。同名项会覆盖 `config.php`，后续调整也应修改此文件。
- SMTP 使用 SSL 465，需在本机补填发件地址、域名、主机、用户名及授权码并测试发送。不要提交凭据。新模板采用 `loglevel = 2`（Warning），不沿用旧实例的调试级别。
- 不迁移旧实例标识、密钥和安装状态。全新安装使用整数 `serverid = 0`，不要把该模板套用到已有实例或修改已设置的 `serverid`。
- 后台任务选择 Cron。确认路径指向新实例，在 `www-data` 的 crontab 中仅保留一条对应任务：

```cron
*/5 * * * * /usr/bin/php -f /var/www/nextcloud/cron.php
```
