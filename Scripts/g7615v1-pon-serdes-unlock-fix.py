#!/usr/bin/env python3
"""
G7615V1 (ZX279132) XG-PON SerDes unlock A/B fix  —  fxfall/ZWRT issue #278
============================================================================
上游 issue #278 (fxfall 本人 2026-12-16 定位):
  ZWRT 原生 PON 驱动在 target/linux/zte/patches-7.3/420-net-zx279133-pon.patch
  里引入下面这行条件:

      if (!pon->is_zx279132 || zx279133_pon_mode_is_epon(mode))
              zx279133_pon_serdes_unlock(pon);

  对 ZX279132 (G7615V1) 的 XG-PON/XGS-PON 模式, is_zx279132=1 且非 epon,
  条件为假 -> 跳过 zx279133_pon_serdes_unlock() -> 上行 SerDes TX 不解锁
  -> ploam_tx=0 -> 永久卡 O3, 到不了 O5。

A/B 修复: 让该调用无条件执行 (改成 if (1) ...), 保持"两行结构 + 行数不变",
不破坏 420.patch 的 hunk 头 (@@ -0,0 +1,9047 @@), 也不改任何寄存器数值。

必须同时改两个文件:
  1) 420.patch : 真正引入该行的新增行 (前缀 '+')
  2) 738.patch : 引用同一行的上下文行 (前缀 ' ')  — 不同步改会让 738 因上下文
     失配而 patch 失败。

用法: python3 g7615v1-pon-serdes-unlock-fix.py <wrt-root>
幂等: 重复执行安全 (已改过则 SKIP)。任一处命中数!=1 立即中止, 绝不产出废包。
"""
import sys
import pathlib

OLD_COND = "if (!pon->is_zx279132 || zx279133_pon_mode_is_epon(mode))"
NEW_COND = "if (1) /* A/B fix fxfall#278: unlock SerDes for ZX279132 XG-PON */"
CALL_LINE = "zx279133_pon_serdes_unlock(pon);"

# 文件 -> 该行在 patch 里的前缀字符 (+: 新增行 / 空格: 上下文行)
TARGETS = {
    "420-net-zx279133-pon.patch": "+",
    "738-net-zx279133-gpon-dual-bob-and-omci-crc.patch": " ",
}


def main() -> int:
    if len(sys.argv) != 2:
        print("usage: g7615v1-pon-serdes-unlock-fix.py <wrt-root>")
        return 2
    root = pathlib.Path(sys.argv[1])
    pdir = root / "target/linux/zte/patches-7.3"
    if not pdir.is_dir():
        print(f"ERROR: patch 目录不存在: {pdir}")
        return 1

    for name, prefix in TARGETS.items():
        path = pdir / name
        if not path.is_file():
            print(f"ERROR: 找不到 patch: {path}")
            return 1
        text = path.read_text(encoding="utf-8")
        lines = text.splitlines(keepends=True)

        old_line = prefix + "\t" + OLD_COND
        new_line = prefix + "\t" + NEW_COND
        done_line = prefix + "\t" + "if (1) /* A/B fix fxfall#278"

        old_hits = [i for i, l in enumerate(lines) if l.rstrip("\n") == old_line]
        done_hits = [i for i, l in enumerate(lines) if l.rstrip("\n").startswith(done_line)]

        if len(old_hits) == 0 and len(done_hits) == 1:
            # 校验 Next 行仍在, 确认之前已正确改过
            i = done_hits[0]
            nxt = lines[i + 1].rstrip("\n") if i + 1 < len(lines) else ""
            if nxt != prefix + "\t\t" + CALL_LINE:
                print(f"ERROR: {name} 已标记修复但下一行不是 unlock 调用 ({nxt!r})")
                return 1
            print(f"SKIP: {name} 已包含 A/B 修复, 无需重复")
            continue

        if len(old_hits) != 1:
            print(f"ERROR: {name} 条件行命中 {len(old_hits)} 次 (期望 1), 上游结构变了, 拒绝盲改")
            for i in old_hits[:5]:
                print(f"  L{i+1}: {lines[i]!r}")
            return 1

        i = old_hits[0]
        nxt = lines[i + 1].rstrip("\n") if i + 1 < len(lines) else ""
        if nxt != prefix + "\t\t" + CALL_LINE:
            print(f"ERROR: {name} 条件行下一行不是 unlock 调用 ({nxt!r}), 拒绝盲改")
            return 1

        lines[i] = new_line + "\n"
        path.write_text("".join(lines), encoding="utf-8", newline="")

        # 回读复核: 行数不变 + 新行 + 调用行都在
        chk = path.read_text(encoding="utf-8").splitlines()
        if len(chk) != len(lines):
            print(f"ERROR: {name} 行数变化, 拒绝继续")
            return 1
        if chk[i].rstrip("\n") != new_line or (
            i + 1 >= len(chk) or chk[i + 1].rstrip("\n") != prefix + "\t\t" + CALL_LINE
        ):
            print(f"ERROR: {name} 修复回读校验失败")
            return 1
        print(f"OK: {name} L{i+1} serdes_unlock 改为无条件调用 (行数 {len(chk)} 不变)")

    print("PASS: G7615V1 XG-PON SerDes 解锁 A/B 修复已落地 (待真机验证 O5)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
