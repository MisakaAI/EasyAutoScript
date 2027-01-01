#!/usr/bin/env bash

set -euo pipefail

sudo apt install apcupsd

# USB UPS 示例：先备份 /etc/apcupsd/apcupsd.conf，再按设备修改对应项。
# DEVICE 留空自动检测；按实际续航设置关机阈值，TIMEOUT 0 禁用计时关机。
# UPSNAME MyUPS
# UPSCABLE usb
# UPSTYPE usb
# DEVICE
# LOCKFILE /var/lock
# BATTERYLEVEL 30
# MINUTES 5
# TIMEOUT 0

# 确认配置后启用并检查状态：
# sudo systemctl enable apcupsd.service
# sudo systemctl restart apcupsd.service
# /usr/sbin/apcaccess status

# 已安装 zsh 时添加状态查询别名，保留已有定义。
if [[ -f /etc/zsh/zshrc ]] && ! grep -Eq '^[[:space:]]*alias[[:space:]]+apcstatus=' /etc/zsh/zshrc; then
    sudo tee -a /etc/zsh/zshrc >/dev/null <<'EOF'

alias apcstatus='/usr/sbin/apcaccess status | grep -E "UPSMODE|BCHARGE|TIMELEFT|STATUS|LOADPCT"'
EOF
fi
