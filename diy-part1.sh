#!/bin/bash
# diy-part1.sh — clone 源码后、feeds update 前执行
# 仅追加 Nikki feed；Nikki 固定到 v1.25.1（最后一个声明支持 OpenWrt 23.05 的版本）
set -e

NIKKI_COMMIT="15e7a8c9b8b5b24908b7de4807340f83232e4f2c"
grep -q '^src-git nikki ' feeds.conf.default || \
  echo "src-git nikki https://github.com/nikkinikki-org/OpenWrt-nikki.git^${NIKKI_COMMIT}" >> feeds.conf.default
