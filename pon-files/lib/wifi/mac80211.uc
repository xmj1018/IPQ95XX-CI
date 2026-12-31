#!/usr/bin/env ucode
import { readfile } from "fs";
import * as uci from 'uci';
import { board_wlan } from 'wifi.utils';

const bands_order = [ "60G", "6G", "5G", "2G" ];
const htmode_order = [ "EHT", "HE", "VHT", "HT" ];

let wlan = board_wlan();
if (!wlan)
	exit(0);

function provision_country_get() {
	let provision;

	try {
		provision = import("provision");
	} catch (e) {
		return;
	}

	let ctx = provision.open();
	if (!ctx)
		return;

	ctx.init();

	return ctx.get("wireless.country");
}

let provision_country = provision_country_get();

let idx = 0;
let commit;

let config = uci.cursor().get_all("wireless") ?? {};

function radio_exists(path, macaddr, phy, radio) {
	for (let name, s in config) {
		if (s[".type"] != "wifi-device")
			continue;
		if (radio != null && int(s.radio) != radio)
			continue;
		if (s.macaddr && lc(s.macaddr) == lc(macaddr))
			return true;
		if (s.phy == phy)
			return true;
		if (!s.path || !path)
			continue;
		if (substr(s.path, -length(path)) == path)
			return true;
	}
}

for (let phy_name, phy in wlan) {
	let info = phy.info;
	if (!info || !length(info.bands))
		continue;

	let radios = length(info.radios) > 0 ? info.radios : [{ bands: info.bands }];
	for (let radio in radios) {
		while (config[`radio${idx}`])
			idx++;
		let name = "radio" + idx;

		let s = "wireless." + name;
		let si = "wireless.default_" + name;

		let band_name = filter(bands_order, (b) => radio.bands[b])[0];
		if (!band_name)
			continue;

		let band = info.bands[band_name];
		let rband = radio.bands[band_name];
		let channel = rband.default_channel ?? "auto";

		let width = band.max_width;
		if (band_name == "2G")
			width = 20;
		// ★2026-12-31 用户要求：5G 频宽固定 160MHz（MT7916 支持 2x2 HE160）
		// 原版把 >80 一律压到 80；这里 5G 保留 160，其余频段仍按 80 封顶。
		else if (band_name == "5G")
			width = (width >= 160) ? 160 : ((width > 80) ? 80 : width);
		else if (width > 80)
			width = 80;

		let htmode = filter(htmode_order, (m) => band[lc(m)])[0];
		if (htmode)
			htmode += width;
		else
			htmode = "NOHT";

		if (!phy.path)
			continue;

		let macaddr = trim(readfile(`/sys/class/ieee80211/${phy_name}/macaddress`));
		if (radio_exists(phy.path, macaddr, phy_name, radio.index))
			continue;

		let id = `phy='${phy_name}'`;
		if (match(phy_name, /^phy[0-9]/))
			id = `path='${phy.path}'`;

		band_name = lc(band_name);

		let country, encryption, defaults, num_global_macaddr;
		if (band_name == '6g') {
			country = '00';
			encryption = 'owe';
		} else {
			encryption = 'none';
		}
		if (wlan.defaults) {
			defaults = wlan.defaults.ssids?.[band_name]?.ssid ? wlan.defaults.ssids?.[band_name] : wlan.defaults.ssids?.all;
			country = wlan.defaults.country;
			num_global_macaddr = wlan.defaults.ssids?.[band_name]?.mac_count;
		}

		if (provision_country)
			country = provision_country;

		// ★2026-12-31 用户要求：国家码固定 US（覆盖 board 默认 / provision），2.4G 与 5G 都写 US；
		// 6G 规范要求 00，本机无 6G 频段，保留原逻辑。
		if (band_name != '6g')
			country = 'US';

		if (!country && band_name != '2g')
			defaults = null;

		// HG5585F 自定义无线（2026-11-29 用户定案，与真机备份完全一致）：
		//   CT -> HG5585F-2.4G / HG5585F-5G
		//   CU -> HG5585F-CU-2.4G / HG5585F-CU-5G
		//   加密 psk2+ccmp、密码 buzhidao625896、无线默认开启（disabled=0）。
		// board_name 在 preinit(/lib/preinit/02_sysinfo) 已写入 /tmp/sysinfo/board_name，
		// 内容即 compatible 第一行 fiberhome,hg5585f-ct / -cu；这里运行时读取以区分 CT/CU。
		let hg_board = 'ct';
		try {
			let bn = trim(readfile('/tmp/sysinfo/board_name') || '');
			if (index(bn, 'cu') >= 0)
				hg_board = 'cu';
		} catch (e) {
			// 读不到时按 CT 兜底（CT 是上游默认 profile）
		}
		let hg_prefix = hg_board == 'cu' ? 'HG5585F-CU' : 'HG5585F';
		let hg_ssid = `${hg_prefix}-5G`;
		let hg_enc = 'psk2+ccmp';
		let hg_key = 'buzhidao625896';
		if (band_name == '2g') {
			hg_ssid = `${hg_prefix}-2.4G`;
		} else if (band_name == '6g') {
			hg_ssid = `${hg_prefix}-6G`;
			hg_enc = 'owe';
			hg_key = '';
		}

		if (length(info.radios) > 0)
			id += `\nset ${s}.radio='${radio.index}'`;

		print(`set ${s}=wifi-device
set ${s}.type='mac80211'
set ${s}.${id}
set ${s}.band='${band_name}'
set ${s}.channel='${channel}'
set ${s}.htmode='${htmode}'
set ${s}.country='${country || ''}'
set ${s}.num_global_macaddr='${num_global_macaddr || ''}'

set ${si}=wifi-iface
set ${si}.device='${name}'
set ${si}.network='lan'
set ${si}.mode='ap'
set ${si}.ssid='${defaults?.ssid || hg_ssid}'
set ${si}.encryption='${defaults?.encryption || hg_enc}'
set ${si}.key='${defaults?.key || hg_key}'
set ${si}.disabled='0'

`);
		config[name] = {};
		commit = true;
	}
}

if (commit)
	print("commit wireless\n");
