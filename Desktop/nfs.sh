#!/usr/bin/env bash

# 以 root 运行，仅安装 NFS 客户端，不挂载共享目录。
apt install -y nfs-common

# 临时挂载示例：将服务器地址、导出路径和本地挂载点替换为实际值。
# mount.nfs 192.168.1.10:/share /mnt

# 如需开机挂载，将对应配置写入 /etc/fstab：
# 192.168.1.10:/share  /mnt  nfs  defaults  0  0
