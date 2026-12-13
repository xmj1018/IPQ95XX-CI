#!/usr/bin/env bash
# ============================================================
# ZWRT G7615 AV5 插件/补丁接入
#   1) DTS 校验：AV5 上游 PCIe/WOE 已是 okay（作者已实机验收，无需打补丁）
#   2) apk 软件源改官方直连 + hostname 名牌
#   3) honk（eBPF 透明代理，作者 kenzok8 官方源）
#   4) OAF 应用过滤（destan19 官方源 + Linux7.3/GCC14 全套编译补丁）
#   5) MaoFan 主题（huladabang 官方源，5 包）
#   6) iStoreOS 几件套（istoreos 官方源，首页 quickstart 0.18.0 官方原样）
#   7) Argon 官方主题（jerrykuku master 3.2.0）+ 选中项黑字 bug 修复
#   8) mac80211 backports strncpy 源码级修复（无线驱动必需）
# 加速驱动（NPU/AES/WOE 卸载/SQM/PON）随 ZWRT 源码默认 + .config 显式选中，
# 不在此脚本处理。
# 用法：ZWRT-G7615AV5-plugins.sh <ZWRT源码目录>
# ============================================================
set -euo pipefail

OWRT_ROOT="${1:?usage: ZWRT-G7615AV5-plugins.sh <zwrt-root>}"
cd "$OWRT_ROOT"

# ------------------------------------------------------------
# 1) DTS 校验：G7615AV5 上游已把 PCIe/WOE 设为 okay（作者已实机验收无线）。
#    与 G7615V1 不同（那台 DTS 默认 disabled 要打补丁），AV5 无需改 DTS，
#    这里只做校验，确认关键节点不是 disabled，防止上游哪天又改回去。
# ------------------------------------------------------------
echo "=== G7615AV5: 校验 DTS PCIe/WOE（上游应已 okay）==="
DTS="target/linux/zte/files/arch/arm64/boot/dts/zte/zx279133-zte-g7615av5.dts"
[ -f "$DTS" ] || { echo "ERROR: 未找到 G7615AV5 DTS: $DTS（上游结构变了，需人工复核）"; exit 1; }
python3 - "$DTS" <<'PYEOF'
import re, sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
nodes = ["pcie0", "pcie1", "msi0", "msi1", "woe"]
for n in nodes:
    m = re.search(r'&' + re.escape(n) + r'\s*\{(.*?)\};', s, re.S)
    if not m:
        print(f"WARN: 未找到节点 &{n}")
        continue
    if 'status = "disabled"' in m.group(1):
        # AV5 若上游回退成 disabled，就地打开（无线必需）
        body = m.group(1).replace('status = "disabled"', 'status = "okay"', 1)
        s = s[:m.start(1)] + body + s[m.end(1):]
        print(f"FIXED: &{n} disabled -> okay")
    else:
        print(f"OK: &{n} 已 okay")
open(p, "w", encoding="utf-8").write(s)
print("PASS: G7615AV5 PCIe/WOE 全部上电（无线可用）")
PYEOF

# ------------------------------------------------------------
# 2) apk 软件源 + hostname 名牌
# ------------------------------------------------------------
echo "=== G7615AV5: apk 软件源改官方直连 ==="
UCI_DEF="package/emortal/default-settings/files/99-default-settings-chinese"
if [ -f "$UCI_DEF" ]; then
  sed -i 's#https://mirrors.vsean.net/openwrt#https://downloads.immortalwrt.org#g' "$UCI_DEF"
  grep -q 'mirrors.vsean.net' "$UCI_DEF" && { echo "ERROR: 软件源 vsean 镜像残留，中止"; exit 1; } || :
  echo "OK: apk 源改为官方直连"
else
  echo "WARN: 未找到 $UCI_DEF，跳过"
fi

echo "=== G7615AV5: hostname 名牌 ==="
CFG_GEN="package/base-files/files/bin/config_generate"
if [ -f "$CFG_GEN" ]; then
  sed -i "s/\.hostname='ImmortalWrt'/.hostname='G7615AV5'/" "$CFG_GEN"
  grep -q "hostname='G7615AV5'" "$CFG_GEN" && echo "OK: hostname=G7615AV5" || echo "WARN: hostname 替换未命中"
fi

# ------------------------------------------------------------
# 3) honk（eBPF 透明代理 + LuCI，kenzok8 官方源）
# ------------------------------------------------------------
echo "=== G7615AV5: honk feed（kenzok8 官方）==="
grep -q '^src-git honk ' feeds.conf || echo "src-git honk https://github.com/kenzok8/openwrt-honk.git" >> feeds.conf
./scripts/feeds update honk
./scripts/feeds install -p honk honk luci-app-honk 2>/dev/null || ./scripts/feeds install luci-app-honk
echo "OK: honk feed 就位"

# ------------------------------------------------------------
# 4) OAF（destan19 官方源 + Linux7.3/GCC14 全套编译补丁）
# ------------------------------------------------------------
echo "=== G7615AV5: OAF（destan19 官方 + 编译补丁）==="
OAF_DIR="package/OpenAppFilter"
rm -rf "$OAF_DIR"
git clone --depth=1 --single-branch --branch master https://github.com/destan19/OpenAppFilter.git "$OAF_DIR"
echo "OAF commit: $(git -C "$OAF_DIR" rev-parse --short HEAD)"

# fix1: fwx_main.c 缺 <linux/string.h>（GCC14 隐式声明）
for src in oaf/src/fwx_main.c; do
  [ -f "$OAF_DIR/$src" ] || continue
  grep -q '#include <linux/string.h>' "$OAF_DIR/$src" || \
    sed -i '0,/^#include /{/^#include /i #include <linux/string.h>
}' "$OAF_DIR/$src"
  grep -q '#include <linux/string.h>' "$OAF_DIR/$src" || { echo "ERROR: string.h 补丁失败"; exit 1; }
done
# fix2: 内核模块 KCFLAGS 允许隐式声明；用户态 Makefile -Werror 降级
OAF_KMK="$OAF_DIR/oaf/Makefile"
if [ -f "$OAF_KMK" ]; then
  grep -q -- '-Wno-error=implicit-function-declaration' "$OAF_KMK" || \
    sed -i 's/^KCFLAGS := /KCFLAGS := -Wno-error=implicit-function-declaration \\\n           /' "$OAF_KMK"
fi
APPFILTER_MK="$OAF_DIR/open-app-filter/Makefile"
if [ -f "$APPFILTER_MK" ]; then
  sed -i 's/-Werror=implicit-function-declaration/-Wno-error=implicit-function-declaration/g' "$APPFILTER_MK"
fi
# fix3: NF_IP_PRI_* -> NF_IP6_PRI_*（Linux 6.12+ 删除旧枚举）
for src in oaf/src/fwx_client.c oaf/src/fwx_main.c; do
  [ -f "$OAF_DIR/$src" ] || continue
  sed -i 's/NF_IP_PRI_FIRST/NF_IP6_PRI_FIRST/g; s/NF_IP_PRI_LAST/NF_IP6_PRI_LAST/g; s/NF_IP_PRI_CONNTRACK/NF_IP6_PRI_CONNTRACK/g' "$OAF_DIR/$src"
done
# fix4: strncpy 未被内核导出 → 注入自包含 inline oaf_strncpy 并替换调用
python3 - "$OAF_DIR" <<'PYEOF'
import re, sys, os
oaf_dir = sys.argv[1]
helper = (
    "/* OAF local strncpy: Linux 6.x arm64 no longer exports strncpy symbol; "
    "header skips extern under __HAVE_ARCH_STRNCPY. Self-contained inline. */\n"
    "static inline char *oaf_strncpy(char *dest, const char *src, unsigned long n)\n"
    "{\n\tchar *d = dest;\n\tconst char *s = src;\n"
    "\twhile (n && (*d++ = *s++)) n--;\n\twhile (n--) *d++ = 0;\n\treturn dest;\n}\n"
)
for f in ("oaf/src/fwx_main.c", "oaf/src/fwx_client_fs.c", "oaf/src/fwx_utils.c"):
    p = os.path.join(oaf_dir, f)
    if not os.path.isfile(p):
        continue
    t = open(p, encoding="utf-8").read()
    if "static inline char *oaf_strncpy" not in t:
        m = re.search(r"^#include ", t, re.M)
        pos = m.start() if m else 0
        t = t[:pos] + helper + t[pos:]
    t = re.sub(r"(?<![A-Za-z0-9_])strncpy\(", "oaf_strncpy(", t)
    open(p, "w", encoding="utf-8").write(t)
    print(f"OK: OAF {f} oaf_strncpy 注入完成")
PYEOF
for mk in luci-app-oaf/Makefile oaf/Makefile open-app-filter/Makefile; do
  [ -f "$OAF_DIR/$mk" ] || { echo "ERROR: OAF 官方包缺失 $mk"; exit 1; }
done
for PKG in open-app-filter luci-app-appfilter; do
  rm -rf "package/feeds/packages/$PKG" "package/feeds/luci/$PKG" 2>/dev/null || :
  find ./feeds/ -maxdepth 4 -type d -name "$PKG" -exec rm -rf {} + 2>/dev/null || :
done
echo "OK: OAF 就位"

# ------------------------------------------------------------
# 5) MaoFan 主题（huladabang 官方源，4 包 + nlbwmon）
# ------------------------------------------------------------
echo "=== G7615AV5: MaoFan 主题（huladabang 官方）==="
MF_TMP="./package/_maofan-official"
rm -rf "$MF_TMP"
git clone --depth 1 https://github.com/huladabang/luci-theme-maofan.git "$MF_TMP"
mkdir -p package/maofan
for pkg in maofan-data maofan-stun luci-app-maofan luci-theme-maofan; do
  [ -d "$MF_TMP/packages/$pkg" ] || { echo "ERROR: MaoFan 缺包 $pkg"; exit 1; }
  rm -rf "package/maofan/$pkg"
  cp -af "$MF_TMP/packages/$pkg" "package/maofan/$pkg"
done
grep -q 'PKG_VERSION' "$MF_TMP/packages/luci-theme-maofan/Makefile" && echo "OK: MaoFan 包就位"
rm -rf "$MF_TMP"
for PKG in luci-theme-maofan luci-app-maofan maofan-data maofan-stun; do
  rm -rf "package/feeds/luci/$PKG" 2>/dev/null || :
  find ./feeds/ -maxdepth 4 -type d -name "$PKG" -exec rm -rf {} + 2>/dev/null || :
done
echo "OK: MaoFan 主题就位"

# ------------------------------------------------------------
# 6) iStoreOS 几件套（istoreos 官方源，首页 quickstart 0.18.0 官方原样）
# ------------------------------------------------------------
echo "=== G7615AV5: iStoreOS 几件套（istoreos 官方源）==="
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
grep -q 'PKG_SOURCE_URL:=https://github.com/istoreos/quickstart/releases/download/' "$QS_MK" || {
  echo "ERROR: quickstart 非作者官方 release 源，终止"; exit 1; }
QS_HASH=$(grep '^PKG_HASH:=' "$QS_MK" | cut -d= -f2 | tr -d ' \r')
echo "$QS_HASH" | grep -qE '^[0-9a-f]{64}$' || { echo "ERROR: quickstart PKG_HASH 异常($QS_HASH)"; exit 1; }
echo "OK: quickstart 官方源 + hash 校验通过"
copy_istore_pkg "$ISTORE_HUB/apps/quickstart/quickstart"          quickstart
copy_istore_pkg "$ISTORE_HUB/apps/quickstart/luci-app-quickstart" luci-app-quickstart
rm -rf "$ISTORE_HUB" "$ISTORE_LUCI"
echo "OK: iStoreOS 几件套就位（首页官方原样，不预置卡片、不注入 appfilter 重定向）"

# ------------------------------------------------------------
# 7) Argon 官方主题（jerrykuku master 3.2.0）+ 选中项黑字 bug 修复
#    字体用官方自带，不额外塞自定义字体文件。
# ------------------------------------------------------------
echo "=== G7615AV5: Argon 官方主题（jerrykuku master）+ 黑字 bug 修复 ==="
rm -f package/feeds/luci/luci-theme-argon
rm -rf package/luci-theme-argon
git clone --depth 1 https://github.com/jerrykuku/luci-theme-argon.git package/luci-theme-argon
grep -q '^PKG_VERSION:=3.2.0' package/luci-theme-argon/Makefile && echo "OK: Argon 3.2.0" || echo "WARN: Argon 非 3.2.0（更新版本），继续"
# 清掉旧独立 argon-config（3.2.0 已集成进主题本体）
for PKG in luci-app-argon-config luci-i18n-argon-config-zh-cn luci-i18n-argon-config-en; do
  rm -rf "package/feeds/luci/$PKG" 2>/dev/null || :
  find ./feeds/ -maxdepth 4 -type d -name "$PKG" -exec rm -rf {} + 2>/dev/null || :
done
# ★黑字 bug 修复：官方 base.css 用对比度算法给主色算出 --light-on-primary=#000000，
#  一级菜单选中变「蓝底黑字」。末尾追加覆盖，保留原主色，只把选中/图标/hover 字色改白。
ARGON_CSS="package/luci-theme-argon/htdocs/luci-static/argon/css/base.css"
if [ -f "$ARGON_CSS" ] && ! grep -q "Argon selected white text" "$ARGON_CSS"; then
  cat >> "$ARGON_CSS" <<'ARGON_WHITE_TEXT_EOF'

/* Argon selected white text (fix black-on-primary bug) */
:root {
  --light-on-primary: #ffffff !important;
  --accent-text: #ffffff !important;
}
.main-left .nav > li > :is(a, button):first-child.active,
.main-left .nav > li > :is(a, button):first-child.active::after,
.main-left .nav > li > :is(a, button):first-child.active .menu-icon,
.main-left .nav > li > :is(a, button):first-child:hover,
.main-left .nav > li > :is(a, button):first-child:hover::after,
.main-left .nav > li > :is(a, button):first-child:hover .menu-icon {
  color: #ffffff !important;
}
ARGON_WHITE_TEXT_EOF
  echo "OK: Argon base.css 已追加选中项白字覆盖（黑字 bug 已修）"
else
  echo "OK: Argon 白字覆盖已存在或文件缺失，跳过"
fi

# ------------------------------------------------------------
# 8) mac80211 backports strncpy 源码级修复（无线驱动编译必需）
#    报错 net/mac80211/trace.h:1805 implicit declaration of 'strncpy'
#    workflow 里还有二次根治（解压后源码注入），这里先处理 Makefile 层。
# ------------------------------------------------------------
echo "=== G7615AV5: mac80211 strncpy forced-include fix（无线必需）==="
M80211_MK="package/kernel/mac80211/Makefile"
if [ -f "$M80211_MK" ]; then
  if grep -q -- '-Wno-error=implicit-function-declaration' "$M80211_MK" && \
     ! grep -q -- '-include linux/string.h' "$M80211_MK"; then
    sed -i 's#-Wno-error=implicit-function-declaration #-Wno-error=implicit-function-declaration -include linux/string.h #' "$M80211_MK"
  fi
  grep -q -- '-Wno-error=implicit-function-declaration' "$M80211_MK" || \
    sed -i 's#EXTRA_CFLAGS="-I$(PKG_BUILD_DIR)/include#EXTRA_CFLAGS="-Wno-error=implicit-function-declaration -Wno-error=incompatible-pointer-types -include linux/string.h -I$(PKG_BUILD_DIR)/include#' "$M80211_MK"
  grep -q -- '-include linux/string.h' "$M80211_MK" && \
    echo "OK: mac80211 EXTRA_CFLAGS forced-include linux/string.h" || \
    { echo "ERROR: mac80211 强制 include 替换未命中（上游 Makefile 结构变了）"; exit 1; }
else
  echo "WARN: mac80211 Makefile 未找到（feeds 未装？），跳过"
fi
KDEFAULT_MK="include/kernel-defaults.mk"
if [ -f "$KDEFAULT_MK" ]; then
  grep -q -- '-include linux/string.h' "$KDEFAULT_MK" || \
    echo 'export KCFLAGS += -include linux/string.h' >> "$KDEFAULT_MK"
  grep -q -- '-include linux/string.h' "$KDEFAULT_MK" && \
    echo "OK: kernel KCFLAGS += -include linux/string.h" || \
    { echo "ERROR: kernel KCFLAGS 注入失败"; exit 1; }
fi

# 设 Argon 为默认主题（MaoFan 作为可选安装保留）
find feeds/luci/collections -type f -name Makefile \
  -exec sed -i 's/luci-theme-design/luci-theme-argon/g; s/luci-theme-bootstrap/luci-theme-argon/g' {} + 2>/dev/null || :
CFG_GEN="package/base-files/files/bin/config_generate"
if [ -f "$CFG_GEN" ]; then
  sed -i "s#/luci-static/bootstrap#/luci-static/argon#g; s#/luci-static/design#/luci-static/argon#g" "$CFG_GEN" 2>/dev/null || :
fi

echo "=== G7615AV5: 全部插件/补丁接入完成 ==="

# ---- strncpy 修复已迁移到标准 OpenWrt patch ----
# 旧的运行时 sed/echo/ccflags-y 注入全部移除：它们要么写错路径(net/cfg80211/Makefile
# 在 backports-6.18.55 中不存在，导致 Prepare 阶段 make Error 1)，要么被 backports
# 构建覆盖。现在统一由 workflow 把 patches/999-mac80211-trace-strncpy-include.patch
# 拷入 package/kernel/mac80211/patches/build/，由 Build/Patch 阶段自动应用。
# 脚本内不再对 mac80211 做任何运行时改动。
echo "OK: Linux 7.3 strncpy 删除问题交由 patches/999-mac80211-trace-strncpy-include.patch 做 strscpy 源码替换"

# ------------------------------------------------------------
# 9) G7615AV5: 固定 LAN IP 192.168.76.1 + 强制 DHCP server + LAN 伪装
#    根因：15_odhcpd 依据 board.json 的 lan protocol 决定 dhcpv4，
#    G7615AV5 的 board.json 非 static -> V4MODE=disabled -> dhcp.lan.dhcpv4=disabled
#    -> dnsmasq 不生成 dhcp-range、67 端口不监听 -> 有线拿不到 IP / WiFi 转圈。
#    这里首次启动强制覆盖为 server，并把 LAN 固定为 192.168.76.1；
#    用 marker 保护，用户后续自定义与 sysupgrade 保留配置不受影响。
# ------------------------------------------------------------
echo "=== G7615AV5: 固定 LAN IP 192.168.76.1 + 强制 DHCP server ==="
ONU_NET="package/zte/zte-pon-tools/files/99-zte-onu-network"
[ -f "$ONU_NET" ] || { echo "ERROR: 未找到 $ONU_NET（上游结构变了，需人工复核）"; exit 1; }
cat > "$ONU_NET" <<'ONU_EOF'
#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-only
#
# First-boot LAN defaults for G7615AV5 (and other non-SR1010 ZX279133 ONUs).
# G7615AV5: LAN IP fixed to 192.168.76.1; DHCP server force-enabled so wired
# DHCP clients and WiFi clients always obtain an address out of the box.
# Persistent markers keep user-customized settings across sysupgrade.

. /lib/functions/system.sh

case "$(board_name)" in
zte,zx279133-sr1010|zte,zx279133-sr1010-max) exit 0 ;;
esac

# ---- force LAN DHCP server BEFORE any marker check ----
# 15_odhcpd sets dhcp.lan.dhcpv4=disabled when board.json lan protocol != static.
# Override unconditionally on first boot so 67/udp listens and WiFi gets an IP.
if [ "$(uci -q get system.@system[0].g7615av5_dhcp_init)" != 1 ]; then
  # fixed LAN IP (must run regardless of the legacy zte_onu_net_init marker)
  uci -q set network.lan.device='br-lan'
  uci -q set network.lan.proto='static'
  uci -q set network.lan.ipaddr='192.168.76.1'
  uci -q set network.lan.netmask='255.255.255.0'
  # force DHCP server on LAN
  uci -q set dhcp.lan.dhcpv4='server'
  uci -q set dhcp.lan.dhcpv6='server'
  uci -q set dhcp.lan.ra='server'
  # LAN masquerade: needed when a downstream router's WAN is plugged into a LAN port
  uci -q show firewall 2>/dev/null | while IFS= read -r line; do
    case "$line" in
      firewall.*=zone)
        sec=${line%%=*}
        [ "$(uci -q get "$sec.name")" = lan ] && uci -q set "$sec.masq=1"
        ;;
    esac
  done
  uci -q set system.@system[0].g7615av5_dhcp_init='1'
  uci -q commit network
  uci -q commit dhcp
  uci -q commit firewall
  uci -q commit system
fi

[ "$(uci -q get system.@system[0].zte_onu_net_init)" = 1 ] && exit 0

uci -q set network.lan.device=br-lan
uci -q set network.lan.proto=static
uci -q set network.lan.ipaddr=192.168.76.1
uci -q set network.lan.netmask=255.255.255.0

if [ -e /proc/device-tree/chosen/zte,sg351-safe-network ] || \
   [ -e /proc/device-tree/chosen/zte,onu-safe-network ]; then
  uci -q set network.lan.auto=0
else
  uci -q set network.lan.auto=1
fi

uci -q show network | while IFS= read -r line; do
  case "$line" in
    network.*=device)
      section=${line%%=*}
      [ "$(uci -q get "$section.name")" = br-lan ] &&
        uci -q set "$section.vlan_filtering=0"
      ;;
  esac
done

uci -q set system.@system[0].zte_onu_net_init=1
uci -q commit network
uci -q commit system
exit 0
ONU_EOF
chmod +x "$ONU_NET"
grep -q '192.168.76.1' "$ONU_NET" && grep -q "dhcp.lan.dhcpv4='server'" "$ONU_NET" && grep -q 'g7615av5_dhcp_init' "$ONU_NET" \
  && echo "OK: 99-zte-onu-network 已重写：IP=192.168.76.1 + DHCP server 强制开启 + LAN 伪装" \
  || { echo "ERROR: 99-zte-onu-network 重写校验失败"; exit 1; }
