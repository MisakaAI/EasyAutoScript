#!/usr/bin/env bash

set -euo pipefail

# 以普通用户运行，安装 IBus 和雾凇拼音；仅安装系统包时使用 sudo。
# Rime: https://rime.im/
if (( EUID == 0 )); then
    echo '请用普通用户运行，不要对整个脚本使用 sudo。' >&2
    exit 1
fi

sudo apt-get install -y ibus ibus-rime librime-plugin-lua git curl

# 指定 IBus 目录，避免 Plum 选中其他前端。
export rime_dir="$HOME/.config/ibus/rime"
mkdir -p "$rime_dir"

# 雾凇拼音: https://github.com/iDvel/rime-ice
tmp_dir=$(mktemp -d)
trap 'rm -rf -- "$tmp_dir"' EXIT
git clone --depth 1 https://github.com/rime/plum.git "$tmp_dir/plum"
bash "$tmp_dir/plum/rime-install" iDvel/rime-ice:others/recipes/full

# 以下两个个人补丁仅在文件不存在时写入，保留已有配置和符号链接。
write_if_missing() {
    if [[ -e "$1" || -L "$1" ]]; then
        printf '保留已有配置：%s\n' "$1"
    else
        cat > "$1"
    fi
}

# 每页显示 9 个候选词，按 F4 打开方案选单。
write_if_missing "$rime_dir/default.custom.yaml" <<'EOF'
patch:
  "menu/page_size": 9
  "switcher/hotkeys": ["F4"]

  # Caps Lock 提交当前编码，左 Shift 临时切换为行内英文输入
  "ascii_composer/switch_key/Caps_Lock": commit_code
  "ascii_composer/switch_key/Shift_L": inline_ascii
EOF

# 让 IBus 横向排列候选词。
write_if_missing "$rime_dir/ibus_rime.custom.yaml" <<'EOF'
patch:
  "style/horizontal": true
EOF

if [[ -n ${DISPLAY:-} || -n ${WAYLAND_DISPLAY:-} ]]; then
    ibus restart || ibus-daemon -drx
else
    echo '未检测到图形会话，请在登录桌面后启动或重启 IBus。'
fi

# 首次使用时，在 IBus 设置（ibus-setup）的“输入法”中添加中文 (Rime)。
