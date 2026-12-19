# ImmortalWrt 23.05 · CMCC RAX3000M NAND（ubootmod / .bin）云编译

基于 ImmortalWrt **openwrt-23.05** 默认配置，额外加入：

- **UPnP**（`luci-app-upnp` + `miniupnpd-nftables`）
- **Nikki**（`luci-app-nikki` + `nikki`，固定 v1.25.1，最后一个声明支持 OpenWrt 23.05 的版本）
- **Nikki GeoSite 数据**（`geosite-lite.dat`，预置为 `/etc/nikki/run/GeoSite.dat`）
- **ttyd 网页终端**（`luci-app-ttyd` + `ttyd`）
- **TurboACC**（来自 `chenmozhijin/turboacc`，Flow Offload + BBR + NFT Fullcone）

## 设备 / 布局

- 目标设备：`cmcc_rax3000m-nand-ubootmod`
- 设备名：RAX3000M NAND version（**custom U-Boot layout**）
- 产物格式：`.bin`（factory.bin / sysupgrade.bin）
- 仅适用于已刷入 custom U-Boot layout 的 RAX3000M NAND；如果你设备是 OpenWrt U-Boot layout（用 `.itb` 的那种），不要刷这个包。

## 用法

1. 进入 **Actions → Build ImmortalWrt 23.05 for RAX3000M NAND → Run workflow**
2. 首次编译约 2–4 小时
3. 完成后在 **Releases**（`build-<run_number>`）或 **Artifacts** 下载

## 刷机

产物：

```text
immortalwrt-mediatek-filogic-cmcc_rax3000m-nand-ubootmod-squashfs-sysupgrade.bin
immortalwrt-mediatek-filogic-cmcc_rax3000m-nand-ubootmod-squashfs-factory.bin
```

- 已在该固件内：用 `sysupgrade.bin`（或 LuCI 里上传 sysupgrade.bin）
- U-Boot Web 恢复页面首次刷入：用 `factory.bin`
- 从其他版本降级时建议先备份，再执行：

```sh
sysupgrade -n /tmp/immortalwrt-mediatek-filogic-cmcc_rax3000m-nand-ubootmod-squashfs-sysupgrade.bin
```

（`-n` 表示不保留旧配置，避免旧 overlay 残留；确认需要保留配置时去掉 `-n`。）

## 文件说明

| 文件 | 作用 |
|---|---|
| `diy-part1.sh` | 添加 Nikki feed，并固定 commit（v1.25.1） |
| `diy-part2.sh` | 选设备、选包、校验关键包、下载并预置 GeoSite.dat |
| `.github/workflows/build.yml` | 云编译流程（含 TurboACC、Artifacts、Release） |

## 说明

- **Nikki**：新版 Nikki 要求 OpenWrt ≥ 24.10，因此固定到 v1.25.1（支持 OpenWrt ≥ 23.05、内核 ≥ 5.13），Mihomo 由包自身从源码编译。
- **Nikki GeoSite**：来源为 `MetaCubeX/meta-rules-dat` 的 `geosite-lite.dat`。Mihomo 只会读取 `GeoSite.dat`，所以固件中存成 `/etc/nikki/run/GeoSite.dat`（Nikki 的 `-d` 工作目录就是 `/etc/nikki/run`）。构建时用固定 SHA256 校验，文件变化会直接让编译失败。
- **TurboACC**：官方脚本会替换 `firewall4`、`nftables`、`libnftnl` 为带补丁的版本并加入 `nft-fullcone`；这里使用 `--no-sfe`，默认启用 **Flow Offload + BBR + NFT Fullcone**，不使用 SFE。
- 产物中的 `preloader` / `uboot.fip` 是给更换 U-Boot 用的，**普通升级只需要 sysupgrade.bin**。

## 刷机后入口

- 默认 IP：`192.168.1.1`
- UPnP：LuCI → 服务 → UPnP
- Nikki：LuCI → 服务 → Nikki（先到 Profile 导入订阅）
- ttyd：LuCI → 服务 → 终端
- TurboACC：LuCI → 网络 → TurboACC

刷前请备份原厂分区 / 原配置。
