#!/usr/bin/env bash
# ============================================================
# MX4301 (Linksys HomeWRK) 专属插件 —— 按 G7615V1 同款清单 (2027-01-02)
#   上游源码：VIKINGYFY/immortalwrt (owrt 分支，clone 时取最新)
#   只叠加用户点名的 G7615V1 插件（全部 clone 官方仓库最新版）：
#     1) honk（eBPF 透明代理，kenzok8 官方源）——内核 BTF 由 Config/PRIVATE.txt 开启
#     2) OAF（destan19 官方源 + 编译修复全套，与 G7615V1-FULL 相同）
#     3) MaoFan 猫饭主题（huladabang 官方源，4 包）
#     4) iStoreOS 全套（istoreos 官方源：quickstart 0.18.0 首页 + istorex/store/taskd）
#        —— 与 N1-plugins.sh 已验证段同源，2027-01-02 用户要求加上
#     5) 磁盘管理 luci-app-diskman（sbwml）/ 分区扩容 luci-app-partexp（sirpdboy）
#        —— 这两个已由 Scripts/Packages.sh 官方源拉最新，无需重复处理
#   无线：SSID/密码由 Settings.sh 写 router-tool defaults（WRT_SSID/WRT_WORD）；
#   国家码 US 是本源码 mac80211.uc 内置默认（configured_country || 'US'），
#   本脚本对该默认值做硬校验，上游改动即编译失败可见。
#   默认主题：猫饭 luci-theme-maofan（WRT_THEME=maofan 由编译入口传），
#   argon 作为备选主题保留（WRT_PACKAGE 显式勾选），第 4 节三项固化仍然生效。
#   硬件加速：NSS 无线数据路径（CONFIG_ATH11K_NSS_WIFI=y）+ PPE 硬件 QoS
#   （qca-ppe-qos / luci-app-qca-ppe-qos），均源码内置，详见入口 WRT_PACKAGE 注释。
#   不改主机名/SSID/默认 IP（统一由 Scripts/Settings.sh 按入口参数处理）。
#   不预置首页卡片、不注入 appfilter 重定向。
# 用法：MX4301-plugins.sh <immortalwrt源码目录>
# ============================================================
set -euo pipefail

OWRT_ROOT="${1:?usage: MX4301-plugins.sh <owrt-root>}"
cd "$OWRT_ROOT"

# ------------------------------------------------------------
# 1) honk（eBPF 透明代理 + LuCI，kenzok8 官方源，最新 main）
# ------------------------------------------------------------
echo "=== MX4301: honk feed（kenzok8 官方）==="
grep -q '^src-git honk ' feeds.conf || echo "src-git honk https://github.com/kenzok8/openwrt-honk.git" >> feeds.conf
./scripts/feeds update honk
./scripts/feeds install -p honk honk luci-app-honk 2>/dev/null || ./scripts/feeds install luci-app-honk
{ [ -d package/feeds/honk/honk ] && [ -d package/feeds/honk/luci-app-honk ]; } \
  && echo "OK: honk feed 就位（honk + luci-app-honk）" \
  || { echo "ERROR: honk feed 目录未就位，中止"; exit 1; }

# ------------------------------------------------------------
# 2) OAF（destan19 官方源 + 编译修复全套，沿用 G7615V1-FULL 已验证做法）
# ------------------------------------------------------------
echo "=== MX4301: OAF（destan19 官方 + 编译补丁）==="
OAF_DIR="package/OpenAppFilter"
rm -rf "$OAF_DIR"
git clone --depth=1 --single-branch --branch master https://github.com/destan19/OpenAppFilter.git "$OAF_DIR"
echo "OAF commit: $(git -C "$OAF_DIR" rev-parse --short HEAD)"

# fix1: 缺 <linux/string.h>（GCC14 隐式声明报错）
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
# 清掉 feeds 里同名旧包，避免 coremark 等包冲突
for PKG in open-app-filter luci-app-appfilter; do
  rm -rf "package/feeds/packages/$PKG" "package/feeds/luci/$PKG" 2>/dev/null || :
  find ./feeds/ -maxdepth 4 -type d -name "$PKG" -exec rm -rf {} + 2>/dev/null || :
done
echo "OK: OAF 就位"

# ------------------------------------------------------------
# 3) MaoFan 猫饭主题（huladabang 官方源，4 包，最新 main）
#    默认主题（2027-01-02 用户指定，默认切换由 WRT_THEME=maofan + Settings.sh 完成），
#    本节只负责把 4 个官方包复制进源码；名牌不在此改。
# ------------------------------------------------------------
echo "=== MX4301: MaoFan 主题（huladabang 官方）==="
MF_TMP="./package/_maofan-official"
rm -rf "$MF_TMP"
git clone --depth 1 https://github.com/huladabang/luci-theme-maofan.git "$MF_TMP"
mkdir -p package/maofan
for pkg in maofan-data maofan-stun luci-app-maofan luci-theme-maofan; do
  [ -d "$MF_TMP/packages/$pkg" ] || { echo "ERROR: MaoFan 缺包 $pkg"; exit 1; }
  rm -rf "package/maofan/$pkg"
  cp -af "$MF_TMP/packages/$pkg" "package/maofan/$pkg"
done
grep -q 'PKG_VERSION' "$MF_TMP/packages/luci-theme-maofan/Makefile" \
  && echo "OK: MaoFan 4 包就位（备选主题，默认仍 argon）" \
  || { echo "ERROR: MaoFan Makefile 异常"; exit 1; }
rm -rf "$MF_TMP"

echo "=== MX4301: 插件接入完成（honk / OAF / MaoFan；diskman/partexp 由 Packages.sh 官方源提供）==="

# ------------------------------------------------------------
# 5) iStoreOS 全套（istoreos 官方源，与 N1-plugins.sh 已验证段同源）
#    quickstart 0.18.0 首页 + luci-app-istorex/luci-app-store/taskd 等，
#    先清 feed 同名旧包再从官方仓复制，避免重复。
#    顶栏状态栏依赖 quickstart.init 的 --http-unix，硬校验。
# ------------------------------------------------------------
echo "=== MX4301: iStoreOS 全套（istoreos 官方源，首页 0.18.0）==="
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
echo "OK: iStoreOS 全套就位（quickstart 0.18.0 / istorex / store / taskd）"

# ------------------------------------------------------------
# 6) 无线国家码 US 硬校验：本源码 mac80211.uc 内置默认即 US
#    （configured_country || 'US'），上游若改动默认值则编译失败可见。
# ------------------------------------------------------------
MAC_UC="./package/network/config/wifi-scripts/files/lib/wifi/mac80211.uc"
[ -f "$MAC_UC" ] || { echo "ERROR: 找不到 mac80211.uc ($MAC_UC)"; exit 1; }
grep -q "uc(configured_country || 'US')" "$MAC_UC" \
  || { echo "ERROR: mac80211.uc 默认国家码不是 US，请人工核对国家码机制"; exit 1; }
echo "OK: 无线默认国家码 US（源码内置，已硬校验）"

# ------------------------------------------------------------
# 4) Argon 主题三项固化（照搬 N1/HG5585F 已验证版本，2027-01-02 用户要求）：
#    1) 一级菜单选中项白字（修复官方对比度算法算出蓝底黑字的 bug）
#    2) 主色 #6A89CC（config + uci-defaults 两处）
#    3) 登录面板透明度 0.3（config + uci-defaults 两处）
#    Argon 本体由 Scripts/Packages.sh 从 jerrykuku 官方 master 克隆（最新 3.2.0+），
#    字体用主题官方自带。本脚本在 Packages.sh 之后执行，直接改包内文件。
# ------------------------------------------------------------
echo "=== MX4301: Argon 三项固化（白字 / 主色 / 透明度）==="
ARGON_PKG="package/luci-theme-argon"
if [ ! -d "$ARGON_PKG" ]; then
  echo "WARN: Packages.sh 未克隆 argon，改为直接克隆 jerrykuku 官方 master"
  rm -f package/feeds/luci/luci-theme-argon
  git clone --depth 1 https://github.com/jerrykuku/luci-theme-argon.git "$ARGON_PKG"
fi
grep -q '^PKG_VERSION:=3.2.0' "$ARGON_PKG/Makefile" \
  || echo "WARN: Argon 版本不是 3.2.0，已是更新版本，继续"

ARGON_CSS="$ARGON_PKG/htdocs/luci-static/argon/css/base.css"
ARGON_CONFIG="$ARGON_PKG/root/etc/config/argon"
ARGON_DEFAULT="$ARGON_PKG/root/etc/uci-defaults/30_luci-theme-argon"

# 1) 选中项强制白字（官方 base.css 给主色算出黑字）
if [ -f "$ARGON_CSS" ] && ! grep -q "Argon selected white text" "$ARGON_CSS"; then
  cat >> "$ARGON_CSS" <<'ARGON_WHITE_TEXT_EOF'

/* Argon selected white text (keep primary #6A89CC) */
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
  echo "Argon base.css: appended selected white-text override"
fi
# 2) 主色 #6A89CC
ARGON_PRIMARY='#6A89CC'
if [ -f "$ARGON_CONFIG" ]; then
  sed -i "s/option primary '[^']*'/option primary '$ARGON_PRIMARY'/" "$ARGON_CONFIG"
  echo "Argon config primary: $(grep -m1 'option primary' "$ARGON_CONFIG" | tr -d '\t')"
fi
if [ -f "$ARGON_DEFAULT" ]; then
  sed -i "s/^primary #[0-9A-Fa-f]\{6\}$/primary $ARGON_PRIMARY/" "$ARGON_DEFAULT"
  echo "Argon uci-defaults primary: $(grep -m1 '^primary ' "$ARGON_DEFAULT")"
fi
# 3) 登录面板透明度 0.3
ARGON_TRANSPARENCY='0.3'
if [ -f "$ARGON_CONFIG" ]; then
  sed -i "s/option transparency '[^']*'/option transparency '$ARGON_TRANSPARENCY'/" "$ARGON_CONFIG"
  echo "Argon config transparency: $(grep -m1 "option transparency '" "$ARGON_CONFIG" | tr -d '\t')"
fi
if [ -f "$ARGON_DEFAULT" ]; then
  sed -i "s/^transparency [0-9.]*$/transparency $ARGON_TRANSPARENCY/" "$ARGON_DEFAULT"
  echo "Argon uci-defaults transparency: $(grep -m1 '^transparency ' "$ARGON_DEFAULT")"
fi
echo "OK: Argon 三项固化完成（白字 / #6A89CC / 0.3）"
