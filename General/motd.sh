#!/usr/bin/env bash

set -euo pipefail

# 以 root 身份执行。install 会替换已有软链接，不改动链接指向的文件。
dir=/etc/update-motd.d
install -m 755 "$(dirname -- "$0")/99-panel" "$dir/99-panel"
sed -i 's/^[[:blank:]]*uname\([[:blank:]]\|$\)/# &/' "$dir/10-uname"
