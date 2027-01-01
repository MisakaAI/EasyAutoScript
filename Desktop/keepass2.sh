#!/usr/bin/env bash

set -euo pipefail

# 以 root 运行。KeePass 2 在 X11 下使用 xdotool 模拟按键进行自动输入。
apt install -y keepass2 xdotool
keepass2='/usr/lib/keepass2'

# 安装简体中文语言包，启动后在 View → Change Language 中选择。
# https://github.com/wha4up/Keepass_Chinese_Simplified_Opt
mkdir -p "$keepass2/Languages"
# 下载成功后再替换语言包，避免重复运行时复制工作目录中的旧文件。
tmp_file=$(mktemp)
trap 'rm -f -- "$tmp_file"' EXIT
wget -O "$tmp_file" https://github.com/wha4up/Keepass_Chinese_Simplified_Opt/releases/download/v2.61-rev2/Chinese_Simplified.lngx
install -m 0644 "$tmp_file" "$keepass2/Languages/Chinese_Simplified.lngx"

# 输出可绑定到桌面全局快捷键的自动输入命令。
echo -e "<KeePass2 Auto-Type>"
echo -e "mono $keepass2/KeePass.exe --auto-type\n"
