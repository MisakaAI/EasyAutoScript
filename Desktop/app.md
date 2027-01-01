# Application

## 浏览器

- [Google Chrome](https://www.google.cn/chrome/)
- [Microsoft Edge](https://www.microsoft.com/edge/download)
- [Firefox](https://www.mozilla.org/firefox/)

## 办公

- [LibreOffice](https://www.libreoffice.org/download/)
- [WPS Office](https://www.wps.cn/product/wpslinux)
- [WPS Office International](https://www.wps.com/download/)
- [Obsidian](https://obsidian.md/download) — 本地 Markdown 笔记

## 即时通讯

- [腾讯会议](https://meeting.tencent.com/download/)
- [钉钉](https://www.dingtalk.com/download)
- [飞书](https://www.feishu.cn/download)

## 网络

- [FlClash](https://github.com/chen08209/FlClash/releases/latest)

## 下载

- [qBittorrent](https://www.qbittorrent.org/download)

## 云存储

- [Nextcloud](https://nextcloud.com/install/)

## 开发

- [Visual Studio Code](https://code.visualstudio.com/Download)

## 三维建模

- [Blender](https://www.blender.org/download/)

## 游戏

- [Steam](https://store.steampowered.com/about/)

## 腾讯系

- [QQ](https://im.qq.com/linuxqq/index.shtml)
- [Weixin](https://linux.weixin.qq.com/)
- [QQ Music](https://y.qq.com/download/download.html)

## 系统启动盘

- [Ventoy](https://www.ventoy.net/cn/download.html)

## Android 投屏控制

- [scrcpy](https://github.com/Genymobile/scrcpy)

## 虚拟机

- [Virt-manager](https://virt-manager.org/)
- [VirtualBox](https://www.virtualbox.org/wiki/Downloads)

```bash
usermod -aG vboxusers $USER

modprobe -r kvm_intel
modprobe -r kvm

cat << EOF >> /etc/modprobe.d/blacklist.conf
# KVM
blacklist kvm
blacklist kvm_intel
EOF
```
