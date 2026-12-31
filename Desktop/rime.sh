#!/usr/bin/env bash

# Rime
# https://rime.im/

# ibus-rime
apt install -y ibus-rime
mkdir -p ~/.config/ibus/rime

cat << 'EOF' > ~/.config/ibus/rime/default.custom.yaml
patch:
  # 设置候选词每页显示的数量（这里设为 9 个）
  "menu/page_size": 9

  # 设置候选词栏为横排显示（true 横排，false 竖排）
  "style/horizontal": true

  # 是否显示系统托盘图标（true显示，false 隐藏）
  "menu/display_tray": true

  # 呼出输入法方案选单的快捷键（这里设为 F4）
  "switcher/hotkeys": ["F4"]

  # 中英文切换相关设置
  ascii_composer:
    switch_key:
      # 按 Caps_Lock 时，将当前未上屏的编码直接上屏并切换为英文
      Caps_Lock: commit_code
      # 按左 Shift 键时，临时进入行内英文输入模式（如右侧也要，可加一行 Shift_R: inline_ascii）
      Shift_L: inline_ascii
EOF

ibus-daemon -drx

# Linux-Mint
# 系统设置 - 键盘 - 布局 - 添加 中文 (Rime) 布局

# 打开 IBus 首选项
# ibus-setup
# Linux Mint 中由 Cinnamon 接管，使用这个命令进行的设置无效。

# 雾凇拼音
# https://github.com/iDvel/rime-ice
cd ~
git clone https://github.com/rime/plum.git plum
cd ~/plum
bash rime-install iDvel/rime-ice:others/recipes/full

cd ~ && rm ~/plum

ibus-daemon -drx
ibus restart
