#!/usr/bin/env bash

set -euo pipefail

# 独立安装常用工具，无需运行完整初始化。
sudo apt install -y htop # 交互式查看进程和系统资源占用
sudo apt install -y tmux # 终端分屏和会话管理
sudo apt install -y screen # 保持和恢复后台终端会话
sudo apt install -y fastfetch # 显示系统和硬件信息
sudo apt install -y nmap # 发现网络主机和扫描端口
sudo apt install -y wakeonlan # 通过局域网唤醒设备
sudo apt install -y zip # 创建 ZIP 压缩包
sudo apt install -y unzip # 解压 ZIP 压缩包
sudo apt install -y zstd # 使用 Zstandard 压缩和解压文件
sudo apt install -y ffmpeg # 音视频转码和处理

# 可选：在 ~/.zshrc 中按需添加别名。
# alias du='du -h --max-depth=1'
# alias wol='wakeonlan 00:00:00:00:00:00'  # 替换为目标网卡地址
