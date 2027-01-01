#!/usr/bin/env bash

set -euo pipefail

# 以 root 身份运行，默认使用清华大学 TUNA 镜像站。
# 用法：bash mirror.sh [tuna|aliyun|huawei|ustc|sdu]

# 现代 APT 内置 HTTPS 支持。若缺少根证书，换源前先用原有源安装：
# apt install -y ca-certificates

. /etc/os-release
mint_repo=linuxmint
case "${1-tuna}" in
    tuna) mirror=https://mirrors.tuna.tsinghua.edu.cn ;;
    aliyun)
        mirror=https://mirrors.aliyun.com
        mint_repo=linuxmint-packages
        ;;
    huawei) mirror=https://mirrors.huaweicloud.com ;;
    ustc) mirror=https://mirrors.ustc.edu.cn ;;
    sdu)
        if [[ $ID == linuxmint ]]; then
            echo "山东大学未提供 Linux Mint 软件包仓库，请选择 tuna、aliyun、huawei 或 ustc。" >&2
            exit 1
        fi
        mirror=https://mirrors.sdu.edu.cn
        ;;
    *)
        echo "用法：bash mirror.sh [tuna|aliyun|huawei|ustc|sdu]" >&2
        exit 2
        ;;
esac
sources_dir=/etc/apt/sources.list.d

# 重复执行时保留第一次切换前的配置。
backup() {
    if [[ -f $1 && ! -e $1.bak ]]; then
        cp -p "$1" "$1.bak"
    fi
}

case "$ID" in
    debian|ubuntu)
        suite=${VERSION_CODENAME:?无法获取发行版代号}
        # Debian 使用独立的安全更新仓库，Ubuntu 则通过套件名区分安全更新。
        if [[ $ID == debian ]]; then
            repo=debian
            security=debian-security
            official='(deb|security|ftp(\.[a-z]+)?)\.debian\.org/debian(-security)?'
            components="main contrib non-free non-free-firmware"
        else
            # Ubuntu 的 ARM 等非 x86 架构使用 ubuntu-ports 镜像。
            case "$(dpkg --print-architecture)" in
                amd64|i386) repo=ubuntu ;;
                *) repo=ubuntu-ports ;;
            esac
            security=$repo
            official='([a-z]+\.)?(archive|security|ports)\.ubuntu\.com/ubuntu(-ports)?'
            components="main restricted universe multiverse"
        fi

        # 按 DEB822 格式重写发行版源，仍使用发行版官方密钥验证仓库签名。
        file=$sources_dir/$ID.sources
        backup "$file"
        cat > "$file" <<EOF
# 如需源码包，将对应的 Types 改为 deb deb-src。
Types: deb
URIs: $mirror/$repo
Suites: $suite $suite-updates $suite-backports
Components: $components
Signed-By: /usr/share/keyrings/$ID-archive-keyring.gpg

# 安全更新也使用所选镜像站，同步可能略晚于官方源。
Types: deb
URIs: $mirror/$security
Suites: $suite-security
Components: $components
Signed-By: /usr/share/keyrings/$ID-archive-keyring.gpg
EOF

        # 避免旧格式的官方二进制源与新配置重复，保留第三方源。
        legacy=/etc/apt/sources.list
        pattern="^[[:space:]]*deb[[:space:]]+https?://$official/?[[:space:]]"
        if [[ -f $legacy ]] && grep -Eq "$pattern" "$legacy"; then
            backup "$legacy"
            sed -Ei "\@$pattern@s/^/# /" "$legacy"
        fi
        ;;
    linuxmint)
        # 仅替换 Mint 及其 Ubuntu 或 Debian 基础源的地址，保留版本代号和组件。
        # 基础源的安全更新也切换到所选镜像站。打开 mintsources 即可能重写此文件。
        file=$sources_dir/official-package-repositories.list
        backup "$file"
        # 同时匹配官方地址和已切换过的镜像地址，便于再次换源。
        sed -Ei "
            s@https?://(packages\.linuxmint\.com|[^/[:space:]]+/linuxmint(-packages)?)/?([[:space:]])@$mirror/$mint_repo/\3@
            s@https?://[^/[:space:]]+/(ubuntu|debian|debian-security)/?([[:space:]])@$mirror/\1\2@
        " "$file"
        ;;
    *)
        echo "不支持为 $ID 切换镜像站，保留现有软件源。" >&2
        ;;
esac

# 更新软件包索引、升级已安装的软件包并清理不再需要的依赖。
apt update && apt upgrade -y && apt autoremove -y
