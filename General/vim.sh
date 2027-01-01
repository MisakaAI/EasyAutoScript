#!/usr/bin/env bash

set -euo pipefail

# 需要 root 权限；配置安装脚本也会以当前身份运行。
# https://github.com/MisakaAI/vim-config
apt install -y vim exuberant-ctags

# 使用独立临时目录，避免占用或删除当前目录下已有的 vim-config。
tmp_dir=$(mktemp -d)
trap 'rm -rf -- "$tmp_dir"' EXIT
git clone --depth=1 https://github.com/MisakaAI/vim-config.git "$tmp_dir/vim-config"
cd "$tmp_dir/vim-config"
bash ./install.sh
