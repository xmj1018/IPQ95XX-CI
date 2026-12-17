#!/usr/bin/env python3
"""G7615V1 不死 U-Boot 运行时适配 —— 注入到 czghzh/openwrt@25b6adf65a 源码树。

配合 g7615v1-board-port.sh 的分区表改造（kernel=裸FIT + ubi），本脚本把
"开机即有无线 / 有 SSH / LED 正常 / 网页升级也能刷"所需的运行时修复前移到源码
阶段，使 CI 直接编出的固件等于验证过的 PERFECT-v3 行为，无需事后魔改。

注入项（全部来自已验证的 PERFECT-v3 修复）：
  1) 4096B MT7916 eeprom 落到 target/.../lib/firmware/mediatek/
     （与 files/lib/firmware/mediatek/ 的同名文件一致，双保险）
  2) platform.sh: CI_UBIPART="kernel2" -> "ubi"，删除 CI_SKIP_KERNEL_MTD=1
     （网页 sysupgrade 写入正确的 kernel/ubi 分区）
  3) 11-mt76-caldata: 给 board_name case 增加 zte,g7615 分支，从内嵌 eeprom
     恢复并在 probe 前校验，避免空 wlan 分区导致 probe -12 / 无无线菜单
  4) etc/config/wireless 预置 2.4G+5G（LuCI 无线菜单恒在）
  5) 01_leds: 给 zte,g7615 绑 LAN1-4 link 灯（PON 灯 green:wan 不动）
  6) 05_fw_defaults / config_generate: root 固定密码 password

用法：python3 g7615v1-nondead-uboot-port.py <wrt源码根目录>
"""
from __future__ import annotations

import hashlib
import sys
from pathlib import Path

EXPECTED_EEPROM_MD5 = "8724e3d823a2ecbfba18c1535cc16b4c"

WIRELESS_CFG = """config wifi-device 'radio0'
\toption type 'mac80211'
\toption path 'pci0000:00/0000:00:00.0/0000:01:00.0'
\toption band '2g'
\toption channel 'auto'
\toption htmode 'HE20'
\toption country 'CN'
\toption cell_density '0'
\toption disabled '0'

config wifi-iface 'default_radio0'
\toption device 'radio0'
\toption network 'lan'
\toption mode 'ap'
\toption ssid 'G7615V1-2.4G'
\toption encryption 'psk2'
\toption key 'buzhidao625896'
\toption disabled '0'

config wifi-device 'radio1'
\toption type 'mac80211'
\toption path 'pci0000:00/0000:00:00.0/0000:01:00.0'
\toption band '5g'
\toption channel 'auto'
\toption htmode 'HE80'
\toption country 'CN'
\toption cell_density '0'
\toption disabled '0'

config wifi-iface 'default_radio1'
\toption device 'radio1'
\toption network 'lan'
\toption mode 'ap'
\toption ssid 'G7615V1-5G'
\toption encryption 'psk2'
\toption key 'buzhidao625896'
\toption disabled '0'
"""

LED_FIX = """\tucidef_set_led_netdev "lan1" "LAN1" "green:lan-1" "lan1" "link"
\tucidef_set_led_netdev "lan2" "LAN2" "green:lan-2" "lan2" "link"
\tucidef_set_led_netdev "lan3" "LAN3" "green:lan-3" "lan3" "link"
\tucidef_set_led_netdev "lan4" "LAN4" "green:lan-4" "lan4" "link"
"""

CALDATA_G7615 = r'''zte,g7615)
	# G7615V1 nondead eeprom: 不死 U-Boot 无 wlan jffs2 分区；直接用内嵌的已验证 4096B eeprom。
	_ee="/lib/firmware/mediatek/mt7916_eeprom.bin"
	_src="/etc/wifi-cal/mt7916_eeprom.bin"
	mkdir -p /lib/firmware/mediatek
	if [ ! -s "$_ee" ]; then
		[ -s "$_src" ] && cp -f "$_src" "$_ee"
	fi
	if [ ! -s "$_ee" ]; then
		caldata_die "no MT7916 eeprom available"
	fi
	# 用板载 MAC 补写 eeprom 的 MAC 字段（若可读）
	lan_mac=$(zte_paramtag_read_mac 2>/dev/null)
	if [ -n "$lan_mac" ]; then
		wifi_mac=$(macaddr_add "$lan_mac" 2)
		[ -n "$wifi_mac" ] && caldata_patch_data "${wifi_mac//:/}" 0x4 "" "$_ee"
	fi
	;;
'''


def w(path: Path, content: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8")


def modify(path: Path, fn, label: str) -> None:
    if not path.exists():
        print(f"  WARN 跳过（文件不存在）: {path}")
        return
    s = path.read_text(encoding="utf-8", errors="replace")
    new = fn(s)
    if new == s:
        print(f"  = 无需改动: {label}")
        return
    w(path, new)
    print(f"  + 已改: {label}")


def main() -> None:
    if len(sys.argv) < 2:
        raise SystemExit("usage: g7615v1-nondead-uboot-port.py <wrt-root>")
    root = Path(sys.argv[1]).resolve()
    scripts = Path(__file__).resolve().parent
    print(f"=== [nondead-uboot-port] ROOT={root} ===")

    # 1) eeprom：从 builder 自带的 files/ 取（已验证 MD5），落到 target firmware 目录
    eeprom_src = scripts.parent / "files" / "lib" / "firmware" / "mediatek" / "mt7916_eeprom.bin"
    if not eeprom_src.exists():
        raise SystemExit(f"missing eeprom: {eeprom_src}")
    eeprom = eeprom_src.read_bytes()
    if len(eeprom) != 4096 or hashlib.md5(eeprom).hexdigest() != EXPECTED_EEPROM_MD5:
        raise SystemExit("eeprom md5 mismatch; refuse to inject")
    dst = root / "target/linux/zx279131/base-files/lib/firmware/mediatek/mt7916_eeprom.bin"
    dst.parent.mkdir(parents=True, exist_ok=True)
    dst.write_bytes(eeprom)
    # 同时补 /etc/wifi-cal/ 作为自愈源
    dst2 = root / "target/linux/zx279131/base-files/etc/wifi-cal/mt7916_eeprom.bin"
    dst2.parent.mkdir(parents=True, exist_ok=True)
    dst2.write_bytes(eeprom)
    print(f"  + eeprom 落位: {dst} 和 {dst2}")

    # 2) platform.sh：修 web 升级分区
    def plat(s: str) -> str:
        s = s.replace('CI_UBIPART="kernel2"', 'CI_UBIPART="ubi"')
        s = s.replace('CI_ROOTPART="rootfs"', 'CI_ROOTPART="ubi"')
        s = "\n".join(ln for ln in s.splitlines() if ln.strip() != "CI_SKIP_KERNEL_MTD=1") + "\n"
        return s
    modify(root / "target/linux/zx279131/base-files/lib/upgrade/platform.sh", plat, "platform.sh kernel/ubi")

    # 3) caldata：加 g7615 分支
    def cal(s: str) -> str:
        if "G7615V1 nondead eeprom" in s:
            return s
        marker = '[ "$FIRMWARE" = "mediatek/mt7916_eeprom.bin" ] || exit 1\n'
        anchor = 'case "$(board_name)" in\n'
        if anchor in s:
            return s.replace(anchor, anchor + CALDATA_G7615, 1)
        if marker in s:
            return s.replace(marker, marker + "\n" + CALDATA_G7615, 1)
        return s
    modify(root / "target/linux/zx279131/base-files/etc/hotplug.d/firmware/11-mt76-caldata", cal, "caldata g7615 分支")

    # 4) root 固定密码：用 OpenWrt 标准 board.d credentials 机制
    #    ucidef_set_root_password_plain -> board.json credentials ->
    #    首次开机 uci-defaults/10_migrate-shadow 写入 /etc/shadow。
    def fw_defaults(s: str) -> str:
        if "G7615V1 ROOT PASSWD" in s:
            return s
        pw = (
            "#!/bin/sh\n"
            ". /lib/functions/uci-defaults.sh\n\n"
            "board_config_update\n\n"
            "# G7615V1 ROOT PASSWD: fixed root password for SSH\n"
            "ucidef_set_root_password_plain \"password\"\n\n"
            "board_config_flush\n\nexit 0\n"
        )
        return pw
    fwd = root / "target/linux/zx279131/base-files/etc/board.d/05_fw_defaults"
    if not fwd.exists() or "G7615V1 ROOT PASSWD" not in fwd.read_text(encoding="utf-8", errors="replace"):
        w(fwd, fw_defaults(""))
        print(f"  + root 密码(board.d credentials): {fwd}")
    else:
        print("  = root 密码已配置")

    # 5) wireless 预置
    wp = root / "target/linux/zx279131/base-files/etc/config/wireless"
    if not wp.exists() or "G7615V1-2.4G" not in wp.read_text(encoding="utf-8", errors="replace"):
        w(wp, WIRELESS_CFG)
        print(f"  + wireless 预置: {wp}")
    else:
        print("  = wireless 已预置")

    # 6) 01_leds：加 g7615 LAN 灯
    def leds(s: str) -> str:
        if "G7615V1 LAN LEDs" in s:
            return s
        ins = '\t# G7615V1 LAN LEDs (link only; green:wan stays on PON)\n' + LED_FIX
        if "board_config_flush" in s:
            return s.replace("board_config_flush", ins + "\nboard_config_flush", 1)
        return s + "\n" + ins
    modify(root / "target/linux/zx279131/base-files/etc/board.d/01_leds", leds, "01_leds LAN 灯")

    print("=== [nondead-uboot-port] 完成 ===")


if __name__ == "__main__":
    main()
