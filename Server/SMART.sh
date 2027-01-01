#!/usr/bin/env bash

set -euo pipefail

sudo apt install smartmontools

# 查看设备及 SMART 状态
# sudo smartctl --scan-open
# sudo smartctl -a /dev/disk/by-id/<DISK_ID>

# 每月 1 日 10:00 输出硬盘报告。已配置本机邮件投递时，cron 会发送命令输出。
# sudo crontab -e
# MAILTO=admin@example.com
# 0 10 1 * * /usr/sbin/smartctl -a /dev/disk/by-id/<DISK_ID>
