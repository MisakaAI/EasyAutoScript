#!/usr/bin/env bash

# 安装 Docker Engine、Buildx 和 Compose，配置 Docker 守护进程代理。
# 默认使用官方仓库，可将 official 改为 tuna，或运行 bash docker.sh tuna。
DEFAULT_REPO="official"
PROXY_URL="http://127.0.0.1:7890"
NO_PROXY="localhost,127.0.0.1,::1,10.0.0.0/8,172.16.0.0/12,192.168.0.0/16"

# 命令或管道失败时立即退出，报告出错行并保留退出码。
set -Eeuo pipefail
trap 'status=$?; printf "第 %s 行执行失败，退出码为 %s，已停止安装。\n" "$LINENO" "$status" >&2; exit "$status"' ERR

# 在修改系统之前检查仓库参数。
if (( $# > 1 )); then
    echo "用法：bash docker.sh [official|tuna]" >&2
    exit 2
fi
case "${1-$DEFAULT_REPO}" in
    official) repo_base="https://download.docker.com/linux" ;;
    tuna) repo_base="https://mirrors.tuna.tsinghua.edu.cn/docker-ce/linux" ;;
    *)
        echo "仓库参数仅支持 official 或 tuna。" >&2
        exit 2
        ;;
esac

# 读取发行版信息，Linux Mint 使用其对应的 Ubuntu 基础版本代号。
if [[ ! -r /etc/os-release ]]; then
    echo "无法读取 /etc/os-release，无法识别当前系统。" >&2
    exit 1
fi
. /etc/os-release
conflicts=(docker.io docker-compose docker-doc docker-buildx podman-docker containerd runc)
case "${ID:-unknown}" in
    ubuntu)
        echo "当前系统是 Ubuntu"
        distro="ubuntu"
        suite="${UBUNTU_CODENAME:-${VERSION_CODENAME:-}}"
        ;;
    linuxmint)
        echo "当前系统是 Linux Mint"
        distro="ubuntu"
        suite="${UBUNTU_CODENAME:-}"
        ;;
    debian)
        echo "当前系统是 Debian"
        distro="debian"
        suite="${VERSION_CODENAME:-}"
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
repo_uri="$repo_base/$distro"
arch=$(dpkg --print-architecture)
echo "使用 Docker 仓库 $repo_uri（$suite，$arch）"

# 仅卸载已安装的冲突包。移除 containerd 或 runc 可能影响其他容器服务。
if [[ "$distro" == ubuntu ]]; then
    conflicts+=(docker-compose-v2)
fi
packages=$(dpkg-query -W -f='${Package} ${db:Status-Status}\n' |
    awk -v names="${conflicts[*]}" '
        BEGIN {
            n = split(names, list)
            for (i = 1; i <= n; i++) wanted[list[i]] = 1
        }
        $1 in wanted && $2 == "installed" { print $1 }
    ')
installed=()
if [[ -n "$packages" ]]; then
    mapfile -t installed <<< "$packages"
    sudo apt-get remove "${installed[@]}"
fi

# 安装 HTTPS 下载工具和证书，将仓库签名公钥保存到独立的密钥目录。
sudo apt-get update
sudo apt-get install ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL "$repo_uri/gpg" -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

# 写入稳定版软件源，仅允许使用指定公钥验证该仓库。
sudo tee /etc/apt/sources.list.d/docker.sources >/dev/null <<EOF
Types: deb
URIs: $repo_uri
Suites: $suite
Components: stable
Architectures: $arch
Signed-By: /etc/apt/keyrings/docker.asc
EOF

# 刷新索引，下载失败时停止，避免使用过期索引安装 Docker。
sudo apt-get -o APT::Update::Error-Mode=any update
sudo apt-get install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# 为 Docker 守护进程设置代理，本机和私有 IPv4 网段直接连接。
sudo mkdir -p /etc/systemd/system/docker.service.d
sudo tee /etc/systemd/system/docker.service.d/http-proxy.conf >/dev/null <<EOF
[Service]
Environment="HTTP_PROXY=$PROXY_URL"
Environment="HTTPS_PROXY=$PROXY_URL"
Environment="NO_PROXY=$NO_PROXY"
EOF

# 重新加载配置，启用开机自启并重启服务。重启可能中断运行中的容器。
sudo systemctl daemon-reload
sudo systemctl enable docker.service
sudo systemctl restart docker.service

# 检查服务状态并显示生效的代理配置。
sudo systemctl is-active --quiet docker.service
sudo systemctl show --property=Environment docker.service

# docker 组拥有等同于 root 的权限。通过 sudo 运行时，使用发起命令的普通用户。
target_user=$(id -un)
if (( EUID == 0 )); then
    target_user=${SUDO_USER:-root}
fi

if [[ "$target_user" != root ]]; then
    user_groups=$(id -nG -- "$target_user")
    if [[ " $user_groups " != *" docker "* ]]; then
        sudo usermod -aG docker -- "$target_user"
        echo "已将用户 $target_user 加入 docker 组，请注销后重新登录以使权限生效。"
    fi
fi
