#!/usr/bin/env bash

# oh my zsh
# https://ohmyz.sh/

# 安装
# sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

# Zsh
apt install -y zsh zsh-syntax-highlighting # zsh-autosuggestions
cat /etc/zsh/zshrc | grep zsh-syntax-highlighting
if [ $? != 0 ]
then
    sh -c 'echo "source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" >> /etc/zsh/zshrc'
    sh -c 'echo "setopt no_nomatch" >> /etc/zsh/zshrc'
    sh -c 'echo "zstyle \":completion:*\" rehash true" >> /etc/zsh/zshrc'
    # sed -i 's/plugins=(git)/plugins=(git zsh-autosuggestions)/g' ~/.zshrc
fi

# 从镜像站安装
# https://help.mirror.nju.edu.cn/ohmyzsh.git/?mirror=NJU

git clone https://mirror.nju.edu.cn/git/ohmyzsh.git
cd ohmyzsh/tools
RUNZSH=no REMOTE=https://mirror.nju.edu.cn/git/ohmyzsh.git sh install.sh

# 启用自动更新
# zstyle ':omz:update' mode auto
sed -i "s/^# zstyle ':omz:update' mode auto/zstyle ':omz:update' mode auto/" ~/.zshrc

# 设置默认主题
# omz theme set ys
sed -i 's/^ZSH_THEME="robbyrussell"/ZSH_THEME="ys"/' ~/.zshrc

# 更改远程仓库
# REMOTE=
# git -C $ZSH remote set-url origin https://mirror.nju.edu.cn/git/ohmyzsh.git
# git -C $ZSH pull

# 更改默认 Shell
# CHSH=yes

# 运行 ZSH
# RUNZSH=no

# 跳过更改默认 Shell 和 运行 ZSH
# sh install.sh --unattended

# 修改默认Shell
# sudo chsh -s $(which zsh) $USER
