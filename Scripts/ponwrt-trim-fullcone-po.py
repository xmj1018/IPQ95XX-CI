#!/usr/bin/env python3
"""剔除 czghzh/openwrt 基座里 luci fullcone patch 中针对 zh_Hans/firewall.po 的翻译 hunk。

官方最新 luci feed 的 firewall.po 行号已漂移，该 hunk（纯中文翻译，两条 msgid/msgstr）
打不上会让 `scripts/feeds update -a` 返回 1，导致编译在第一道门槛中止。删掉这一个 hunk
不影响 fullcone NAT 功能（前两个功能 hunk：rpcd ucode 探测、zones.js 开关照常应用）。

用法: python3 ponwrt-trim-fullcone-po.py <wrt根目录，默认 .>
"""
import os
import re
import sys

PATCH_REL = os.path.join("patches", "feeds", "luci", "001-luci-add-fullcone-nat-option.patch")
DROP_MARK = "applications/luci-app-firewall/po/"


def main():
    root = sys.argv[1] if len(sys.argv) > 1 else "."
    path = os.path.join(root, PATCH_REL)
    if not os.path.exists(path):
        print("[trim-fullcone-po] patch not present, nothing to do:", path)
        return 0

    with open(path, encoding="utf-8", errors="replace") as fh:
        text = fh.read()

    heads = [m.start() for m in re.finditer(r"(?m)^--- a/", text)]
    if not heads:
        print("[trim-fullcone-po] no '--- a/' sections found, leave patch as-is")
        return 0

    kept = text[: heads[0]]
    dropped = []
    for i, h in enumerate(heads):
        end = heads[i + 1] if i + 1 < len(heads) else len(text)
        seg = text[h:end]
        first = seg.splitlines()[0] if seg.splitlines() else ""
        if DROP_MARK in first or DROP_MARK in "\n".join(seg.splitlines()[:3]):
            dropped.append(first)
            continue
        kept += seg

    if not dropped:
        print("[trim-fullcone-po] no po hunk to drop, patch unchanged")
        return 0

    with open(path, "w", encoding="utf-8", newline="\n") as fh:
        fh.write(kept)

    print("[trim-fullcone-po] dropped hunks:")
    for d in dropped:
        print("   -", d)
    print("[trim-fullcone-po] patch trimmed OK:", path)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
