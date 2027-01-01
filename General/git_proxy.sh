#!/bin/bash
set -e

usage() {
    echo "用法: $0 [set|unset] [--global|--local]
  set       设置 Git HTTP/HTTPS 代理为 http://127.0.0.1:7890（默认）
  unset     清除所选范围内的代理配置
  --global  修改当前用户的全局配置（默认）
  --local   仅修改当前 Git 仓库的配置
  --help    显示此说明"
}

action=
scope=
for arg in "$@"; do
    case $arg in
        --help) usage; exit 0 ;;
        set|unset)
            if [[ -z $action ]]; then
                action=$arg
                continue
            fi
            ;;
        --global|--local)
            if [[ -z $scope ]]; then
                scope=$arg
                continue
            fi
            ;;
    esac
    echo "无效或重复的参数: $arg" >&2
    usage >&2
    exit 2
done
action=${action:-set}
scope=${scope:---global}

if [[ $scope == --local ]]; then
    git rev-parse --git-dir >/dev/null
fi

if [[ $action == set ]]; then
    git config "$scope" --replace-all http.proxy 'http://127.0.0.1:7890'
else
    # 清除仓库配置后，Git 仍可能使用全局配置或环境变量中的代理。
    # 配置项不存在时 --unset-all 返回 5，视为已清除。
    git config "$scope" --unset-all http.proxy || {
        status=$?
        if (( status != 5 )); then
            exit "$status"
        fi
    }
fi
