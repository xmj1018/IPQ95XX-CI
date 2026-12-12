# G7615V1 编译进度（守护进程自动更新）

> 本文件由后台守护进程自动推送，打开即可看到最新状态。固件在本仓库 **Releases** 页下载。

- 状态：**🔄 自动编译/修复中**
- 本次尝试：第 2 次（最多 14 次）
- 当前 GitHub run：`48935445003`
- 最近更新：2026-12-12 14:00:12
- 已降级插件：无

## 失败与修复历史

| 尝试 | run id | 失败类型 | 详情 |
|---|---|---|---|
| 1 | 48839534850 | MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3) |
| 2 | 48854149613 | MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3) |
| 3 | 48868372158 | MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3) |
| 4 | 48884082464 | MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3) |
| 5 | 48896522443 | MANUAL_FIX | 强制 include linux/string.h 修复 strncpy；取消旧 run 重新编译 |
| 6 | 48896522443 | CONFIG_GUARD_MISS | 缺包校验中止: PACKAGE_luci-app-honk, PACKAGE_honk |
| 0 | ? | ? | 根治 strncpy: 内核 KCFLAGS -include linux/string.h；恢复 HONK；禁用阉割保底 |
| 2 | 48901442241 | MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3) |
| 3 | 48911462190 | MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3) |
| RESET | - | MANUAL_FIX | 源码级 strncpy include 已固化进 workflow，重置守护重新派发 |
| 1 | 48924370883 | MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3) |

---

<details><summary>展开完整运行日志</summary>

```

ed conclusion=None
[12-12 05:56:42]   heartbeat pushed to GitHub
[12-12 05:57:43]   run 48884082464 status=in_progress conclusion=None
[12-12 06:06:58]   heartbeat pushed to GitHub
[12-12 06:17:10]   heartbeat pushed to GitHub
[12-12 06:27:23]   heartbeat pushed to GitHub
[12-12 06:37:35]   heartbeat pushed to GitHub
[12-12 06:47:48]   heartbeat pushed to GitHub
[12-12 06:58:00]   heartbeat pushed to GitHub
[12-12 07:08:16]   heartbeat pushed to GitHub
[12-12 07:15:22]   run 48884082464 status=completed conclusion=failure
[12-12 07:15:28]   failed steps: [('G7615V1 (ZX279132, Wi-Fi on)', 'Build firmware')]
[12-12 07:15:30]   classified: MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3)
[12-12 07:15:30]   applying fix for MAC80211_STRNCPY (mac80211 backports strncpy 隐式声明(GCC14/Linux7.3))
[12-12 07:15:30]   mac80211 strncpy fix already present
[12-12 07:15:30]   guard already softened
[12-12 07:15:30]   attempt>=4: progressive downgrade of optional plugins to secure a firmware
[12-12 07:15:35]   committed+pushed: guard: autofix MAC80211_STRNCPY (attempt 4) | synced log/status to GitHub
[12-12 07:15:35]   cooling down 90s before retry...
[12-12 07:17:05] === attempt 5 ===
[12-12 07:17:05]   dispatching NEW run (previous attempt failed)...
[12-12 07:17:14]   monitoring run 48896522443
[12-12 07:17:15]   run 48896522443 status=in_progress conclusion=None
[12-12 07:17:25]   heartbeat pushed to GitHub
[12-12 07:27:36]   heartbeat pushed to GitHub
[12-12 07:37:52]   heartbeat pushed to GitHub
[12-12 07:44:53] ========== BUILD GUARD START ==========
[12-12 07:44:53] === attempt 6 ===
[12-12 07:44:53]   monitoring run 48896522443
[12-12 07:44:56]   run 48896522443 status=completed conclusion=cancelled
[12-12 07:45:02]   failed steps: []
[12-12 07:45:04]   classified: CONFIG_GUARD_MISS | 缺包校验中止: PACKAGE_luci-app-honk, PACKAGE_honk
[12-12 07:45:04]   applying fix for CONFIG_GUARD_MISS (缺包校验中止: PACKAGE_luci-app-honk, PACKAGE_honk)
[12-12 07:45:04]   guard already softened
[12-12 07:45:04]   cooling down 120s before retry...
[12-12 07:48:12] ========== BUILD GUARD START ==========
[12-12 07:48:12] === attempt 7 ===
[12-12 07:48:12]   monitoring run 48900811476
[12-12 07:48:15]   run 48900811476 status=in_progress conclusion=None
[12-12 07:48:26]   heartbeat pushed to GitHub
[12-12 07:52:49] ========== BUILD GUARD START ==========
[12-12 07:52:49] === attempt 1 ===
[12-12 07:52:49]   monitoring run 48901442241
[12-12 07:52:51]   run 48901442241 status=in_progress conclusion=None
[12-12 07:52:51]   status push skipped: TypeError('%d format: a real number is required, not str')
[12-12 07:52:51]   heartbeat push skipped: TypeError('%d format: a real number is required, not str')
[12-12 07:53:19] ========== BUILD GUARD START ==========
[12-12 07:53:19] === attempt 2 ===
[12-12 07:53:19]   monitoring run 48901442241
[12-12 07:53:21]   run 48901442241 status=in_progress conclusion=None
[12-12 07:53:32]   heartbeat pushed to GitHub
[12-12 08:03:44]   heartbeat pushed to GitHub
[12-12 08:08:15]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48901442241: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 08:09:33]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48901442241: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 08:10:51]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48901442241: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 08:12:09]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48901442241: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 08:13:27]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48901442241: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 08:14:45]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48901442241: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 08:14:46]   heartbeat push skipped: RuntimeError("git push origin main FAILED: fatal: unable to access 'https://github.com/xmj1018/IPQ95XX-CI.git/': CONNECT tunnel failed, response 502\n")
[12-12 08:16:04]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48901442241: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 08:17:22]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48901442241: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 08:18:40]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48901442241: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 08:25:50]   heartbeat pushed to GitHub
[12-12 08:36:03]   heartbeat pushed to GitHub
[12-12 08:46:15]   heartbeat pushed to GitHub
[12-12 08:56:28]   heartbeat pushed to GitHub
[12-12 09:06:42]   heartbeat pushed to GitHub
[12-12 09:11:47]   run 48901442241 status=completed conclusion=failure
[12-12 09:11:53]   failed steps: [('G7615V1 (ZX279132, Wi-Fi on)', 'Build firmware')]
[12-12 09:11:56]   classified: MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3)
[12-12 09:11:56]   applying fix for MAC80211_STRNCPY (mac80211 backports strncpy 隐式声明(GCC14/Linux7.3))
[12-12 09:11:56]   mac80211 strncpy fix already present
[12-12 09:11:56]   guard already softened
[12-12 09:11:56]   cooling down 150s before retry...
[12-12 09:14:26] === attempt 3 ===
[12-12 09:14:26]   dispatching NEW run (previous attempt failed)...
[12-12 09:14:38]   monitoring run 48911462190
[12-12 09:14:39]   run 48911462190 status=in_progress conclusion=None
[12-12 09:14:49]   heartbeat pushed to GitHub
[12-12 09:25:02]   heartbeat pushed to GitHub
[12-12 09:35:15]   heartbeat pushed to GitHub
[12-12 09:45:28]   heartbeat pushed to GitHub
[12-12 09:55:42]   heartbeat pushed to GitHub
[12-12 10:05:56]   heartbeat pushed to GitHub
[12-12 10:16:10]   heartbeat pushed to GitHub
[12-12 10:26:25]   heartbeat pushed to GitHub
[12-12 10:36:40]   heartbeat pushed to GitHub
[12-12 10:46:56]   heartbeat pushed to GitHub
[12-12 10:57:24]   heartbeat pushed to GitHub
[12-12 11:07:42]   heartbeat pushed to GitHub
[12-12 11:08:42]   run 48911462190 status=completed conclusion=failure
[12-12 11:08:48]   failed steps: [('G7615V1 (ZX279132, Wi-Fi on)', 'Build firmware')]
[12-12 11:08:53]   classified: MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3)
[12-12 11:08:53]   applying fix for MAC80211_STRNCPY (mac80211 backports strncpy 隐式声明(GCC14/Linux7.3))
[12-12 11:08:53]   mac80211 strncpy fix already present
[12-12 11:08:53]   guard already softened
[12-12 11:08:53]   cooling down 165s before retry...
[12-12 11:11:38] === attempt 4 ===
[12-12 11:11:38]   dispatching NEW run (previous attempt failed)...
[12-12 11:11:55]   monitoring run 48923671581
[12-12 11:11:55]   run 48923671581 status=in_progress conclusion=None
[12-12 11:12:04]   heartbeat pushed to GitHub
[12-12 11:19:14] ========== BUILD GUARD START ==========
[12-12 11:19:14] === attempt 1 ===
[12-12 11:19:14]   monitoring run 48924370883
[12-12 11:19:16]   run 48924370883 status=in_progress conclusion=None
[12-12 11:19:27]   heartbeat pushed to GitHub
[12-12 11:25:19]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 11:29:57]   heartbeat pushed to GitHub
[12-12 11:31:57]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 11:40:45]   heartbeat pushed to GitHub
[12-12 11:51:21]   heartbeat pushed to GitHub
[12-12 11:58:21]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:00:40]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:01:58]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:01:59]   heartbeat push skipped: RuntimeError("git push origin main FAILED: fatal: unable to access 'https://github.com/xmj1018/IPQ95XX-CI.git/': CONNECT tunnel failed, response 502\n")
[12-12 12:03:17]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:04:35]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:05:53]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:07:11]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:08:29]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:09:47]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:11:05]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:12:23]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:12:23]   heartbeat push skipped: RuntimeError("git push origin main FAILED: fatal: unable to access 'https://github.com/xmj1018/IPQ95XX-CI.git/': CONNECT tunnel failed, response 502\n")
[12-12 12:13:42]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:15:00]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:16:18]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:17:36]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:18:54]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:20:12]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:21:30]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:22:48]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:22:48]   heartbeat push skipped: RuntimeError("git push origin main FAILED: fatal: unable to access 'https://github.com/xmj1018/IPQ95XX-CI.git/': CONNECT tunnel failed, response 502\n")
[12-12 12:24:06]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:25:24]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:26:42]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:28:01]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:29:19]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:30:37]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:31:55]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:33:13]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:33:13]   heartbeat push skipped: RuntimeError("git push origin main FAILED: fatal: unable to access 'https://github.com/xmj1018/IPQ95XX-CI.git/': CONNECT tunnel failed, response 502\n")
[12-12 12:34:31]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:35:49]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:37:07]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:38:25]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:39:43]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:41:01]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:42:19]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:43:50]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:44:02]   heartbeat push skipped: RuntimeError("git push origin main FAILED: fatal: unable to access 'https://github.com/xmj1018/IPQ95XX-CI.git/': CONNECT tunnel failed, response 502\n")
[12-12 12:45:27]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:46:45]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:48:03]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:49:21]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:50:39]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:51:57]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:53:15]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:54:33]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:54:34]   heartbeat push skipped: RuntimeError("git push origin main FAILED: fatal: unable to access 'https://github.com/xmj1018/IPQ95XX-CI.git/': CONNECT tunnel failed, response 502\n")
[12-12 12:55:52]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:57:10]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:58:28]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 12:59:46]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 13:01:17]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 13:02:59]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 13:04:21]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 13:05:39]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 13:05:40]   heartbeat push skipped: RuntimeError("git push origin main FAILED: fatal: unable to access 'https://github.com/xmj1018/IPQ95XX-CI.git/': CONNECT tunnel failed, response 502\n")
[12-12 13:06:58]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 13:08:16]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 13:09:34]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 13:10:52]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 13:12:10]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48924370883: URLError(OSError('Tunnel connection failed: 502 Bad Gateway'))")
[12-12 13:13:12]   run 48924370883 status=completed conclusion=failure
[12-12 13:13:18]   failed steps: [('G7615V1 (ZX279132, Wi-Fi on)', 'Build firmware')]
[12-12 13:14:53]   classified: MAC80211_STRNCPY | mac80211 backports strncpy 隐式声明(GCC14/Linux7.3)
[12-12 13:14:53]   applying fix for MAC80211_STRNCPY (mac80211 backports strncpy 隐式声明(GCC14/Linux7.3))
[12-12 13:14:53]   mac80211 strncpy fix already present
[12-12 13:14:53]   guard already softened
[12-12 13:14:53]   cooling down 180s before retry...
[12-12 13:17:53] === attempt 2 ===
[12-12 13:17:53]   dispatching NEW run (previous attempt failed)...
[12-12 13:18:11]   monitoring run 48935445003
[12-12 13:18:12]   run 48935445003 status=in_progress conclusion=None
[12-12 13:18:25]   heartbeat pushed to GitHub
[12-12 13:21:49]   poll error: RuntimeError("api failed /repos/xmj1018/IPQ95XX-CI/actions/runs/48935445003: URLError(SSLEOFError(8, '[SSL: UNEXPECTED_EOF_WHILE_READING] EOF occurred in violation of protocol (_ssl.c:1032)'))")
[12-12 13:29:23]   heartbeat pushed to GitHub
[12-12 13:39:44]   heartbeat pushed to GitHub
[12-12 13:50:01]   heartbeat pushed to GitHub

```

</details>
