#!/usr/bin/env bash

set -euo pipefail

if (( EUID != 0 )); then
    echo '请以 root 身份运行。' >&2
    exit 1
fi

# 与按本地时间保存硬件时钟（RTC）的系统双启动时使用。
# 按本地时间解释 RTC，并据此调整系统时钟；切换前请确认 RTC 的实际时间。
timedatectl set-local-rtc 1 --adjust-system-clock

# 如需恢复 UTC 模式，可单独执行以下命令：
# timedatectl set-local-rtc 0

# 关闭网络自动校时，恢复时将 false 改为 true。
timedatectl set-ntp false
