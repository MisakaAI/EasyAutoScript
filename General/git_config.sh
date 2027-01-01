#!/bin/bash
set -e

# 以日常使用 Git 的用户运行，以下设置对该用户的所有仓库生效。
# 提交时使用的作者身份，与远程仓库的登录凭据无关。
git config --global user.name "MisakaAI"
git config --global user.email "ai@misaka.cn"

git config --global color.ui true # 输出到终端时显示颜色
git config --global push.default simple # 推送当前分支到同名远程分支
git config --global core.autocrlf input # 暂存文本文件时将 CRLF 转为 LF，检出时不转换
git config --global core.safecrlf true # 拒绝不可逆的换行符转换
git config --global core.quotepath false # 中文文件名或者路径不转义
git config --global core.editor vim # 使用 Vim 编辑提交信息等内容
git config --global format.pretty oneline # 显示历史记录时，每个提交的信息只显示一行
git config --global credential.helper store # 将凭据以明文形式保存在磁盘上
git config --global log.abbrevCommit true # 默认显示短 Hash
git config --global core.abbrev 8 # 短 Hash 默认显示 8 位，有歧义时自动加长

# '*' 关闭仓库所有者检查；只替换已有的通配符，保留具体目录条目。
git config --global --fixed-value --replace-all safe.directory '*' '*'

# 列出所有全局配置，分享输出前注意检查是否包含敏感信息。
git config --global -l
