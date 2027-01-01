#!/usr/bin/env bash

set -euo pipefail

# 以 root 身份修改本机主机名，不改动 /etc/hosts。
if (( EUID != 0 )); then
    echo '请以 root 身份运行。' >&2
    exit 1
fi

read -r -p '请输入主机名（留空不修改）：' hostname

# 先设置当前主机名，命令成功后再覆盖持久配置。
if test -n "$hostname"; then
    hostname -- "$hostname"
    printf '%s\n' "$hostname" > /etc/hostname
fi
