#!/bin/bash

set -euo pipefail

# 安装 lm-sensors 后，可用以下命令查看或持续监控温度：
# sensors
# 仅显示 k10temp-pci-00c3 的温度
# sensors | grep "k10temp-pci-00c3" -A 2
# 监控温度
# watch sensors

shopt -s nullglob
sensors=(/sys/class/hwmon/hwmon*/temp1_input)
if (( ${#sensors[@]} == 0 )); then
    echo '未找到 hwmon 温度通道。' >&2
    exit 1
fi

# --json 输出传感器名称和摄氏温度，保留同名设备的独立读数。
json=false
if [[ ${1:-} == --json ]]; then
    json=true
    separator=''
    printf '['
fi

# hwmon 编号可能变化，按设备名称显示第一个温度通道。
# sysfs 以千分之一摄氏度为单位，跳过读取失败的通道，避免误报为 0 °C。
for sensor in "${sensors[@]}"; do
    read -r name < "${sensor%/*}/name"
    [[ $name == acpitz ]] && continue
    read -r temp < "$sensor" 2>/dev/null || continue
    temp=$(LC_ALL=C awk -v temp="$temp" 'BEGIN {printf "%.2f", temp / 1000}')

    if $json; then
        printf '%s\n  {"sensor": "%s", "temperature_c": %s}' "$separator" "$name" "$temp"
        separator=','
        continue
    fi

    case "$name" in
        nvme)      name='NVMe 固态硬盘' ;;
        k10temp)   name='AMD 处理器（温控）' ;;
        iwlwifi_*) name='英特尔无线网卡' ;;
        amdgpu)    name='AMD 显卡' ;;
    esac
    printf '%s: %s °C\n' "$name" "$temp"
done

if $json; then
    printf '\n]\n'
fi
