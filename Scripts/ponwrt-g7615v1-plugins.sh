#!/usr/bin/env bash
# ============================================================
# PonWrt G7615V1 —— 插件接入（全部走各插件官方仓库最新源码）
#
# 与 ZWRT-G7615V1-plugins.sh 的本质区别：
#   * 基座不再是 ZWRT 私有栈，而是 OpenWrt 主线 in-tree xpon 栈
#     （kmod-<zx27913x>-xpon + airoha-ponctl/pond/luci-app-pon）。
#   * **不硬编码 PON 身份**（不写 SN/regid/LOID/vendor）——沿用套件自带的
#     pon-board-identity 从板载分区读取真实身份，这正是 CMCC 固件能在
#     电信机上拨号的原因（身份来自机器本身，与固件运营商版本无关）。
#   * 插件一律取作者官方仓库默认分支 HEAD（git clone --depth 1 不带 tag），
#     天然跟随官方最新版，无需在本脚本里写死版本号。
#
# 用法：
#   ponwrt-g7615v1-plugins.sh <源码目录> feeds     # 追加 feeds 条目（feeds update 之前）
#   ponwrt-g7615v1-plugins.sh <源码目录> apply     # 接插件 + 机型定制 + 校验（feeds install 之后）
#   ponwrt-g7615v1-plugins.sh <源码目录> --probe   # 列出可用 target/device/PON 包
# ============================================================
set -euo pipefail

ROOT="${1:?usage: ponwrt-g7615v1-plugins.sh <src-root> <feeds|apply|--probe>}"
MODE="${2:-apply}"
cd "$ROOT"

# ------------------------------------------------------------
# --probe：给 workflow 探测基座 target/device/PON 包名
# ------------------------------------------------------------
if [ "$MODE" = "--probe" ]; then
  echo "=== zx279 target 目录 ==="
  ls -d target/linux/zx279* 2>/dev/null || true
  echo "=== in-tree xpon 包 ==="
  ls -d package/kernel/*xpon* 2>/dev/null || true
  echo "=== PON userspace 包 ==="
  ls -d package/network/*pon* feeds/pon_userspace/* 2>/dev/null || true
  echo "=== device profiles ==="
  grep -rhoE '^define Device/[A-Za-z0-9_.-]+' target/linux/zx279*/image/*.mk 2>/dev/null \
    | sed 's#^define Device/##' | sort -u || true
  echo "PROBE_DONE"
  exit 0
fi

# ------------------------------------------------------------
# feeds：追加官方插件 feed（honk / partexp / diskman），并确认 PON feeds 就位
# ------------------------------------------------------------
if [ "$MODE" = "feeds" ]; then
  [ -f feeds.conf ] || cp feeds.conf.default feeds.conf

  # 基座自带 openwrt/video feed 的 qt5base 存在 Kconfig 循环依赖
  # （choice <choice> <-> PACKAGE_qt5base-gui <-> BUILD_..._OPENGL_OPENGLES2），
  # 会让 make defconfig 报错中断。本固件不含任何视频包，剔除该 feed。
  sed -i 's|^src-git video |#src-git video |' feeds.conf

  add_feed() {
    local name="$1" url="$2"
    grep -q "^src-git ${name} " feeds.conf || echo "src-git ${name} ${url}" >> feeds.conf
    echo "  feed: ${name} -> ${url} (官方默认分支 HEAD)"
  }
  echo "=== PonWrt-G7615V1: 追加官方插件 feeds（均为作者官方仓库最新）==="
  add_feed honk     https://github.com/kenzok8/openwrt-honk.git
  add_feed partexp  https://github.com/sirpdboy/luci-app-partexp.git
  add_feed diskman  https://github.com/sbwml/luci-app-diskman.git

  # PON feeds：主线 feeds.conf.default 已带 czghzh 的 pon_drivers/pon_userspace。
  # 若某基座 ref 缺失，则补 pbs05（固件 apk 元数据里的 userspace 来源，同源）。
  grep -q '^src-git pon_drivers ' feeds.conf || \
    echo "src-git pon_drivers https://github.com/pbs05/openwrt-pon-drivers.git" >> feeds.conf
  grep -q '^src-git pon_userspace ' feeds.conf || \
    echo "src-git pon_userspace https://github.com/pbs05/openwrt-pon-userspace.git" >> feeds.conf

  echo "=== 生效 feeds.conf ==="
  cat feeds.conf
  echo "OK: feeds 条目就位（插件/PON 全部官方源，跟随最新）"
  exit 0
fi

# ------------------------------------------------------------
# apply：feeds install 之后运行——清同名冲突包 + clone 官方插件最新 + 机型定制 + 校验
# ------------------------------------------------------------
[ "$MODE" = "apply" ] || { echo "ERROR: 未知模式 $MODE"; exit 1; }

echo "########## PonWrt-G7615V1 插件接入（官方最新源码）##########"

# --- 1) honk（eBPF 透明代理，kenzok8 官方 feed，feeds install 已就位）---
echo "=== [1/7] honk（kenzok8 官方）==="
ls -d package/feeds/honk/luci-app-honk >/dev/null 2>&1 \
  && echo "OK: luci-app-honk (官方 feed)" \
  || { echo "ERROR: honk feed 未安装 luci-app-honk"; exit 1; }

# --- 2) OAF（destan19 官方源 + 6.18/GCC 编译补丁）---
echo "=== [2/7] OAF（destan19 官方 master）==="
OAF_DIR="package/OpenAppFilter"
rm -rf "$OAF_DIR"
git clone --depth=1 https://github.com/destan19/OpenAppFilter.git "$OAF_DIR"
echo "  OAF commit: $(git -C "$OAF_DIR" rev-parse --short HEAD)"
# fix: GCC14 隐式声明 / 缺 string.h / NF_IP_PRI_* 删除 / strncpy 未导出
for src in oaf/src/fwx_main.c; do
  [ -f "$OAF_DIR/$src" ] || continue
  grep -q '#include <linux/string.h>' "$OAF_DIR/$src" || \
    sed -i '0,/^#include /{/^#include /i #include <linux/string.h>
}' "$OAF_DIR/$src"
done
OAF_KMK="$OAF_DIR/oaf/Makefile"
[ -f "$OAF_KMK" ] && grep -q -- '-Wno-error=implicit-function-declaration' "$OAF_KMK" || \
  [ ! -f "$OAF_KMK" ] || sed -i 's/^KCFLAGS := /KCFLAGS := -Wno-error=implicit-function-declaration \\\n           /' "$OAF_KMK"
APPFILTER_MK="$OAF_DIR/open-app-filter/Makefile"
[ -f "$APPFILTER_MK" ] && \
  sed -i 's/-Werror=implicit-function-declaration/-Wno-error=implicit-function-declaration/g' "$APPFILTER_MK"
for src in oaf/src/fwx_client.c oaf/src/fwx_main.c; do
  [ -f "$OAF_DIR/$src" ] || continue
  sed -i 's/NF_IP_PRI_FIRST/NF_IP6_PRI_FIRST/g; s/NF_IP_PRI_LAST/NF_IP6_PRI_LAST/g; s/NF_IP_PRI_CONNTRACK/NF_IP6_PRI_CONNTRACK/g' "$OAF_DIR/$src"
done
python3 - "$OAF_DIR" <<'PYEOF'
import re, sys, os
d = sys.argv[1]
helper = (
    "/* OAF local strncpy: arm64 kernel no longer exports strncpy. Self-contained. */\n"
    "static inline char *oaf_strncpy(char *dest, const char *src, unsigned long n)\n"
    "{\n\tchar *d = dest;\n\tconst char *s = src;\n"
    "\twhile (n && (*d++ = *s++)) n--;\n\twhile (n--) *d++ = 0;\n\treturn dest;\n}\n"
)
for f in ("oaf/src/fwx_main.c", "oaf/src/fwx_client_fs.c", "oaf/src/fwx_utils.c"):
    p = os.path.join(d, f)
    if not os.path.isfile(p):
        continue
    t = open(p, encoding="utf-8").read()
    if "static inline char *oaf_strncpy" not in t:
        m = re.search(r"^#include ", t, re.M)
        t = t[:m.start()] + helper + t[m.start():] if m else helper + t
    t = re.sub(r"(?<![A-Za-z0-9_])strncpy\(", "oaf_strncpy(", t)
    open(p, "w", encoding="utf-8").write(t)
    print(f"  OK: OAF {f} strncpy->inline 完成")
PYEOF
# 清 feeds 里同名包，避免 kmod-oaf 符号冲突
for PKG in open-app-filter luci-app-appfilter luci-app-oaf; do
  rm -rf "package/feeds/packages/$PKG" "package/feeds/luci/$PKG" 2>/dev/null || :
  find ./feeds/ -maxdepth 4 -type d -name "$PKG" -exec rm -rf {} + 2>/dev/null || :
done
for mk in oaf/Makefile open-app-filter/Makefile luci-app-oaf/Makefile; do
  [ -f "$OAF_DIR/$mk" ] || { echo "ERROR: OAF 缺 $mk"; exit 1; }
done
echo "OK: OAF 就位"

# --- 3) MaoFan 主题（huladabang 官方最新，4 包 + nlbwmon）---
echo "=== [3/7] MaoFan（huladabang 官方最新）==="
MF_TMP="./package/_maofan-official"
rm -rf "$MF_TMP"
git clone --depth=1 https://github.com/huladabang/luci-theme-maofan.git "$MF_TMP"
mkdir -p package/maofan
for pkg in maofan-data maofan-stun luci-app-maofan luci-theme-maofan; do
  [ -d "$MF_TMP/packages/$pkg" ] || { echo "ERROR: MaoFan 缺包 $pkg"; exit 1; }
  rm -rf "package/maofan/$pkg"
  cp -af "$MF_TMP/packages/$pkg" "package/maofan/$pkg"
done
rm -rf "$MF_TMP"
# 品牌名走作者官方 UCI 接口 maofan.main.brand_title（存在才设，结构变了不阻断）
MF_CFG="package/maofan/maofan-data/root/etc/config/maofan"
if [ -f "$MF_CFG" ] && [ "$(grep -c "option brand_title ''" "$MF_CFG")" -eq 1 ]; then
  sed -i "s/option brand_title ''/option brand_title 'G7615V1'/" "$MF_CFG"
  echo "OK: MaoFan 品牌名=G7615V1（官方 UCI 接口）"
else
  echo "WARN: MaoFan brand_title 默认行结构变化，跳过品牌名设置（不阻断）"
fi
for PKG in luci-theme-maofan luci-app-maofan maofan-data maofan-stun; do
  rm -rf "package/feeds/luci/$PKG" 2>/dev/null || :
  find ./feeds/ -maxdepth 4 -type d -name "$PKG" -exec rm -rf {} + 2>/dev/null || :
done
# 设 MaoFan 为默认主题（尽力而为）
find feeds/luci/collections -type f -name Makefile \
  -exec sed -i 's/luci-theme-bootstrap/luci-theme-maofan/g; s/luci-theme-design/luci-theme-maofan/g' {} + 2>/dev/null || :
CFG_GEN="package/base-files/files/bin/config_generate"
[ -f "$CFG_GEN" ] && sed -i "s#/luci-static/bootstrap#/luci-static/maofan#g" "$CFG_GEN" 2>/dev/null || :
echo "OK: MaoFan 就位"

# --- 4) iStoreOS 几件套（istoreos 官方最新）---
echo "=== [4/7] iStoreOS（istoreos 官方最新）==="
ISTORE_HUB="./package/_istoreos-app-hub"
ISTORE_LUCI="./package/_istoreos-luci"
rm -rf "$ISTORE_HUB" "$ISTORE_LUCI"
git clone --depth=1 --single-branch --branch main https://github.com/istoreos/istoreos-app-hub.git "$ISTORE_HUB"
git clone --depth=1 --single-branch --branch main https://github.com/istoreos/istore.git "$ISTORE_LUCI"
copy_istore_pkg() {
  local src="$1" name="$2"
  [ -d "$src" ] || { echo "ERROR: 官方包源不存在: $src"; exit 1; }
  rm -rf "./package/$name"
  cp -af "$src" "./package/$name"
}
for PKG in quickstart luci-app-quickstart luci-app-istorex luci-app-store taskd luci-lib-taskd luci-lib-xterm; do
  find ./feeds/luci/ ./feeds/packages/ -maxdepth 4 -type d -iname "*$PKG*" -exec rm -rf {} + 2>/dev/null || :
done
copy_istore_pkg "$ISTORE_HUB/apps/istorex/luci-app-istorex" luci-app-istorex
copy_istore_pkg "$ISTORE_LUCI/luci/luci-app-store"      luci-app-store
copy_istore_pkg "$ISTORE_LUCI/luci/taskd"               taskd
copy_istore_pkg "$ISTORE_LUCI/luci/luci-lib-taskd"      luci-lib-taskd
copy_istore_pkg "$ISTORE_LUCI/luci/luci-lib-xterm"      luci-lib-xterm
QS_MK="$ISTORE_HUB/apps/quickstart/quickstart/Makefile"
grep -q 'PKG_SOURCE_URL:=https://github.com/istoreos/quickstart/releases/download/' "$QS_MK" || {
  echo "ERROR: quickstart 非作者官方 release 源，终止"; exit 1; }
copy_istore_pkg "$ISTORE_HUB/apps/quickstart/quickstart"          quickstart
copy_istore_pkg "$ISTORE_HUB/apps/quickstart/luci-app-quickstart" luci-app-quickstart

# --- 关键修复：剔除旧写法 LUCI_EXTRA_DEPENDS:=xxx (>=版本) ---
# 官方 luci.mk 会自行构造 LUCI_EXTRA_DEPENDS（追加 ucode 约束）用于生成 Kconfig 符号；
# iStoreOS 包里手写的同名变量（如 "luci-lib-taskd (>=1.0.19)"）是旧写法，会覆盖官方
# 构造、令 FormatDepends 解析出的 config 符号失效 —— 这正是 luci-app-store/istorex/
# quickstart 三个包在 .config 里"完全无符号行"、Configure 硬校验 exit 1 的根因。
# 依赖本身已在 LUCI_DEPENDS 用 +包名 正确声明，删掉版本约束不影响构建与功能。
for d in quickstart luci-app-quickstart luci-app-istorex luci-app-store \
         taskd luci-lib-taskd luci-lib-xterm; do
  mf="./package/$d/Makefile"
  if [ -f "$mf" ]; then
    sed -i '/^LUCI_EXTRA_DEPENDS[ ?]*:=/d' "$mf"
    echo "  OK: $d 旧写法 LUCI_EXTRA_DEPENDS 已剔除"
  fi
done
rm -rf "$ISTORE_HUB" "$ISTORE_LUCI"
echo "OK: iStoreOS 几件套就位（官方 release 源）"

# --- 5) Argon 主题（jerrykuku 官方最新）+ 选中项黑字修复 ---
echo "=== [5/7] Argon（jerrykuku 官方最新）==="
rm -f package/feeds/luci/luci-theme-argon
rm -rf package/luci-theme-argon
git clone --depth=1 https://github.com/jerrykuku/luci-theme-argon.git package/luci-theme-argon
for PKG in luci-app-argon-config luci-i18n-argon-config-zh-cn luci-i18n-argon-config-en; do
  rm -rf "package/feeds/luci/$PKG" 2>/dev/null || :
  find ./feeds/ -maxdepth 4 -type d -name "$PKG" -exec rm -rf {} + 2>/dev/null || :
done
ARGON_CSS="package/luci-theme-argon/htdocs/luci-static/argon/css/base.css"
if [ -f "$ARGON_CSS" ] && ! grep -q "Argon selected white text" "$ARGON_CSS"; then
  cat >> "$ARGON_CSS" <<'ARGON_EOF'

/* Argon selected white text (fix black-on-primary bug) */
:root { --light-on-primary: #ffffff !important; --accent-text: #ffffff !important; }
.main-left .nav > li > :is(a, button):first-child.active,
.main-left .nav > li > :is(a, button):first-child.active::after,
.main-left .nav > li > :is(a, button):first-child.active .menu-icon,
.main-left .nav > li > :is(a, button):first-child:hover,
.main-left .nav > li > :is(a, button):first-child:hover::after,
.main-left .nav > li > :is(a, button):first-child:hover .menu-icon { color: #ffffff !important; }
ARGON_EOF
  echo "OK: Argon 选中项白字修复已追加"
fi

# --- 6) diskman / partexp / zram（官方 feed，feeds install 已就位）---
echo "=== [6/7] diskman / partexp / zram（官方 feed）==="
for p in luci-app-diskman luci-app-partexp zram-swap; do
  if ls -d package/feeds/*/"$p" >/dev/null 2>&1; then echo "  OK: $p"; else echo "  WARN: $p 未在 feed 中找到（config 校验会提示）"; fi
done

# --- 7) 机型定制（尽力而为：路径存在才改，不因路径差异阻断 CI）---
echo "=== [7/7] 机型定制（hostname/SSID/IP/国家码，尽力而为）==="
# hostname
CFG_GEN="package/base-files/files/bin/config_generate"
if [ -f "$CFG_GEN" ]; then
  sed -i -E "s/\.hostname='[^']*'/.hostname='G7615V1'/" "$CFG_GEN" 2>/dev/null || :
  grep -q "\.hostname='G7615V1'" "$CFG_GEN" && echo "  OK: hostname=G7615V1" || echo "  WARN: hostname 结构变化，跳过"
fi
# SSID / 加密 / 密码（wifi-scripts/mac80211.uc）
WIFI_UC="package/network/config/wifi-scripts/files/lib/wifi/mac80211.uc"
if [ -f "$WIFI_UC" ]; then
  python3 - "$WIFI_UC" <<'PYEOF'
import sys
p=sys.argv[1]; s=open(p,encoding="utf-8").read()
def sub(old,new):
    global s
    if old in s: s=s.replace(old,new); return True
    return False
a=sub('let default_ssid = `ZWRT-${uc(band_name)}`;', "let default_ssid = band_name === '2g' ? 'G7615V1-2.4G' : 'G7615V1-5G';")
b=sub("encryption = 'none';", "encryption = 'psk2+ccmp';")
c=sub('set ${si}.key=\'${defaults?.key || ""}\'', 'set ${si}.key=\'${defaults?.key || "buzhidao625896"}\'')
if a or b or c:
    open(p,"w",encoding="utf-8").write(s)
    print(f"  OK: SSID/加密/密码 定制已应用 (ssid={a} enc={b} key={c})")
else:
    print("  WARN: mac80211.uc 结构与预期不符，跳过（不阻断）")
PYEOF
else
  echo "  WARN: 未找到 mac80211.uc，跳过 SSID 定制"
fi
# PON 身份：显式声明不硬编码
echo "  OK: PON 身份沿用板载读取（pon-board-identity），未硬编码 SN/regid/LOID"

# --- 硬校验：关键插件包必须在源码树就位 ---
echo "=== 硬校验：插件包就位 ==="
FAIL=0
for p in luci-app-honk luci-app-oaf luci-app-maofan luci-theme-maofan \
         luci-app-store luci-app-istorex luci-app-quickstart quickstart \
         luci-theme-argon luci-app-diskman luci-app-partexp; do
  # 插件落点分两类：实体嵌套目录（package/OpenAppFilter/luci-app-oaf、
  # package/maofan/luci-app-maofan，type d）与 feeds install 生成的符号链接
  # （package/feeds/<feed>/<pkg>，type l）。两类都要认，递归查 package/。
  if find package \( -type d -o -type l \) -name "$p" -print -quit 2>/dev/null | grep -q .; then
    echo "  OK      $p"
  else
    echo "  MISSING $p"; FAIL=1
  fi
done
[ "$FAIL" -eq 0 ] || { echo "ERROR: 有插件未就位，终止"; exit 1; }
echo "########## PonWrt-G7615V1 插件接入完成（全部官方最新源码）##########"
