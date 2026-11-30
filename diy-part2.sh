#!/bin/sh
# 脚本功能：检查 N1 首次启动网络配置及板载无线固件文件。
# 检查初始化脚本存在性、可执行权限和 Shell 语法，提前拦截文件部署错误。
set -eu

N1_INIT="files/etc/uci-defaults/zz-n1-custom"

test -f "$N1_INIT" || {
    echo "::error::缺少 N1 默认配置 $N1_INIT"
    exit 1
}

test -x "$N1_INIT" || {
    echo "::error::N1 初始化脚本缺少可执行权限：$N1_INIT"
    exit 1
}

sh -n "$N1_INIT" || {
    echo "::error::N1 初始化脚本 Shell 语法检查失败：$N1_INIT"
    exit 1
}

test -f files/lib/firmware/brcm/brcmfmac43455-sdio.phicomm,n1.txt || {
    echo "::error::缺少 N1 BCM43455 NVRAM 文件"
    exit 1
}

test -L files/lib/firmware/brcm/brcmfmac43455-sdio.phicomm,n1.bin || {
    echo "::error::缺少 N1 BCM43455 固件软链接"
    exit 1
}

test -L files/lib/firmware/brcm/brcmfmac43455-sdio.phicomm,n1.clm_blob || {
    echo "::error::缺少 N1 BCM43455 CLM 软链接"
    exit 1
}

echo "N1 Lite 首次启动配置及无线固件检查通过。"
