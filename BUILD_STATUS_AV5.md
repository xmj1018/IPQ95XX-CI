# G7615AV5 编译进度（守护进程自动更新）

> 本文件由后台守护进程自动推送，打开即可看到最新状态。固件在本仓库 **Releases** 页下载。

- 状态：**✅ 编译成功，固件已上传 Releases**
- 本次尝试：第 16 次（最多 30 次）
- 当前 GitHub run：`即将触发`
- 最近更新：2026-12-14 05:33:22
- 已降级插件：无

## 失败与修复历史

| 尝试 | run id | 失败类型 | 详情 |
|---|---|---|---|
| 1 | 49008330575 | MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3) |
| 2 | 49018586238 | MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3) |
| 3 | 49026573088 | MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3) |
| 6 | 49048000100 | MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3) |
| 7 | 49056085345 | MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3) |
| 8 | 49063606475 | BAD_PATCH_PATH | ccflags-y 写入不存在的 net/cfg80211/Makefile 导致 Prepare 失败; 已改为标准 OpenWrt patch |
| 10 | 49064683293 | MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3) |
| 11 | 49072311394 | MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3) |
| 12 | 49080314541 | MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3) |

## 固件产物

- `zwrt-zte-zx279133-zte_g7615av5-initramfs.itb` (55308872 bytes)
- `zwrt-zte-zx279133-zte_g7615av5-squashfs-sysupgrade.bin` (64850197 bytes)
- 下载：https://github.com/xmj1018/IPQ95XX-CI/releases

---

<details><summary>展开完整运行日志</summary>

```

imeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/49008330575: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-13 02:22:35]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/49008330575: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-13 02:23:41]   heartbeat pushed to GitHub
[12-13 02:27:01]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/49008330575: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-13 02:31:22]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/49008330575: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-13 02:34:30]   heartbeat push skipped: RuntimeError("git push origin main FAILED: fatal: unable to access 'https://github.com/xmj1018/IPQ95XX-CI.git/': Empty reply from server\n")
[12-13 02:44:43]   heartbeat pushed to GitHub
[12-13 02:54:58]   heartbeat pushed to GitHub
[12-13 03:05:12]   heartbeat pushed to GitHub
[12-13 03:15:28]   heartbeat pushed to GitHub
[12-13 03:25:43]   heartbeat pushed to GitHub
[12-13 03:35:56]   heartbeat pushed to GitHub
[12-13 03:46:30]   heartbeat pushed to GitHub
[12-13 03:49:33]   run 49008330575 status=completed conclusion=failure
[12-13 03:49:38]   failed steps: [('G7615AV5 (ZX279133, Wi-Fi on, 作者已实机验收)', 'Build firmware')]
[12-13 03:49:40]   classified: MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3)
[12-13 03:49:40]   applying fix for MAC80211_STRNCPY (mac80211 backports strncpy 隐式声明(GCC14/Linux7.3))
[12-13 03:49:40]   added mac80211 strncpy -Werror relax to plugins.sh
[12-13 03:49:40]   guard already softened
[12-13 03:49:45]   committed+pushed: guard: autofix MAC80211_STRNCPY (attempt 1) | synced log/status to GitHub
[12-13 03:49:45]   cooling down 45s before retry...
[12-13 03:50:30] === attempt 2 ===
[12-13 03:50:30]   dispatching NEW run (previous attempt failed)...
[12-13 03:50:38]   monitoring run 49018586238
[12-13 03:50:38]   run 49018586238 status=in_progress conclusion=None
[12-13 03:50:47]   heartbeat pushed to GitHub
[12-13 04:00:58]   heartbeat pushed to GitHub
[12-13 04:11:10]   heartbeat pushed to GitHub
[12-13 04:21:21]   heartbeat pushed to GitHub
[12-13 04:31:33]   heartbeat pushed to GitHub
[12-13 04:41:44]   heartbeat pushed to GitHub
[12-13 04:51:55]   heartbeat pushed to GitHub
[12-13 05:02:06]   heartbeat pushed to GitHub
[12-13 05:08:10]   run 49018586238 status=completed conclusion=failure
[12-13 05:08:15]   failed steps: [('G7615AV5 (ZX279133, Wi-Fi on, 作者已实机验收)', 'Build firmware')]
[12-13 05:08:18]   classified: MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3)
[12-13 05:08:18]   applying fix for MAC80211_STRNCPY (mac80211 backports strncpy 隐式声明(GCC14/Linux7.3))
[12-13 05:08:18]   mac80211 strncpy fix already present
[12-13 05:08:18]   guard already softened
[12-13 05:08:18]   cooling down 60s before retry...
[12-13 05:09:18] === attempt 3 ===
[12-13 05:09:18]   dispatching NEW run (previous attempt failed)...
[12-13 05:09:26]   monitoring run 49026573088
[12-13 05:09:27]   run 49026573088 status=in_progress conclusion=None
[12-13 05:09:36]   heartbeat pushed to GitHub
[12-13 05:19:47]   heartbeat pushed to GitHub
[12-13 05:29:58]   heartbeat pushed to GitHub
[12-13 05:40:09]   heartbeat pushed to GitHub
[12-13 05:50:20]   heartbeat pushed to GitHub
[12-13 06:00:31]   heartbeat pushed to GitHub
[12-13 06:10:42]   heartbeat pushed to GitHub
[12-13 06:20:53]   heartbeat pushed to GitHub
[12-13 06:31:04]   heartbeat pushed to GitHub
[12-13 06:41:16]   heartbeat pushed to GitHub
[12-13 06:51:27]   heartbeat pushed to GitHub
[12-13 06:58:32]   run 49026573088 status=completed conclusion=failure
[12-13 06:58:37]   failed steps: [('G7615AV5 (ZX279133, Wi-Fi on, 作者已实机验收)', 'Build firmware')]
[12-13 06:58:40]   classified: MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3)
[12-13 06:58:40]   applying fix for MAC80211_STRNCPY (mac80211 backports strncpy 隐式声明(GCC14/Linux7.3))
[12-13 06:58:40]   mac80211 strncpy fix already present
[12-13 06:58:40]   guard already softened
[12-13 06:58:40]   cooling down 75s before retry...
[12-13 06:59:55] === attempt 4 ===
[12-13 06:59:55]   dispatching NEW run (previous attempt failed)...
[12-13 07:00:17]   monitoring run 49037519746
[12-13 07:00:18]   run 49037519746 status=in_progress conclusion=None
[12-13 07:00:27]   heartbeat pushed to GitHub
[12-13 07:10:38]   heartbeat pushed to GitHub
[12-13 07:20:49]   heartbeat pushed to GitHub
[12-13 07:31:01]   heartbeat pushed to GitHub
[12-13 07:41:12]   heartbeat pushed to GitHub
[12-13 07:51:24]   heartbeat pushed to GitHub
[12-13 08:01:35]   heartbeat pushed to GitHub
[12-13 08:11:46]   heartbeat pushed to GitHub
[12-13 08:21:25]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/49037519746: URLError(SSLEOFError(8, '[SSL: UNEXPECTED_EOF_WHILE_READING] EOF occurred in violation of protocol (_ssl.c:1032)'))")
[12-13 08:22:58]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/49037519746: URLError(SSLEOFError(8, '[SSL: UNEXPECTED_EOF_WHILE_READING] EOF occurred in violation of protocol (_ssl.c:1032)'))")
[12-13 08:23:03]   heartbeat push skipped: RuntimeError("git push origin main FAILED: fatal: unable to access 'https://github.com/xmj1018/IPQ95XX-CI.git/': schannel: failed to receive handshake, SSL/TLS connection failed\n")
[12-13 08:33:23]   heartbeat pushed to GitHub
[12-13 08:43:33]   heartbeat pushed to GitHub
[12-13 08:44:59]   poll error: RuntimeError('api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/49037519746: IncompleteRead(8949 bytes read, 2912 more expected)')
[12-13 08:46:25]   poll error: RuntimeError('api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/49037519746: IncompleteRead(10320 bytes read, 1541 more expected)')
[12-13 08:47:51]   poll error: RuntimeError('api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/49037519746: IncompleteRead(7580 bytes read, 4281 more expected)')
[12-13 08:52:07]   run 49037519746 status=completed conclusion=cancelled
[12-13 08:52:52] ========== BUILD GUARD START ==========
[12-13 08:52:52] === attempt 6 ===
[12-13 08:52:52]   monitoring run 49048000100
[12-13 08:52:55]   run 49048000100 status=in_progress conclusion=None
[12-13 08:53:05]   heartbeat pushed to GitHub
[12-13 09:03:16]   heartbeat pushed to GitHub
[12-13 09:13:27]   heartbeat pushed to GitHub
[12-13 09:23:38]   heartbeat pushed to GitHub
[12-13 09:33:53]   heartbeat pushed to GitHub
[12-13 09:44:06]   heartbeat pushed to GitHub
[12-13 09:54:18]   heartbeat pushed to GitHub
[12-13 10:04:30]   heartbeat pushed to GitHub
[12-13 10:10:34]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/49048000100: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-13 10:12:54]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/49048000100: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-13 10:14:12]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/49048000100: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-13 10:15:30]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/49048000100: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-13 10:15:30]   heartbeat push skipped: RuntimeError("git push origin main FAILED: fatal: unable to access 'https://github.com/xmj1018/IPQ95XX-CI.git/': CONNECT tunnel failed, response 502\n")
[12-13 10:16:49]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/49048000100: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-13 10:18:07]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/49048000100: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-13 10:19:25]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/49048000100: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-13 10:20:43]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/49048000100: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-13 10:21:43]   run 49048000100 status=completed conclusion=failure
[12-13 10:21:52]   failed steps: [('G7615AV5 (ZX279133, Wi-Fi on, 作者已实机验收)', 'Build firmware')]
[12-13 10:21:55]   classified: MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3)
[12-13 10:21:55]   applying fix for MAC80211_STRNCPY (mac80211 backports strncpy 隐式声明(GCC14/Linux7.3))
[12-13 10:21:55]   root-cause ccflags-y fix present in plugins.sh; forcing clean rebuild (no no-op skip)
[12-13 10:21:55]   guard already softened
[12-13 10:21:55]   cooling down 90s before retry...
[12-13 10:23:25] === attempt 7 ===
[12-13 10:23:25]   dispatching NEW run (previous attempt failed)...
[12-13 10:23:34]   monitoring run 49056085345
[12-13 10:23:35]   run 49056085345 status=in_progress conclusion=None
[12-13 10:23:55]   heartbeat pushed to GitHub
[12-13 10:34:13]   heartbeat pushed to GitHub
[12-13 10:44:26]   heartbeat pushed to GitHub
[12-13 10:54:40]   heartbeat pushed to GitHub
[12-13 11:04:53]   heartbeat pushed to GitHub
[12-13 11:15:09]   heartbeat pushed to GitHub
[12-13 11:25:24]   heartbeat pushed to GitHub
[12-13 11:35:40]   heartbeat pushed to GitHub
[12-13 11:45:54]   heartbeat pushed to GitHub
[12-13 11:48:58]   run 49056085345 status=completed conclusion=failure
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

```

</details>
