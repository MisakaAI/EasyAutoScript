#!/usr/bin/env bash

set -euo pipefail

sudo apt install udisks2

# 挂载示例：先核对分区、文件系统和挂载点，再手动添加到 /etc/fstab。
# lsblk -f
# sudo blkid
# sudo mkdir -p /mnt/volume1 /mnt/volume2
# UUID=<UUID1> /mnt/volume1 ext4 defaults 0 2
# UUID=<UUID2> /mnt/volume2 ext4 defaults 0 2
# sudo findmnt --verify
# sudo systemctl daemon-reload
# sudo mount /mnt/volume1
# sudo mount /mnt/volume2

# 关机时按启动顺序的逆序停止服务：先停共享，再卸载，最后停止 udisks2。
# 其他占用磁盘的服务也应列入 Before。手动停止此单元同样会执行 ExecStop。
unit=/etc/systemd/system/close-udisk.service
if [[ ! -e $unit && ! -L $unit ]]; then
    sudo tee "$unit" >/dev/null <<'EOF'
[Unit]
Description=Unmount USB disks on shutdown
Wants=udisks2.service
After=local-fs.target udisks2.service
Before=smbd.service

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/usr/bin/true
ExecStop=/usr/bin/sync
# 按实际设备修改。断电前须成功卸载该设备的所有分区。
# ExecStop=/usr/bin/udisksctl unmount --no-user-interaction -b /dev/disk/by-uuid/<UUID1>
# ExecStop=/usr/bin/udisksctl unmount --no-user-interaction -b /dev/disk/by-uuid/<UUID2>
# ExecStop=/usr/bin/udisksctl power-off --no-user-interaction -b /dev/disk/by-id/<USB_DISK_ID>
TimeoutStopSec=120

[Install]
WantedBy=multi-user.target
EOF
fi

# 核对并取消所需命令的注释后再启用：
# sudo systemctl daemon-reload
# sudo systemctl enable --now close-udisk.service
