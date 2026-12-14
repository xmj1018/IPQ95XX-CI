#!/usr/bin/env bash
# ============================================================
# ZWRT G7615 V1 插件/补丁接入
#   1) 只读校验官方 DTS 已原生启用 PCIe/WOE（不修改源码）
#   2) honk（eBPF 透明代理，作者 kenzok8 官方源）
#   3) OAF 应用过滤（destan19 官方源，含 Linux7.3/GCC14 编译补丁）
#   4) MaoFan 主题（huladabang 官方源，4 包全装）
# 无线(eeprom/caldata)、PON、2.5G 全部沿用 ZWRT 官方 next 原生实现。
# 8) 无线国家码 CN->US（用户指定，改写官方 seed，放开信道/功率限制）
# 加速驱动（NPU/AES/BTTL SEC/SQM/PON/无线卸载）随 ZWRT 源码默认 +
# .config 显式选中，不在此脚本处理。
# 小内存优化：zram-swap + kmod-zram；磁盘管理(diskman) + 分区扩容(partexp) 在 .config + workflow feed 注入。
# 用法：ZWRT-G7615V1-plugins.sh <ZWRT源码目录>
# ============================================================
set -euo pipefail

OWRT_ROOT="${1:?usage: ZWRT-G7615V1-plugins.sh <zwrt-root>}"
cd "$OWRT_ROOT"

# ------------------------------------------------------------
# 1) 校验官方 DTS 已原生启用 PCIe0/1 + WOE（不再自行改 DTS）
#    上游 a89eb086 (12-14) 已正式收编 ZX279132/G7615 V1，官方 DTS 内
#    &pcie0 / &pcie1 / &woe 均为 status="okay"；356d4469 进一步修了
#    M6.17-OPEN 冷启动 PCIe AXI 挂死与 UBI sysupgrade。
#    此处只做只读校验，一旦上游结构变化立即报错，绝不回退到自改 DTS。
# ------------------------------------------------------------
echo "=== G7615V1: 校验官方 DTS 已启用 PCIe/WOE（不修改源码）==="
DTS="target/linux/zte/files/arch/arm64/boot/dts/zte/zx279132-zte-g7615.dts"
[ -f "$DTS" ] || { echo "ERROR: 未找到官方 G7615 DTS: $DTS"; exit 1; }
python3 - "$DTS" <<'PYEOF'
import re, sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
expect = {"pcie0": "okay", "pcie1": "okay", "woe": "okay", "pcie2": "disabled"}
for n, want in expect.items():
    m = re.search(r'&' + n + r'\s*\{(.*?)\};', s, re.S)
    if not m:
        print(f"ERROR: 官方 DTS 缺节点 &{n}"); sys.exit(1)
    got = "okay" if 'status = "okay"' in m.group(1) else (
          "disabled" if 'status = "disabled"' in m.group(1) else "none")
    if got != want:
        print(f"ERROR: &{n} status={got}, 期望 {want}（上游结构变了，需人工复核）"); sys.exit(1)
    print(f"  OK: &{n} = {want}")
print("PASS: 官方 DTS PCIe/WOE 状态符合预期，无需补丁")
PYEOF
echo "OK: 官方 DTS 校验通过"

# ------------------------------------------------------------
# 2) 修正 apk 软件源（vsean 302 跳板间歇截断，沿用作者其它机型验证过的修法）
# ------------------------------------------------------------
echo "=== G7615V1: apk 软件源改官方直连 ==="
UCI_DEF="package/emortal/default-settings/files/99-default-settings-chinese"
if [ -f "$UCI_DEF" ]; then
  sed -i 's#https://mirrors.vsean.net/openwrt#https://downloads.immortalwrt.org#g' "$UCI_DEF"
  echo "OK: apk 源改为 downloads.immortalwrt.org"
else
  echo "WARN: 未找到 $UCI_DEF，跳过"
fi

# ------------------------------------------------------------
# 3) hostname 名牌（LuCI 左上角显示的就是它）
#    上游 next 默认是 .hostname='ZWRT'（老版本是 ImmortalWrt），必须通配替换任何
#    单引号字面值；只命中固定默认值，不会碰到运行时动态赋值。
# ------------------------------------------------------------
echo "=== G7615V1: hostname 名牌 ==="
CFG_GEN="package/base-files/files/bin/config_generate"
if [ -f "$CFG_GEN" ]; then
  sed -i -E "s/\.hostname='[^']*'/.hostname='G7615V1'/" "$CFG_GEN"
  grep -q "\.hostname='G7615V1'" "$CFG_GEN" \
    && echo "OK: hostname=G7615V1（LuCI 左上角名牌）" \
    || { echo "ERROR: hostname 替换失败，config_generate 结构变了"; exit 1; }
else
  echo "ERROR: 未找到 $CFG_GEN，hostname 无法设置"; exit 1
fi

# ------------------------------------------------------------
# 4) honk（eBPF 透明代理 + LuCI，kenzok8 官方源）
# ------------------------------------------------------------
echo "=== G7615V1: honk feed（kenzok8 官方）==="
grep -q '^src-git honk ' feeds.conf || echo "src-git honk https://github.com/kenzok8/openwrt-honk.git" >> feeds.conf
./scripts/feeds update honk
./scripts/feeds install -p honk honk luci-app-honk 2>/dev/null || ./scripts/feeds install luci-app-honk
echo "OK: honk feed 就位"

# ------------------------------------------------------------
# 5) OAF（destan19 官方源 + Linux7.3/GCC14 全套编译补丁）
# 以下补丁逐条来自 F7005MV3 真机编译踩坑记录，勿删。
# ------------------------------------------------------------
echo "=== G7615V1: OAF（destan19 官方 + 编译补丁）==="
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
# 6) MaoFan 主题（huladabang 官方源，4 包 + nlbwmon）
# ------------------------------------------------------------
echo "=== G7615V1: MaoFan 主题（huladabang 官方）==="
MF_TMP="./package/_maofan-official"
rm -rf "$MF_TMP"
git clone --depth 1 https://github.com/huladabang/luci-theme-maofan.git "$MF_TMP"
mkdir -p package/maofan
for pkg in maofan-data maofan-stun luci-app-maofan luci-theme-maofan; do
  [ -d "$MF_TMP/packages/$pkg" ] || { echo "ERROR: MaoFan 缺包 $pkg"; exit 1; }
  rm -rf "package/maofan/$pkg"
  cp -af "$MF_TMP/packages/$pkg" "package/maofan/$pkg"
done
grep -q '^PKG_VERSION:=1' "$MF_TMP/packages/luci-theme-maofan/Makefile" && echo "OK: MaoFan 包就位"

# 左上角/登录页品牌名：作者 MaoFan 官方接口就是 UCI maofan.main.brand_title
# （header.ut / sysauth.ut 读它，空则回退 version.distname=ZWRT/OpenWrt）。
# 复用 AV5 已验证方案：用作者自带配置项把出厂值设成主机名 G7615V1，不改主题源码。
# 用户在 LuCI「猫点饭 -> 概览」里仍可自行改（这是普通 UCI 项）。
MF_CFG="package/maofan/maofan-data/root/etc/config/maofan"
[ -f "$MF_CFG" ] || { echo "ERROR: 未找到 MaoFan 官方配置 $MF_CFG（上游结构变了，需人工复核）"; exit 1; }
# 严格唯一命中：作者默认这一行是 option brand_title ''（空）
[ "$(grep -c "option brand_title ''" "$MF_CFG")" -eq 1 ] || {
  echo "ERROR: brand_title 默认行命中数!=1（上游可能已改或已设值），拒绝继续"; grep -n 'brand_title' "$MF_CFG"; exit 1; }
sed -i "s/option brand_title ''/option brand_title 'G7615V1'/" "$MF_CFG"
grep -q "option brand_title 'G7615V1'" "$MF_CFG" \
  && echo "OK: MaoFan 品牌名=G7615V1（左上角/登录页，作者官方 UCI 接口）" \
  || { echo "ERROR: MaoFan brand_title 设置失败"; exit 1; }

rm -rf "$MF_TMP"
# 清掉 feeds 里可能同名包，避免冲突
for PKG in luci-theme-maofan luci-app-maofan maofan-data maofan-stun; do
  rm -rf "package/feeds/luci/$PKG" 2>/dev/null || :
  find ./feeds/ -maxdepth 4 -type d -name "$PKG" -exec rm -rf {} + 2>/dev/null || :
done

# 设 MaoFan 为默认主题（改 collections Makefile 的默认 theme 依赖）
find feeds/luci/collections -type f -name Makefile \
  -exec sed -i 's/luci-theme-design/luci-theme-maofan/g; s/luci-theme-bootstrap/luci-theme-maofan/g' {} + 2>/dev/null || :
# 同时设 uci 默认 mediaurlbase（config_generate 里）
CFG_GEN="package/base-files/files/bin/config_generate"
if [ -f "$CFG_GEN" ]; then
  sed -i "s#/luci-static/bootstrap#/luci-static/maofan#g; s#/luci-static/design#/luci-static/maofan#g" "$CFG_GEN" 2>/dev/null || :
fi
echo "OK: MaoFan 主题就位并设为默认"

# ------------------------------------------------------------
# 6b) iStoreOS 几件套（istoreos 官方源，首页 quickstart 0.18.0 官方原样）
#     复用 AV5 已验证方案；不预置首页卡片、不注入 appfilter 重定向。
# ------------------------------------------------------------
echo "=== G7615V1: iStoreOS 几件套（istoreos 官方源）==="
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
# 7) mac80211 strncpy：复用 AV5 已验证的源码级 patch
#    Linux 7.3 删除 strncpy 声明，backports-6.18.55 的 trace.h 仍调用它。
#    之前的 EXTRA_CFLAGS / KCFLAGS 注入对内核 kbuild 路径无效（会被 backports
#    命令行覆盖），故废弃。改为标准 OpenWrt patch（strncpy -> strscpy），由
#    workflow 在 Build/Patch 阶段安装到 mac80211/patches/build/ 自动应用。
#    脚本内不再对 mac80211 做任何运行时改动。
# ------------------------------------------------------------
echo "OK: Linux 7.3 strncpy 删除问题交由 patches/999-mac80211-trace-strncpy-include.patch 做 strscpy 源码替换（复用 AV5 已验证方案）"
# MAC80211_STRNCPY_FIXED

# ------------------------------------------------------------
# 8) 无线射频国家码：CN -> US（用户指定，放开信道/功率限制）
#    官方 09-zte-mt76-mac 首次启动写 country=CN。这里改成 US，并把触发条件
#    从"空或00才设"放宽为"非 US 即纠正"，确保 sysupgrade 保留旧配置时也生效。
#    其余 macaddr_base / HE40 / HE160 出厂逻辑全部沿用官方，不做改动。
# ------------------------------------------------------------
echo "=== G7615V1: 无线国家码 CN -> US ==="
SEED="target/linux/zte/zx279133/base-files/etc/hotplug.d/ieee80211/09-zte-mt76-mac"
[ -f "$SEED" ] || { echo "ERROR: 未找到官方 seed: $SEED"; exit 1; }
python3 - "$SEED" <<'PYEOF'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
old_val = 'wireless.$sec.country=CN'
new_val = 'wireless.$sec.country=US'
old_cond = 'if [ -z "$country" ] || [ "$country" = "00" ]; then'
new_cond = 'if [ "$country" != "US" ]; then'
if s.count(old_val) != 1 or s.count(old_cond) != 1:
    print(f"ERROR: country命中={s.count(old_val)} 条件命中={s.count(old_cond)}，上游结构变了，拒绝继续")
    sys.exit(1)
s = s.replace(old_val, new_val).replace(old_cond, new_cond)
open(p, "w", encoding="utf-8", newline="").write(s)
print("PASS: 国家码 CN->US，条件放宽为 !=US（旧配置也纠正）")
PYEOF
grep -q 'wireless\.$sec\.country=US' "$SEED" \
  && echo "OK: 官方 seed 国家码已设为 US" \
  || { echo "ERROR: 国家码替换失败"; exit 1; }

# ------------------------------------------------------------
# 9) G7615V1: 出厂 SSID / 加密 / 密码固化
#    上游 wifi-scripts/mac80211.uc 默认 SSID 写死 ZWRT-${band}、加密 none、密码空。
#    用户要求：SSID = 主机名+2.4G / 主机名+5G，即 G7615V1-2.4G / G7615V1-5G。
#    改源码生成模板（源头），首次启动即正确；LuCI 里仍可自行改（只 seed 一次）。
# ------------------------------------------------------------
echo "=== G7615V1: 出厂 SSID/加密/密码固化（G7615V1-2.4G / G7615V1-5G）==="
WIFI_UC="package/network/config/wifi-scripts/files/lib/wifi/mac80211.uc"
[ -f "$WIFI_UC" ] || { echo "ERROR: 未找到 $WIFI_UC（上游结构变了，需人工复核）"; exit 1; }
python3 - "$WIFI_UC" <<'PYEOF'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
rules = [
    ("SSID ZWRT->G7615V1-2.4G/5G",
     'let default_ssid = `ZWRT-${uc(band_name)}`;',
     "let default_ssid = band_name === '2g' ? 'G7615V1-2.4G' : 'G7615V1-5G';", 1),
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
for token in ["'G7615V1-2.4G'", "'G7615V1-5G'", "encryption = 'psk2+ccmp';", 'buzhidao625896']:
    if token not in s:
        print(f"ERROR: 复核失败，缺少 {token}")
        sys.exit(1)
print("PASS: 出厂 SSID/加密/密码已固化（G7615V1-2.4G / G7615V1-5G）")
PYEOF

# ------------------------------------------------------------
# 10) G7615V1: Argon 官方主题（jerrykuku master 3.2.0）+ 选中项黑字 bug 修复
#     与猫饭并存（猫饭设为默认，Argon 可在 LuCI 切换）。字体用官方自带。
# ------------------------------------------------------------
echo "=== G7615V1: Argon 官方主题（jerrykuku master）+ 黑字 bug 修复 ==="
rm -f package/feeds/luci/luci-theme-argon
rm -rf package/luci-theme-argon
git clone --depth 1 https://github.com/jerrykuku/luci-theme-argon.git package/luci-theme-argon
grep -q '^PKG_VERSION:=3.2.0' package/luci-theme-argon/Makefile && echo "OK: Argon 3.2.0" || echo "WARN: Argon 非 3.2.0（更新版本），继续"
for PKG in luci-app-argon-config luci-i18n-argon-config-zh-cn luci-i18n-argon-config-en; do
  rm -rf "package/feeds/luci/$PKG" 2>/dev/null || :
  find ./feeds/ -maxdepth 4 -type d -name "$PKG" -exec rm -rf {} + 2>/dev/null || :
done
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
# 11) G7615V1: 出厂 LAN IP 固定为 192.168.75.1（用户指定）
#    最小改动：把官方 99-zte-onu-network 里的 ipaddr 从 192.168.1.1
#    精确替换为 192.168.75.1，保留作者全部逻辑与 marker 保护。
#    DHCP/无线由上游 next 官方修复，不重复强制 DHCP。
# ------------------------------------------------------------
echo "=== G7615V1: 出厂 LAN IP 固定为 192.168.75.1 ==="
ONU_NET="package/zte/zte-pon-tools/files/99-zte-onu-network"
[ -f "$ONU_NET" ] || { echo "ERROR: 未找到 $ONU_NET（上游结构变了，需人工复核）"; exit 1; }
grep -q 'network.lan.ipaddr=192.168.1.1' "$ONU_NET" || {
  grep -q 'network.lan.ipaddr=192.168.75.1' "$ONU_NET" \
    && echo "OK: LAN IP 已是 192.168.75.1（无需重复改）" \
    || { echo "ERROR: 官方 99-zte-onu-network 的 ipaddr 行结构与预期不符，需人工复核"; exit 1; }
}
sed -i 's/network\.lan\.ipaddr=192\.168\.1\.1/network.lan.ipaddr=192.168.75.1/g' "$ONU_NET"
grep -q 'network.lan.ipaddr=192.168.75.1' "$ONU_NET" \
  && echo "OK: 99-zte-onu-network 出厂 IP = 192.168.75.1" \
  || { echo "ERROR: LAN IP 替换失败"; exit 1; }

# ------------------------------------------------------------
# 12) G7615V1: PON 光模块总开关默认开 + 本机出厂参数固化
#     上游 #223 (78e5fc4) 把 pon.main.enabled 默认改成 0（安全默认），
#     需显式打开才能点亮激光、启动 zte-pond。同时把本机光模块真实出厂
#     参数 (SN/regid/LOID/vendor_id) 固化进 /etc/config/pon，即使
#     parameter tags 分区异常也能注册上线（用户 LuCI 改动仍保留）。
#     官方 next 的 PON 光口驱动/校准/OMCI 全部沿用，无任何第三方固件代码。
echo "=== G7615V1: PON 总开关默认开 + 真实出厂参数固化 ==="
PON_CFG="package/zte/zte-pon-tools/files/pon.config"
[ -f "$PON_CFG" ] || { echo "ERROR: 未找到 $PON_CFG（上游结构变了，需人工复核）"; exit 1; }
python3 - "$PON_CFG" <<'PYEOF'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
rules = [
    ("PON总开关 0->1", "option enabled '0'", "option enabled '1'", 1),
    ("SN", "option serial_number ''", "option serial_number 'ZTEGD44407D0'", 1),
    ("regid", "option registration_id ''", "option registration_id 'GD44407D0'", 1),
    ("LOID", "option loid ''", "option loid 'ZJ1000003422764'", 1),
    ("vendor_id", "option vendor_id ''", "option vendor_id 'ZTEG'", 1),
]
for name, old, new, want in rules:
    got = s.count(old)
    if got != want:
        print(f"ERROR: {name} 命中 {got} 次（期望 {want}），上游可能已改，拒绝继续")
        sys.exit(1)
    s = s.replace(old, new)
    print(f"  OK: {name}")
open(p, "w", encoding="utf-8").write(s)
for token in ["option enabled '1'", "option serial_number 'ZTEGD44407D0'",
              "option registration_id 'GD44407D0'", "option loid 'ZJ1000003422764'",
              "option vendor_id 'ZTEG'"]:
    if token not in s:
        print(f"ERROR: 复核失败，缺少 {token}")
        sys.exit(1)
print("PASS: PON 总开关默认开 + 真实出厂参数已固化（SN/regid/LOID/vendor_id）")
PYEOF

echo "=== G7615V1: kernel 镜像上限 8M -> 12M（BTF内核9.89M超8M，U-Boot全空间槽为12M）==="
PONMK="target/linux/zte/image/pon-onus.mk"
[ -f "$PONMK" ] || { echo "ERROR: 未找到 $PONMK（上游结构变了，需人工复核）"; exit 1; }
python3 - "$PONMK" <<'PYEOF'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
needle = "define Device/zte_g7615\n"
if s.count(needle) != 1:
    print("ERROR: zte_g7615 device 块命中 %d 次（期望 1）" % s.count(needle)); sys.exit(1)
start = s.index(needle)
end = s.find("\nendef", start)
block = s[start:end]
if "KERNEL_SIZE := 12288k" in block:
    print("  OK: KERNEL_SIZE 已是 12288k (12M)，无需修改")
else:
    dtsline = "  DEVICE_DTS := zx279132-zte-g7615\n"
    if block.count(dtsline) != 1:
        print("ERROR: DEVICE_DTS 行命中 %d 次，上游结构变了" % block.count(dtsline)); sys.exit(1)
    block2 = block.replace(dtsline, dtsline + "  KERNEL_SIZE := 12288k\n", 1)
    s = s[:start] + block2 + s[end:]
    open(p, "w", encoding="utf-8").write(s)
    print("  OK: KERNEL_SIZE 8192k(继承模板) -> 12288k (12M)，覆盖写入 zte_g7615 块")
PYEOF
grep -A8 "define Device/zte_g7615$" "$PONMK" | grep -q "KERNEL_SIZE := 12288k" \
  && echo "PASS: G7615V1 kernel 镜像上限 = 12M（12288k）" \
  || { echo "ERROR: KERNEL_SIZE 覆盖失败，拒绝继续"; exit 1; }

echo "=== G7615V1: 全部插件/补丁接入完成 ==="
