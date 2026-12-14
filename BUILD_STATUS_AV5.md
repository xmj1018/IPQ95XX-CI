# G7615AV5 编译进度（守护进程自动更新）

> 本文件由后台守护进程自动推送，打开即可看到最新状态。固件在本仓库 **Releases** 页下载。

- 状态：**✅ 编译成功，固件已上传 Releases**
- 本次尝试：第 1 次（最多 30 次）
- 当前 GitHub run：`即将触发`
- 最近更新：2026-12-15 04:29:03
- 已降级插件：无

## 失败与修复历史

（暂无失败记录，当前编译正常进行中）

## 固件产物

- `zwrt-zte-zx279133-zte_g7615av5-initramfs.itb` (48245468 bytes)
- `zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin` (53483797 bytes)
- 下载：https://github.com/xmj1018/IPQ95XX-CI/releases

---

<details><summary>展开完整运行日志</summary>

```

tatus=completed conclusion=failure
[12-13 11:49:04]   failed steps: [('G7615AV5 (ZX279133, Wi-Fi on, 作者已实机验收)', 'Build firmware')]
[12-13 11:49:09]   classified: MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3)
[12-13 11:49:09]   applying fix for MAC80211_STRNCPY (mac80211 backports strncpy 隐式声明(GCC14/Linux7.3))
[12-13 11:49:09]   root-cause ccflags-y fix present in plugins.sh; forcing clean rebuild (no no-op skip)
[12-13 11:49:09]   guard already softened
[12-13 11:49:09]   cooling down 105s before retry...
[12-13 11:50:54] === attempt 8 ===
[12-13 11:50:54]   dispatching NEW run (previous attempt failed)...
[12-13 11:51:03]   monitoring run 49063606475
[12-13 11:51:04]   run 49063606475 status=in_progress conclusion=None
[12-13 11:51:13]   heartbeat pushed to GitHub
[12-13 12:04:31] ========== BUILD GUARD START ==========
[12-13 12:04:31] === attempt 10 ===
[12-13 12:04:31]   monitoring run 49064683293
[12-13 12:04:34]   run 49064683293 status=in_progress conclusion=None
[12-13 12:04:47]   heartbeat pushed to GitHub
[12-13 12:15:01]   heartbeat pushed to GitHub
[12-13 12:25:18]   heartbeat pushed to GitHub
[12-13 12:35:32]   heartbeat pushed to GitHub
[12-13 12:45:47]   heartbeat pushed to GitHub
[12-13 12:56:01]   heartbeat pushed to GitHub
[12-13 13:06:15]   heartbeat pushed to GitHub
[12-13 13:16:38]   heartbeat pushed to GitHub
[12-13 13:26:57]   heartbeat pushed to GitHub
[12-13 13:32:04]   run 49064683293 status=completed conclusion=failure
[12-13 13:32:10]   failed steps: [('G7615AV5 (ZX279133, Wi-Fi on, 作者已实机验收)', 'Build firmware')]
[12-13 13:32:22]   classified: MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3)
[12-13 13:32:22]   applying fix for MAC80211_STRNCPY (mac80211 backports strncpy 隐式声明(GCC14/Linux7.3))
[12-13 13:32:22]   standard strncpy patch present -> source-level fix in place; no code change needed
[12-13 13:32:22]   guard already softened
[12-13 13:32:22]   cooling down 135s before retry...
[12-13 13:34:37] === attempt 11 ===
[12-13 13:34:37]   dispatching NEW run (previous attempt failed)...
[12-13 13:34:47]   monitoring run 49072311394
[12-13 13:34:49]   run 49072311394 status=in_progress conclusion=None
[12-13 13:34:58]   heartbeat pushed to GitHub
[12-13 13:45:14]   heartbeat pushed to GitHub
[12-13 13:55:33]   heartbeat pushed to GitHub
[12-13 14:05:55]   heartbeat pushed to GitHub
[12-13 14:16:11]   heartbeat pushed to GitHub
[12-13 14:26:29]   heartbeat pushed to GitHub
[12-13 14:36:47]   heartbeat pushed to GitHub
[12-13 14:47:03]   heartbeat pushed to GitHub
[12-13 14:57:19]   heartbeat pushed to GitHub
[12-13 15:06:28]   run 49072311394 status=completed conclusion=failure
[12-13 15:06:33]   failed steps: [('G7615AV5 (ZX279133, Wi-Fi on, 作者已实机验收)', 'Build firmware')]
[12-13 15:06:46]   classified: MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3)
[12-13 15:06:46]   applying fix for MAC80211_STRNCPY (mac80211 backports strncpy 隐式声明(GCC14/Linux7.3))
[12-13 15:06:46]   standard strncpy patch present -> source-level fix in place; no code change needed
[12-13 15:06:46]   guard already softened
[12-13 15:06:46]   cooling down 150s before retry...
[12-13 15:09:16] === attempt 12 ===
[12-13 15:09:16]   dispatching NEW run (previous attempt failed)...
[12-13 15:09:27]   monitoring run 49080314541
[12-13 15:09:28]   run 49080314541 status=in_progress conclusion=None
[12-13 15:09:42]   heartbeat pushed to GitHub
[12-13 15:19:58]   heartbeat pushed to GitHub
[12-13 15:30:17]   heartbeat pushed to GitHub
[12-13 15:40:35]   heartbeat pushed to GitHub
[12-13 15:50:54]   heartbeat pushed to GitHub
[12-13 16:01:19]   heartbeat pushed to GitHub
[12-13 16:11:35]   heartbeat pushed to GitHub
[12-13 16:22:02]   heartbeat pushed to GitHub
[12-13 16:32:17]   heartbeat pushed to GitHub
[12-13 16:33:18]   run 49080314541 status=completed conclusion=failure
[12-13 16:33:25]   failed steps: [('G7615AV5 (ZX279133, Wi-Fi on, 作者已实机验收)', 'Build firmware')]
[12-13 16:33:35]   classified: MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3)
[12-13 16:33:35]   applying fix for MAC80211_STRNCPY (mac80211 backports strncpy 隐式声明(GCC14/Linux7.3))
[12-13 16:33:35]   standard strncpy patch present -> source-level fix in place; no code change needed
[12-13 16:33:35]   guard already softened
[12-13 16:33:35]   cooling down 165s before retry...
[12-13 16:36:20] === attempt 13 ===
[12-13 16:36:20]   dispatching NEW run (previous attempt failed)...
[12-13 16:36:31]   monitoring run 49087975247
[12-13 16:36:33]   run 49087975247 status=in_progress conclusion=None
[12-13 16:36:50]   heartbeat pushed to GitHub
[12-13 16:47:06]   heartbeat pushed to GitHub
[12-13 16:57:23]   heartbeat pushed to GitHub
[12-13 17:12] ROOT CAUSE CONFIRMED: Linux 7.3 removed strncpy declaration; include-only patch useless. Upgraded to strscpy source patch; cancelled doomed run 49087975247; dispatching fresh run.
[12-13 17:09:10] ========== BUILD GUARD START ==========
[12-13 17:09:10] === attempt 14 ===
[12-13 17:09:12]   dispatching NEW run (previous attempt failed)...
[12-13 17:09:21]   monitoring run 49091005354
[12-13 17:09:22]   run 49091005354 status=in_progress conclusion=None
[12-13 17:09:33]   heartbeat pushed to GitHub
[12-13 17:19:54]   heartbeat pushed to GitHub
[12-13 17:30:15]   heartbeat pushed to GitHub
[12-13 17:40:32]   heartbeat pushed to GitHub
[12-13 17:50:50]   heartbeat pushed to GitHub
[12-13 17:57:31]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/49091005354: URLError(SSLEOFError(8, '[SSL: UNEXPECTED_EOF_WHILE_READING] EOF occurred in violation of protocol (_ssl.c:1032)'))")
[12-13 18:01:39]   heartbeat pushed to GitHub
[12-13 18:11:54]   heartbeat pushed to GitHub
[12-13 18:13:42]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/49091005354: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-13 18:15:42]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/49091005354: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-13 18:17:41]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/49091005354: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-13 18:22:36]   heartbeat pushed to GitHub
[12-13 18:33:27]   heartbeat pushed to GitHub
[12-13 18:41:41]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/49091005354: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-13 18:43:29]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/49091005354: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-13 18:43:52]   heartbeat push skipped: RuntimeError("git push origin main FAILED: fatal: unable to access 'https://github.com/xmj1018/IPQ95XX-CI.git/': CONNECT tunnel failed, response 502\n")
[12-13 18:45:05]   run 49091005354 status=completed conclusion=success
[12-13 18:45:10] BUILD SUCCESS (run 49091005354)
[12-13 18:45:12]   release g7615av5-261213-1042 assets=2
[12-13 18:45:54]   downloaded zwrt-zte-zx279133-zte_g7615av5-initramfs.itb (52486484 bytes)
[12-13 18:47:17]   downloaded zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin (59945237 bytes)
[12-13 18:47:33]   committed+pushed: guard: BUILD SUCCESS - firmware ready in Releases | synced log/status to GitHub
[12-13 18:47:33] ========== DONE, firmware ready ==========
[12-13 23:47:33] [step] === AV5 单步守护 ===
[12-13 23:47:55] [step] 已触发新编译 run 49129930837（原因：无进行中的编译，启动最新源码编译）
[12-13 23:50:27] [step] === AV5 单步守护 ===
[12-13 23:50:29] [step] run 49129930837 status=in_progress conclusion=None
[12-13 23:50:29] [step] 编译进行中，本次不改动，等待下次检查。
[12-14 00:50:41] [step] === AV5 单步守护 ===
[12-14 00:50:44] [step] run 49129930837 status=in_progress conclusion=None
[12-14 00:50:44] [step] 编译进行中，本次不改动，等待下次检查。
[12-14 01:50:39] [step] === AV5 单步守护 ===
[12-14 01:50:41] [step] run 49129930837 status=completed conclusion=success
[12-14 01:50:42] [step] release g7615av5-261213-1733 predates run start, skip (stale)
[12-14 01:50:42] [step] WARN: build success but no fresh release asset yet; keep watch (not marking done)
[12-14 01:50:42] [step] BUILD_PENDING_RELEASE
[12-14 02:50:44] [step] === AV5 单步守护 ===
[12-14 02:50:46] [step] run 49129930837 status=completed conclusion=success
[12-14 02:50:47] [step] release g7615av5-261213-1733 predates run start, skip (stale)
[12-14 02:50:47] [step] WARN: build success but no fresh release asset yet; keep watch (not marking done)
[12-14 02:50:47] [step] BUILD_PENDING_RELEASE
[12-14 03:50:55] [step] === AV5 单步守护 ===
[12-14 03:50:57] [step] run 49129930837 status=completed conclusion=success
[12-14 03:50:58] [step] release g7615av5-261213-1733 predates run start, skip (stale)
[12-14 03:50:58] [step] WARN: build success but no fresh release asset yet; keep watch (not marking done)
[12-14 03:50:58] [step] BUILD_PENDING_RELEASE
[12-14 03:52:48] [step] === AV5 单步守护 ===
[12-14 03:52:49] [step] run 49155959444 status=in_progress conclusion=None
[12-14 03:52:49] [step] 编译进行中，本次不改动，等待下次检查。
[12-14 03:52:51] [step] === AV5 单步守护 ===
[12-14 03:52:52] [step] run 49155959444 status=in_progress conclusion=None
[12-14 03:52:52] [step] 编译进行中，本次不改动，等待下次检查。
[12-14 04:12:49] [step] === AV5 单步守护 ===
[12-14 04:12:52] [step] run 49155959444 status=in_progress conclusion=None
[12-14 04:12:52] [step] 编译进行中，本次不改动，等待下次检查。
[12-14 04:32:52] [step] === AV5 单步守护 ===
[12-14 04:32:55] [step] run 49155959444 status=in_progress conclusion=None
[12-14 04:32:55] [step] 编译进行中，本次不改动，等待下次检查。
[12-14 04:50:46] [step] === AV5 单步守护 ===
[12-14 04:50:48] [step] run 49155959444 status=in_progress conclusion=None
[12-14 04:50:48] [step] 编译进行中，本次不改动，等待下次检查。
[12-14 04:52:56] [step] === AV5 单步守护 ===
[12-14 04:52:57] [step] run 49155959444 status=in_progress conclusion=None
[12-14 04:52:57] [step] 编译进行中，本次不改动，等待下次检查。
[12-14 05:12:58] [step] === AV5 单步守护 ===
[12-14 05:13:00] [step] run 49155959444 status=in_progress conclusion=None
[12-14 05:13:00] [step] 编译进行中，本次不改动，等待下次检查。
[12-14 05:33:00] [step] === AV5 单步守护 ===
[12-14 05:33:03] [step] run 49155959444 status=completed conclusion=success
[12-14 05:33:04] [step] using fresh release g7615av5-261213-2123 (created 2026-12-13T19:51:09Z)
[12-14 05:33:13] [step] downloaded zwrt-zte-zx279133-zte_g7615av5-initramfs.itb (55308872 bytes)
[12-14 05:33:22] [step] downloaded zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin (64850197 bytes)
[12-14 05:33:26]   committed+pushed: guard: BUILD SUCCESS - firmware ready in Releases | synced log/status to GitHub
[12-14 05:33:26] [step] BUILD_SUCCESS
[12-14 05:33:26] [step] FIRMWARE=C:\Users\xmj1018\WorkBuddy\2026-11-24-01-26-46\G7615AV5-固件\zwrt-zte-zx279133-zte_g7615av5-initramfs.itb (55308872 bytes)
[12-14 05:33:26] [step] FIRMWARE=C:\Users\xmj1018\WorkBuddy\2026-11-24-01-26-46\G7615AV5-固件\zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin (64850197 bytes)
[12-14 05:33:26] [step] DOWNLOAD=https://github.com/xmj1018/IPQ95XX-CI/releases
[12-14 05:50:37] [step] === AV5 单步守护 ===
[12-14 05:50:37] [step] 状态已是成功，无需操作。固件：[['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-initramfs.itb', 55308872], ['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin', 64850197]]
[12-14 05:50:37] [step] DOWNLOAD=https://github.com/xmj1018/IPQ95XX-CI/releases
[12-14 06:50:33] [step] === AV5 单步守护 ===
[12-14 06:50:33] [step] 状态已是成功，无需操作。固件：[['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-initramfs.itb', 55308872], ['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin', 64850197]]
[12-14 06:50:33] [step] DOWNLOAD=https://github.com/xmj1018/IPQ95XX-CI/releases
[12-14 07:50:50] [step] === AV5 单步守护 ===
[12-14 07:50:50] [step] 状态已是成功，无需操作。固件：[['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-initramfs.itb', 55308872], ['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin', 64850197]]
[12-14 07:50:50] [step] DOWNLOAD=https://github.com/xmj1018/IPQ95XX-CI/releases
[12-14 07:51:28] [step] === AV5 单步守护 ===
[12-14 07:51:28] [step] 状态已是成功，无需操作。固件：[['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-initramfs.itb', 55308872], ['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin', 64850197]]
[12-14 07:51:28] [step] DOWNLOAD=https://github.com/xmj1018/IPQ95XX-CI/releases
[12-14 09:03:50] [step] === AV5 单步守护 ===
[12-14 09:03:50] [step] 状态已是成功，无需操作。固件：[['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-initramfs.itb', 55308872], ['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin', 64850197]]
[12-14 09:03:50] [step] DOWNLOAD=https://github.com/xmj1018/IPQ95XX-CI/releases
[12-14 10:03:20] [step] === AV5 单步守护 ===
[12-14 10:03:20] [step] 状态已是成功，无需操作。固件：[['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-initramfs.itb', 55308872], ['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin', 64850197]]
[12-14 10:03:20] [step] DOWNLOAD=https://github.com/xmj1018/IPQ95XX-CI/releases
[12-14 11:02:11] [step] === AV5 单步守护 ===
[12-14 11:02:11] [step] 状态已是成功，无需操作。固件：[['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-initramfs.itb', 55308872], ['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin', 64850197]]
[12-14 11:02:11] [step] DOWNLOAD=https://github.com/xmj1018/IPQ95XX-CI/releases
[12-14 11:50:39] [step] === AV5 单步守护 ===
[12-14 11:50:39] [step] 状态已是成功，无需操作。固件：[['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-initramfs.itb', 55308872], ['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin', 64850197]]
[12-14 11:50:39] [step] DOWNLOAD=https://github.com/xmj1018/IPQ95XX-CI/releases
[12-14 12:50:35] [step] === AV5 单步守护 ===
[12-14 12:50:35] [step] 状态已是成功，无需操作。固件：[['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-initramfs.itb', 55308872], ['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin', 64850197]]
[12-14 12:50:35] [step] DOWNLOAD=https://github.com/xmj1018/IPQ95XX-CI/releases
[12-14 13:50:40] [step] === AV5 单步守护 ===
[12-14 13:50:40] [step] 状态已是成功，无需操作。固件：[['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-initramfs.itb', 55308872], ['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin', 64850197]]
[12-14 13:50:40] [step] DOWNLOAD=https://github.com/xmj1018/IPQ95XX-CI/releases
[12-14 14:53:59] [step] === AV5 单步守护 ===
[12-14 14:53:59] [step] 状态已是成功，无需操作。固件：[['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-initramfs.itb', 55308872], ['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin', 64850197]]
[12-14 14:53:59] [step] DOWNLOAD=https://github.com/xmj1018/IPQ95XX-CI/releases
[12-14 15:50:35] [step] === AV5 单步守护 ===
[12-14 15:50:35] [step] 状态已是成功，无需操作。固件：[['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-initramfs.itb', 55308872], ['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin', 64850197]]
[12-14 15:50:35] [step] DOWNLOAD=https://github.com/xmj1018/IPQ95XX-CI/releases
[12-14 16:50:24] [step] === AV5 单步守护 ===
[12-14 16:50:24] [step] 状态已是成功，无需操作。固件：[['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-initramfs.itb', 55308872], ['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin', 64850197]]
[12-14 16:50:24] [step] DOWNLOAD=https://github.com/xmj1018/IPQ95XX-CI/releases
[12-14 17:50:56] [step] === AV5 单步守护 ===
[12-14 17:50:56] [step] 状态已是成功，无需操作。固件：[['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-initramfs.itb', 55308872], ['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin', 64850197]]
[12-14 17:50:56] [step] DOWNLOAD=https://github.com/xmj1018/IPQ95XX-CI/releases
[12-14 18:50:53] [step] === AV5 单步守护 ===
[12-14 18:50:53] [step] 状态已是成功，无需操作。固件：[['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-initramfs.itb', 55308872], ['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin', 64850197]]
[12-14 18:50:53] [step] DOWNLOAD=https://github.com/xmj1018/IPQ95XX-CI/releases
[12-14 19:51:00] [step] === AV5 单步守护 ===
[12-14 19:51:00] [step] 状态已是成功，无需操作。固件：[['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-initramfs.itb', 55308872], ['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin', 64850197]]
[12-14 19:51:00] [step] DOWNLOAD=https://github.com/xmj1018/IPQ95XX-CI/releases
[12-14 20:51:20] [step] === AV5 单步守护 ===
[12-14 20:51:20] [step] 状态已是成功，无需操作。固件：[['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-initramfs.itb', 55308872], ['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin', 64850197]]
[12-14 20:51:20] [step] DOWNLOAD=https://github.com/xmj1018/IPQ95XX-CI/releases
[12-14 21:50:42] [step] === AV5 单步守护 ===
[12-14 21:50:42] [step] 状态已是成功，无需操作。固件：[['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-initramfs.itb', 55308872], ['C:\\Users\\xmj1018\\WorkBuddy\\2026-11-24-01-26-46\\G7615AV5-固件\\zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin', 64850197]]
[12-14 21:50:42] [step] DOWNLOAD=https://github.com/xmj1018/IPQ95XX-CI/releases
[12-15 02:25:04] [step] === AV5 单步守护 ===
[12-15 02:25:06] [step] run 49359832712 status=in_progress conclusion=None
[12-15 02:25:06] [step] 编译进行中，本次不改动，等待下次检查。
[12-15 02:45:07] [step] === AV5 单步守护 ===
[12-15 02:45:09] [step] run 49359832712 status=in_progress conclusion=None
[12-15 02:45:09] [step] 编译进行中，本次不改动，等待下次检查。
[12-15 03:08:33] [step] === AV5 单步守护 ===
[12-15 03:08:35] [step] run 49359832712 status=in_progress conclusion=None
[12-15 03:08:35] [step] 编译进行中，本次不改动，等待下次检查。
[12-15 03:28:36] [step] === AV5 单步守护 ===
[12-15 03:28:37] [step] run 49359832712 status=in_progress conclusion=None
[12-15 03:28:37] [step] 编译进行中，本次不改动，等待下次检查。
[12-15 03:48:38] [step] === AV5 单步守护 ===
[12-15 03:48:39] [step] run 49359832712 status=in_progress conclusion=None
[12-15 03:48:39] [step] 编译进行中，本次不改动，等待下次检查。
[12-15 04:08:40] [step] === AV5 单步守护 ===
[12-15 04:08:41] [step] run 49359832712 status=in_progress conclusion=None
[12-15 04:08:41] [step] 编译进行中，本次不改动，等待下次检查。
[12-15 04:28:42] [step] === AV5 单步守护 ===
[12-15 04:28:43] [step] run 49359832712 status=completed conclusion=success
[12-15 04:28:45] [step] using fresh release g7615av5-261214-2022 (created 2026-12-14T20:19:16Z)
[12-15 04:28:52] [step] downloaded zwrt-zte-zx279133-zte_g7615av5-initramfs.itb (48245468 bytes)
[12-15 04:29:03] [step] downloaded zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin (53483797 bytes)

```

</details>
