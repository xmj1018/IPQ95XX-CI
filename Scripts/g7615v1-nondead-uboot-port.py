#!/usr/bin/env python3
"""G7615V1 不死 U-Boot 运行时适配 —— 注入到 czghzh/openwrt@25b6adf65a 源码树。

配合 g7615v1-board-port.sh 的分区表改造（kernel=裸FIT + ubi），本脚本把
"开机即有无线 / 有 SSH / LED 正常 / 网页升级也能刷"所需的运行时修复前移到源码
阶段，使 CI 直接编出的固件等于验证过的 PERFECT-v3 行为，无需事后魔改。

注入项（全部来自已验证的 PERFECT-v3 修复）：
  1) 4096B MT7916 eeprom 落到 target/.../lib/firmware/mediatek/
     （与 files/lib/firmware/mediatek/ 的同名文件一致，双保险）
  2) platform.sh: 整体替换为防变砖升级逻辑（kernel/ubi 布局）
     - 借鉴 ZWRT commit 88af74b：校验->解出FIT->重建UBI->写rootfs->恢复配置->最后写kernel
     - 避免标准 nand_upgrade_tar 先擦 kernel 导致 UBI 重建失败时变砖(无限重启)
  3) 11-mt76-caldata: 给 board_name case 增加 zte,g7615 分支，从内嵌 eeprom
     恢复并在 probe 前校验，避免空 wlan 分区导致 probe -12 / 无无线菜单
  4) etc/config/wireless 预置 2.4G+5G（LuCI 无线菜单恒在）
  5) 01_leds: 给 zte,g7615 绑 LAN1-4 link 灯（PON 灯 green:wan 不动）
  6) 06_g7615_rootpw / config_generate: root 固定密码 password
     （改名避开官方 uboot-envtools 提供的 05_fw_defaults，否则 apk 安装时
       报 "trying to overwrite etc/board.d/05_fw_defaults owned by base-files" 冲突）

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

# ---------------------------------------------------------------------------
# G7615V1 sysupgrade platform.sh —— 防变砖升级逻辑
#
# 根因（已对照 czghzh/openwrt@25b6adf65a 的 nand.sh 逐行确认）：
#   nand_upgrade_tar() 在 line 343-344 先把 kernel MTD 首 eraseblock 清零
#   （invalidate），再在 line 351 调 nand_upgrade_prepare_ubi() 重建 UBI。
#   若重建 UBI 失败（如 switch_to_ramfs 后 squashfs root 的 ubiblock 仍被占用），
#   nand_do_upgrade_failed() 会带着已被擦掉头的 kernel 重启 -> no_valid_kernel
#   -> 卡 U-Boot / 无限重启。这正是用户刷 CI 包反复遇到的问题类别。
#
# 修复（借鉴 ZWRT commit 88af74b，适配我们的布局）：
#   kernel 40 MiB 裸 FIT @ 0x1700000 (mtd "kernel")
#   ubi    193 MiB UBI     @ 0x3f00000 (mtd "ubi", volumes rootfs/rootfs_data)
#   两分区不重叠，故升级顺序改为：校验/解出 FIT -> detach UBI -> 重建卷 ->
#   写 rootfs -> 恢复配置 -> 最后写 kernel。任何前序失败都保留旧 kernel 可启动。
# ---------------------------------------------------------------------------
PLATFORM_SH = r'''# SPDX-License-Identifier: GPL-2.0-only
# G7615V1 (ZX279132) sysupgrade for non-dead U-Boot kernel+ubi layout.
#   kernel = 40 MiB raw FIT @ 0x1700000 (mtd "kernel")
#   ubi    = 193 MiB UBI    @ 0x3f00000 (mtd "ubi", rootfs/rootfs_data volumes)
# Rebuild UBI first and write the FIT kernel LAST, so a failed UBI rebuild
# never leaves a zeroed kernel header (no_valid_kernel -> recovery loop).

RAMFS_COPY_BIN='nandwrite flash_erase mtd ubiattach ubidetach ubiformat ubimkvol ubirmvol ubiupdatevol ubiblock hexdump'

REQUIRE_IMAGE_METADATA=1

CI_UBIPART="ubi"
CI_KERNPART="kernel"
CI_ROOTPART="rootfs"

ZTE_G7615_KERNEL_SIZE=41943040
ZTE_G7615_UBI_SIZE=202375168

zte_g7615_board_dir() {
	local img="$1" cmd
	cmd="$(identify_if_gzip "$img")cat"
	$cmd < "$img" | tar tf - 2>/dev/null | grep -m 1 '^sysupgrade-.*/$' | sed 's:/$::'
}

zte_g7615_check_image() {
	local img="$1" cmd board_dir kmtd umtd ksz klen rlen rtype

	kmtd="$(find_mtd_index kernel)"
	umtd="$(find_mtd_index ubi)"
	[ -n "$kmtd" ] && [ -n "$umtd" ] || {
		v "G7615 kernel/ubi MTD partitions not found"
		return 1
	}
	ksz="$(cat "/sys/class/mtd/mtd${kmtd}/size" 2>/dev/null)"
	[ "$ksz" = "$ZTE_G7615_KERNEL_SIZE" ] || {
		v "G7615 unexpected kernel partition size (${ksz:-none}); wrong image/device?"
		return 1
	}

	cmd="$(identify_if_gzip "$img")cat"
	nand_verify_tar_file "$img" "$cmd" || return 1

	board_dir="$(zte_g7615_board_dir "$img")"
	[ -n "$board_dir" ] || {
		v "G7615 sysupgrade tar is missing the board directory"
		return 1
	}

	klen="$( ($cmd < "$img" | tar xOf - "$board_dir/kernel" | wc -c) 2>/dev/null )"
	[ -n "$klen" ] && [ "$klen" -gt 0 ] && [ "$klen" -le "$ksz" ] || {
		v "G7615 FIT kernel is missing or too large ($klen / $ksz)"
		return 1
	}

	rlen="$( ($cmd < "$img" | tar xOf - "$board_dir/root" | wc -c) 2>/dev/null )"
	rtype="$(identify_tar "$img" "$cmd" "$board_dir/root")"
	[ -n "$rlen" ] && [ "$rlen" -gt 0 ] && [ "$rlen" -lt "$ZTE_G7615_UBI_SIZE" ] &&
		[ "$rtype" = "squashfs" ] || {
		v "G7615 sysupgrade tar has missing or invalid root (type=${rtype:-none} size=${rlen:-none})"
		return 1
	}
	return 0
}

zte_g7615_do_upgrade() {
	local img="$1" cmd board_dir ktmp="/tmp/g7615-kernel.itb"
	local kmtd umtd klen rlen ubidev rootvol

	cmd="$(identify_if_gzip "$img")cat"
	nand_verify_tar_file "$img" "$cmd" || {
		v "G7615 sysupgrade tar integrity check failed; flash untouched"
		return 1
	}
	board_dir="$(zte_g7615_board_dir "$img")"
	[ -n "$board_dir" ] || {
		v "G7615 sysupgrade tar is missing the board directory; flash untouched"
		return 1
	}

	kmtd="$(find_mtd_index kernel)"
	umtd="$(find_mtd_index ubi)"
	[ -n "$kmtd" ] && [ -n "$umtd" ] &&
		[ -c "/dev/mtd${kmtd}" ] && [ -c "/dev/mtd${umtd}" ] || {
		v "G7615 kernel/ubi MTD devices not found; flash untouched"
		return 1
	}

	# Stage 0: extract FIT to a regular file first - a broken tar pipe must
	# never turn into a half-written kernel partition.
	rm -f "$ktmp"
	if ! $cmd < "$img" | tar xOf - "$board_dir/kernel" > "$ktmp" || [ ! -s "$ktmp" ]; then
		rm -f "$ktmp"
		v "G7615 failed to extract FIT kernel; flash untouched"
		return 1
	fi
	klen="$(wc -c < "$ktmp")"
	[ "$klen" -gt 0 ] && [ "$klen" -le "$ZTE_G7615_KERNEL_SIZE" ] || {
		rm -f "$ktmp"
		v "G7615 FIT kernel size out of range ($klen); flash untouched"
		return 1
	}
	rlen="$( ($cmd < "$img" | tar xOf - "$board_dir/root" | wc -c) 2>/dev/null )"
	[ -n "$rlen" ] && [ "$rlen" -gt 0 ] && [ "$rlen" -lt "$ZTE_G7615_UBI_SIZE" ] || {
		rm -f "$ktmp"
		v "G7615 root image size out of range (${rlen:-none}); flash untouched"
		return 1
	}

	# Stage 1: release every UBI reference (incl. ubiblock that a running
	# squashfs root keeps across switch_to_ramfs), then rebuild the volumes.
	nand_detach_ubi "ubi" || v "G7615 UBI was not attached, continuing"

	v "G7615 formatting ubi (mtd${umtd})..."
	if ! ubiformat "/dev/mtd${umtd}" -y; then
		rm -f "$ktmp"; v "G7615 ubiformat failed; kernel untouched"; return 1
	fi
	if ! ubiattach -m "$umtd"; then
		rm -f "$ktmp"; v "G7615 ubiattach failed; kernel untouched"; return 1
	fi
	ubidev="$(nand_find_ubi ubi)"
	[ -n "$ubidev" ] || {
		rm -f "$ktmp"; v "G7615 cannot find attached UBI device; kernel untouched"; return 1
	}
	if ! ubimkvol "/dev/$ubidev" -N rootfs -s "$rlen" ||
	   ! ubimkvol "/dev/$ubidev" -N rootfs_data -m; then
		rm -f "$ktmp"; v "G7615 cannot create UBI volumes; kernel untouched"; return 1
	fi
	rootvol="$(nand_find_volume "$ubidev" rootfs)"
	[ -n "$rootvol" ] || {
		rm -f "$ktmp"; v "G7615 rootfs UBI volume not found; kernel untouched"; return 1
	}
	v "G7615 writing rootfs ($rlen bytes)..."
	if ! $cmd < "$img" | tar xOf - "$board_dir/root" | ubiupdatevol "/dev/$rootvol" -s "$rlen" -; then
		rm -f "$ktmp"; v "G7615 rootfs write failed; kernel untouched"; return 1
	fi
	nand_do_restore_config

	# Stage 2 (LAST, destructive): only now touch the kernel partition.
	v "G7615 writing FIT kernel to mtd${kmtd} ($klen bytes)..."
	if ! mtd write "$ktmp" kernel; then
		rm -f "$ktmp"
		v "G7615 kernel write failed; old kernel may still be bootable"
		return 1
	fi
	rm -f "$ktmp"
	sync
	v "G7615 sysupgrade successful"
	return 0
}

platform_check_image() {
	[ "$#" -gt 1 ] && return 1
	local board="$(board_name)"
	case "$board" in
		zte,g7615|zte,g7615-cmcc|zte,g7615-cu|zte,g7615-ct)
			zte_g7615_check_image "$1"
			;;
		*)
			return 0
			;;
	esac
}

platform_do_upgrade() {
	local board="$(board_name)"
	case "$board" in
		zte,g7615|zte,g7615-cmcc|zte,g7615-cu|zte,g7615-ct)
			zte_g7615_do_upgrade "$1"
			;;
		zte,f7610m0|\
		zte,f7610u)
			nand_do_upgrade "$1"
			;;
		*)
			nand_do_upgrade "$1"
			;;
	esac
}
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

    # 2) platform.sh：整体替换为防变砖升级逻辑（kernel/ubi 布局 + 最后写 kernel）
    #    整文件覆盖，避免字符串 replace 误伤（旧版曾把 CI_ROOTPART 误改成 ubi，
    #    但它是 UBI volume 名应保留 rootfs —— v3 从未改它）。
    modify(root / "target/linux/zx279131/base-files/lib/upgrade/platform.sh",
           lambda s: PLATFORM_SH, "platform.sh 防变砖(kernel/ubi + kernel last)")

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
    # 注意：不能叫 05_fw_defaults —— 官方 uboot-envtools(feeds/base) 也提供同名文件
    # （install -m0644 uboot-envtools/files/fw_defaults .../etc/board.d/05_fw_defaults），
    # apk 装包时报 "trying to overwrite ... owned by base-files" 导致 package/install 失败。
    # 用 06_ 前缀：board.d 按文件名字典序执行，紧跟官方 05 之后，root 密码照常写入。
    fwd = root / "target/linux/zx279131/base-files/etc/board.d/06_g7615_rootpw"
    if not fwd.exists() or "G7615V1 ROOT PASSWD" not in fwd.read_text(encoding="utf-8", errors="replace"):
        w(fwd, fw_defaults(""))
        print(f"  + root 密码(board.d credentials): {fwd}")
    else:
        print("  = root 密码已配置")
    # 清理旧注入残留：若源码树里还留着旧的 05_fw_defaults（我们此前写入、撞官方包），删掉
    old_fwd = root / "target/linux/zx279131/base-files/etc/board.d/05_fw_defaults"
    if old_fwd.exists() and "G7615V1 ROOT PASSWD" in old_fwd.read_text(encoding="utf-8", errors="replace"):
        old_fwd.unlink()
        print(f"  - 删除旧冲突文件: {old_fwd}")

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
