#!/bin/bash

set -euo pipefail

# 安装 lm-sensors 后，可用以下命令查看或持续监控温度：
# sensors
# 仅显示 k10temp-pci-00c3 的温度
# sensors | grep "k10temp-pci-00c3" -A 2
# 监控温度
# watch sensors

# hwmon 编号可能随启动顺序变化，可查看各目录下的 name 文件确认设备。
# 读取各设备的第一个温度通道；读取失败时退出，避免误报为 0 °C。
temp1=$(cat /sys/class/hwmon/hwmon1/temp1_input)
temp2=$(cat /sys/class/hwmon/hwmon2/temp1_input)

# sysfs 以千分之一摄氏度为单位，转换后保留两位小数。
celsius1=$(awk "BEGIN {printf \"%.2f\n\", $temp1 / 1000}")
celsius2=$(awk "BEGIN {printf \"%.2f\n\", $temp2 / 1000}")

echo "hwmon1: $celsius1 °C"
echo "hwmon2: $celsius2 °C"
