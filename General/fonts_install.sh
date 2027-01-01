#!/usr/bin/env bash

set -euo pipefail

# 先将字体放入 /usr/share/fonts，再以 root 身份运行此脚本。
# 为当前目录生成传统 X11 字体索引，不递归处理子目录。
cd /usr/share/fonts
mkfontscale
mkfontdir

# 强制重建 Fontconfig 配置中各字体目录的缓存。
fc-cache -fv
cd -
