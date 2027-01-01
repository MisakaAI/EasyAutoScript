#!/usr/bin/env bash

set -euo pipefail

if (( EUID == 0 )); then
    echo '请用普通用户运行，不要对整个脚本使用 sudo。' >&2
    exit 1
fi

sudo apt-get install -y ca-certificates git zsh zsh-syntax-highlighting

# /etc/zsh/zshrc 对所有用户的交互式 Zsh 生效，逐项补齐缺失的设置。
# 依次保留未匹配的通配符、补全时刷新命令缓存、加载语法高亮。
for setting in 'setopt no_nomatch' 'zstyle ":completion:*" rehash true' \
    'source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh'; do
    if ! grep -Fxq "$setting" /etc/zsh/zshrc; then
        printf '\n%s\n' "$setting" | sudo tee -a /etc/zsh/zshrc >/dev/null
    fi
done

# 南京大学镜像：https://help.mirror.nju.edu.cn/ohmyzsh.git/?mirror=NJU
remote=https://mirror.nju.edu.cn/git/ohmyzsh.git
export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
if [[ -f "$ZSH/oh-my-zsh.sh" ]]; then
    echo 'Oh My Zsh 已安装，跳过重复安装。'
    exit 0
fi

# 临时目录只存放安装程序，正式安装位置由 $ZSH 指定。
tmp_dir=$(mktemp -d)
trap 'rm -rf -- "$tmp_dir"' EXIT
git clone --depth 1 "$remote" "$tmp_dir/ohmyzsh"

zshrc="${ZDOTDIR:-$HOME}/.zshrc"
existing=false
if [[ -e "$zshrc" || -L "$zshrc" ]]; then
    existing=true
fi

# 保留已有的 .zshrc，安装后不自动进入 Zsh。
RUNZSH=no KEEP_ZSHRC=yes REMOTE="$remote" sh "$tmp_dir/ohmyzsh/tools/install.sh"

if [[ $existing == true ]]; then
    echo "已保留 $zshrc，请确认其中已加载 Oh My Zsh。"
else
    # 仅对新生成的配置启用自动更新和 ys 主题。
    sed -i \
        -e "s/^# *zstyle ':omz:update' mode auto\b/zstyle ':omz:update' mode auto/" \
        -e 's/^ZSH_THEME="robbyrussell"/ZSH_THEME="ys"/' "$zshrc"
fi
