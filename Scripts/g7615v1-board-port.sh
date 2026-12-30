#!/bin/bash
# G7615V1 (ZX279132) 板级适配注入器 —— 注入到 czghzh/openwrt@25b6adf65a 基座
#
# 基座自带 zx279131 target + in-tree kmod-zx279131-xpon（能拨号的官方 xpon 栈），
# 但公开仓库只有 F7610U/F7610M0 的板级文件。本脚本按 ZWRT 实机验证过的 G7615V1
# 硬件参数，用 czgh 的 dtsi 节点（&pon/&i2c0/&spifc/&pcie）写出 G7615V1 DTS，
# 并注入 device profile、网络配置、GN28L95 校准件。
#
# 用法：bash g7615v1-board-port.sh <wrt源码根目录>
set -e

ROOT="${1:-.}"
DTS_DIR="$ROOT/target/linux/zx279131/dts"
IMG_DIR="$ROOT/target/linux/zx279131/image"
BD_DIR="$ROOT/target/linux/zx279131/base-files/etc/board.d"
FW_DIR="$ROOT/target/linux/zx279131/base-files/lib/firmware/zte"
SCRIPTS_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "=== [g7615v1-board-port] ROOT=$ROOT ==="
[ -d "$DTS_DIR" ] || { echo "ERROR: 基座无 zx279131/dts，仓库选错了"; exit 1; }

# ---------- 1) G7615V1 DTS ----------
# 全部硬件参数来自 ZWRT master 的 zx279132-zte-g7615.dts（实机验证，对齐 M6.16-OPEN
# prod-single-104 分区）。GPIO 用 czgh dtsi 的 &gpio0 全局编号：ZX27913x 的 GPIO
# 是单控制器全局编号，bank.pin -> global = bank*32 + pin（gpio3.2=98, gpio1.13=45...）
# PON/BOSA 用 czgh 的 &pon + semtech BOSA 绑定（能拨号的官方栈），不是 ZWRT 私有 &pon_port。
cat > "$DTS_DIR/zx279131-zte-g7615.dts" <<'DTS'
// SPDX-License-Identifier: GPL-2.0-or-later
/*
 * ZTE ZXHN G7615 V1 (ZX279132, project-132SG) — CU/CT/CMCC 通用
 * 硬件参数移植自 ZWRT master zx279132-zte-g7615.dts（实机验证）：
 *   - SoC ZX279132 / 512MiB DDR / Syzygy M6.16 prod-single-104 分区
 *   - MT7976CN+MT7916AN (PCIe0/1, 0-CPU WOE) / RTL8221B 2.5G (lan1)
 *   - GN28L95 BOSA on i2c0, 多协议 PON
 * 适配到 czghzh/openwrt zx279131 dtsi（&pon/&i2c0/&spifc/&pcie 官方 xpon 栈）。
 */
/dts-v1/;

#include "zx279131.dtsi"
#include <dt-bindings/gpio/gpio.h>
#include <dt-bindings/input/input.h>
#include <dt-bindings/leds/common.h>

/ {
	model = "ZTE ZXHN G7615 V1";
	compatible = "zte,g7615", "zte,g7615-cmcc", "zte,g7615-cu",
		     "zte,g7615-ct", "zte,zx279132", "zte,zx279131";

	aliases {
		serial0 = &uart0;
		i2c0 = &i2c0;
		led-boot = &led_power;
		led-failsafe = &led_power;
		led-running = &led_power;
		led-upgrade = &led_power;
	};

	chosen {
		stdout-path = "serial0:115200n8";
		bootargs = "console=ttyAMA0,115200n8 earlycon=zteuart,mmio32,0x10d0d000";
	};

	memory@80000000 {
		device_type = "memory";
		reg = <0x0 0x80000000 0x0 0x20000000>;
	};

	reserved-memory {
		#address-cells = <2>;
		#size-cells = <2>;
		ranges;

		pp_pool: pp-pool@9cc00000 {
			reg = <0x0 0x9cc00000 0x0 0x01900000>;
		};

		pp_rings: pp-rings@9e500000 {
			reg = <0x0 0x9e500000 0x0 0x00300000>;
			no-map;
		};
	};

	leds {
		compatible = "gpio-leds";

		led_power: led-power {
			color = <LED_COLOR_ID_GREEN>;
			function = LED_FUNCTION_POWER;
			gpios = <&gpio0 98 GPIO_ACTIVE_LOW>;   /* gpio3.2 */
			default-state = "on";
		};

		led_pon: led-pon {
			color = <LED_COLOR_ID_GREEN>;
			function = "pon";
			gpios = <&gpio0 45 GPIO_ACTIVE_LOW>;   /* gpio1.13 */
			linux,default-trigger = "pon0-registration";
		};

		led_los: led-los {
			color = <LED_COLOR_ID_RED>;
			function = LED_FUNCTION_FAULT;
			gpios = <&gpio0 46 GPIO_ACTIVE_LOW>;   /* gpio1.14 */
			linux,default-trigger = "pon0-los";
		};

		led_net: led-net {
			color = <LED_COLOR_ID_GREEN>;
			function = "net";
			gpios = <&gpio0 39 GPIO_ACTIVE_LOW>;   /* gpio1.7 */
			linux,default-trigger = "pon0-online";
		};

		led_lan1: led-lan1 {
			color = <LED_COLOR_ID_GREEN>;
			function = "lan1";
			gpios = <&gpio0 69 GPIO_ACTIVE_LOW>;   /* gpio2.5 */
		};

		led_lan2: led-lan2 {
			color = <LED_COLOR_ID_GREEN>;
			function = "lan2";
			gpios = <&gpio0 133 GPIO_ACTIVE_LOW>;  /* gpio4.5 */
		};

		led_lan3: led-lan3 {
			color = <LED_COLOR_ID_GREEN>;
			function = "lan3";
			gpios = <&gpio0 134 GPIO_ACTIVE_LOW>;  /* gpio4.6 */
		};

		led_lan4: led-lan4 {
			color = <LED_COLOR_ID_GREEN>;
			function = "lan4";
			gpios = <&gpio0 135 GPIO_ACTIVE_LOW>;  /* gpio4.7 */
		};

		led_usb: led-usb {
			color = <LED_COLOR_ID_GREEN>;
			function = LED_FUNCTION_USB;
			gpios = <&gpio0 129 GPIO_ACTIVE_LOW>;  /* gpio4.1 */
			linux,default-trigger = "usbport";
		};

		led_wlan: led-wlan {
			color = <LED_COLOR_ID_GREEN>;
			function = LED_FUNCTION_WLAN;
			gpios = <&gpio0 79 GPIO_ACTIVE_LOW>;   /* gpio2.15 */
			linux,default-trigger = "phy0tpt";
		};

		led_wps: led-wps {
			color = <LED_COLOR_ID_GREEN>;
			function = LED_FUNCTION_WPS;
			gpios = <&gpio0 70 GPIO_ACTIVE_LOW>;   /* gpio2.6 */
		};

		led_phone: led-phone {
			color = <LED_COLOR_ID_GREEN>;
			function = "phone";
			gpios = <&gpio0 13 GPIO_ACTIVE_LOW>;   /* gpio0.13 */
		};
	};

	keys {
		compatible = "gpio-keys-polled";
		poll-interval = <20>;

		reset {
			label = "reset";
			linux,code = <KEY_RESTART>;
			gpios = <&gpio0 42 GPIO_ACTIVE_LOW>;   /* gpio1.10 */
			debounce-interval = <60>;
		};

		wps {
			label = "wps";
			linux,code = <KEY_WPS_BUTTON>;
			gpios = <&gpio0 36 GPIO_ACTIVE_LOW>;   /* gpio1.4 */
			debounce-interval = <60>;
		};

		wlan {
			label = "wlan";
			linux,code = <KEY_RFKILL>;
			gpios = <&gpio0 1 GPIO_ACTIVE_LOW>;    /* gpio0.1 */
			debounce-interval = <60>;
		};
	};
};

&uart0 {
	status = "okay";
};

&usb3 {
	status = "okay";
};

&usb2 {
	status = "okay";
};

/* GN28L95 BOSA 光前端：czgh 驱动认 semtech,gn28l96/97（同 paged-bosa 框架），
 * 校准件 BOB_GN28L95_GPON_ZX279132_55.bin 由下方 firmware 注入。
 * G7615V1: txp=gpio2.2(global 66, active-low), opsd=gpio2.1(global 65, active-low),
 *          ben=gpio2.3(global 67). */
&i2c0 {
	status = "okay";

	pon_bosa: pon-frontend@51 {
		compatible = "semtech,gn28l97", "semtech,gn28l96";
		reg = <0x51>;
		rx-los-gpios = <&gpio0 65 GPIO_ACTIVE_HIGH>;   /* opsd / gpio2.1 */
		tx-power-gpios = <&gpio0 66 GPIO_ACTIVE_LOW>;  /* txp / gpio2.2 */
		ben-gpios = <&gpio0 67 GPIO_ACTIVE_HIGH>;     /* pon_ben / gpio2.3 */
	};
};

&pon {
	pon-frontend = <&pon_bosa>;
	status = "okay";
};

&eth0 {
	memory-region = <&pp_pool>, <&pp_rings>;
	status = "okay";
};

&pcie0 {
	status = "okay";

	pcie@0,0 {
		device_type = "pci";
		#address-cells = <3>;
		#size-cells = <2>;
		ranges;
		reg = <0x0000 0 0 0 0>;

		wifi@0,0 {
			compatible = "mediatek,mt76";
			reg = <0x0000 0 0 0 0>;
		};
	};
};

&pcie1 {
	status = "okay";

	pcie@0,0 {
		device_type = "pci";
		#address-cells = <3>;
		#size-cells = <2>;
		ranges;
		reg = <0x0000 0 0 0 0>;

		wifi@0,0 {
			compatible = "mediatek,mt76";
			reg = <0x0000 0 0 0 0>;
		};
	};
};

/* 不死 U-Boot（CMCC 原厂 M6.16 prod-single）分区布局 —— 实机提取自
 * openwrt-snapshot-...-zx279132-generic-zte_g7615-cmcc 原包 FIT DTB。
 * 不死 U-Boot 固化只认 kernel(=原 kernel1, 裸 FIT) + ubi(=原 kernel2,
 * linux,ubi, rootfs/rootfs_data 两个卷合一)。之前用 prod-single-104 的
 * kernel@0xd00000 + rootfs/rootfs_data 分家布局，不死 U-Boot 刷入后内核
 * 按新表找不到 rootfs -> 无限重启。这里对齐原厂布局，CI 直接编出可刷包。
 */
&spifc {
	status = "okay";

	flash@0 {
		compatible = "spi-nand";
		reg = <0>;
		spi-max-frequency = <104000000>;
		spi-rx-bus-width = <1>;
		spi-tx-bus-width = <1>;

		partitions {
			compatible = "fixed-partitions";
			#address-cells = <1>;
			#size-cells = <1>;

			partition@0 {
				label = "u-boot";
				reg = <0x00000000 0x00300000>;
				read-only;
			};

			partition@300000 {
				label = "others";
				reg = <0x00300000 0x00200000>;
				read-only;
			};

			partition@500000 {
				label = "parameter-tags";
				reg = <0x00500000 0x00200000>;
			};

			partition@700000 {
				label = "wlan";
				reg = <0x00700000 0x00200000>;
			};

			partition@900000 {
				label = "usercfg";
				reg = <0x00900000 0x00800000>;
			};

			partition@1100000 {
				label = "middle";
				reg = <0x01100000 0x00600000>;
			};

			partition@1700000 {
				label = "kernel";
				reg = <0x01700000 0x02800000>;
			};

			partition@3f00000 {
				compatible = "linux,ubi";
				label = "ubi";
				reg = <0x03f00000 0x0c100000>;
			};
		};
	};
};
DTS
echo "  [1/4] DTS 写入 $(basename "$DTS_DIR/zx279131-zte-g7615.dts")"

# ---------- 2) 修正 dtsi 中的 CRLF 潜在问题（DTS 编译要求 LF）----------
if grep -q $'\r' "$DTS_DIR/zx279131-zte-g7615.dts"; then
  tr -d '\r' < "$DTS_DIR/zx279131-zte-g7615.dts" > "$DTS_DIR/.g7615.tmp" && mv "$DTS_DIR/.g7615.tmp" "$DTS_DIR/zx279131-zte-g7615.dts"
fi

# ---------- 3) device profile 注入 ----------
if ! grep -q 'define Device/zte_g7615' "$IMG_DIR/generic.mk"; then
cat >> "$IMG_DIR/generic.mk" <<'MK'

define Device/zte_g7615
  $(call Device/FitImage)
  DEVICE_VENDOR := ZTE
  DEVICE_MODEL := ZXHN G7615 V1
  SOC := zx279131
  DEVICE_DTS := zx279131-zte-g7615
  BLOCKSIZE := 128k
  PAGESIZE := 2048
  # 不死 U-Boot 布局：kernel=裸 FIT（写 mtd kernel），rootfs=单一 UBI（写 mtd ubi）。
  # 切勿把 kernel 塞进 UBI（不死 UB 读不到裸 FIT），故不设 kernel-in-ubi 开关。
  # sysupgrade-tar 不传参时用 $(IMAGE_KERNEL)=裸 FIT + $(IMAGE_ROOTFS)=squashfs，
  # 不死 UB 的 sysupgrade 脚本按 tar 内 kernel/root 分别写 kernel / ubi 分区。
  IMAGES := sysupgrade.bin factory.bin
  IMAGE/sysupgrade.bin := sysupgrade-tar | append-metadata
  IMAGE/factory.bin := append-ubi
  DEVICE_PACKAGES += kmod-gpio-button-hotplug $(ZX279131_USB_PACKAGES) \
	kmod-nft-bridge kmod-nf-conntrack-bridge iperf3 \
	kmod-zx279131-xpon airoha-ponctl airoha-pond luci-app-pon \
	kmod-mt7915e kmod-mt7916-firmware wpad-basic-mbedtls \
	htop
endef
TARGET_DEVICES += zte_g7615
MK
  echo "  [2/4] device zte_g7615 注入 generic.mk"
else
  echo "  [2/4] device zte_g7615 已存在，跳过"
fi

# ---------- 4) board.d 网络/LED 注入 ----------
if [ -f "$BD_DIR/02_network" ] && ! grep -q 'zte,g7615' "$BD_DIR/02_network"; then
  python3 - "$BD_DIR/02_network" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
old='case "$(board_name)" in\nzte,f7610m0|\\'
new='case "$(board_name)" in\nzte,g7615|\\'
# 在 f7610m0 分支前插入 g7615（G7615 端口：lan1=2.5G, lan2-4=1G, wan=pon0）
s=s.replace(old, 'zte,g7615)\n\tucidef_set_interfaces_lan_wan "lan1 lan2 lan3 lan4" "pon0"\n\tlan_mac=$(zte_paramtag_read_mac)\n\tif [ -n "$lan_mac" ]; then\n\t\tucidef_set_interface_macaddr "lan" "$lan_mac"\n\t\tucidef_set_interface_macaddr "wan" "$(macaddr_add "$lan_mac" 1)"\n\tfi\n\t;;\n' + old, 1)
open(p,'w',encoding='utf-8').write(s)
print("  [3/4] 02_network 注入 zte,g7615 分支")
PY
else
  echo "  [3/4] 02_network 已含 g7615 或无文件，跳过"
fi

# ---------- 5) GN28L95 BOSA 校准件注入 ----------
mkdir -p "$FW_DIR"
CALIB_SRC="$SCRIPTS_DIR/../files/lib/firmware/zte/BOB_GN28L95_GPON_ZX279132_55.bin"
if [ -f "$CALIB_SRC" ]; then
  cp -f "$CALIB_SRC" "$FW_DIR/" && echo "  [4/4] GN28L95 校准件注入 lib/firmware/zte/"
else
  echo "  [4/4] WARN: 本地未找到校准件 $CALIB_SRC，尝试从 CMCC 基座 files/ 取"
  # 基座 files/ 目录兜底
  find "$ROOT" -name 'BOB_GN28L95_GPON_ZX279132_55.bin' -exec cp -f {} "$FW_DIR/" \; 2>/dev/null || true
  [ -f "$FW_DIR/BOB_GN28L95_GPON_ZX279132_55.bin" ] && echo "      校准件已就位" || echo "      WARN: 校准件缺失（驱动会尝试从出厂分区读取）"
fi

echo "=== [g7615v1-board-port] 完成 ==="
echo "  device: zte_g7615 (target/linux/zx279131)"
echo "  DTS:    zx279131-zte-g7615.dts"
echo "  PON:    kmod-zx279131-xpon + airoha-ponctl/pond + luci-app-pon"
