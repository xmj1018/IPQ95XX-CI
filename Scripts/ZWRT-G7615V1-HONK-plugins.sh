#!/usr/bin/env bash
# ============================================================
# ZWRT G7615 V1 —— 精简快速验证版 (2026-12-18)
#   只加 HONK(+BTF)，其余插件全停。目的：最快编一版验证 PON serdes_unlock 修复能否到 O5。
#   保留：DTS 校验 / apk 源 / hostname / HONK feed / strncpy 编译补丁 / 国家码 US /
#         SSID 密码 / LAN IP / PON 总开关+实机参数 / kernel 12M。
#   删除：OAF / MaoFan / iStoreOS / Argon 四个插件段。
#   用法：ZWRT-G7615V1-HONK-plugins.sh <ZWRT源码目录>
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
#    上游 master 默认是 .hostname='ZWRT'（老版本是 ImmortalWrt），必须通配替换任何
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
# 6) MaoFan 主题（huladabang 官方源，4 包 + nlbwmon）
# ------------------------------------------------------------
# 6b) iStoreOS 几件套（istoreos 官方源，首页 quickstart 官方原样）
#     用户要求"全插件、不精简"：恢复 quickstart / istorex / store 全套。
#     不预置首页卡片、不注入 appfilter 重定向（沿用作者官方原样）。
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
# 10) Argon 官方主题（jerrykuku master 3.2.0）+ 选中项黑字 bug 修复
#     与 MaoFan 并存（MaoFan 默认，Argon 可在 LuCI 切换）。左上角品牌名取
#     系统 hostname=G7615V1（Argon header.ut 直接读 ubus board hostname），
#     天然一致，无需改主题源码。
# ------------------------------------------------------------
# 11) G7615V1: 出厂 LAN IP 固定为 192.168.75.1（用户指定）
#    最小改动：把官方 99-zte-onu-network 里的 ipaddr 从 192.168.1.1
#    精确替换为 192.168.75.1，保留作者全部逻辑与 marker 保护。
#    DHCP/无线由上游 master 官方修复，不重复强制 DHCP。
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
# 12) G7615V1: PON 光模块总开关默认开 + 实机拨号成功参数固化
#     上游 #223 (78e5fc4) 把 pon.main.enabled 默认改成 0（安全默认），
#     需显式打开才能点亮激光、启动 zte-pond。同时把运营商下发、已在 CMCC
#     实机 PPPoE 拨号成功的 XG-PON 注册参数固化进 /etc/config/pon：
#       SN=SKYWA8D0B641  regid/PLOAM=A183058946  vendor=SKYW
#     （注意：不是 mtd2 里的出厂 SN ZTEGD44407D0——那是设备序列号，
#      运营商实际认证用的是下面这套，两者不同，填错就注册不上。）
#     官方 master 的 PON 光口驱动/校准/OMCI 全部沿用，无任何第三方固件代码。
echo "=== G7615V1: PON 总开关默认开 + 实机拨号参数固化 ==="
PON_CFG="package/zte/zte-pon-tools/files/pon.config"
[ -f "$PON_CFG" ] || { echo "ERROR: 未找到 $PON_CFG（上游结构变了，需人工复核）"; exit 1; }
python3 - "$PON_CFG" <<'PYEOF'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
rules = [
    ("PON总开关 0->1", "option enabled '0'", "option enabled '1'", 1),
    ("SN", "option serial_number ''", "option serial_number 'SKYWA8D0B641'", 1),
    ("regid/PLOAM", "option registration_id ''", "option registration_id 'A183058946'", 1),
    ("LOID", "option loid ''", "option loid 'A183058946'", 1),
    ("loid_password", "option loid_password ''", "option loid_password 'A183058946'", 1),
    ("vendor_id", "option vendor_id ''", "option vendor_id 'SKYW'", 1),
    ("equipment_id", "option equipment_id ''", "option equipment_id 'G7615V1'", 1),
    ("omcc_version", "option omcc_version ''", "option omcc_version '0xa2'", 1),
]
for name, old, new, want in rules:
    got = s.count(old)
    if got != want:
        print(f"ERROR: {name} 命中 {got} 次（期望 {want}），上游可能已改，拒绝继续")
        sys.exit(1)
    s = s.replace(old, new)
    print(f"  OK: {name}")
open(p, "w", encoding="utf-8").write(s)
for token in ["option enabled '1'", "option serial_number 'SKYWA8D0B641'",
              "option registration_id 'A183058946'", "option loid 'A183058946'",
              "option loid_password 'A183058946'", "option vendor_id 'SKYW'",
              "option equipment_id 'G7615V1'", "option omcc_version '0xa2'"]:
    if token not in s:
        print(f"ERROR: 复核失败，缺少 {token}")
        sys.exit(1)
print("PASS: PON 总开关默认开 + 实机拨号参数已固化（SN/regid/LOID/vendor/equipment/omcc）")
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
