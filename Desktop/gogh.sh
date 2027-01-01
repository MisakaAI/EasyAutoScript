#!/usr/bin/env bash

set -euo pipefail

# 在目标用户的桌面终端中运行，主题会写入该用户的终端配置。
# https://github.com/Gogh-Co/Gogh

sudo apt-get install dconf-cli uuid-runtime wget

# 单独下载官方脚本，避免下载失败时仍执行不完整的内容。
gogh=$(wget -O- https://gogh.website/gogh)

# 如需交互选择主题，用下一行替换末行。
# bash -c "$gogh"
bash -c "$gogh" -- "Kanagawa Wave"
