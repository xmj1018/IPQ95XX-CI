# G7615 V1 编译进度（守护自动更新）

> 固件在本仓库 Releases 页下载（tag 前缀 g7615v1-）。

- 状态：**✅ 成功**
- 本次尝试：第 0 次（上限 12）
- 当前 run：`即将触发`
- 最近更新：2026-12-15 21:18:05

## 失败与修复历史

| 尝试 | run id | 类型 | 详情 |
|---|---|---|---|

## 固件产物

- `zwrt-zte-zx279133-zte_g7615-initramfs.itb` (54157360 bytes)
- `zwrt-zte-zx279133-zte_g7615-squashfs-sysupgrade.bin` (64307493 bytes)

下载：https://github.com/xmj1018/IPQ95XX-CI/releases

---

<details><summary>完整日志</summary>

```

"NOTICE: module '$mod' is built-in."; elif [ -e $mod ]; then mkdir -p /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-sha3/lib/modules/7.3.8 ; cp -fpR -L $mod /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-sha3/lib/modules/7.3.8/ ; else echo "ERROR: module '$mod' is missing." >&2; exit 1; fi; done;
2026-12-14T09:55:20.3722101Z for mod in /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/crypto/sha512.ko /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/lib/crypto/libsha512.ko; do if grep -q "${mod##/home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/}" "/home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/modules.builtin"; then echo "NOTICE: module '$mod' is built-in."; elif [ -e $mod ]; then mkdir -p /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-sha512/lib/modules/7.3.8 ; cp -fpR -L $mod /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-sha512/lib/modules/7.3.8/ ; else echo "ERROR: module '$mod' is missing." >&2; exit 1; fi; done;
2026-12-14T09:55:20.4388310Z for mod in /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/crypto/drbg.ko /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/crypto/jitterentropy_rng.ko /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/crypto/rng.ko; do if grep -q "${mod##/home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/}" "/home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/modules.builtin"; then echo "NOTICE: module '$mod' is built-in."; elif [ -e $mod ]; then mkdir -p /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-rng/lib/modules/7.3.8 ; cp -fpR -L $mod /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-rng/lib/modules/7.3.8/ ; else echo "ERROR: module '$mod' is missing." >&2; exit 1; fi; done;
2026-12-14T09:55:20.5157828Z for mod in /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/crypto/sha256.ko ; do if grep -q "${mod##/home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/}" "/home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/modules.builtin"; then echo "NOTICE: module '$mod' is built-in."; elif [ -e $mod ]; then mkdir -p /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-sha256/lib/modules/7.3.8 ; cp -fpR -L $mod /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-sha256/lib/modules/7.3.8/ ; else echo "ERROR: module '$mod' is missing." >&2; exit 1; fi; done;
[12-14 18:36:07] MAC80211_STRNCPY: patch valid=True (already installed by workflow)
[12-14 18:36:12] 已触发新编译 run 49266662747（原因：失败后自动重试）
[12-14 18:48:08] === V1 单步守护 ===
[12-14 18:48:11] run 49268639049 status=in_progress conclusion=None
[12-14 18:48:11] 编译进行中，本次不改动。
[12-14 18:53:00] === V1 单步守护 ===
[12-14 18:53:02] run 49268639049 status=completed conclusion=failure
[12-14 18:53:06] BUILD_FAILED category=MAC80211_STRNCPY detail=mac80211 backports strncpy 隐式声明(GCC14/Linux7.3)
[12-14 18:53:06] 关键错误日志:
2026-12-14T10:51:02.0929205Z [36;1m# plugins.sh 已改模板，这里二次确认，缺一即中止，杜绝废包。[0m
2026-12-14T10:51:02.0931038Z [36;1m    || { echo "ERROR: PON 出厂配置缺失 [$tok]，终止"; exit 1; }[0m
2026-12-14T10:51:02.0933955Z [36;1m  || { echo "ERROR: patch 未包含 strscpy 替换，拒绝编译"; exit 1; }[0m
2026-12-14T10:51:02.0936382Z [36;1m  && echo "OK: strscpy patch 已安装" || { echo "ERROR: patch 安装失败"; exit 1; }[0m
2026-12-14T10:51:24.4722623Z [36;1m  || { echo "ERROR: 真实 eeprom 未注入"; exit 1; }[0m
2026-12-14T10:51:24.4723560Z [36;1m  || { echo "ERROR: eeprom md5 不符($EE_MD5),拒绝编译"; exit 1; }[0m
2026-12-14T10:51:24.4724700Z [36;1mecho "=== 关键包校验（缺一即中止）==="[0m
2026-12-14T10:51:24.4730270Z [36;1m    echo "  MISS $p  <-- 中止"[0m
[12-14 18:53:06] MAC80211_STRNCPY: patch valid=True (already installed by workflow)
[12-14 18:53:10] 已触发新编译 run 49269627840（原因：失败后自动重试）
[12-14 19:48:55] === V1 单步守护 ===
[12-14 19:48:57] run 49269841496 status=in_progress conclusion=None
[12-14 19:48:57] 编译进行中，本次不改动。
[12-14 21:49:36] === V1 单步守护 ===
[12-14 21:49:38] run 49289764596 status=in_progress conclusion=None
[12-14 21:49:38] 编译进行中，本次不改动。
[12-15 00:10:41] 已触发新编译 run 49331290202（原因：用户明确授权开始编译（全官方master + 4插件 + US国家码））
[12-15 00:10:49] === V1 单步守护 ===
[12-15 00:10:52] run 49331290202 status=in_progress conclusion=None
[12-15 00:10:52] 编译进行中，本次不改动。
[12-15 00:15:52] === V1 单步守护 ===
[12-15 00:15:54] run 49331290202 status=in_progress conclusion=None
[12-15 00:15:54] 编译进行中，本次不改动。
[12-15 00:20:55] === V1 单步守护 ===
[12-15 00:20:58] run 49331290202 status=in_progress conclusion=None
[12-15 00:20:58] 编译进行中，本次不改动。
[12-15 00:25:58] === V1 单步守护 ===
[12-15 00:26:01] run 49331290202 status=in_progress conclusion=None
[12-15 00:26:01] 编译进行中，本次不改动。
[12-15 00:31:01] === V1 单步守护 ===
[12-15 00:31:04] run 49331290202 status=in_progress conclusion=None
[12-15 00:31:04] 编译进行中，本次不改动。
[12-15 00:36:04] === V1 单步守护 ===
[12-15 00:36:07] run 49331290202 status=in_progress conclusion=None
[12-15 00:36:07] 编译进行中，本次不改动。
[12-15 00:41:07] === V1 单步守护 ===
[12-15 00:41:09] run 49331290202 status=in_progress conclusion=None
[12-15 00:41:09] 编译进行中，本次不改动。
[12-15 00:46:09] === V1 单步守护 ===
[12-15 00:46:12] run 49331290202 status=in_progress conclusion=None
[12-15 00:46:12] 编译进行中，本次不改动。
[12-15 00:51:12] === V1 单步守护 ===
[12-15 00:51:14] run 49331290202 status=in_progress conclusion=None
[12-15 00:51:14] 编译进行中，本次不改动。
[12-15 00:56:14] === V1 单步守护 ===
[12-15 00:56:17] run 49331290202 status=in_progress conclusion=None
[12-15 00:56:17] 编译进行中，本次不改动。
[12-15 01:01:17] === V1 单步守护 ===
[12-15 01:01:20] run 49331290202 status=in_progress conclusion=None
[12-15 01:01:20] 编译进行中，本次不改动。
[12-15 01:06:20] === V1 单步守护 ===
[12-15 01:06:22] run 49331290202 status=in_progress conclusion=None
[12-15 01:06:22] 编译进行中，本次不改动。
[12-15 01:11:23] === V1 单步守护 ===
[12-15 01:11:25] run 49331290202 status=in_progress conclusion=None
[12-15 01:11:25] 编译进行中，本次不改动。
[12-15 01:16:25] === V1 单步守护 ===
[12-15 01:16:27] run 49331290202 status=in_progress conclusion=None
[12-15 01:16:27] 编译进行中，本次不改动。
[12-15 01:21:27] === V1 单步守护 ===
[12-15 01:21:29] run 49331290202 status=in_progress conclusion=None
[12-15 01:21:29] 编译进行中，本次不改动。
[12-15 01:26:30] === V1 单步守护 ===
[12-15 01:26:32] run 49331290202 status=in_progress conclusion=None
[12-15 01:26:32] 编译进行中，本次不改动。
[12-15 01:31:32] === V1 单步守护 ===
[12-15 01:31:34] run 49331290202 status=in_progress conclusion=None
[12-15 01:31:34] 编译进行中，本次不改动。
[12-15 01:36:35] === V1 单步守护 ===
[12-15 01:36:36] run 49331290202 status=in_progress conclusion=None
[12-15 01:36:36] 编译进行中，本次不改动。
[12-15 01:41:37] === V1 单步守护 ===
[12-15 01:41:39] run 49331290202 status=in_progress conclusion=None
[12-15 01:41:39] 编译进行中，本次不改动。
[12-15 01:46:39] === V1 单步守护 ===
[12-15 01:46:41] run 49331290202 status=in_progress conclusion=None
[12-15 01:46:41] 编译进行中，本次不改动。
[12-15 01:51:41] === V1 单步守护 ===
[12-15 01:51:43] run 49331290202 status=completed conclusion=success
[12-15 01:51:45] release g7615v1-261214-1746 predates run, skip (stale)
[12-15 01:51:45] BUILD_PENDING_RELEASE: 编译成功但新 Release 资产未就绪，继续等待
[12-15 02:58:26] === V1 单步守护 ===
[12-15 02:58:27] run 49366661498 status=in_progress conclusion=None
[12-15 02:58:27] 编译进行中，本次不改动。
[12-15 03:03:28] === V1 单步守护 ===
[12-15 03:03:30] run 49366661498 status=in_progress conclusion=None
[12-15 03:03:30] 编译进行中，本次不改动。
[12-15 03:08:30] === V1 单步守护 ===
[12-15 03:08:32] run 49366661498 status=in_progress conclusion=None
[12-15 03:08:32] 编译进行中，本次不改动。
[12-15 03:13:32] === V1 单步守护 ===
[12-15 03:13:34] run 49366661498 status=in_progress conclusion=None
[12-15 03:13:34] 编译进行中，本次不改动。
[12-15 03:18:34] === V1 单步守护 ===
[12-15 03:18:36] run 49366661498 status=in_progress conclusion=None
[12-15 03:18:36] 编译进行中，本次不改动。
[12-15 03:23:36] === V1 单步守护 ===
[12-15 03:23:38] run 49366661498 status=in_progress conclusion=None
[12-15 03:23:38] 编译进行中，本次不改动。
[12-15 03:28:39] === V1 单步守护 ===
[12-15 03:28:40] run 49366661498 status=in_progress conclusion=None
[12-15 03:28:40] 编译进行中，本次不改动。
[12-15 03:33:41] === V1 单步守护 ===
[12-15 03:33:43] run 49366661498 status=in_progress conclusion=None
[12-15 03:33:43] 编译进行中，本次不改动。
[12-15 03:38:43] === V1 单步守护 ===
[12-15 03:38:45] run 49366661498 status=in_progress conclusion=None
[12-15 03:38:45] 编译进行中，本次不改动。
[12-15 03:43:45] === V1 单步守护 ===
[12-15 03:43:47] run 49366661498 status=in_progress conclusion=None
[12-15 03:43:47] 编译进行中，本次不改动。
[12-15 03:48:47] === V1 单步守护 ===
[12-15 03:48:49] run 49366661498 status=in_progress conclusion=None
[12-15 03:48:49] 编译进行中，本次不改动。
[12-15 03:53:50] === V1 单步守护 ===
[12-15 03:53:52] run 49366661498 status=in_progress conclusion=None
[12-15 03:53:52] 编译进行中，本次不改动。
[12-15 03:58:52] === V1 单步守护 ===
[12-15 03:58:54] run 49366661498 status=in_progress conclusion=None
[12-15 03:58:54] 编译进行中，本次不改动。
[12-15 04:03:54] === V1 单步守护 ===
[12-15 04:03:56] run 49366661498 status=in_progress conclusion=None
[12-15 04:03:56] 编译进行中，本次不改动。
[12-15 04:08:56] === V1 单步守护 ===
[12-15 04:08:58] run 49366661498 status=in_progress conclusion=None
[12-15 04:08:58] 编译进行中，本次不改动。
[12-15 04:13:58] === V1 单步守护 ===
[12-15 04:14:00] run 49366661498 status=in_progress conclusion=None
[12-15 04:14:00] 编译进行中，本次不改动。
[12-15 04:19:00] === V1 单步守护 ===
[12-15 04:19:02] run 49366661498 status=completed conclusion=success
[12-15 04:19:04] using fresh release g7615v1-261214-2017 (created 2026-12-14T18:57:56Z)
[12-15 04:19:10] downloaded zwrt-zte-zx279133-zte_g7615-initramfs.itb (48195272 bytes)
[12-15 04:19:16] downloaded zwrt-zte-zx279133-zte_g7615-squashfs-sysupgrade.bin (55122213 bytes)
[12-15 04:19:20] status pushed: guard: V1 BUILD SUCCESS
[12-15 04:19:20] BUILD_SUCCESS
[12-15 04:19:20] FIRMWARE=C:\Users\xmj1018\WorkBuddy\2026-11-24-01-26-46\G7615V1-固件\zwrt-zte-zx279133-zte_g7615-initramfs.itb (48195272 bytes)
[12-15 04:19:20] FIRMWARE=C:\Users\xmj1018\WorkBuddy\2026-11-24-01-26-46\G7615V1-固件\zwrt-zte-zx279133-zte_g7615-squashfs-sysupgrade.bin (55122213 bytes)
[12-15 04:19:20] DOWNLOAD=https://github.com/xmj1018/IPQ95XX-CI/releases
[12-15 10:05:13] === V1 单步守护 ===
[12-15 10:05:16] run 49443677935 status=in_progress conclusion=None
[12-15 10:05:16] 编译进行中，本次不改动。
[12-15 10:10:17] === V1 单步守护 ===
[12-15 10:10:19] run 49443677935 status=in_progress conclusion=None
[12-15 10:10:19] 编译进行中，本次不改动。
[12-15 10:15:19] === V1 单步守护 ===
[12-15 10:15:21] run 49443677935 status=in_progress conclusion=None
[12-15 10:15:21] 编译进行中，本次不改动。
[12-15 10:20:22] === V1 单步守护 ===
[12-15 10:20:24] run 49443677935 status=in_progress conclusion=None
[12-15 10:20:24] 编译进行中，本次不改动。
[12-15 10:25:24] === V1 单步守护 ===
[12-15 10:25:26] run 49443677935 status=in_progress conclusion=None
[12-15 10:25:26] 编译进行中，本次不改动。
[12-15 10:30:27] === V1 单步守护 ===
[12-15 10:30:29] run 49443677935 status=in_progress conclusion=None
[12-15 10:30:29] 编译进行中，本次不改动。
[12-15 10:35:29] === V1 单步守护 ===
[12-15 10:35:32] run 49443677935 status=in_progress conclusion=None
[12-15 10:35:32] 编译进行中，本次不改动。
[12-15 10:40:32] === V1 单步守护 ===
[12-15 10:40:34] run 49443677935 status=in_progress conclusion=None
[12-15 10:40:34] 编译进行中，本次不改动。
[12-15 10:45:34] === V1 单步守护 ===
[12-15 10:45:36] run 49443677935 status=in_progress conclusion=None
[12-15 10:45:36] 编译进行中，本次不改动。
[12-15 10:50:37] === V1 单步守护 ===
[12-15 10:50:39] run 49443677935 status=in_progress conclusion=None
[12-15 10:50:39] 编译进行中，本次不改动。
[12-15 10:55:39] === V1 单步守护 ===
[12-15 10:55:41] run 49443677935 status=in_progress conclusion=None
[12-15 10:55:41] 编译进行中，本次不改动。
[12-15 11:00:41] === V1 单步守护 ===
[12-15 11:00:44] run 49443677935 status=in_progress conclusion=None
[12-15 11:00:44] 编译进行中，本次不改动。
[12-15 11:05:44] === V1 单步守护 ===
[12-15 11:05:46] run 49443677935 status=in_progress conclusion=None
[12-15 11:05:46] 编译进行中，本次不改动。
[12-15 11:10:47] === V1 单步守护 ===
[12-15 11:10:49] run 49443677935 status=in_progress conclusion=None
[12-15 11:10:49] 编译进行中，本次不改动。
[12-15 11:15:49] === V1 单步守护 ===
[12-15 11:15:51] run 49443677935 status=in_progress conclusion=None
[12-15 11:15:51] 编译进行中，本次不改动。
[12-15 11:20:51] === V1 单步守护 ===
[12-15 11:20:53] run 49443677935 status=in_progress conclusion=None
[12-15 11:20:53] 编译进行中，本次不改动。
[12-15 11:25:53] === V1 单步守护 ===
[12-15 11:25:55] run 49443677935 status=completed conclusion=success
[12-15 11:25:57] using fresh release g7615v1-261215-0322 (created 2026-12-15T02:03:12Z)
[12-15 11:26:07] downloaded zwrt-zte-zx279133-zte_g7615-initramfs.itb (48203680 bytes)
[12-15 11:26:16] downloaded zwrt-zte-zx279133-zte_g7615-squashfs-sysupgrade.bin (55122213 bytes)
[12-15 11:26:22] status pushed: guard: V1 BUILD SUCCESS
[12-15 11:26:22] BUILD_SUCCESS
[12-15 11:26:22] FIRMWARE=C:\Users\xmj1018\WorkBuddy\2026-11-24-01-26-46\G7615V1-固件\zwrt-zte-zx279133-zte_g7615-initramfs.itb (48203680 bytes)
[12-15 11:26:22] FIRMWARE=C:\Users\xmj1018\WorkBuddy\2026-11-24-01-26-46\G7615V1-固件\zwrt-zte-zx279133-zte_g7615-squashfs-sysupgrade.bin (55122213 bytes)
[12-15 11:26:22] DOWNLOAD=https://github.com/xmj1018/IPQ95XX-CI/releases
[12-15 13:59:22] === V1 单步守护 ===
[12-15 13:59:26] run 49475379208 status=in_progress conclusion=None
[12-15 13:59:26] 编译进行中，本次不改动。
[12-15 14:04:26] === V1 单步守护 ===
[12-15 14:04:29] run 49475379208 status=in_progress conclusion=None
[12-15 14:04:29] 编译进行中，本次不改动。
[12-15 14:09:29] === V1 单步守护 ===
[12-15 14:09:33] run 49475379208 status=in_progress conclusion=None
[12-15 14:09:33] 编译进行中，本次不改动。
[12-15 14:14:33] === V1 单步守护 ===
[12-15 14:14:36] run 49475379208 status=in_progress conclusion=None
[12-15 14:14:36] 编译进行中，本次不改动。
[12-15 14:19:37] === V1 单步守护 ===
[12-15 14:19:41] run 49475379208 status=in_progress conclusion=None
[12-15 14:19:41] 编译进行中，本次不改动。
[12-15 14:24:42] === V1 单步守护 ===
[12-15 14:24:44] run 49475379208 status=in_progress conclusion=None
[12-15 14:24:44] 编译进行中，本次不改动。
[12-15 14:29:44] === V1 单步守护 ===
[12-15 14:29:47] run 49475379208 status=in_progress conclusion=None
[12-15 14:29:47] 编译进行中，本次不改动。
[12-15 14:34:47] === V1 单步守护 ===
[12-15 14:34:51] run 49475379208 status=in_progress conclusion=None
[12-15 14:34:51] 编译进行中，本次不改动。
[12-15 14:39:51] === V1 单步守护 ===
[12-15 14:39:54] run 49475379208 status=in_progress conclusion=None
[12-15 14:39:54] 编译进行中，本次不改动。
[12-15 14:44:54] === V1 单步守护 ===
[12-15 14:44:56] run 49475379208 status=in_progress conclusion=None
[12-15 14:44:56] 编译进行中，本次不改动。
[12-15 14:49:57] === V1 单步守护 ===
[12-15 14:50:00] run 49475379208 status=in_progress conclusion=None
[12-15 14:50:00] 编译进行中，本次不改动。
[12-15 14:55:00] === V1 单步守护 ===
[12-15 14:55:03] run 49475379208 status=in_progress conclusion=None
[12-15 14:55:03] 编译进行中，本次不改动。
[12-15 15:00:03] === V1 单步守护 ===
[12-15 15:00:06] run 49475379208 status=in_progress conclusion=None
[12-15 15:00:06] 编译进行中，本次不改动。
[12-15 15:05:06] === V1 单步守护 ===
[12-15 15:05:08] run 49475379208 status=in_progress conclusion=None
[12-15 15:05:08] 编译进行中，本次不改动。
[12-15 15:10:09] === V1 单步守护 ===
[12-15 15:10:12] run 49475379208 status=in_progress conclusion=None
[12-15 15:10:12] 编译进行中，本次不改动。
[12-15 15:15:12] === V1 单步守护 ===
[12-15 15:15:15] run 49475379208 status=in_progress conclusion=None
[12-15 15:15:15] 编译进行中，本次不改动。
[12-15 15:20:15] === V1 单步守护 ===
[12-15 15:20:18] run 49475379208 status=in_progress conclusion=None
[12-15 15:20:18] 编译进行中，本次不改动。
[12-15 15:25:18] === V1 单步守护 ===
[12-15 15:25:20] run 49475379208 status=in_progress conclusion=None
[12-15 15:25:21] 编译进行中，本次不改动。
[12-15 15:30:21] === V1 单步守护 ===
[12-15 15:30:23] run 49475379208 status=completed conclusion=success
[12-15 15:30:26] using fresh release g7615v1-261215-0726 (created 2026-12-15T05:58:37Z)
[12-15 15:31:01] downloaded zwrt-zte-zx279133-zte_g7615-initramfs.itb (48227740 bytes)
[12-15 15:31:46] downloaded zwrt-zte-zx279133-zte_g7615-squashfs-sysupgrade.bin (55255333 bytes)
[12-15 15:31:51] status pushed: guard: V1 BUILD SUCCESS
[12-15 15:31:51] BUILD_SUCCESS
[12-15 15:31:51] FIRMWARE=C:\Users\xmj1018\WorkBuddy\2026-11-24-01-26-46\G7615V1-固件\zwrt-zte-zx279133-zte_g7615-initramfs.itb (48227740 bytes)
[12-15 15:31:51] FIRMWARE=C:\Users\xmj1018\WorkBuddy\2026-11-24-01-26-46\G7615V1-固件\zwrt-zte-zx279133-zte_g7615-squashfs-sysupgrade.bin (55255333 bytes)
[12-15 15:31:51] DOWNLOAD=https://github.com/xmj1018/IPQ95XX-CI/releases
[12-15 19:50:52] === V1 单步守护 ===
[12-15 19:50:55] === V1 单步守护 ===
[12-15 19:50:56] run 49533312276 status=in_progress conclusion=None
[12-15 19:50:56] 编译进行中，本次不改动。
[12-15 19:50:59] run 49533312276 status=in_progress conclusion=None
[12-15 19:50:59] 编译进行中，本次不改动。
[12-15 19:55:56] === V1 单步守护 ===
[12-15 19:55:58] run 49533312276 status=in_progress conclusion=None
[12-15 19:55:58] 编译进行中，本次不改动。
[12-15 20:00:59] === V1 单步守护 ===
[12-15 20:01:03] run 49533312276 status=in_progress conclusion=None
[12-15 20:01:03] 编译进行中，本次不改动。
[12-15 20:06:03] === V1 单步守护 ===
[12-15 20:06:06] run 49533312276 status=in_progress conclusion=None
[12-15 20:06:06] 编译进行中，本次不改动。
[12-15 20:11:06] === V1 单步守护 ===
[12-15 20:11:09] run 49533312276 status=in_progress conclusion=None
[12-15 20:11:09] 编译进行中，本次不改动。
[12-15 20:16:09] === V1 单步守护 ===
[12-15 20:16:13] run 49533312276 status=in_progress conclusion=None
[12-15 20:16:13] 编译进行中，本次不改动。
[12-15 20:21:13] === V1 单步守护 ===
[12-15 20:21:22] run 49533312276 status=in_progress conclusion=None
[12-15 20:21:22] 编译进行中，本次不改动。
[12-15 20:26:22] === V1 单步守护 ===
[12-15 20:26:25] run 49533312276 status=in_progress conclusion=None
[12-15 20:26:25] 编译进行中，本次不改动。
[12-15 20:31:26] === V1 单步守护 ===
[12-15 20:31:29] run 49533312276 status=in_progress conclusion=None
[12-15 20:31:29] 编译进行中，本次不改动。
[12-15 20:36:29] === V1 单步守护 ===
[12-15 20:36:33] run 49533312276 status=in_progress conclusion=None
[12-15 20:36:33] 编译进行中，本次不改动。
[12-15 20:41:33] === V1 单步守护 ===
[12-15 20:41:36] run 49533312276 status=in_progress conclusion=None
[12-15 20:41:36] 编译进行中，本次不改动。
[12-15 20:46:37] === V1 单步守护 ===
[12-15 20:46:44] run 49533312276 status=in_progress conclusion=None
[12-15 20:46:44] 编译进行中，本次不改动。
[12-15 20:51:44] === V1 单步守护 ===
[12-15 20:51:47] run 49533312276 status=in_progress conclusion=None
[12-15 20:51:47] 编译进行中，本次不改动。
[12-15 20:56:47] === V1 单步守护 ===
[12-15 20:56:50] run 49533312276 status=in_progress conclusion=None
[12-15 20:56:50] 编译进行中，本次不改动。
[12-15 21:01:50] === V1 单步守护 ===
[12-15 21:01:53] run 49533312276 status=in_progress conclusion=None
[12-15 21:01:53] 编译进行中，本次不改动。
[12-15 21:06:53] === V1 单步守护 ===
[12-15 21:06:56] run 49533312276 status=in_progress conclusion=None
[12-15 21:06:56] 编译进行中，本次不改动。
[12-15 21:11:56] === V1 单步守护 ===
[12-15 21:11:59] run 49533312276 status=completed conclusion=success
[12-15 21:12:01] using fresh release g7615v1-261215-1310 (created 2026-12-15T11:50:04Z)
[12-15 21:14:10] downloaded zwrt-zte-zx279133-zte_g7615-initramfs.itb (54157360 bytes)
[12-15 21:18:05] downloaded zwrt-zte-zx279133-zte_g7615-squashfs-sysupgrade.bin (64307493 bytes)

```

</details>
