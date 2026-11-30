#!/bin/sh
# 脚本功能：在 feeds update 前添加 Argon 主题软件源。
# 其余软件包全部使用 ImmortalWrt 官方 feeds。
set -eu

# 精简不使用的电话软件源。
sed -i '/^src-git telephony /d' feeds.conf.default

# 幂等添加 Argon 官方仓库。
if ! grep -q '^src-git argon ' feeds.conf.default; then
    echo 'src-git argon https://github.com/jerrykuku/luci-theme-argon.git;master' >> feeds.conf.default
fi

echo "===== N1 Lite feeds ====="
cat feeds.conf.default
