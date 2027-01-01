#!/usr/bin/env bash

set -euo pipefail

# https://nginx.org/en/linux_packages.html
# Linux Mint 使用对应的 Ubuntu 基础版本代号。
. /etc/os-release
case "${ID:-unknown}" in
    ubuntu|linuxmint)
        distro=ubuntu
        suite=${UBUNTU_CODENAME:-}
        if [[ "$ID" == ubuntu ]]; then
            suite=${suite:-${VERSION_CODENAME:-}}
        fi
        keyring=ubuntu-keyring
        ;;
    debian)
        distro=debian
        suite=${VERSION_CODENAME:-}
        keyring=debian-archive-keyring
        ;;
    *)
        echo "本脚本不支持当前系统：${ID:-unknown}" >&2
        exit 1
        ;;
esac

if [[ -z "$suite" ]]; then
    echo "无法确定 $distro 仓库所需的版本代号，已停止安装。" >&2
    exit 1
fi
echo "当前系统是 $ID，使用 Nginx 的 $distro 仓库（$suite）"

sudo apt install curl gnupg2 ca-certificates "$keyring"

# 导入一个官方的 nginx 签名密钥，以便 apt 验证软件包的真实性。
curl https://nginx.org/keys/nginx_signing.key | gpg --dearmor \
    | sudo tee /usr/share/keyrings/nginx-archive-keyring.gpg >/dev/null

# 确认下载的文件包含正确的密钥
# 8540A6F18833A80E9C1653A42FD21310B49F6B46
# 573BFD6B3D8FBC641079A6ABABF5BD827BD9BF62
# 9E9BE90EACBCDE69FE9B204CBCDCD8A38D88A2B3
gpg --dry-run --quiet --no-keyring --import --import-options import-show /usr/share/keyrings/nginx-archive-keyring.gpg

# 稳定的 nginx 软件包
echo "deb [signed-by=/usr/share/keyrings/nginx-archive-keyring.gpg] \
https://nginx.org/packages/$distro $suite nginx" \
    | sudo tee /etc/apt/sources.list.d/nginx.list

# 设置仓库钉顶
echo -e "Package: *\nPin: origin nginx.org\nPin: release o=nginx\nPin-Priority: 900\n" \
    | sudo tee /etc/apt/preferences.d/99nginx

# 安装 nginx
sudo apt update
sudo apt install nginx

