#!/usr/bin/env python3
# ============================================================
# G7615V1: 把 CMCC 实机拨号成功的 GN28L95 BOSA 校准机制移植进 ZWRT 原生 PON 栈
#
# 背景（实证）：
#   - CMCC 能拨号的 zx279132-xpon.ko = czghzh/openwrt zx279131-xpon 源码（95 符号逐字对应），
#     但它绑死 czghzh 专属以太网驱动符号，无法塞进 ZWRT 7.3.8 的 kmod-zte-npu-pon。
#   - 真正让 CMCC 点亮光口的是校准资产 BOB_GN28L95_GPON_ZX279132_55.bin（内含
#     ZTE_XGPON1ASY + GN28L95），通过 I2C 0x51 写进 BOSA，TX bias 才从 0 起来。
#   - ZWRT 原生 zte-pon-calibrate 有完整的 GN28L95 bin 写入逻辑（同样 I2C 0x51），
#     但只在 mtd 的 GN25L95_datas/tagparam 分区和 /tagparam 搜索，没有
#     /lib/firmware/zte，也没有 CMCC 那个精确文件名 -> 校准永不加载 -> 卡 O3。
#
# 本脚本做两件事（都在 ZWRT 源码上，编译期执行）：
#   1) 给 find_bin_calib_file 的 gpon_cands 加 CMCC 精确文件名（Pass 1 精确命中）。
#   2) 给 mount_all_calib_sources 增加一个搜索源 /lib/firmware/zte（固件里已由
#      files/lib/firmware/zte/ 预置该 bin）。
#   3) 把 pon.config 的 omcc_version 从 0xa2 改为 CMCC 实机的 0xb0。
# 不打任何内核驱动补丁，不改 DTS，无线/网络/插件全部保留 ZWRT 官方。
# ============================================================
import sys
from pathlib import Path

root = Path(sys.argv[1])
calib = root / "package/zte/zte-pon-tools/src/pon_calibrate.c"
poncfg = root / "package/zte/zte-pon-tools/files/pon.config"

BIN_NAME = "BOB_GN28L95_GPON_ZX279132_55.bin"

# ---- 1) pon_calibrate.c: gpon_cands 精确候选名 ----
s = calib.read_text(encoding="utf-8")
old_cands = '\tstatic const char * const gpon_cands[] = {\n\t\t"bob_GN28L96_gpon.bin",'
new_cands = ('\tstatic const char * const gpon_cands[] = {\n'
             '\t\t"' + BIN_NAME + '",\n'
             '\t\t"bob_GN28L96_gpon.bin",')
if s.count(old_cands) != 1:
    print(f"ERROR: gpon_cands anchor 命中 {s.count(old_cands)} 次（期望 1），上游结构变了")
    sys.exit(1)
s = s.replace(old_cands, new_cands, 1)
print("  OK: gpon_cands 已加入 CMCC 精确文件名 " + BIN_NAME)

# ---- 2) pon_calibrate.c: 增加 /lib/firmware/zte 搜索源 ----
# 目标 anchor 是 #endif 之后、函数结尾处那个 *nmnts_out = nmnts;（全文件唯一带 #endif 前缀）
old_mount = ('#endif\n'
             '\t*nmnts_out = nmnts;\n'
             '}\n')
new_mount = ('#endif\n'
             '\t/* G7615V1: CMCC GN28L95 calibration asset in /lib/firmware/zte */\n'
             '\tif (nmnts < MAX_CALIB_MOUNTS && !zc_root_prefix()[0]) {\n'
             '\t\tstruct stat st_fw;\n'
             '\t\tif (stat("/lib/firmware/zte", &st_fw) == 0 && S_ISDIR(st_fw.st_mode)) {\n'
             '\t\t\tsnprintf(mounts[nmnts].dir, sizeof(mounts[nmnts].dir), "/lib/firmware/zte");\n'
             '\t\t\tsnprintf(mounts[nmnts].part_idx, sizeof(mounts[nmnts].part_idx), "fw");\n'
             '\t\t\tsnprintf(mounts[nmnts].part_name, sizeof(mounts[nmnts].part_name), "firmware-zte");\n'
             '\t\t\tmounts[nmnts].mounted = false;\n'
             '\t\t\tnmnts++;\n'
             '\t\t}\n'
             '\t}\n'
             '\t*nmnts_out = nmnts;\n'
             '}\n')
if s.count(old_mount) != 1:
    print(f"ERROR: mount anchor 命中 {s.count(old_mount)} 次（期望 1），上游结构变了")
    sys.exit(1)
s = s.replace(old_mount, new_mount, 1)
print("  OK: mount_all_calib_sources 已增加 /lib/firmware/zte 搜索源")

calib.write_text(s, encoding="utf-8")

# ---- 3) pon.config: OMCC 0xa2 -> 0xb0（CMCC 实机拨号成功值）----
c = poncfg.read_text(encoding="utf-8")
if "option omcc_version '0xa2'" in c:
    c = c.replace("option omcc_version '0xa2'", "option omcc_version '0xb0'", 1)
    print("  OK: omcc_version 0xa2 -> 0xb0（CMCC 实机值）")
elif "option omcc_version '0xb0'" in c:
    print("  OK: omcc_version 已是 0xb0")
else:
    print("WARN: pon.config 未找到 omcc_version 0xa2/0xb0，跳过（不影响校准移植）")

poncfg.write_text(c, encoding="utf-8")
print("PASS: CMCC GN28L95 BOSA 校准机制已移植进 ZWRT 原生 PON 栈")
