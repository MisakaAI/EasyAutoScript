#!/usr/bin/env bash

set -euo pipefail

sudo apt install samba samba-vfs-modules

# 保留现有 smb.conf。确认协议和客户端兼容后，在其 [global] 末尾加入：
# include = /etc/samba/smb-global.conf
# 按实际允许的网段配置访问限制，例如：
# hosts allow = 192.0.2.0/24
if [[ ! -e /etc/samba/smb-global.conf && ! -L /etc/samba/smb-global.conf ]]; then
    sudo tee /etc/samba/smb-global.conf >/dev/null <<'EOF'
[global]
    workgroup = WORKGROUP
    server string = Samba Server Version %v
    server role = standalone server
    server min protocol = SMB3_11
    smb encrypt = required
    smb2 max read = 65536
    smb2 max write = 65536
    map to guest = never
    logging = file
    log file = /var/log/samba/log.%m
    max log size = 1000
    log level = 0
    security = user
    passdb backend = tdbsam
    load printers = no
    max connections = 200

    # macOS
    vfs objects = catia fruit streams_xattr
    ea support = yes
    fruit:metadata = stream
    fruit:model = MacSamba
    fruit:posix_rename = yes
    fruit:veto_appledouble = no
    fruit:wipe_intentionally_left_blank_rfork = yes
    fruit:delete_empty_adfiles = yes
    fruit:aapl = yes
EOF
fi

# /etc/samba/smb.conf 共享示例，按需合并，避免重复定义 [homes]。
# [homes]
#     valid users = %S
#     browseable = no
#     writable = yes
#     create mask = 0644
#     directory mask = 0755
#     inherit acls = yes
#
# [Data]
#     path = /srv/samba/data
#     valid users = username
#     guest ok = no
#     writable = yes
#     browseable = yes
#     create mask = 0644
#     directory mask = 0755
#
# [TimeMachine]
#     path = /srv/samba/timemachine
#     valid users = username
#     guest ok = no
#     writable = yes
#     browseable = no
#     create mask = 0644
#     directory mask = 0755
#     fruit:time machine = yes
#     fruit:time machine max size = 500G

# 为已有系统用户设置 Samba 密码，检查配置后重启。
# sudo smbpasswd -a username
# sudo pdbedit -L
# sudo testparm -s && sudo systemctl restart smbd.service
