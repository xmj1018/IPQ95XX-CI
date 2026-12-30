#!/usr/bin/env bash
# ============================================================
# G7615V1 FULL — 全新纯净插件脚本 (2026-12-19)
# 原则：源码一律 fxfall/ZWRT master 官方最新，插件一律各自官方源最新。
#      不打任何移植/修复补丁（PON SerDes/CMCC校准/静态eeprom/WOE关闭/
#      strncpy/KERNEL_SIZE/DHCP注入 全部不做，官方源码已修复，群里裸编即用）。
# 本脚本只做两件事：
#   A) 用官方源安装用户点名插件
#   B) 写入用户指定的出厂默认值（IP/SSID/密码/国家码/信道/名牌/语言代码）
# 用法：g7615v1-plugins-clean.sh <ZWRT源码目录>
# ============================================================
set -euo pipefail
OWRT_ROOT="${1:?usage: g7615v1-plugins-clean.sh <zwrt-root>}"
cd "$OWRT_ROOT"

echo "########## A. 官方源安装插件 ##########"

# --- A1) honk (kenzok8 官方 feed) ---
echo "=== honk (kenzok8 官方) ==="
grep -q '^src-git honk ' feeds.conf || echo "src-git honk https://github.com/kenzok8/openwrt-honk.git" >> feeds.conf
./scripts/feeds update honk
./scripts/feeds install -p honk honk luci-app-honk 2>/dev/null || ./scripts/feeds install luci-app-honk
echo "OK: honk feed"

# --- A2) OAF (destan19 官方) + 编译兼容修正(仅让 GCC14 编过，不改 ZWRT) ---
echo "=== OAF (destan19 官方) ==="
OAF_DIR="package/OpenAppFilter"
rm -rf "$OAF_DIR"
git clone --depth=1 --single-branch --branch master https://github.com/destan19/OpenAppFilter.git "$OAF_DIR"
echo "OAF commit: $(git -C "$OAF_DIR" rev-parse --short HEAD)"
# GCC14: 内核模块补 <linux/string.h>；用户态 -Werror 降级；6.12+ NF_IP6_PRI 枚举
for src in oaf/src/fwx_main.c; do
  [ -f "$OAF_DIR/$src" ] || continue
  grep -q '#include <linux/string.h>' "$OAF_DIR/$src" || \
    sed -i '0,/^#include /{/^#include /i #include <linux/string.h>
}' "$OAF_DIR/$src"
done
[ -f "$OAF_DIR/oaf/Makefile" ] && sed -i 's/^KCFLAGS := /KCFLAGS := -Wno-error=implicit-function-declaration \\\n           /' "$OAF_DIR/oaf/Makefile" || :
[ -f "$OAF_DIR/open-app-filter/Makefile" ] && sed -i 's/-Werror=implicit-function-declaration/-Wno-error=implicit-function-declaration/g' "$OAF_DIR/open-app-filter/Makefile" || :
for src in oaf/src/fwx_client.c oaf/src/fwx_main.c; do
  [ -f "$OAF_DIR/$src" ] || continue
  sed -i 's/NF_IP_PRI_FIRST/NF_IP6_PRI_FIRST/g; s/NF_IP_PRI_LAST/NF_IP6_PRI_LAST/g; s/NF_IP_PRI_CONNTRACK/NF_IP6_PRI_CONNTRACK/g' "$OAF_DIR/$src"
done
echo "OK: OAF"

# --- A3) MaoFan 主题 (huladabang 官方) ---
echo "=== MaoFan (huladabang 官方) ==="
MF_TMP="./package/_maofan-official"
rm -rf "$MF_TMP"
git clone --depth 1 https://github.com/huladabang/luci-theme-maofan.git "$MF_TMP"
mkdir -p package/maofan
for pkg in maofan-data maofan-stun luci-app-maofan luci-theme-maofan; do
  [ -d "$MF_TMP/packages/$pkg" ] || { echo "ERROR: MaoFan 缺包 $pkg"; exit 1; }
  rm -rf "package/maofan/$pkg"
  cp -af "$MF_TMP/packages/$pkg" "package/maofan/$pkg"
done
rm -rf "$MF_TMP"
echo "OK: MaoFan 包"

# --- A4) iStoreOS 几件套 (istoreos 官方) ---
echo "=== iStoreOS (istoreos 官方) ==="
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
copy_istore_pkg "$ISTORE_HUB/apps/istorex/luci-app-istorex" luci-app-istorex
copy_istore_pkg "$ISTORE_LUCI/luci/luci-app-store"      luci-app-store
copy_istore_pkg "$ISTORE_LUCI/luci/taskd"               taskd
copy_istore_pkg "$ISTORE_LUCI/luci/luci-lib-taskd"      luci-lib-taskd
copy_istore_pkg "$ISTORE_LUCI/luci/luci-lib-xterm"      luci-lib-xterm
QS_MK="$ISTORE_HUB/apps/quickstart/quickstart/Makefile"
grep -q 'PKG_SOURCE_URL:=https://github.com/istoreos/quickstart/releases/download/' "$QS_MK" || { echo "ERROR: quickstart 非官方源"; exit 1; }
copy_istore_pkg "$ISTORE_HUB/apps/quickstart/quickstart"          quickstart
copy_istore_pkg "$ISTORE_HUB/apps/quickstart/luci-app-quickstart" luci-app-quickstart
rm -rf "$ISTORE_HUB" "$ISTORE_LUCI"
echo "OK: iStoreOS 几件套"

# --- A5) Argon 主题 (jerrykuku 官方) + 选中项白字 ---
echo "=== Argon (jerrykuku 官方) ==="
rm -f package/feeds/luci/luci-theme-argon
rm -rf package/luci-theme-argon
git clone --depth 1 https://github.com/jerrykuku/luci-theme-argon.git package/luci-theme-argon
ARGON_CSS="package/luci-theme-argon/htdocs/luci-static/argon/css/base.css"
if [ -f "$ARGON_CSS" ] && ! grep -q "Argon selected white text" "$ARGON_CSS"; then
  cat >> "$ARGON_CSS" <<'EOF'

/* Argon selected white text (fix black-on-primary bug) */
:root { --light-on-primary: #ffffff !important; --accent-text: #ffffff !important; }
.main-left .nav > li > :is(a, button):first-child.active,
.main-left .nav > li > :is(a, button):first-child.active::after,
.main-left .nav > li > :is(a, button):first-child.active .menu-icon,
.main-left .nav > li > :is(a, button):first-child:hover,
.main-left .nav > li > :is(a, button):first-child:hover::after,
.main-left .nav > li > :is(a, button):first-child:hover .menu-icon { color: #ffffff !important; }
EOF
fi
echo "OK: Argon"

echo "########## B. 出厂默认值 ##########"

# --- B1) 系统 hostname = G7615V1 (Argon 左上角读它) ---
CFG_GEN=$(find package/base-files -name config_generate -type f 2>/dev/null | head -1)
[ -n "$CFG_GEN" ] || { echo "ERROR: 未找到 config_generate"; exit 1; }
sed -i -E "s/\.hostname='[^']*'/.hostname='G7615V1'/" "$CFG_GEN"
grep -q "\.hostname='G7615V1'" "$CFG_GEN" || { echo "ERROR: hostname 设置失败"; exit 1; }
echo "OK: hostname=G7615V1"

# --- B2) 猫饭左上角名牌 = MaoWrt (作者官方 UCI brand_title) ---
MF_CFG=$(find package/maofan/maofan-data -path '*/etc/config/maofan' -type f 2>/dev/null | head -1)
[ -n "$MF_CFG" ] || { echo "ERROR: 未找到猫饭 maofan 配置"; exit 1; }
python3 - "$MF_CFG" <<'PYEOF'
import sys,re
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
# 作者默认 option brand_title ''（空）；已是别的值则直接改成 MaoWrt
s2=re.sub(r"(option brand_title\s+')[^']*(')", r"\1MaoWrt\2", s, count=1)
if s2==s:
    print("ERROR: brand_title 字段未命中，上游结构变了"); sys.exit(1)
open(p,'w',encoding='utf-8').write(s2)
if "option brand_title 'MaoWrt'" not in s2:
    print("ERROR: brand_title 复核失败"); sys.exit(1)
print("OK: 猫饭名牌 = MaoWrt")
PYEOF

# --- B3) 默认主题 = 猫饭 ---
find feeds/luci/collections -type f -name Makefile \
  -exec sed -i 's/luci-theme-design/luci-theme-maofan/g; s/luci-theme-bootstrap/luci-theme-maofan/g' {} + 2>/dev/null || :
sed -i "s#/luci-static/bootstrap#/luci-static/maofan#g; s#/luci-static/design#/luci-static/maofan#g" "$CFG_GEN" 2>/dev/null || :
echo "OK: 默认主题 = 猫饭"

# --- B4) 国家码 US + 信道 1/36 (官方 hotplug seed) ---
SEED=$(find target/linux/zte -name '09-zte-mt76-mac' -type f 2>/dev/null | head -1)
if [ -n "$SEED" ]; then
  sed -i 's/wireless\.$sec\.country=CN/wireless.$sec.country=US/g' "$SEED"
  sed -i 's/if \[ -z "\$country" \] || \[ "\$country" = "00" \]; then/if [ "$country" != "US" ]; then/g' "$SEED"
  grep -q 'wireless\.$sec\.country=US' "$SEED" && echo "OK: 国家码 US" || { echo "ERROR: 国家码设置失败"; exit 1; }
  # 信道: 参考用户 75.1 实机文件 2.4G=1 / 5G=36
  sed -i 's/wireless\.$sec\.channel=6/wireless.$sec.channel=1/g' "$SEED"
  sed -i 's/wireless\.$sec\.channel=44/wireless.$sec.channel=36/g' "$SEED"
  echo "OK: 信道 2.4G=1 / 5G=36 (按官方 seed 结构)"
else
  echo "WARN: 未找到 09-zte-mt76-mac，国家码/信道走官方默认"
fi

# --- B5) SSID / 加密 / 密码 (官方 wifi 生成模板) ---
WIFI_UC=$(find package/network/config -name mac80211.uc -type f 2>/dev/null | head -1)
[ -n "$WIFI_UC" ] || { echo "ERROR: 未找到 mac80211.uc"; exit 1; }
python3 - "$WIFI_UC" <<'PYEOF'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
rules=[
 ("SSID", 'let default_ssid = `ZWRT-${uc(band_name)}`;',
         "let default_ssid = band_name === '2g' ? 'G7615V1-2.4G' : 'G7615V1-5G';"),
 ("加密", "encryption = 'none';", "encryption = 'psk2+ccmp';"),
 ("密码", 'set ${si}.key=\'${defaults?.key || ""}\'',
         'set ${si}.key=\'${defaults?.key || "buzhidao625896"}\''),
]
for name,old,new in rules:
    if old not in s:
        print(f"ERROR: {name} 模板未命中，上游结构变了"); sys.exit(1)
    s=s.replace(old,new,1)
open(p,'w',encoding='utf-8').write(s)
for t in ["'G7615V1-2.4G'","'G7615V1-5G'","'psk2+ccmp'","buzhidao625896"]:
    if t not in s: print(f"ERROR: 复核缺 {t}"); sys.exit(1)
print("OK: SSID/加密/密码 固化")
PYEOF

# --- B6) LAN 出厂 IP = 192.168.75.1 (官方 zte 网络脚本) ---
ONU_NET=$(find package/zte -name '99-zte-onu-network' -type f 2>/dev/null | head -1)
if [ -n "$ONU_NET" ]; then
  sed -i 's/network\.lan\.ipaddr=192\.168\.1\.1/network.lan.ipaddr=192.168.75.1/g' "$ONU_NET"
  grep -q 'network.lan.ipaddr=192.168.75.1' "$ONU_NET" && echo "OK: LAN IP=192.168.75.1" || echo "WARN: LAN IP 已非 192.168.1.1 结构，检查官方默认"
else
  echo "WARN: 未找到 99-zte-onu-network，LAN IP 走官方默认"
fi

# --- B7) 修正 LuCI 语言代码 zh_cn -> zh-cn ---
# ZWRT 出厂脚本 98-sr1010-defaults 写死 luci.main.lang='zh_cn'(下划线,老版代码)，
# 但新版 JS LuCI 的语言代码与所有 *.lmo 均为 zh-cn(连字符)，翻译端点按 *.${lang}.lmo
# 匹配不到 -> 返回空字典 -> HONK 等所有走 _() 的页面显示英文原文(中英混杂)。
# 这里把所有 uci-defaults 里的 zh_cn 出厂种子改成 zh-cn，出厂即全中文。
LANG_FIXED=0
for f in $(find target/linux package/base-files -path '*/uci-defaults/*' -type f 2>/dev/null); do
  if grep -q "luci\.main\.lang='zh_cn'" "$f" 2>/dev/null; then
    sed -i "s/luci\.main\.lang='zh_cn'/luci.main.lang='zh-cn'/g" "$f"
    grep -q "luci\.main\.lang='zh-cn'" "$f" && LANG_FIXED=$((LANG_FIXED+1)) && echo "  修正: $f"
  fi
done
[ "$LANG_FIXED" -ge 1 ] \
  && echo "OK: LuCI 语言代码 zh_cn->zh-cn (修正 $LANG_FIXED 处出厂脚本，出厂全中文)" \
  || echo "WARN: 未找到 zh_cn 语言种子，官方可能已修，跳过"

echo "=== G7615V1 FULL: 插件与出厂配置完成（零移植补丁）==="
