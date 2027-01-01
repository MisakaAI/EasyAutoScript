#!/usr/bin/env bash

set -euo pipefail

# 仅用于 Debian resolvconf，不直接修改 /etc/resolv.conf。
dir=/etc/resolvconf/resolv.conf.d
if [[ ! -d $dir ]] || ! command -v resolvconf >/dev/null; then
    echo '需要已配置的 Debian resolvconf。' >&2
    exit 1
fi

# 保留原有注释和配置。glibc 通常只使用前三个 nameserver，按需调整顺序。
if [[ ! -s $dir/head ]] || ! grep -q '^[[:space:]]*[^#[:space:]]' "$dir/head"; then
    cat >> "$dir/head" <<'EOF'
nameserver 1.1.1.1
nameserver 1.0.0.1
nameserver 2606:4700:4700::1111
nameserver 2606:4700:4700::1001
nameserver 8.8.8.8
nameserver 8.8.4.4
nameserver 2001:4860:4860::8888
nameserver 2001:4860:4860::8844
EOF
fi

if [[ ! -s $dir/tail ]] || ! grep -q '^[[:space:]]*[^#[:space:]]' "$dir/tail"; then
    cat >> "$dir/tail" <<'EOF'
nameserver 223.5.5.5
nameserver 223.6.6.6
nameserver 2400:3200::1
nameserver 2400:3200:baba::1
EOF
fi
resolvconf -u
