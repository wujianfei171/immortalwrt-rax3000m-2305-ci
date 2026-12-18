# ImmortalWrt 23.05 · CMCC RAX3000M NAND 云编译

基于 ImmortalWrt **openwrt-23.05** 默认配置，额外加入：

- **UPnP**（`luci-app-upnp` + `miniupnpd-nftables`）
- **Nikki**（`luci-app-nikki` + `nikki`，固定 v1.25.1，最后一个声明支持 OpenWrt 23.05 的版本）
- **Alist**（使用 ImmortalWrt 23.05 自带 `alist` 3.35.0 + `luci-app-alist`）
- **ttyd 网页终端**（`luci-app-ttyd` + `ttyd`）
- **TurboACC**（来自 `chenmozhijin/turboacc`，Flow Offload + BBR + NFT Fullcone）

## 设备 / 布局

- 目标设备：`cmcc_rax3000m`（**OpenWrt U-Boot layout**，生成 `.itb`）
- 这个布局就是 24.10 / 25.12 使用的 `cmcc_rax3000m` 布局，NAND 版同样适用。
- 如果你现在还是旧的 **custom U-Boot layout**（固件名带 `-nand-ubootmod`，产物是 `.bin`），这个 `.itb` 不适用，需要把 diy-part2.sh 里的设备换成 `cmcc_rax3000m-nand-ubootmod` 重新编译。

## 用法

1. 进入 **Actions → Build ImmortalWrt 23.05 for RAX3000M NAND → Run workflow**
2. 首次编译约 2–4 小时
3. 完成后在 **Releases**（`build-<run_number>`）或 **Artifacts** 下载
4. 升级时用：

```text
immortalwrt-mediatek-filogic-cmcc_rax3000m-squashfs-sysupgrade.itb
```

从 24.10 / 25.12 降级到 23.05 时建议先备份，再执行：

```sh
sysupgrade -n /tmp/immortalwrt-mediatek-filogic-cmcc_rax3000m-squashfs-sysupgrade.itb
```

（`-n` 表示不保留旧配置，避免旧版本 overlay / 配置残留引起问题。）

## 文件说明

| 文件 | 作用 |
|---|---|
| `diy-part1.sh` | 添加 Nikki feed，并固定 commit（v1.25.1） |
| `diy-part2.sh` | 选设备、选包、校验关键包是否选中 |
| `.github/workflows/build.yml` | 云编译流程（含 TurboACC、Artifacts、Release） |

## 说明

- **Nikki**：新版 Nikki 要求 OpenWrt ≥ 24.10，因此这里固定到 v1.25.1（支持 OpenWrt ≥ 23.05、内核 ≥ 5.13），Mihomo 由包自身从源码编译。
- **Alist**：23.05 自带 `luci-app-alist` 和 `alist` 3.35.0，Go 1.21 可编译，因此没有额外引入第三方 alist feed。
- **TurboACC**：官方脚本会替换 `firewall4`、`nftables`、`libnftnl` 为带补丁的版本并加入 `nft-fullcone`；这里使用 `--no-sfe`，默认启用 **Flow Offload + BBR + NFT Fullcone**，不使用 SFE（TurboACC 作者也不推荐默认开 SFE）。需要 SFE 可在 `diy-part2.sh` 里改 `INCLUDE_SHORTCUT_FE_CM=y`、`INCLUDE_OFFLOADING=n` 并改用不带 `--no-sfe` 的脚本。
- 产物中的 `preloader` / `uboot.fip` 是给更换 U-Boot 用的，**普通升级只需要 sysupgrade.itb**。

## 刷机

- 输出文件：`immortalwrt-mediatek-filogic-cmcc_rax3000m-squashfs-sysupgrade.itb`
- 默认 IP：`192.168.1.1`
- UPnP：LuCI → 服务 → UPnP
- Nikki：LuCI → 服务 → Nikki（先到 Profile 导入订阅）
- Alist：LuCI → 服务 → AList
- ttyd：LuCI → 服务 → 终端
- TurboACC：LuCI → 网络 → TurboACC

刷前请备份原厂分区 / 原配置。
