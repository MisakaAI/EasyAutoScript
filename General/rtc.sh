#!/usr/bin/env bash

set -euo pipefail

if (( EUID != 0 )); then
    echo '请以 root 身份运行。' >&2
    exit 1
fi

# 将硬件时间设置为 localtime
# --adjust-system-clock 修改本地RTC模式时，需要调整系统时钟
timedatectl set-local-rtc 1 --adjust-system-clock

# 硬件时间设置成 UTC
# timedatectl set-local-rtc 0

# 网络时间同步[布尔值]
timedatectl set-ntp false

# 将系统时钟设置到硬件时钟
hwclock --systohc