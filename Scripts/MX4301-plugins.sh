#!/usr/bin/env bash
# ============================================================
# MX4301 (Linksys HomeWRK) 专属插件 —— 2027-01-02
#   上游源码：VIKINGYFY/immortalwrt (owrt 分支，clone 时取最新)
#
#   ★框架 Scripts/PRIVATE.sh（由 Packages.sh 末尾 source，先于本脚本执行）
#     已经提供，本脚本绝不重复做：
#       - honk / luci-app-honk / doona / v2ray-geodata（kenzok8 官方源 pkg 模式）
#       - OAF 本体克隆（destan19 官方 master）
#       - iStoreOS 全套（istoreos 官方仓精确拷贝 + quickstart 0.18.0 硬校验）
#       - user-files overlay + Argon 三项固化（白字 / #6A89CC / 0.3）
#       - homeproxy-hiddify（luci-app-re-homeproxy）
#   ★本脚本只做框架没做的事：
#     1) OAF 编译修复四件套（GCC14 头文件 / 内核 6.12+ 枚举 / strncpy / -Werror）
#        —— PRIVATE.sh 只克隆不打补丁，本源码 GCC14 + 内核 6.18 下 OAF 不修必炸
#     2) MaoFan 猫饭主题 4 包（huladabang 官方源；默认主题由 WRT_THEME=maofan 切换）
#        + 左上角品牌名预置为 HomeWrk（否则猫饭显示 version.distname=ImmortalWrt）
#     3) 无线默认国家码 US 硬校验（本源码 mac80211.uc 内置默认即 US）
#        + 5GHz 频宽直接锁 HE80（IPQ8174/ath11k 硬件不支持 160MHz，
#          配置里绝不写 HE160/80+80，固定非 DFS 信道确保 5.2G/5.8G 可发射）
#     4) Argon 三项固化幂等复查
#     5) HomeWRK 机型专属清理：兜底删除 SBE1V1K 风扇/RGB 全套，
#        预置 router-tool.defaults（SSID=HomeWrk / key=buzhidao625896），
#        并保护编译入口 WRT_WORD 不被公共 user-files 的 12345678 覆盖
#   用法：MX4301-plugins.sh <immortalwrt源码目录>
# ============================================================
set -euo pipefail

OWRT_ROOT="${1:?usage: MX4301-plugins.sh <owrt-root>}"
cd "$OWRT_ROOT"

# ------------------------------------------------------------
# 1) OAF（destan19 官方源 + 编译修复全套，沿用 G7615V1-FULL 已验证做法）
#    PRIVATE.sh 已把官方源克隆到 package/OpenAppFilter，这里重克隆一份
#    并打编译补丁（补丁是本机型的真正增量）。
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
echo "OK: OAF 编译补丁就位（fix1~4）"

# ------------------------------------------------------------
# 2) MaoFan 猫饭主题（huladabang 官方源，4 包，最新 main）
#    默认主题（2027-01-02 用户指定，默认切换由 WRT_THEME=maofan + Settings.sh 完成），
#    并把左上角品牌名预置为 HomeWrk（用户 2027-01-02 指定）。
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
  && echo "OK: MaoFan 4 包就位（默认主题）" \
  || { echo "ERROR: MaoFan Makefile 异常"; exit 1; }
rm -rf "$MF_TMP"

# 左上角品牌名：猫饭 header.ut / sysauth.ut 读 uci.get('maofan','main','brand_title')，
# 为空则回退 version.distname（即 ImmortalWrt）。改包内默认配置 + uci-defaults 兜底
# （只在值不是 HomeWrk 时才写，避免每次开机写 flash）。
MF_CFG="package/maofan/maofan-data/root/etc/config/maofan"
[ -f "$MF_CFG" ] || { echo "ERROR: 找不到 $MF_CFG"; exit 1; }
grep -q "^config main 'main'" "$MF_CFG" || { echo "ERROR: 猫饭主配置段异常"; exit 1; }
sed -i "s/option brand_title '[^']*'/option brand_title 'HomeWrk'/" "$MF_CFG"
grep -q "option brand_title 'HomeWrk'" "$MF_CFG" \
  || { echo "ERROR: 猫饭品牌名写入失败"; exit 1; }
mkdir -p ./files/etc/uci-defaults
cat > ./files/etc/uci-defaults/90-maofan-brand <<'MAOFAN_BRAND_EOF'
#!/bin/sh
# HomeWRK: 猫饭主题左上角品牌名（与 WRT_NAME 一致，默认是 ImmortalWrt）
[ "$(uci -q get maofan.main.brand_title 2>/dev/null)" = "HomeWrk" ] && exit 0
uci -q get maofan.main >/dev/null 2>&1 || {
  uci add maofan main >/dev/null 2>&1
  uci rename maofan.@main[-1]=main >/dev/null 2>&1
}
uci set maofan.main.brand_title='HomeWrk'
uci commit maofan 2>/dev/null || true
rm -f /tmp/luci-indexcache* /tmp/luci-modulecache/* 2>/dev/null || :
exit 0
MAOFAN_BRAND_EOF
chmod 755 ./files/etc/uci-defaults/90-maofan-brand
echo "OK: 猫饭左上角品牌名 = HomeWrk（包内默认 + uci-defaults 兜底）"

# ------------------------------------------------------------
# 3) 无线国家码 US 硬校验：本源码 mac80211.uc 内置默认即 US
#    （configured_country || 'US'），上游若改动默认值则编译失败可见。
# ------------------------------------------------------------
MAC_UC="./package/network/config/wifi-scripts/files/lib/wifi/mac80211.uc"
[ -f "$MAC_UC" ] || { echo "ERROR: 找不到 mac80211.uc ($MAC_UC)"; exit 1; }
grep -q "uc(configured_country || 'US')" "$MAC_UC" \
  || { echo "ERROR: mac80211.uc 默认国家码不是 US，请人工核对国家码机制"; exit 1; }
echo "OK: 无线默认国家码 US（源码内置，已硬校验）"

# ------------------------------------------------------------
# 3b) HomeWRK 4301 5GHz 频宽直接锁 80MHz（用户 2027-01-02 指定）
#   IPQ8174/ath11k 硬件不支持 160MHz，配置文件里绝不写 HE160/80+80。
#   mac80211.uc 的 ap_defaults 分支会用 maximum_channel_plan() 生成 HE160
#   并置 channel='auto'（还会触发 DFS-CAC 导致 AP-DISABLED），因此在该分支
#   直接把 5G 锁成 HE80 + 非 DFS 信道（5.2G=36 / 5.8G=149），不再先写 160
#   再事后替换。非 ap_defaults 分支前段已把 width 限到 80，同样只出 HE80。
# ------------------------------------------------------------
echo "=== MX4301: 5GHz 频宽直接锁 80MHz（不生成 160）==="
python3 - "$MAC_UC" <<'PYEOF'
import sys
p = sys.argv[1]
t = open(p, encoding='utf-8').read()
marker = '// HomeWRK 5GHz max 80MHz'
if marker not in t:
    old = '\t\t\t\t\thtmode = plan?.htmode ?? htmode;\n'
    assert old in t, 'mac80211.uc 未找到 htmode = plan?.htmode 赋值行，需人工核对'
    new = old + (
        '\t\t\t\t\t' + marker + ': IPQ8174/ath11k 5G does not support 160MHz; lock HE80 directly\n'
        '\t\t\t\t\tif (band_name == "5G") {\n'
        '\t\t\t\t\t\thtmode = "HE80";\n'
        '\t\t\t\t\t\tchannel = (rband.default_channel ?? band.default_channel ?? 36) >= 100 ? "149" : "36";\n'
        '\t\t\t\t\t}\n'
    )
    t = t.replace(old, new, 1)
    old_ch = "\t\t\t\t\telse channels = join(' ', plan.channels);\n"
    assert old_ch in t, 'mac80211.uc 未找到 channels 赋值行，需人工核对'
    t = t.replace(old_ch, '\t\t\t\t\telse if (band_name != "5G") channels = join(\' \', plan.channels);\n', 1)
    open(p, 'w', encoding='utf-8', newline='').write(t)
    print('OK: mac80211.uc 5G 直接锁 HE80 + 非 DFS 信道，已注入')
else:
    print('OK: mac80211.uc 5G 频宽补丁已存在')
PYEOF
grep -q "HomeWRK 5GHz max 80MHz" "$MAC_UC" \
  && grep -q 'htmode = "HE80"' "$MAC_UC" \
  || { echo "ERROR: 5G 频宽补丁失败"; exit 1; }
# 开机兜底：无论首次生成还是保留配置升级，5g 的 htmode/auto_htmode 一律 HE80，
# 5.2G 固定非 DFS 信道 36，5.8G 固定 149，杜绝配置里再出现 160。
mkdir -p ./files/etc/uci-defaults
cat > ./files/etc/uci-defaults/92-homewrk-wifi80 <<'WIFI80_EOF'
#!/bin/sh
# HomeWrk 4301: IPQ8174/ath11k 5G 不支持 160MHz，5.2G/5.8G 一律锁 HE80
# 实测：channel=auto 会走 maximum_channel_plan 的 HE160 并触发 DFS-CAC 失败，
# 导致 5.2G AP-DISABLED；必须固定非 DFS 信道 36（5.2G）/ 149（5.8G）。
changed=0
for s in $(uci -q show wireless 2>/dev/null | sed -n 's/^\(wireless\.[^.]*\)\.band=.*/\1/p'); do
  [ "$(uci -q get "${s}.band")" = "5g" ] || continue
  for opt in htmode auto_htmode; do
    [ "$(uci -q get "${s}.${opt}" 2>/dev/null)" = "HE80" ] || { uci set "${s}.${opt}=HE80"; changed=1; }
  done
done
if [ -n "$(uci -q get wireless.radio0.band 2>/dev/null)" ] && \
   [ "$(uci -q get wireless.radio0.band)" = "5g" ]; then
  [ "$(uci -q get wireless.radio0.channel)" = "36" ] || { uci set wireless.radio0.channel='36'; changed=1; }
fi
if [ -n "$(uci -q get wireless.radio2.band 2>/dev/null)" ] && \
   [ "$(uci -q get wireless.radio2.band)" = "5g" ]; then
  [ "$(uci -q get wireless.radio2.channel)" = "149" ] || { uci set wireless.radio2.channel='149'; changed=1; }
fi
[ "$changed" = "1" ] && uci commit wireless 2>/dev/null || true
exit 0
WIFI80_EOF
chmod 755 ./files/etc/uci-defaults/92-homewrk-wifi80
echo "OK: 5G 频宽 HE80 开机兜底已就位（5.2G ch36 / 5.8G ch149，配置不写 160）"

# ------------------------------------------------------------
# 4) Argon 三项固化兜底（PRIVATE.sh 已做，此处幂等复查；仅当
#    user-files overlay 未执行时才由本节兜底克隆）。三项：
#    1) 一级菜单选中项白字  2) 主色 #6A89CC  3) 登录面板透明度 0.3
# ------------------------------------------------------------
echo "=== MX4301: Argon 三项固化（幂等复查）==="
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

# ------------------------------------------------------------
# 5) HomeWRK 机型专属清理：SBE1V1K 风扇/RGB 兜底删除 + 保护无线密码
#    PRIVATE.sh 已按 WRT_NAME 白名单清理，这里再兜底一次防止顺序变动。
#    HomeWRK 无风扇、无 RGB 状态灯；VIKINGYFY owrt 源码里没有
#    package/emortal/luci-app-router-tool/root/etc/config/router-tool，
#    Settings.sh 的 sed 实际命中不到，故在此预置 /etc/config/router-tool
#    的 wireless.defaults（SSID=HomeWRK / key=buzhidao625896）；
#    公共 user-files 的 91-ssid-model-prefix 无条件把 key 重置为 12345678，
#    改为仅空值兜底，避免覆盖预置密码。
# ------------------------------------------------------------
echo "=== MX4301: 机型专属清理（无风扇/RGB，保护无线密码）==="
rm -f \
  ./files/usr/share/luci/menu.d/luci-app-sbe1v1k.json \
  ./files/usr/share/rpcd/acl.d/luci-app-sbe1v1k.json \
  ./files/www/luci-static/resources/view/sbe1v1k/fan.js \
  ./files/www/luci-static/resources/view/sbe1v1k/led.js \
  ./files/etc/init.d/fanctl ./files/etc/init.d/ledctl \
  ./files/etc/config/fan ./files/etc/config/led \
  ./files/usr/sbin/fanctl ./files/usr/sbin/ledctl \
  ./files/usr/lib/sbe1v1k/fanctl ./files/usr/lib/sbe1v1k/ledctl \
  ./files/usr/lib/sbe1v1k/init.fanctl ./files/usr/lib/sbe1v1k/init.ledctl \
  ./files/usr/lib/sbe1v1k/config.fan ./files/usr/lib/sbe1v1k/config.led \
  ./files/etc/uci-defaults/99-hwctrl-enable 2>/dev/null || :
rmdir ./files/usr/lib/sbe1v1k ./files/www/luci-static/resources/view/sbe1v1k 2>/dev/null || :
# 预置无线出厂参数：mac80211.uc 第 79-86 行要求
# /etc/config/router-tool 的 wireless.defaults 段含 ssid 与合法 key，
# 才会用它生成 SSID 前缀与密码（否则回退 hostname + 12345678）。
mkdir -p ./files/etc/config
cat > ./files/etc/config/router-tool <<'ROUTER_TOOL_EOF'
config wireless 'defaults'
	option ssid 'HomeWrk'
	option key 'buzhidao625896'
ROUTER_TOOL_EOF
echo "OK: /etc/config/router-tool 预置（SSID=HomeWrk / key=buzhidao625896）"
if [ -f ./files/etc/uci-defaults/91-ssid-model-prefix ]; then
  python3 - <<'PYEOF'
p = './files/etc/uci-defaults/91-ssid-model-prefix'
t = open(p, encoding='utf-8').read()
old = "uci set router-tool.defaults.key='12345678'"
new = "[ -z \"$(uci -q get router-tool.defaults.key 2>/dev/null)\" ] && uci set router-tool.defaults.key='12345678'"
if old in t:
    t = t.replace(old, new, 1)
    open(p, 'w', encoding='utf-8').write(t)
    print('OK: 91-ssid-model-prefix 不再覆盖编译期无线密码')
PYEOF
fi
echo "OK: HomeWRK 已清除 SBE1V1K 风扇/RGB 全套"
echo "=== MX4301: 插件脚本完成（OAF补丁 / MaoFan+HomeWrk名牌 / 国家码US校验 / Argon复查 / 清理）==="
