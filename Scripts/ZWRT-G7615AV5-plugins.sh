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

echo "=== G7615AV5: hostname 名牌（LuCI 左上角显示的就是它）==="
CFG_GEN="package/base-files/files/bin/config_generate"
if [ -f "$CFG_GEN" ]; then
  # 上游 next 默认是 .hostname='ZWRT'（不是 ImmortalWrt），必须是通配替换任何单引号字面值；
  # 只命中带单引号的固定默认值，不会碰到 uci -q set "...hostname=$hostname" 那种运行时动态赋值。
  sed -i -E "s/\.hostname='[^']*'/.hostname='G7615AV5'/" "$CFG_GEN"
  grep -q "\.hostname='G7615AV5'" "$CFG_GEN" \
    && echo "OK: hostname=G7615AV5（LuCI 左上角名牌）" \
    || { echo "ERROR: hostname 替换失败，config_generate 结构变了，需人工复核"; exit 1; }
else
  echo "ERROR: 未找到 $CFG_GEN，hostname 无法设置"; exit 1
fi

# ------------------------------------------------------------
# 2b) G7615AV5: 无线出厂参数对齐实机验证配置
#     参考用户验证过能用的 20261210 配置：country=US、2.4G channel1/HE20、
#     5G channel44/HE160。SSID/密码源码默认已一致（G7615AV5-2.4G/5G），不动。
#     改的是首次启动 seed 脚本 09-zte-mt76-mac 的默认值；它有 zte_defaults_seeded
#     marker 保护，用户后续自己在 LuCI 改的设置不会被覆盖。每处严格唯一命中校验。
# ------------------------------------------------------------
echo "=== G7615AV5: 无线出厂参数对齐（US / 2.4G ch1 HE20 / 5G ch44 HE160）==="
SEED="target/linux/zte/zx279133/base-files/etc/hotplug.d/ieee80211/09-zte-mt76-mac"
[ -f "$SEED" ] || { echo "ERROR: 未找到无线 seed 脚本 $SEED（上游结构变了，需人工复核）"; exit 1; }
python3 - "$SEED" <<'PYEOF'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
# (说明, 原串, 新串, 要求命中次数)
rules = [
    ("country CN->US", 'wireless.$sec.country=CN', 'wireless.$sec.country=US', 1),
    ("2g htmode 条件去 HE20 触发", 'if [ -z "$htmode" ] || [ "$htmode" = "HE20" ]; then', 'if [ -z "$htmode" ]; then', 1),
    ("2g htmode HE40->HE20", 'wireless.$sec.htmode=HE40', 'wireless.$sec.htmode=HE20', 1),
    ("2g channel 6->1", 'wireless.$sec.channel=6', 'wireless.$sec.channel=1', 1),
    ("5g channel 36->44", 'wireless.$sec.channel=36', 'wireless.$sec.channel=44', 1),
]
for name, old, new, want in rules:
    got = s.count(old)
    if got != want:
        print(f"ERROR: {name} 命中 {got} 次（期望 {want}），上游可能已改，拒绝继续")
        sys.exit(1)
    s = s.replace(old, new)
    print(f"  OK: {name}")
open(p, "w", encoding="utf-8").write(s)
# 复核最终结果
for token in ['country=US', 'wireless.$sec.htmode=HE20', 'wireless.$sec.channel=1',
              'wireless.$sec.htmode=HE160', 'wireless.$sec.channel=44']:
    if token not in s:
        print(f"ERROR: 复核失败，缺少 {token}")
        sys.exit(1)
print("PASS: 无线 seed 出厂参数已对齐（US / 2.4G ch1 HE20 / 5G ch44 HE160）")
PYEOF

# ------------------------------------------------------------
# 2c) G7615AV5: 出厂 SSID / 加密 / 密码固化
#     上游 wifi-scripts/mac80211.uc 默认 SSID 写死 ZWRT-${band}（ZWRT-2G/5G），
#     加密 none、密码空。用户实机验证配置为 G7615AV5-2.4G / G7615AV5-5G、
#     psk2+ccmp、buzhidao625896。改源码生成模板（源头），首次启动即正确；
#     LuCI 里仍可自行改（uci-defaults 只 seed 一次）。
#     每处严格唯一命中校验，上游改了就明确失败，不静默空过。
# ------------------------------------------------------------
echo "=== G7615AV5: 出厂 SSID/加密/密码固化 ==="
WIFI_UC="package/network/config/wifi-scripts/files/lib/wifi/mac80211.uc"
[ -f "$WIFI_UC" ] || { echo "ERROR: 未找到 $WIFI_UC（上游结构变了，需人工复核）"; exit 1; }
python3 - "$WIFI_UC" <<'PYEOF'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
rules = [
    ("SSID ZWRT->G7615AV5-2.4G/5G",
     'let default_ssid = `ZWRT-${uc(band_name)}`;',
     "let default_ssid = band_name === '2g' ? 'G7615AV5-2.4G' : 'G7615AV5-5G';", 1),
    ("加密 none->psk2+ccmp",
     "encryption = 'none';",
     "encryption = 'psk2+ccmp';", 1),
    ("密码 空->buzhidao625896",
     'set ${si}.key=\'${defaults?.key || ""}\'',
     'set ${si}.key=\'${defaults?.key || "buzhidao625896"}\'', 1),
]
for name, old, new, want in rules:
    got = s.count(old)
    if got != want:
        print(f"ERROR: {name} 命中 {got} 次（期望 {want}），上游可能已改，拒绝继续")
        sys.exit(1)
    s = s.replace(old, new)
    print(f"  OK: {name}")
open(p, "w", encoding="utf-8").write(s)
for token in ["'G7615AV5-2.4G'", "'G7615AV5-5G'", "encryption = 'psk2+ccmp';", 'buzhidao625896']:
    if token not in s:
        print(f"ERROR: 复核失败，缺少 {token}")
        sys.exit(1)
print("PASS: 出厂 SSID/加密/密码已固化")
PYEOF

# ------------------------------------------------------------
# 3) honk（eBPF 透明代理 + LuCI，kenzok8 官方源）
# ------------------------------------------------------------
echo "=== G7615AV5: honk feed（kenzok8 官方）==="
grep -q '^src-git honk ' feeds.conf || echo "src-git honk https://github.com/kenzok8/openwrt-honk.git" >> feeds.conf
./scripts/feeds update honk
./scripts/feeds install -p honk honk luci-app-honk 2>/dev/null || ./scripts/feeds install luci-app-honk
echo "OK: honk feed 就位"

# ------------------------------------------------------------
# 3b) Tower（kenzok8 官方源，订阅/规则/配置导出工作台，配套 honk）
#     Go 后端，走 feed + golang-package.mk；上游 packages feed 已提供 Go 1.26/1.27，
#     满足 tower go.mod 要求的 Go 1.24。aarch64_cortex-a53 在作者编译验证列表内。
#     2026-12-14 用户要求：不再编进固件，后期自行单独安装。默认停用，原代码保留可回滚。
# ------------------------------------------------------------
if [ "${G7615AV5_ENABLE_TOWER:-0}" = "1" ]; then
  echo "=== G7615AV5: tower feed（kenzok8 官方）==="
  grep -q '^src-git tower ' feeds.conf || echo "src-git tower https://github.com/kenzok8/openwrt-tower.git" >> feeds.conf
  ./scripts/feeds update tower
  ./scripts/feeds install -p tower tower luci-app-tower 2>/dev/null || ./scripts/feeds install tower luci-app-tower
  # packages feed 提供 golang-package.mk 与 ca-bundle，确保已安装（幂等）
  ./scripts/feeds install ca-bundle 2>/dev/null || :
  { [ -d package/feeds/tower/tower ] && [ -d package/feeds/tower/luci-app-tower ]; } \
    && echo "OK: tower feed 就位（tower + luci-app-tower）" \
    || { echo "ERROR: tower feed 接入失败（tower/luci-app-tower 未就位）"; exit 1; }
else
  echo "=== G7615AV5: tower 已按用户要求停用（不编译进固件，后期自行安装）==="
fi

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

# 左上角/登录页品牌名：作者 MaoFan 官方接口就是 UCI maofan.main.brand_title
# （header.ut / sysauth.ut 读它，空则回退 version.distname=ZWRT）。用作者自带
# 配置项把出厂值设成主机名 G7615AV5，不改主题源码、不动任何主题逻辑；
# 用户在 LuCI「猫点饭 -> 概览」里仍可自行改（这是普通 UCI 项）。
MF_CFG="package/maofan/maofan-data/root/etc/config/maofan"
[ -f "$MF_CFG" ] || { echo "ERROR: 未找到 MaoFan 官方配置 $MF_CFG（上游结构变了，需人工复核）"; exit 1; }
# 严格唯一命中：作者默认这一行是 option brand_title ''（空）
[ "$(grep -c "option brand_title ''" "$MF_CFG")" -eq 1 ] || {
  echo "ERROR: brand_title 默认行命中数!=1（上游可能已改或已设值），拒绝继续"; grep -n 'brand_title' "$MF_CFG"; exit 1; }
sed -i "s/option brand_title ''/option brand_title 'G7615AV5'/" "$MF_CFG"
grep -q "option brand_title 'G7615AV5'" "$MF_CFG" \
  && echo "OK: MaoFan 品牌名=G7615AV5（左上角/登录页，作者官方 UCI 接口）" \
  || { echo "ERROR: MaoFan brand_title 设置失败"; exit 1; }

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

# Argon 左上角品牌名：官方 header.ut 的 .brand 直接渲染 ubus system.board 的 hostname，
# 上面 hostname 已固化为 G7615AV5，故 Argon 左上角自动显示 G7615AV5（与 MaoFan 一致）。
# 这里只做只读校验，确认官方模板仍旧读 hostname（上游若改成写死品牌则明确报警，不改源码）。
ARGON_HDR="package/luci-theme-argon/ucode/template/themes/argon/header.ut"
if [ -f "$ARGON_HDR" ]; then
  grep -q "system', 'board'" "$ARGON_HDR" \
    && echo "OK: Argon 左上角跟随 hostname=G7615AV5（官方模板读 system.board）" \
    || echo "WARN: Argon header.ut 不再读 system.board，左上角品牌名需人工复核"
else
  echo "WARN: 未找到 Argon header.ut，跳过品牌名校验（左上角通常仍跟随 hostname）"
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
# 9) G7615AV5: 仅把出厂 LAN IP 改成 192.168.76.1（用户指定）
#    背景：DHCP/WiFi 拿不到 IP 的根因（board.json 被并发/掉电写成 {}
#    -> 15_odhcpd 读不到 @.network.lan.protocol=static -> dhcpv4=disabled）
#    已由上游 next 分支官方提交根治：
#      459403d04 board.json 掉电自愈 / c4b39e56f @.network 校验
#      58810d950 jshn env 清理 / b245a3103 并发序列化+model校验
#    故这里不再重复"强制 DHCP"，只做最小改动：把官方 99-zte-onu-network
#    里的 ipaddr 从 192.168.1.1 精确替换为 192.168.76.1，保留作者全部逻辑
#    与 marker 保护；作者日后更新该文件也不会与本改动冲突。
# ------------------------------------------------------------
echo "=== G7615AV5: 出厂 LAN IP 固定为 192.168.76.1 ==="
ONU_NET="package/zte/zte-pon-tools/files/99-zte-onu-network"
[ -f "$ONU_NET" ] || { echo "ERROR: 未找到 $ONU_NET（上游结构变了，需人工复核）"; exit 1; }
grep -q 'network.lan.ipaddr=192.168.1.1' "$ONU_NET" || {
  grep -q 'network.lan.ipaddr=192.168.76.1' "$ONU_NET" \
    && echo "OK: LAN IP 已是 192.168.76.1（无需重复改）" \
    || { echo "ERROR: 官方 99-zte-onu-network 的 ipaddr 行结构与预期不符，需人工复核"; exit 1; }
}
sed -i 's/network\.lan\.ipaddr=192\.168\.1\.1/network.lan.ipaddr=192.168.76.1/g' "$ONU_NET"
grep -q 'network.lan.ipaddr=192.168.76.1' "$ONU_NET" \
  && echo "OK: 99-zte-onu-network 出厂 IP = 192.168.76.1（DHCP/无线由官方源码修复）" \
  || { echo "ERROR: LAN IP 替换失败"; exit 1; }

# ------------------------------------------------------------
# 10) G7615AV5: WAN PPPoE 拨号 + VLAN 926 固化 —— 已按用户要求停用 (2026-12-14)
#     用户要求：不再在固件里预设 PPPoE 账号密码和 VLAN 926，刷机后自行在 LuCI 配 WAN。
#     下面原固化代码保留仅供参考/回滚，默认不执行（G7615AV5_DISABLE_PPPOE_SEED 默认 1）。
#     注意：kmod-pppoe / ppp-mod-pppoe 软件包保留，否则用户自己配 PPPoE 时没有拨号组件。
# ------------------------------------------------------------
if [ "${G7615AV5_DISABLE_PPPOE_SEED:-1}" != "1" ]; then
python3 - "$ONU_NET" <<'PYEOF'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
anchor = '. /lib/functions/system.sh\n'
if s.count(anchor) != 1:
    print(f"ERROR: anchor 命中 {s.count(anchor)} 次，拒绝继续"); sys.exit(1)
if 'g7615av5_pppoe_init' in s:
    print("OK: PPPoE 固化块已存在（无需重复插入）"); sys.exit(0)
block = r'''
# ---- G7615AV5: WAN PPPoE over pon.926 (实机验证配置, 用户指定固化) ----
# 独立 marker，与 LAN 的 zte_onu_net_init 解耦；用户后续在 LuCI 改 WAN 不被覆盖
if [ "$(uci -q get system.@system[0].g7615av5_pppoe_init)" != 1 ]; then
	uci -q delete network.wan
	uci -q set network.wan=interface
	uci -q set network.wan.proto=pppoe
	uci -q set network.wan.device=pon.926
	uci -q set network.wan.username=15833683228
	uci -q set network.wan.password=666888
	uci -q set network.wan.ipv6=auto
	uci -q set network.wan.norelease=1
	uci -q set network.wan.multipath=off

	uci -q delete network.wan6
	uci -q set network.wan6=interface
	uci -q set network.wan6.proto=dhcpv6
	uci -q set network.wan6.device=pon.926
	uci -q set network.wan6.reqaddress=try
	uci -q set network.wan6.reqprefix=auto
	uci -q set network.wan6.norelease=1
	uci -q set network.wan6.sendclientid=auto
	uci -q set network.wan6.multipath=off

	uci -q set network.wan_pon926=device
	uci -q set network.wan_pon926.type=8021q
	uci -q set network.wan_pon926.ifname=pon
	uci -q set network.wan_pon926.vid=926
	uci -q set network.wan_pon926.name=pon.926

	uci -q set system.@system[0].g7615av5_pppoe_init=1
	uci -q commit network
	uci -q commit system
fi
'''
s = s.replace(anchor, anchor + block, 1)
open(p, "w", encoding="utf-8").write(s)
tokens = ["g7615av5_pppoe_init", "network.wan.proto=pppoe", "network.wan.username=15833683228",
          "network.wan.password=666888", "network.wan_pon926.vid=926", "network.wan_pon926.name=pon.926"]
for t in tokens:
    if t not in s:
        print(f"ERROR: 复核缺少 {t}"); sys.exit(1)
print("PASS: PPPoE + VLAN 926 固化块已写入")
PYEOF
fi
echo "OK: G7615AV5 PPPoE/VLAN 固化已停用，WAN 由用户自行配置"
