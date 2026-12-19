#!/bin/bash
# diy-part2.sh — feeds / TurboACC 准备完成后执行
# 在 ImmortalWrt 23.05 默认配置基础上增加：
#   UPnP、Nikki、ttyd、TurboACC
set -e

# ===== 1. 设备 + 包 =====
# cmcc_rax3000m-nand-ubootmod = RAX3000M NAND（custom U-Boot layout），生成 .bin
cat > .config <<'EOF'
CONFIG_TARGET_mediatek=y
CONFIG_TARGET_mediatek_filogic=y
CONFIG_TARGET_mediatek_filogic_DEVICE_cmcc_rax3000m-nand-ubootmod=y

# 无线驱动（目标默认已带，显式写出以防被 package 配置覆盖）
CONFIG_PACKAGE_kmod-mt7915e=y
CONFIG_PACKAGE_wpad-openssl=y

# UPnP
CONFIG_PACKAGE_luci-app-upnp=y
CONFIG_PACKAGE_miniupnpd-nftables=y

# ttyd
CONFIG_PACKAGE_luci-app-ttyd=y
CONFIG_PACKAGE_ttyd=y

# Nikki（v1.25.1，Mihomo 内核由包自身编译）
CONFIG_PACKAGE_luci-app-nikki=y
CONFIG_PACKAGE_nikki=y

# TurboACC（使用 Flow Offload + BBR + NFT Fullcone，默认不使用 SFE）
CONFIG_PACKAGE_luci-app-turboacc=y
CONFIG_PACKAGE_luci-app-turboacc_INCLUDE_OFFLOADING=y
CONFIG_PACKAGE_luci-app-turboacc_INCLUDE_SHORTCUT_FE=n
CONFIG_PACKAGE_luci-app-turboacc_INCLUDE_SHORTCUT_FE_CM=n
CONFIG_PACKAGE_luci-app-turboacc_INCLUDE_SHORTCUT_FE_DRV=n
CONFIG_PACKAGE_luci-app-turboacc_INCLUDE_BBR_CCA=y
CONFIG_PACKAGE_luci-app-turboacc_INCLUDE_NFT_FULLCONE=y
EOF

make defconfig

# ===== 2. 校验关键包都被真正选中（避免依赖变化导致漏包） =====
grep -q '^CONFIG_TARGET_mediatek_filogic_DEVICE_cmcc_rax3000m-nand-ubootmod=y' .config || {
  echo "ERROR: device cmcc_rax3000m-nand-ubootmod is not selected"
  exit 1
}

check_pkg() {
  grep -q "^CONFIG_PACKAGE_${1}=y" .config || {
    echo "ERROR: package '${1}' is not enabled in .config"
    exit 1
  }
}

check_pkg luci-app-upnp
check_pkg miniupnpd-nftables
check_pkg luci-app-ttyd
check_pkg luci-app-nikki
check_pkg nikki
check_pkg luci-app-turboacc
check_pkg kmod-mt7915e
check_pkg wpad-openssl

# ===== 3. 预置 Nikki 的 GeoSite 数据 =====
# Mihomo 只识别工作目录下的 GeoSite.dat，所以把 geosite-lite.dat 存成 GeoSite.dat。
# Nikki 启动 mihomo 时使用 -d /etc/nikki/run，这里最终会进入
# /etc/nikki/run/GeoSite.dat，开机后无需联网下载即可使用 geosite 规则。
GEO_SITE_URL="https://testingcf.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@release/geosite-lite.dat"
GEO_SITE_SHA256="b8c5706889a8ad4a48662e84b14a4d35abf0b10de47c85c94febfad841150af5"
mkdir -p files/etc/nikki/run
curl -fsSL --retry 3 --retry-delay 3 "$GEO_SITE_URL" -o files/etc/nikki/run/GeoSite.dat
echo "${GEO_SITE_SHA256}  files/etc/nikki/run/GeoSite.dat" | sha256sum -c -
