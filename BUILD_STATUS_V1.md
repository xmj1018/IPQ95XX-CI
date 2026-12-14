# G7615 V1 编译进度（守护自动更新）

> 固件在本仓库 Releases 页下载（tag 前缀 g7615v1-）。

- 状态：**✅ 成功**
- 本次尝试：第 1 次（上限 12）
- 当前 run：`即将触发`
- 最近更新：2026-12-15 04:19:16

## 失败与修复历史

| 尝试 | run id | 类型 | 详情 |
|---|---|---|---|

## 固件产物

- `zwrt-zte-zx279133-zte_g7615-initramfs.itb` (48195272 bytes)
- `zwrt-zte-zx279133-zte_g7615-squashfs-sysupgrade.bin` (55122213 bytes)

下载：https://github.com/xmj1018/IPQ95XX-CI/releases

---

<details><summary>完整日志</summary>

```

l/linux-zte_zx279133/linux-7.3.8/modules.builtin"; then echo "NOTICE: module '$mod' is built-in."; elif [ -e $mod ]; then mkdir -p /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-sha3/lib/modules/7.3.8 ; cp -fpR -L $mod /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-sha3/lib/modules/7.3.8/ ; else echo "ERROR: module '$mod' is missing." >&2; exit 1; fi; done;
2026-12-14T05:45:33.3149062Z for mod in /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/crypto/sha512.ko /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/lib/crypto/libsha512.ko; do if grep -q "${mod##/home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/}" "/home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/modules.builtin"; then echo "NOTICE: module '$mod' is built-in."; elif [ -e $mod ]; then mkdir -p /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-sha512/lib/modules/7.3.8 ; cp -fpR -L $mod /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-sha512/lib/modules/7.3.8/ ; else echo "ERROR: module '$mod' is missing." >&2; exit 1; fi; done;
2026-12-14T05:45:33.4257640Z for mod in /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/crypto/drbg.ko /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/crypto/jitterentropy_rng.ko /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/crypto/rng.ko; do if grep -q "${mod##/home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/}" "/home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/modules.builtin"; then echo "NOTICE: module '$mod' is built-in."; elif [ -e $mod ]; then mkdir -p /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-rng/lib/modules/7.3.8 ; cp -fpR -L $mod /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-rng/lib/modules/7.3.8/ ; else echo "ERROR: module '$mod' is missing." >&2; exit 1; fi; done;
2026-12-14T05:45:33.5545812Z for mod in /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/crypto/sha256.ko ; do if grep -q "${mod##/home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/}" "/home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/modules.builtin"; then echo "NOTICE: module '$mod' is built-in."; elif [ -e $mod ]; then mkdir -p /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-sha256/lib/modules/7.3.8 ; cp -fpR -L $mod /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-sha256/lib/modules/7.3.8/ ; else echo "ERROR: module '$mod' is missing." >&2; exit 1; fi; done;
[12-14 14:49:12] MAC80211_STRNCPY: patch valid=True (already installed by workflow)
[12-14 14:49:12] added strncpy->strscpy source fallback
[12-14 14:49:18] autofix committed+pushed
[12-14 14:49:23] 已触发新编译 run 49230094667（原因：失败后自动重试）
[12-14 15:35:23] === V1 单步守护 ===
[12-14 15:35:27] run 49230094667 status=in_progress conclusion=None
[12-14 15:35:27] 编译进行中，本次不改动。
[12-14 16:35:34] === V1 单步守护 ===
[12-14 16:35:46] run 49230094667 status=completed conclusion=failure
[12-14 16:35:55] BUILD_FAILED category=MAC80211_STRNCPY detail=mac80211 backports strncpy 隐式声明(GCC14/Linux7.3)
[12-14 16:35:55] 关键错误日志:
x-a53_musl/linux-zte_zx279133/linux-7.3.8/}" "/home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/modules.builtin"; then echo "NOTICE: module '$mod' is built-in."; elif [ -e $mod ]; then mkdir -p /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-sha3/lib/modules/7.3.8 ; cp -fpR -L $mod /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-sha3/lib/modules/7.3.8/ ; else echo "ERROR: module '$mod' is missing." >&2; exit 1; fi; done;
2026-12-14T08:09:54.2337495Z for mod in /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/crypto/sha512.ko /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/lib/crypto/libsha512.ko; do if grep -q "${mod##/home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/}" "/home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/modules.builtin"; then echo "NOTICE: module '$mod' is built-in."; elif [ -e $mod ]; then mkdir -p /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-sha512/lib/modules/7.3.8 ; cp -fpR -L $mod /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-sha512/lib/modules/7.3.8/ ; else echo "ERROR: module '$mod' is missing." >&2; exit 1; fi; done;
2026-12-14T08:09:54.2973865Z for mod in /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/crypto/drbg.ko /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/crypto/jitterentropy_rng.ko /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/crypto/rng.ko; do if grep -q "${mod##/home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/}" "/home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/modules.builtin"; then echo "NOTICE: module '$mod' is built-in."; elif [ -e $mod ]; then mkdir -p /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-rng/lib/modules/7.3.8 ; cp -fpR -L $mod /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-rng/lib/modules/7.3.8/ ; else echo "ERROR: module '$mod' is missing." >&2; exit 1; fi; done;
2026-12-14T08:09:54.3708705Z for mod in /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/crypto/sha256.ko ; do if grep -q "${mod##/home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/}" "/home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/modules.builtin"; then echo "NOTICE: module '$mod' is built-in."; elif [ -e $mod ]; then mkdir -p /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-sha256/lib/modules/7.3.8 ; cp -fpR -L $mod /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-sha256/lib/modules/7.3.8/ ; else echo "ERROR: module '$mod' is missing." >&2; exit 1; fi; done;
[12-14 16:35:55] MAC80211_STRNCPY: patch valid=True (already installed by workflow)
[12-14 16:36:07] 已触发新编译 run 49245674402（原因：失败后自动重试）
[12-14 17:35:52] === V1 单步守护 ===
[12-14 17:35:55] run 49245674402 status=in_progress conclusion=None
[12-14 17:35:55] 编译进行中，本次不改动。
[12-14 18:36:00] === V1 单步守护 ===
[12-14 18:36:03] run 49245674402 status=completed conclusion=failure
[12-14 18:36:07] BUILD_FAILED category=MAC80211_STRNCPY detail=mac80211 backports strncpy 隐式声明(GCC14/Linux7.3)
[12-14 18:36:07] 关键错误日志:
x-a53_musl/linux-zte_zx279133/linux-7.3.8/}" "/home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.8/modules.builtin"; then echo "NOTICE: module '$mod' is built-in."; elif [ -e $mod ]; then mkdir -p /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-sha3/lib/modules/7.3.8 ; cp -fpR -L $mod /home/runner/work/IPQ95XX-CI/IPQ95XX-CI/wrt/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/packages/ipkg-aarch64_cortex-a53/kmod-crypto-sha3/lib/modules/7.3.8/ ; else echo "ERROR: module '$mod' is missing." >&2; exit 1; fi; done;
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
[12-15 00:10:41] 已触发新编译 run 49331290202（原因：用户明确授权开始编译（全官方next + 4插件 + US国家码））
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

```

</details>
