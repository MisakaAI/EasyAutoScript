#!/usr/bin/env bash

set -euo pipefail

# 在 Ubuntu 26.04 上以需要同步的普通用户运行，首次授权需要交互。
# https://github.com/abraunegg/onedrive/blob/master/docs/ubuntu-package-install.md
# 可选桌面界面：https://github.com/sweatshopking/DriveDeck
. /etc/os-release
if [[ $ID != ubuntu || ${VERSION_ID:-} != 26.04 ]]; then
    echo '此软件源仅适用于 Ubuntu 26.04。' >&2
    exit 1
fi
if (( EUID == 0 )); then
    echo '请用需要同步 OneDrive 的普通用户运行。' >&2
    exit 1
fi

sudo apt-get update
sudo apt-get install --no-install-recommends ca-certificates curl gpg

# 先检查下载的公钥能否解析，再替换密钥文件；此处不校验指纹。
repo=https://download.opensuse.org/repositories/home:/npreining:/debian-ubuntu-onedrive/xUbuntu_26.04
keyring=/usr/share/keyrings/obs-onedrive.gpg
tmp_dir=$(mktemp -d)
trap 'rm -rf -- "$tmp_dir"' EXIT
curl -fsSL "$repo/Release.key" | gpg --batch --dearmor -o "$tmp_dir/onedrive.gpg"
gpg --batch --show-keys "$tmp_dir/onedrive.gpg" >/dev/null
sudo install -m 0644 "$tmp_dir/onedrive.gpg" "$keyring"

# 通过 signed-by 将该密钥的信任范围限定到 OneDrive 软件源。
arch=$(dpkg --print-architecture)
echo "deb [arch=$arch signed-by=$keyring] $repo/ ./" | sudo tee /etc/apt/sources.list.d/onedrive.list >/dev/null
sudo apt-get -o APT::Update::Error-Mode=any update
sudo apt-get install --no-install-recommends --no-install-suggests onedrive

# 移除全局自启动链接会影响所有用户，但不会删除各自的用户级链接。
link=/etc/systemd/user/default.target.wants/onedrive.service
if [[ -L $link ]]; then
    sudo rm "$link"
fi

# 当前用户没有可用的令牌文件时才提示授权。
if [[ ! -s "${XDG_CONFIG_HOME:-$HOME/.config}/onedrive/refresh_token" ]]; then
    echo '请按提示完成 OneDrive 账户授权。'
    onedrive
fi

# 立即启动同步，并在当前用户登录时自动启动。
systemctl --user daemon-reload
systemctl --user enable --now onedrive.service
