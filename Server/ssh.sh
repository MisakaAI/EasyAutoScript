#!/usr/bin/env bash

set -euo pipefail

# 客户端生成密钥并部署公钥（以普通用户执行）：
# mkdir -p ~/.ssh && chmod 700 ~/.ssh
# ssh-keygen -t ecdsa -b 521 -a 64 -f ~/.ssh/id_ecdsa_p521 -C "your_email@example.com"
# ssh-keygen -lf ~/.ssh/id_ecdsa_p521.pub
# ssh-copy-id -i ~/.ssh/id_ecdsa_p521.pub user@example.com
# ssh -i ~/.ssh/id_ecdsa_p521 user@example.com

# Debian 13：先确认普通用户可以登录，测试新连接前不要关闭当前会话。
# --disable-password 仅允许公钥登录，重跑时省略此参数不会恢复密码登录。
if (( $# > 1 )) || [[ -n ${1:-} && ${1:-} != --disable-password ]]; then
    echo "用法：sudo bash $0 [--disable-password]" >&2
    exit 2
fi

# Debian 13 默认在 /etc/ssh/sshd_config 开头通过 Include 按文件名字典序读取 sshd_config.d/*.conf。
# 下列全局配置项重复时以首次读取的值为准，因此 00-*.conf 优先于主文件中 Include 之后的同名配置。
# 安装时服务可能自动启动，先写入配置，不覆盖已有文件。
mkdir -p /etc/ssh/sshd_config.d
cd /etc/ssh/sshd_config.d
if [[ ! -e 00-hardening.conf && ! -L 00-hardening.conf ]]; then
    cat > 00-hardening.conf <<'EOF'
# 禁止 root 通过 SSH 登录，即使使用公钥也不例外。
PermitRootLogin no
# 禁止空密码登录。
PermitEmptyPasswords no
# 启用公钥认证。
PubkeyAuthentication yes

# 启用操作系统的 TCP 保活探测。
TCPKeepAlive yes
# 连续 60 秒未收到客户端数据时，通过 SSH 加密通道发送保活请求。
ClientAliveInterval 60
# 连续 10 次保活请求未获响应时断开连接；正常响应的空闲会话不受影响。
ClientAliveCountMax 10
EOF
fi

if [[ ${1:-} == --disable-password && ! -e 00-publickey.conf && ! -L 00-publickey.conf ]]; then
    cat > 00-publickey.conf <<'EOF'
# 仅允许公钥认证，排除其他登录方式。
AuthenticationMethods publickey
# 禁用密码认证。
PasswordAuthentication no
# 禁用键盘交互认证，防止通过 PAM 等机制输入密码登录。
KbdInteractiveAuthentication no
EOF
fi

# 安装 openssh
apt-get install -y openssh-server openssh-client

# 服务未启动时，sshd 自检也需要运行目录。
install -d -m 0755 /run/sshd
/usr/sbin/sshd -t
config=$(/usr/sbin/sshd -T)
grep -Fxq 'permitrootlogin no' <<< "$config" || {
    echo '禁止 root 登录未生效，请检查已有 SSH 配置。' >&2
    exit 1
}
if [[ ${1:-} == --disable-password ]]; then
    grep -Fxq 'authenticationmethods publickey' <<< "$config" || {
        echo '仅公钥认证未生效，请检查已有 SSH 配置。' >&2
        exit 1
    }
fi
systemctl enable --now ssh.service
systemctl reload ssh.service
