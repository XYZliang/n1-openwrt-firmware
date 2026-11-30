# N1 Lite — ImmortalWrt for Phicomm N1

基于 ImmortalWrt `openwrt-25.12` 构建的斐讯 N1（Amlogic S905D）精简固件。固件保留双 WiFi STA、独立 LAN、目的网段策略路由、基础网络服务和 Docker，并由 ophub 重打包 N1 启动镜像。

## 固件配置

| 模块 | 集成内容 |
| --- | --- |
| 平台 | Phicomm N1 / Amlogic S905D / aarch64 |
| 系统 | ImmortalWrt 25.12，armsr/armv8 rootfs |
| 启动镜像 | ophub `remake -b s905d` 重打包 |
| 管理地址 | `192.168.99.1` |
| Web 界面 | LuCI + Argon 主题 + 简体中文 |
| 多 WAN | mwan3 + LuCI mwan3 |
| 目的网段分流 | pbr + luci-app-pbr |
| PPPoE 多拨 | luci-app-syncdial + macvlan |
| DDNS | ddns-scripts + LuCI |
| UPnP | miniupnpd（由 luci-app-upnp 依赖引入） |
| 终端 | ttyd + LuCI |
| 容器 | Docker Engine + Docker CLI + Compose + luci-app-dockerman |
| N1 无线 | BCM43455 / AP6255 / brcmfmac SDIO，含专用固件、CLM 与 NVRAM |
| USB 无线 | MediaTek MT7921AU / kmod-mt7921u |
| 802.1X | wpad-openssl、CA 证书、OpenSSL 工具、EAP 认证诊断 |
| 网络诊断 | tcpdump、iperf3、usbutils |

## 网络规划

- LAN：N1 有线口 `eth0` 桥接为 `br-lan`；网段 `192.168.99.0/24`，路由器地址 `192.168.99.1`；DHCPv4 地址池 `192.168.99.100–192.168.99.249`。首次启动脚本在 odhcpd 默认配置后创建 LAN 并启用 DHCP，网线连接即可进入 LuCI。
- Office STA：绑定网络接口 `wwan_office`，DHCP 默认路由 metric 20。
- Guest STA：绑定网络接口 `wwan_guest`，DHCP 默认路由 metric 10，作为默认公网出口。
- 两个上游分别使用独立防火墙区域和 NAT。
- LAN 可以访问 Office 与 Guest；Office 与 Guest 之间双向禁止转发。
- IPv6 上游暂时关闭，避免第一版遗漏 IPv6 策略；后续可在确认企业 IPv6 网段及防火墙规则后启用。
- PBR 已启用并预置公司网段策略：`9.0.0.0/8` 指向 `wwan_office`。后续可在 LuCI 的 PBR 页面继续添加其他公司 CIDR；未匹配流量使用 Guest 默认路由。
- PBR 开启严格策略执行，Office 接口不可用时，匹配的公司网段流量不会回落到 Guest。

## 802.1X 与 MAC 注册

- 两路上游分别使用对应无线 STA 的 EAP 身份、密码或证书。
- 当前板载 BCM43455 使用 ImmortalWrt 对 N1 采用的 Raspberry Pi 4 AP6255 校准参数，NVRAM 预设本地管理 MAC `02:b7:bc:20:dd:b0`；使用 MAC 注册的企业网络时，先通过 `iw dev` 核对无线接口实际 MAC，再登记板载 WiFi 与 USB WiFi 的地址。
- 普通 STA + NAT 路由模式下，上游 AP 看到的是 N1 的无线 STA MAC；下游键盘和 MacBook 的 MAC 不会逐台透传到上游。下游设备通过 N1 的上游 IP 访问企业网络。
- 如果企业要求每台下游设备分别进行 MAC 准入，需要企业网络明确支持相应的多客户端桥接/准入方案；普通 NAT 路由无法提供逐台 MAC 认证。
- 公司服务器反向访问键盘时，可在 Office 区域配置限定源地址和端口的 DNAT 规则。需要先确认服务器网段、键盘服务端口和企业 WiFi 的客户端访问策略。第一版不预置 DMZ 或全端口映射。

## 无线并发说明

固件包含板载 BCM43455 与 MT7921AU USB 驱动，可用于两个独立 STA 上游。N1 板载无线同时打包 CYW43455 固件、CLM 和 phicomm,n1 专用 NVRAM 文件。下游 AP 与 STA 是否能在同一物理射频上并发，取决于驱动的 interface combinations、固件能力及同射频信道约束。刷机后使用 `iw list` 检查 `valid interface combinations`，再验证双 STA + AP 并发。若两张无线网卡均专用于 STA，需要额外 AP 射频或使用有线 LAN 接入下游设备。

## Docker 存储建议

N1 的 eMMC 容量有限，固件预留 2 GiB rootfs。建议连接 USB SSD，格式化为 ext4，并将 Docker 的 data-root 迁移到外置存储后再部署较大的镜像和容器。

## 编译方式

- 推送到 `n1-lite` 分支自动触发 GitHub Actions。
- 也可以在 Actions 页面手动运行 `Build N1 Lite`。
- 编译产物包含 N1 直刷镜像和 armsr 原始镜像。
- 成功构建后自动上传 Artifact，并发布 GitHub Release。

## 刷机提示

请确认设备已具备适配 N1 的第三方 U-Boot。优先使用 Actions / Release 中的 `s905d` 直刷镜像；刷写前核对镜像文件名、校验值和目标存储设备。首次启动后通过 LAN 访问 `http://192.168.99.1`。

## 免责声明

仅供个人学习与家用网络实验使用。刷写前请自行备份原有系统和配置。
