#!/usr/bin/env bash

set -euo pipefail

# 官方安装
# https://github.com/astral-sh/uv
curl -LsSf https://astral.sh/uv/install.sh | sh

# 使用中科大镜像进行安装
# export UV_DOWNLOAD_URL="https://mirrors.ustc.edu.cn/github-release/astral-sh/uv/LatestRelease/"
# curl -LsSf "${UV_DOWNLOAD_URL}uv-installer.sh" | sh

# if ! grep -q '^export UV_DOWNLOAD_URL=' ~/.zshrc 2>/dev/null; then
#     printf '\n# 下载、安装或更新 uv（中科大镜像）\nexport UV_DOWNLOAD_URL="%s"\n' "$UV_DOWNLOAD_URL" >> ~/.zshrc
# fi

# 配置 uv 下载 Python 发行版的镜像
if ! grep -q '^export UV_PYTHON_INSTALL_MIRROR=' ~/.zshrc 2>/dev/null; then
    cat >> ~/.zshrc <<'EOF'

# uv 下载 Python 发行版
export UV_PYTHON_INSTALL_MIRROR="https://mirrors.ustc.edu.cn/github-release/astral-sh/python-build-standalone/"
EOF
fi

# 南京大学镜像站（备用）
# export UV_PYTHON_INSTALL_MIRROR="https://mirror.nju.edu.cn/github-release/astral-sh/python-build-standalone/"

# 仅在没有用户配置时写入中科大镜像。
mkdir -p ~/.config/uv
if [[ ! -e ~/.config/uv/uv.toml && ! -L ~/.config/uv/uv.toml ]]; then
    cat > ~/.config/uv/uv.toml <<'EOF'
[[index]]
name = "pypi"
url = "https://pypi.org/simple"
default = true

[[proxy-index]]
name = "ustc"
url = "https://mirrors.ustc.edu.cn/pypi/simple"
artifact-base-url = "https://mirrors.ustc.edu.cn/pypi/packages"
proxy-for = "pypi"
EOF
fi

# 如需改用清华大学 TUNA，手动替换上面的索引配置：
# [[index]]
# url = "https://mirrors.tuna.tsinghua.edu.cn/pypi/web/simple/"
# default = true
