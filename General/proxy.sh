#!/bin/bash

# 以普通用户运行 bash General/proxy.sh，仅写入 /usr/local/bin 时使用 sudo。
set -e

sudo install -m 644 /dev/stdin /usr/local/bin/proxy.sh <<'EOF'
export ALL_PROXY="http://127.0.0.1:7890"
export HTTP_PROXY="$ALL_PROXY"
export HTTPS_PROXY="$ALL_PROXY"
export NO_PROXY="localhost,127.0.0.1,::1,.local,10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,100.64.0.0/10"

export all_proxy="$ALL_PROXY"
export http_proxy="$HTTP_PROXY"
export https_proxy="$HTTPS_PROXY"
export no_proxy="$NO_PROXY"
EOF

alias_line="alias proxy='source /usr/local/bin/proxy.sh'"
touch ~/.zshrc
if ! grep -Fxq "$alias_line" ~/.zshrc; then
    printf '\n%s\n' "$alias_line" >> ~/.zshrc
fi

echo '重新打开 Zsh 或执行 source ~/.zshrc 后，输入 proxy 启用代理。'
