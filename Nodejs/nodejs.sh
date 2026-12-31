#!/usr/bin/env bash

# Node.js
# https://nodejs.org/zh-cn/download

# 下载并安装 nvm：
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash

# 代替重启 shell
\. "$HOME/.nvm/nvm.sh"

# 下载并安装 Node.js：
nvm install 26

# 验证 Node.js 版本：
node -v # Should print "v26.15.1".

# 验证 npm 版本：
npm -v # Should print "11.21.3".

# 使用 npmmirror 镜像站
# https://npmmirror.com/
npm config set registry https://registry.npmmirror.com

# 检查仓库源
npm get registry
