#!/usr/bin/env bash
# ============================================================
# N1 插件源接入：全部走原作者官方仓库，每次编译拉最新。
# 用法：N1-plugins.sh <OpenWrt源码目录> <仓库根目录>
# 与 HG5585F workflow「Add extra feeds」逻辑一致，额外做首页顶栏校验。
# ============================================================
set -euo pipefail

OWRT_ROOT="${1:?usage: N1-plugins.sh <owrt-root> <repo-root>}"
REPO_ROOT="${2:?usage: N1-plugins.sh <owrt-root> <repo-root>}"
cd "$OWRT_ROOT"

echo "=== N1: 安装插件 feed（作者官方源）==="
# honk 集成包原作者就是 kenzok8（核心 daeuniverse/honk、Web Zakkaus/doona），非中间打包仓。
grep -q '^src-git honk ' feeds.conf || echo "src-git honk https://github.com/kenzok8/openwrt-honk.git" >> feeds.conf
grep -q '^src-git partexp ' feeds.conf || echo "src-git partexp https://github.com/sirpdboy/luci-app-partexp.git" >> feeds.conf
grep -q '^src-git diskman ' feeds.conf || echo "src-git diskman https://github.com/sbwml/luci-app-diskman.git" >> feeds.conf
./scripts/feeds update honk partexp diskman
./scripts/feeds install honk luci-app-honk luci-app-partexp luci-app-diskman

echo "=== N1: 晶晨宝盒 luci-app-amlogic（ophub 官方源，U盘/TF卡写 eMMC）==="
# 官方仓库 ophub/luci-app-amlogic（Flippy 搭档 ophub 本人维护），main=JS 版 PKG_RELEASE:=2。
# 功能：把 U 盘/TF 卡里的 OpenWrt 一键写入 eMMC（Install OpenWrt），用户明确要求必须有。
AML_DIR="package/luci-app-amlogic"
rm -rf "$AML_DIR"
git clone --depth=1 --single-branch --branch main https://github.com/ophub/luci-app-amlogic.git "$AML_DIR"
AML_MK="$AML_DIR/luci-app-amlogic/Makefile"
[ -f "$AML_MK" ] || AML_MK="$AML_DIR/Makefile"
[ -f "$AML_MK" ] || { echo "ERROR: 晶晨宝盒官方 Makefile 缺失"; exit 1; }
grep -q '^PKG_NAME:=luci-app-amlogic$' "$AML_MK" || { echo "ERROR: 晶晨宝盒包名异常"; exit 1; }
grep -q 'ophub/luci-app-amlogic' "$AML_MK" || { echo "ERROR: 晶晨宝盒非 ophub 官方源"; exit 1; }
echo "晶晨宝盒版本: $(grep '^PKG_VERSION:=' "$AML_MK" | head -1)"
# 宝盒依赖（LUCI_DEPENDS）：独立包按目录校验；rpcd-mod-ucode 是 rpcd 用
# BuildPlugin,ucode 生成的子包（无独立目录），单独按源码定义校验。
# 真正的把关在 Configure 的 defconfig 硬校验：缺依赖宝盒就选不中，那步会中止。
for dep in jq perl pv blkid block-mount curl dosfstools e2fsprogs fdisk losetup lsblk parted uuidgen; do
  if ls -d package/feeds/*/"$dep" >/dev/null 2>&1; then
    echo "OK: 晶晨宝盒依赖 $dep 就位"
  else
    echo "ERROR: 晶晨宝盒依赖 $dep 不在 feed，宝盒会被丢弃，中止"; exit 1
  fi
done
# rpcd-mod-ucode：由 package/system/rpcd/Makefile 的 BuildPlugin,ucode 生成。
if grep -rq 'BuildPlugin,ucode' package/system/rpcd/Makefile feeds/packages/system/rpcd/Makefile 2>/dev/null; then
  echo "OK: 晶晨宝盒依赖 rpcd-mod-ucode 就位（rpcd BuildPlugin,ucode）"
else
  echo "WARN: 未找到 rpcd-mod-ucode 定义，最终以 defconfig 硬校验为准"
fi
echo "OK: 晶晨宝盒官方源 + 依赖全部就位"

echo "=== N1: iStoreOS 全套（istoreos 官方源，首页 0.18.0）==="
ISTORE_HUB="./package/_istoreos-app-hub"
ISTORE_LUCI="./package/_istoreos-luci"
rm -rf "$ISTORE_HUB" "$ISTORE_LUCI"
git clone --depth=1 --single-branch --branch main https://github.com/istoreos/istoreos-app-hub.git "$ISTORE_HUB"
git clone --depth=1 --single-branch --branch main https://github.com/istoreos/istore.git "$ISTORE_LUCI"

for PKG in quickstart luci-app-quickstart luci-app-istorex luci-app-store taskd luci-lib-taskd luci-lib-xterm; do
  find ./feeds/luci/ ./feeds/packages/ -maxdepth 4 -type d -iname "*$PKG*" -exec rm -rf {} + 2>/dev/null || :
done

copy_istore_pkg() {
  local src="$1" name="$2"
  [ -d "$src" ] || { echo "ERROR: 官方包源不存在: $src"; exit 1; }
  rm -rf "./package/$name"
  cp -af "$src" "./package/$name"
}
copy_istore_pkg "$ISTORE_HUB/apps/istorex/luci-app-istorex" luci-app-istorex
copy_istore_pkg "$ISTORE_LUCI/luci/luci-app-store"      luci-app-store
copy_istore_pkg "$ISTORE_LUCI/luci/taskd"               taskd
copy_istore_pkg "$ISTORE_LUCI/luci/luci-lib-taskd"      luci-lib-taskd
copy_istore_pkg "$ISTORE_LUCI/luci/luci-lib-xterm"      luci-lib-xterm

QS_MK="$ISTORE_HUB/apps/quickstart/quickstart/Makefile"
FRONT_MK="$ISTORE_HUB/apps/quickstart/luci-app-quickstart/Makefile"
grep -q '^PKG_VERSION:=0.18.0$' "$QS_MK" || { echo "ERROR: quickstart 后端不是官网最新 0.18.0"; exit 1; }
grep -q '^PKG_VERSION:=0.18.0-r1' "$FRONT_MK" || { echo "ERROR: 首页前端不是官网最新 0.18.0-r1"; exit 1; }
grep -q 'PKG_SOURCE_URL:=https://github.com/istoreos/quickstart/releases/download/' "$QS_MK" || { echo "ERROR: quickstart 非作者官方 release 源"; exit 1; }
QS_HASH=$(grep '^PKG_HASH:=' "$QS_MK" | cut -d= -f2 | tr -d ' \r')
echo "$QS_HASH" | grep -qE '^[0-9a-f]{64}$' || { echo "ERROR: quickstart PKG_HASH 异常($QS_HASH)"; exit 1; }

# ★首页顶部状态栏修复：0.18.0 顶部 CPU/内存/温度来自后端 /system/status/，
# 后端 init 必须带 --http-unix（前端走 http.sock 反代），缺了顶栏会显示「—」。
QS_INIT="$ISTORE_HUB/apps/quickstart/quickstart/files/quickstart.init"
[ -f "$QS_INIT" ] || QS_INIT=$(find "$ISTORE_HUB/apps/quickstart/quickstart" -name 'quickstart.init' | head -1)
[ -n "$QS_INIT" ] && [ -f "$QS_INIT" ] || { echo "ERROR: 找不到官方 quickstart.init，无法校验顶栏后端"; exit 1; }
grep -q -- '--http-unix' "$QS_INIT" || { echo "ERROR: 官方 quickstart.init 无 --http-unix，首页顶部状态栏会取不到数据"; exit 1; }
echo "OK: 首页顶部状态栏后端校验通过（http.sock + /system/status/）"

copy_istore_pkg "$ISTORE_HUB/apps/quickstart/quickstart"         quickstart
copy_istore_pkg "$ISTORE_HUB/apps/quickstart/luci-app-quickstart" luci-app-quickstart
rm -rf "$ISTORE_HUB" "$ISTORE_LUCI"

echo "=== N1: Argon 主题（jerrykuku 官方 master，3.2.0）==="
rm -f package/feeds/luci/luci-theme-argon
rm -rf package/luci-theme-argon
git clone --depth 1 https://github.com/jerrykuku/luci-theme-argon.git package/luci-theme-argon
grep -q '^PKG_VERSION:=3.2.0' package/luci-theme-argon/Makefile || { echo "WARN: Argon 版本不是 3.2.0，已是更新版本，继续"; true; }

echo "=== N1: OAF（destan19 官方 master）==="
OAF_DIR="package/OpenAppFilter"
rm -rf "$OAF_DIR"
git clone --depth=1 --single-branch --branch master https://github.com/destan19/OpenAppFilter.git "$OAF_DIR"
echo "OAF commit: $(git -C "$OAF_DIR" rev-parse --short HEAD)"
# 清掉 feed 里可能重复的 OAF 包（kmod-oaf 符号冲突）：
# 源目录与 package/feeds/ 软链都要删，否则 install -a 建立的软链仍会引入重复的
# KernelPackage/oaf → kmod-oaf，defconfig 时符号递归冲突把 OAF 整个丢弃。
for PKG in open-app-filter luci-app-appfilter; do
  rm -rf "package/feeds/packages/$PKG" "package/feeds/luci/$PKG" 2>/dev/null || :
  find ./feeds/ -maxdepth 4 -type d -name "$PKG" -exec rm -rf {} + 2>/dev/null || :
done
for mk in luci-app-oaf/Makefile oaf/Makefile open-app-filter/Makefile; do
  [ -f "$OAF_DIR/$mk" ] || { echo "ERROR: OAF 官方包缺失 $mk"; exit 1; }
done
# ★家长控制能点开的前提：OAF 界面依赖 luci-lib-jsonc + luci-compat 必须在 luci feed 就位，
# 缺任一个 make defconfig 会静默丢弃 luci-app-oaf → 首页家长控制卡片点开 404/空白。
for dep in luci-lib-jsonc luci-compat; do
  if ls -d package/feeds/luci/"$dep" >/dev/null 2>&1; then
    echo "OK: OAF 依赖 $dep 就位"
  else
    echo "ERROR: OAF 依赖 $dep 不在 luci feed，家长控制界面会被丢弃，中止"; exit 1
  fi
done
# 首页「家长控制」卡片跳 /admin/services/appfilter，destan19 注册的是 /admin/services/oaf。
mkdir -p "$OAF_DIR/luci-app-oaf/luasrc/controller"
printf '%s\n' \
  'module("luci.controller.appfilter", package.seeall)' \
  'function index()' \
  '    entry({"admin", "services", "appfilter"},' \
  '          alias("admin", "services", "oaf", "dashboard"),' \
  '          _("Parental Control"), 20).dependent = true' \
  'end' \
  > "$OAF_DIR/luci-app-oaf/luasrc/controller/appfilter.lua"
echo "OK: 家长控制路径别名 appfilter -> oaf/dashboard"

echo "=== N1: 设 argon 为默认主题（HG 已验证：bootstrap 会按字母序抢回默认）==="
find feeds/luci/collections -type f -name Makefile \
  -exec sed -i 's/luci-theme-bootstrap/luci-theme-argon/g' {} + 2>/dev/null || :
grep -rn 'luci-theme' feeds/luci/collections/*/Makefile 2>/dev/null || true

echo "=== N1: 插件源接入完成 ==="
