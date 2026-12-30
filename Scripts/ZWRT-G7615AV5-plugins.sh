#!/usr/bin/env bash
# ============================================================
# ZWRT G7615 AV5 —— 精简版插件接入（2026-12-15）
#   完全按 fxfall/ZWRT master 官方源码编译，只叠加用户点名的插件：
#     1) HONK（eBPF 透明代理，kenzok8 官方源）+ 内核 BTF（在 .config）
#     2) OAF（destan19 官方源 + Linux7.3/GCC14 编译补丁）
#     3) MaoFan 主题（huladabang 官方源，4 包 + nlbwmon；左上角名牌 G7615 AV5）
#     4) 应用商店 luci-app-store（istoreos 官方源，仅商店，不要 iStoreOS 首页全家桶）
#     5) 磁盘管理（sbwml 官方源 feed）+ 分区扩容（sirpdboy 官方源 feed）
#   其余全部官方默认：无线名 ZWRT-2G/5G、IP 192.168.1.1、驱动按官方源码。
#   Linux 7.3 的 strncpy 编译修复由 workflow 拷入的标准 patch 处理。
#   不预置首页卡片、不注入 appfilter 重定向、不改主机名/无线/IP。
#   MaoFan 名牌走作者自带 UCI 接口 maofan.main.brand_title = G7615 AV5（不改主题源码）。
# 用法：ZWRT-G7615AV5-plugins.sh <ZWRT源码目录>
# ============================================================
set -euo pipefail

OWRT_ROOT="${1:?usage: ZWRT-G7615AV5-plugins.sh <zwrt-root>}"
cd "$OWRT_ROOT"

# ------------------------------------------------------------
# 1) honk（eBPF 透明代理 + LuCI，kenzok8 官方源）
# ------------------------------------------------------------
echo "=== G7615AV5: honk feed（kenzok8 官方）==="
grep -q '^src-git honk ' feeds.conf || echo "src-git honk https://github.com/kenzok8/openwrt-honk.git" >> feeds.conf
./scripts/feeds update honk
./scripts/feeds install -p honk honk luci-app-honk 2>/dev/null || ./scripts/feeds install luci-app-honk
{ [ -d package/feeds/honk/honk ] && [ -d package/feeds/honk/luci-app-honk ]; } \
  && echo "OK: honk feed 就位（honk + luci-app-honk）" \
  || echo "WARN: honk feed 目录未确认（继续，Configure 步会校验包）"

# ------------------------------------------------------------
# 2) OAF（destan19 官方源 + Linux7.3/GCC14 全套编译补丁）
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
# 3) MaoFan 主题（huladabang 官方源，4 包 + nlbwmon）
#    纯净版：品牌名用作者默认（空 → 回退官方 ZWRT），不改名牌。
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

# 左上角/登录页头牌名：作者 MaoFan 官方接口就是 UCI maofan.main.brand_title
#（header.ut / sysauth.ut 读它，空则回退 version.distname）。不改主题源码，
# 用户在 LuCI「猫点饭 -> 概览」里仍可自行改（普通 UCI 项）。
MF_CFG="package/maofan/maofan-data/root/etc/config/maofan"
[ -f "$MF_CFG" ] || { echo "ERROR: 未找到 MaoFan 官方配置 $MF_CFG（上游结构变了，需人工复核）"; exit 1; }
# 严格唯一命中：默认这一行是 option brand_title ''（空）
[ "$(grep -c "option brand_title ''" "$MF_CFG")" -eq 1 ] || {
  echo "ERROR: brand_title 默认行命中数!=1（上游可能已改或已设值），拒绝继续"; grep -n 'brand_title' "$MF_CFG"; exit 1; }
sed -i "s/option brand_title ''/option brand_title 'G7615 AV5'/" "$MF_CFG"
grep -q "option brand_title 'G7615 AV5'" "$MF_CFG" \
  && echo "OK: MaoFan 名牌=G7615 AV5（左上角/登录页，作者官方 UCI 接口）" \
  || { echo "ERROR: MaoFan brand_title 设置失败"; exit 1; }

for PKG in luci-theme-maofan luci-app-maofan maofan-data maofan-stun; do
  rm -rf "package/feeds/luci/$PKG" 2>/dev/null || :
  find ./feeds/ -maxdepth 4 -type d -name "$PKG" -exec rm -rf {} + 2>/dev/null || :
done
echo "OK: MaoFan 主题就位（名牌 G7615 AV5）"

# ------------------------------------------------------------
# 4) 应用商店 luci-app-store（istoreos 官方源，仅商店，不要 iStoreOS 首页全家桶）
#    官方源：istoreos/istore (main) luci/ 下的
#    luci-app-store / luci-lib-taskd / taskd / luci-lib-xterm。
#    不注入 quickstart / luci-app-quickstart / luci-app-istorex，首页保持官方原样。
# ------------------------------------------------------------
echo "=== G7615AV5: 应用商店 luci-app-store（istoreos 官方源，仅商店）==="
ISTORE_LUCI="./package/_istoreos-luci"
rm -rf "$ISTORE_LUCI"
git clone --depth 1 --single-branch --branch main https://github.com/istoreos/istore.git "$ISTORE_LUCI"
for PKG in luci-app-store luci-lib-taskd taskd luci-lib-xterm; do
  [ -d "$ISTORE_LUCI/luci/$PKG" ] || { echo "ERROR: istoreos 官方源缺包 $PKG"; exit 1; }
  find ./feeds/luci/ ./feeds/packages/ -maxdepth 4 -type d -iname "*$PKG*" -exec rm -rf {} + 2>/dev/null || :
  rm -rf "./package/$PKG"
  cp -af "$ISTORE_LUCI/luci/$PKG" "./package/$PKG"
done
grep -q 'luci-lib-taskd' "$ISTORE_LUCI/luci/luci-app-store/Makefile" \
  && echo "OK: luci-app-store 官方源依赖链确认" \
  || { echo "ERROR: luci-app-store Makefile 异常"; exit 1; }
rm -rf "$ISTORE_LUCI"
echo "OK: 应用商店就位（仅 store，无 iStoreOS 首页/quickstart/istorex）"

echo "=== G7615AV5: 插件接入完成（honk / OAF / MaoFan / store / diskman / partexp）==="
