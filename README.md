# N1 Lite — ImmortalWrt for Phicomm N1

基于 ImmortalWrt \`openwrt-25.12\` 构建的斐讯 N1（Amlogic S905D）精简固件。固件保留多 WAN、无线接入、基础网络服务和 Docker，并由 ophub 重打包 N1 启动镜像。

## 固件配置

| 模块 | 集成内容 |
| --- | --- |
| 平台 | Phicomm N1 / Amlogic S905D / aarch64 |
| 系统 | ImmortalWrt 25.12，armsr/armv8 rootfs |
| 启动镜像 | ophub \`remake -b s905d\` 重打包 |
| 管理地址 | \`192.168.99.1\` |
| Web 界面 | LuCI + Argon 主题 + 简体中文 |
| 多 WAN | mwan3 + LuCI mwan3 |
| PPPoE 多拨 | luci-app-syncdial + macvlan |
| DDNS | ddns-scripts + LuCI |
| UPnP | miniupnpd（由 luci-app-upnp 依赖引入） |
| 终端 | ttyd + LuCI |
| 容器 | Docker Engine + Docker CLI + Compose + luci-app-dockerman |
| N1 无线 | BCM43455 / AP6255 / brcmfmac SDIO；wpad-openssl 完整 EAP supplicant |
| USB 存储 | USB Mass Storage / UAS / ext4 / exFAT / VFAT |
| 802.1X | wpad-openssl、CA 证书、OpenSSL 工具、EAP 认证诊断 |

## 网络能力说明

- mwan3 提供多 WAN 策略路由、按连接负载均衡和故障切换。
- syncdial 提供 PPPoE 多拨管理入口。
- 多个 WiFi STA 接口可以作为独立 WAN 接入 mwan3，具体并发能力取决于无线芯片、驱动和射频配置。
- mwan3 按连接分配流量。单条 TCP 连接通常使用其中一条 WAN 链路；跨链路带宽聚合需要 MPTCP、代理隧道或服务端配合。

## 双上游网络隔离

首次启动脚本预建两个三层 DHCP 接口和独立防火墙区域：

- 办公网 STA 绑定 `wwan_office`，归属 `office` 区域。
- Guest STA 绑定 `wwan_guest`，归属 `guest` 区域。
- LAN 可以分别转发至 office 和 guest，出口由 mwan3 策略选择。
- office 与 guest 之间配置双向显式 REJECT，两个区域均启用独立 NAT。
- 两路 STA 必须作为独立三层接口使用，不加入同一个二层 bridge。
- 上游 802.1X 应使用公司授权的 EAP 身份、密码或证书；按公司设备注册流程登记 N1 实际无线接口 MAC。

标准 NAT 会将下游设备流量转换为 N1 上游接口地址，LAN 侧 MAC 与私有地址不会作为二层帧转发到上游。NAT 不提供隐藏路由器或规避企业 NAC 的保证；请确认公司网络允许该网关及下游设备共享接入。

## Docker 存储建议

N1 的 eMMC 容量有限，固件预留 2 GiB rootfs。建议连接 USB SSD，格式化为 ext4，并将 Docker 的 data-root 迁移到外置存储后再部署较大的镜像和容器。

## 无线驱动说明

固件集成 N1 板载 BCM43455 SDIO 驱动及固件。MT7921AU 等 USB WiFi 芯片驱动暂不纳入第一版，待基础固件完成启动、无线和 mwan3 验证后再单独加入，控制内核模块组合与排障范围。

## 编译方式

- 推送到 \`n1-lite\` 分支自动触发 GitHub Actions。
- 也可以在 Actions 页面手动运行 \`Build N1 Lite\`。
- 编译产物包含 N1 直刷镜像和 armsr 原始镜像。
- 成功构建后自动上传 Artifact，并发布 GitHub Release。

## 刷机提示

请确认设备已具备适配 N1 的第三方 U-Boot。优先使用 Actions / Release 中的 \`s905d\` 直刷镜像；刷写前核对镜像文件名、校验值和目标存储设备。首次启动后通过 LAN 访问 \`http://192.168.99.1\`。

## 免责声明

仅供个人学习与家用网络实验使用。刷写前请自行备份原有系统和配置。
