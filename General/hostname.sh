#!/usr/bin/env bash

set -euo pipefail

# 修改主机名
if (( EUID != 0 )); then
    echo '请以 root 身份运行。' >&2
    exit 1
fi

echo "请输入主机名："
read hostname

### 更改主机名
if test -n "$hostname"; then
    echo "$hostname" > /etc/hostname
    hostname -F /etc/hostname
fi
