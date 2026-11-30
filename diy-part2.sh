#!/bin/sh
# 脚本功能：检查 N1 Lite 固件默认配置文件。
# 代理、组网及 Go/BPF 专用补丁已从构建流程移除。
set -eu

test -f files/etc/uci-defaults/99-n1-custom || {
    echo "::error::缺少 N1 默认配置 files/etc/uci-defaults/99-n1-custom"
    exit 1
}

echo "N1 Lite 默认配置检查通过。"
