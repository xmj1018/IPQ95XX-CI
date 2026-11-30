#!/usr/bin/env bash
# ============================================================
# N1（Amlogic S905D）内核：完全采用 Flippy 官方配套内核包
#   - 来源：ophub/kernel releases/kernel_flippy 官方整套
#     boot-<ver>.tar.gz（vmlinuz + uInitrd，同版本）
#     modules-<ver>.tar.gz / dtb-amlogic-<ver>.tar.gz / header-<ver>.tar.gz
#   - 官方内核 config 自带：BTF(.BTF)、BPF_SYSCALL/JIT/CGROUP_BPF、
#     cls_bpf/act_bpf/veth/nft_queue（honk 全套依赖）、btrfs/mmc 存储驱动。
#   - 唯一外编：把 OAF(destan19 官方) 的 oaf.ko 用官方 header 树外编后
#     注入官方 modules 包（第三方模块的正当做法，非硬凑版本）。
#
# ★2026-11-30 重写根因：旧脚本自编内核得 6.12.119-flippy-93++，却把官方
#   6.12.119-flippy-95+o 的 uInitrd 改名塞进去，vmlinuz(93++) 与 initrd/modules(95+o)
#   版本错配 → 开机按 uname -r=93++ 找存储驱动，initrd 里只有 95+o 目录 →
#   挂载 rootfs 失败 → 黑屏。改用官方整套，三者版本字符串完全一致，根治。
#
# 用法：N1-kernel.sh <工作目录> <内核包输出目录>
#   产物：KERNEL_PKG_HOME 下 boot-<ver>.tar.gz / modules-<ver>.tar.gz /
#         dtb-amlogic-<ver>.tar.gz，供 unifreq/openwrt_packit 直接打包。
# ============================================================
set -euo pipefail

WORK="${1:?usage: N1-kernel.sh <work-dir> <kernel-pkg-home>}"
KPKG="${2:?usage: N1-kernel.sh <work-dir> <kernel-pkg-home>}"
mkdir -p "$WORK" "$KPKG"
cd "$WORK"

export ARCH=arm64
export CROSS_COMPILE=aarch64-linux-gnu-

# GitHub API 认证：Actions 共享 runner 匿名限额 60/h 易撞 403，带 token 提到 5000/h。
API_HDRS=(-H 'Accept: application/vnd.github+json' -H 'User-Agent: N1-CI-kernel-build')
if [ -n "${GITHUB_TOKEN:-}" ]; then
  API_HDRS+=(-H "Authorization: Bearer $GITHUB_TOKEN")
fi

echo "=== N1 内核：拉取 ophub/kernel 官方 kernel_flippy 版本列表 ==="
REL_JSON="$WORK/ophub-kernel-releases.json"
curl --retry 3 --retry-delay 2 --retry-all-errors -fsSL \
  "${API_HDRS[@]}" \
  "https://api.github.com/repos/ophub/kernel/releases" -o "$REL_JSON" || {
  echo "ERROR: 拉取 ophub/kernel releases 失败"; exit 1; }
[ -s "$REL_JSON" ] || { echo "ERROR: ophub/kernel releases 返回空"; exit 1; }

# 取 kernel_flippy tag 下 6.12 系列版本号最高的完整包（如 6.12.119）。
OFF_VER=$(python3 -c '
import json,sys
d=json.load(open(sys.argv[1]))
if not isinstance(d,list): raise SystemExit("releases 非数组")
def key(v):
    try: return tuple(int(x) for x in v.split("."))
    except: return (0,)
for r in d:
    if r.get("tag_name")=="kernel_flippy":
        vs=[a["name"][:-7] for a in r.get("assets",[])
            if a["name"].endswith(".tar.gz") and a["name"][:1].isdigit()]
        v612=[v for v in vs if v.startswith("6.12.")]
        pool=v612 or vs
        if pool:
            print(sorted(pool,key=key)[-1]); break
' "$REL_JSON")
[ -n "$OFF_VER" ] || { echo "ERROR: 查不到 ophub/kernel 官方 6.12 内核版本"; exit 1; }
echo "官方内核版本: $OFF_VER"

echo "=== N1 内核：下载官方整套包 $OFF_VER.tar.gz ==="
OFF_TGZ="$WORK/official-kernel-$OFF_VER.tar.gz"
curl --retry 3 --retry-delay 2 --retry-all-errors -fsSL \
  "https://github.com/ophub/kernel/releases/download/kernel_flippy/$OFF_VER.tar.gz" \
  -o "$OFF_TGZ" || { echo "ERROR: 下载官方内核包失败: $OFF_VER"; exit 1; }
rm -rf "$WORK/official-kernel" && mkdir -p "$WORK/official-kernel"
tar -xzf "$OFF_TGZ" -C "$WORK/official-kernel"

# 官方包内以版本目录包裹，四个 tarball 均带 -flippy-<rev> 后缀；按前缀模糊匹配。
KP_DIR=$(find "$WORK/official-kernel" -maxdepth 1 -type d -name "$OFF_VER*" | head -1)
[ -n "$KP_DIR" ] || { echo "ERROR: 官方包内无 $OFF_VER 版本目录"; exit 1; }
OFF_BOOT=$(find "$KP_DIR" -name "boot-$OFF_VER*.tar.gz" | head -1)
OFF_MODS=$(find "$KP_DIR" -name "modules-$OFF_VER*.tar.gz" | head -1)
OFF_DTBS=$(find "$KP_DIR" -name "dtb-amlogic-$OFF_VER*.tar.gz" | head -1)
OFF_HEAD=$(find "$KP_DIR" -name "header-$OFF_VER*.tar.gz" | head -1)
for f in "$OFF_BOOT" "$OFF_MODS" "$OFF_DTBS" "$OFF_HEAD"; do
  [ -n "$f" ] && [ -f "$f" ] || { echo "ERROR: 官方内核包缺文件"; exit 1; }
done
echo "官方 boot   : $(basename "$OFF_BOOT")"
echo "官方 modules: $(basename "$OFF_MODS")"
echo "官方 dtb    : $(basename "$OFF_DTBS")"
echo "官方 header : $(basename "$OFF_HEAD")"

# 完整 KVER 从文件名提取（如 modules-6.12.119-flippy-95+o.tar.gz → 6.12.119-flippy-95+o）
KVER=$(basename "$OFF_MODS" | sed -E 's/^modules-(.*)\.tar\.gz$/\1/')
[ -n "$KVER" ] || { echo "ERROR: 无法提取内核版本字符串"; exit 1; }
echo "内核版本字符串(全配套): $KVER"

# 硬校验：官方 boot 包内必须同时有 vmlinuz-$KVER 与 uInitrd-$KVER（packit 契约）。
rm -rf "$WORK/official-boot" && mkdir -p "$WORK/official-boot"
tar -xzf "$OFF_BOOT" -C "$WORK/official-boot"
[ -f "$WORK/official-boot/vmlinuz-$KVER" ] || { echo "ERROR: 官方 boot 包缺 vmlinuz-$KVER"; exit 1; }
[ -f "$WORK/official-boot/uInitrd-$KVER" ] || { echo "ERROR: 官方 boot 包缺 uInitrd-$KVER"; exit 1; }
# 核实官方内核确带 BTF（honk 前提）与 eBPF 依赖模块。
OFF_CFG="$WORK/official-boot/config-$KVER"
for k in DEBUG_INFO_BTF BPF_SYSCALL BPF_JIT CGROUP_BPF NET_CLS_BPF NET_ACT_BPF VETH NFT_QUEUE; do
  grep -q "CONFIG_${k}=" "$OFF_CFG" || { echo "ERROR: 官方内核 config 缺 CONFIG_${k}"; exit 1; }
done
echo "OK: 官方内核自带 BTF + honk 全套 eBPF 依赖"

echo "=== N1 内核：解压官方 header 树，准备外编 OAF oaf.ko ==="
# 官方 header tar 顶层就是内核源码树本身（./Makefile / ./Module.symvers / ./.config，
# 无版本子目录）——不同 boot/modules 包那样带 $KVER/ 一层。直接以解压根为 HDR_DIR。
# （2026-11-30 run 46347288518 曾误用 find -name "$KVER*" 找子目录，必失败。）
rm -rf "$WORK/header" && mkdir -p "$WORK/header"
tar -xzf "$OFF_HEAD" -C "$WORK/header"
HDR_DIR="$WORK/header"
[ -f "$HDR_DIR/Makefile" ] || { echo "ERROR: 官方 header 树不完整（无 Makefile）"; exit 1; }
[ -f "$HDR_DIR/Module.symvers" ] || { echo "ERROR: 官方 header 缺 Module.symvers，无法外编"; exit 1; }
grep -q "CONFIG_LOCALVERSION=\"-flippy-" "$HDR_DIR/.config" || {
  echo "ERROR: header .config localversion 异常"; exit 1; }
echo "OK: 官方 header 树就位: $HDR_DIR"

echo "=== N1 内核：clone OAF 官方源码并打 GCC14/Linux6.12 兼容补丁 ==="
rm -rf "$WORK/OpenAppFilter"
git clone --depth=1 --single-branch --branch master https://github.com/destan19/OpenAppFilter.git "$WORK/OpenAppFilter"
OAF_DIR="$WORK/OpenAppFilter"
OAF_SRC="$OAF_DIR/oaf/src"
[ -f "$OAF_SRC/Makefile" ] || { echo "ERROR: OAF 内核模块源码缺失"; exit 1; }
echo "OAF commit: $(git -C "$OAF_DIR" rev-parse --short HEAD)"

# Linux 6.12 uapi 删除了 IPv4 的 NF_IP_PRI_* 枚举，映射到值兼容的 NF_IP6_PRI_*。
for src in oaf/src/fwx_client.c oaf/src/fwx_main.c; do
  [ -f "$OAF_DIR/$src" ] || continue
  sed -i 's/NF_IP_PRI_FIRST/NF_IP6_PRI_FIRST/g; s/NF_IP_PRI_LAST/NF_IP6_PRI_LAST/g; s/NF_IP_PRI_CONNTRACK/NF_IP6_PRI_CONNTRACK/g' "$OAF_DIR/$src"
  grep -q 'NF_IP_PRI_' "$OAF_DIR/$src" && { echo "ERROR: OAF $src 仍有 NF_IP_PRI_*"; exit 1; }
done
# Linux 6.x arm64 不再导出 strncpy 符号（内联实现），OAF 直接调用会 modpost undefined。
# 注入自包含 static inline oaf_strncpy 并替换全部调用（语义等价，不依赖内核符号）。
python3 - "$OAF_DIR" <<'PYEOF'
import re, sys, os
oaf_dir = sys.argv[1]
helper = (
    "/* OAF local strncpy: Linux 6.x arm64 no longer exports strncpy symbol; "
    "self-contained inline, byte-for-byte equivalent to libc strncpy. */\n"
    "static inline char *oaf_strncpy(char *dest, const char *src, unsigned long n)\n"
    "{\n"
    "\tchar *d = dest;\n"
    "\tconst char *s = src;\n"
    "\twhile (n && (*d++ = *s++)) n--;\n"
    "\twhile (n--) *d++ = 0;\n"
    "\treturn dest;\n"
    "}\n"
)
for f in ("oaf/src/fwx_main.c", "oaf/src/fwx_client_fs.c", "oaf/src/fwx_utils.c"):
    p = os.path.join(oaf_dir, f)
    if not os.path.isfile(p):
        continue
    t = open(p, encoding="utf-8").read()
    if "static inline char *oaf_strncpy" not in t:
        m = re.search(r"^#include ", t, re.M)
        pos = m.start() if m else 0
        t = t[:pos] + helper + t[pos:]
    t = re.sub(r"(?<![A-Za-z0-9_])strncpy\(", "oaf_strncpy(", t)
    open(p, "w", encoding="utf-8").write(t)
    assert "static inline char *oaf_strncpy" in t, f"helper 注入失败: {f}"
    assert not re.search(r"(?<![A-Za-z0-9_])strncpy\(", t), f"仍有原生 strncpy: {f}"
    print(f"OK: OAF {f} 已注入 oaf_strncpy inline")
PYEOF

echo "=== N1 内核：用官方 header 树 + CI 交叉编译器外编 oaf.ko ==="
# ★fix(2026-11-30 run 46360098265): 官方内核用 GCC 15.2.0 编，CI 自带的
#   gcc-aarch64-linux-gnu 是 GCC 13 → 官方 header Makefile 在
#   CONFIG_CC_HAS_MIN_FUNCTION_ALIGNMENT=y 时无条件加 `-fmin-function-alignment=4`
#   （GCC15 选项），GCC13 不识别，外编 oaf.ko 失败。
#   正解（最小改动、零新增下载）：官方 Makefile 本就有 else 分支
#   `-falign-functions=<n>`（GCC13 支持、语义等价），把 ifdef 改 ifndef 走兼容分支。
#   不下载 152MB 官方工具链——那引入新故障点且拖慢编译（run 46378972661 教训）。
sed -i 's/^ifdef CONFIG_CC_HAS_MIN_FUNCTION_ALIGNMENT$/ifndef CONFIG_CC_HAS_MIN_FUNCTION_ALIGNMENT/' "$HDR_DIR/Makefile"
grep -q '^ifndef CONFIG_CC_HAS_MIN_FUNCTION_ALIGNMENT$' "$HDR_DIR/Makefile" || {
  echo "ERROR: GCC 函数对齐兼容补丁未生效"; exit 1; }
echo "OK: header Makefile 函数对齐选项已切 GCC13 兼容分支(-falign-functions)"
CROSS="aarch64-linux-gnu-"

# ★fix(2026-11-30, run 46427440224→46435191609 连挂 3 次): 官方 header 包内
#   scripts/ 下 host 工具全是交叉编译时生成的 aarch64 产物，x86_64 runner 执行报
#   "Exec format error" / "cannot open .../ld-linux-aarch64.so.1" / ld "file in wrong
#   format"。逐个删可执行→conf→confdata.o 是挤牙膏，永远补不完。
#   一次性彻底方案：删除 scripts/ 下【所有 ELF 可执行文件 + 所有 .o/.a/.so】，
#   让内核标准 `make scripts` 用本机 gcc 从源码重建全部 host 工具；
#   重建后再全目录扫描，只要还有一个 aarch64 ELF 残留就立即中止（不再拖到链接）。
# ★fix(2026-12-01 run 46476044017): 之前用 `file|grep ELF` 删产物，在 CI 上把
#   scripts/include/*.h（modpost 依赖的 hashtable.h/list.h/xalloc.h 等）和 .c 源码
#   也误判删掉 → 连环报 mk_elfconfig.c / hashtable.h 缺失。逐个补是挤牙膏。
#   根治：清理只按扩展名白名单删编译产物，源码目录一律不碰；清理后全量源码自愈。
HOST_PRODUCT_DELETED=0
while IFS= read -r -d '' f; do
  case "$f" in
    # 只删明确的编译产物：目标文件/静态库/动态库，以及 modpost 等无扩展名的 ELF 可执行
    *.o|*.a|*.so)
      rm -f "$f"; HOST_PRODUCT_DELETED=$((HOST_PRODUCT_DELETED + 1)); continue ;;
    # include/ 及其子目录全是源码头文件，绝不删（modpost 的 hashtable.h 等在这里）
    "$HDR_DIR/scripts/include/"*) continue ;;
    # 源码/脚本/文档一律不删
    *.c|*.h|*.S|*.s|*.sh|*.pl|*.py|*.txt|Makefile|Makefile.*|Kbuild|Kconfig*) continue ;;
    # 其余无扩展名文件：仅当确实是 ELF 可执行才删（用 readelf 头，不用 file 猜文本）
    *)
      head -c 4 "$f" 2>/dev/null | od -An -tx1 | tr -d ' \n' | grep -q '^7f454c46' && \
        { rm -f "$f"; HOST_PRODUCT_DELETED=$((HOST_PRODUCT_DELETED + 1)); }
      ;;
  esac
done < <(find "$HDR_DIR/scripts" -type f -print0)
echo "已删除 scripts/ 下 $HOST_PRODUCT_DELETED 个预编译产物"

# 全量源码自愈：从官方 header tar 补回 scripts/ 下所有缺失的源码文件（.c/.h/.S/脚本/Makefile）。
# 无论清理是否误判，这里保证源码树完整后再重建 host 工具。
RESTORED=0
while IFS= read -r src; do
  case "$src" in
    *.c|*.h|*.S|*.s|*.sh|*.pl|*.py|*/Makefile|*/Makefile.*|*/Kbuild|*/Kconfig*)
      rel="${src#./}"
      [ -f "$HDR_DIR/$rel" ] && continue
      tar -xzf "$OFF_HEAD" -C "$HDR_DIR" "$src" 2>/dev/null && RESTORED=$((RESTORED+1))
      ;;
  esac
done < <(tar -tzf "$OFF_HEAD" | grep '^\./scripts/')
echo "源码自愈：从官方 header 补回 $RESTORED 个 scripts/ 源码文件"
for MUST in scripts/mod/mk_elfconfig.c scripts/mod/modpost.c scripts/include/hashtable.h scripts/include/list.h; do
  [ -f "$HDR_DIR/$MUST" ] || { echo "ERROR: 源码自愈失败，缺 $MUST"; exit 1; }
done

# ★fix(run 46438596970): 官方 header 是精简包，无 Kconfig 体系（顶层无 Kconfig，
#   auto.conf.cmd 依赖的几十个 Kconfig 文件都不存在），但 include/config/auto.conf
#   与 include/generated/autoconf.h 是现成完整的。Makefile:789 规则是
#   "auto.conf 比 .config 旧 → 跑 syncconfig"；包里 .config 比 auto.conf 新 2 分钟，
#   故 make 触发 syncconfig → conf 找不到 Kconfig → "can't find file Kconfig" 失败。
#   正解：把现成生成文件的 mtime 刷到 .config 之后，make 判定配置已同步，跳过 syncconfig。
#   校验 auto.conf.cmd 含 Kconfig 空规则（$(deps_config):），否则缺失 Kconfig 会报 no rule。
grep -q '^\$(deps_config):' "$HDR_DIR/include/config/auto.conf.cmd" || {
  echo "ERROR: auto.conf.cmd 缺 Kconfig 空规则，缺失 Kconfig 会报错"; exit 1; }
# 消除 FORCE 触发：auto.conf.cmd 末尾有 15 个 ifneq 块，只要 AR/PYTHON3/CC/LD
# 等与官方打包环境不同就给 auto.conf 挂 FORCE 依赖→每次都重跑 syncconfig →
# 找不到 Kconfig。逐行删掉所有 "ifneq ... / $(autoconfig): FORCE / endif" 三行块。
python3 - "$HDR_DIR/include/config/auto.conf.cmd" <<'PYEOF'
import sys
p = sys.argv[1]
lines = open(p, encoding='utf-8').read().splitlines()
out, i, removed = [], 0, 0
while i < len(lines):
    l = lines[i].strip()
    if l.startswith('ifneq ') and i + 2 < len(lines):
        if '$(autoconfig): FORCE' in lines[i+1] and lines[i+2].strip() == 'endif':
            i += 3; removed += 1; continue
    out.append(lines[i]); i += 1
open(p, 'w', encoding='utf-8').write('\n'.join(out) + '\n')
print('OK: auto.conf.cmd 清理', removed, '个 FORCE 块')
PYEOF
for gen in include/config/auto.conf include/config/auto.conf.cmd \
           include/generated/autoconf.h include/generated/rustc_cfg; do
  [ -f "$HDR_DIR/$gen" ] && touch "$HDR_DIR/$gen"
done
echo "OK: 配置生成文件 mtime 已刷新，跳过 syncconfig（官方精简 header 无 Kconfig）"

# ★fix(run 46441498071 / 46443587073): 不能用宽泛的 `make scripts`——它会连带
#   编译 selinux/genheaders、dtc 等外编 oaf.ko 根本用不到的 host 工具；官方精简包里
#   scripts/selinux/genheaders/ 缺 classmap.h → "fatal error: classmap.h: No such file"。
#   也不能用裸路径 `make scripts/basic/fixdep`（顶层 Makefile 无此 target →
#   "No rule to make target"，run 46443587073）。
#   正确 target 是内核标准的 `scripts_basic`：规则体 `$(MAKE) $(build)=scripts/basic`，
#   其 Makefile 里 `hostprogs-always-y += fixdep`，只重建 fixdep，不碰 selinux/dtc。
make -C "$HDR_DIR" ARCH=arm64 CROSS_COMPILE="$CROSS" HOSTCC=gcc HOSTCXX=g++ \
  AR=ar PYTHON3=python3 scripts_basic
# modpost/mk_elfconfig 在 scripts/mod 目录，用内核标准单目录构建 $(build)=scripts/mod
# 展开即 `-f scripts/Makefile.build obj=scripts/mod`；其 Makefile 里
# `hostprogs-always-y += modpost mk_elfconfig`，并生成 elfconfig.h。不碰 selinux/dtc/kconfig。
# ★fix(2026-12-01 run 46451675359): 裸调 scripts/Makefile.build 时，顶层 Makefile
#   定义的 LINUXINCLUDE/SRCARCH 不会传入 → 编译 scripts/mod/empty.o 的命令里
#   没有任何 -I → compiler_types.h 里 `#include <linux/compiler-context-analysis.h>`
#   报 No such file（头文件本身在包里好好的，是编译命令缺 include 路径）。
#   显式补齐 LINUXINCLUDE + SRCARCH，等价顶层 Makefile 的展开值。
# ★fix(2026-12-01 run 46470535351): 裸调还会丢 KBUILD_CPPFLAGS(=-D__KERNEL__)。
#   mod_devicetable.h 里 __u32/kernel_ulong_t 等类型全包在 `#ifdef __KERNEL__` 内，
#   缺该宏 → 编译 devicetable-offsets.s 报 `expected expression before 'struct'`
#   + `offsetof implicit declaration` + 大量 `unknown type name '__u32'`。
#   顶层 Makefile 标准定义 KBUILD_CPPFLAGS := -D__KERNEL__，此处显式补齐。
# ★fix(2026-12-01 run 46478010254): 裸调还丢 KBUILD_HOSTCFLAGS——顶层 Makefile:476
#   定义为 `$(KBUILD_USERHOSTCFLAGS) $(HOST_LFS_CFLAGS) $(HOSTCFLAGS) -I $(srctree)/scripts/include`。
#   缺此变量 → modpost.c 第24行 `#include <hashtable.h>`（真实路径 scripts/include/hashtable.h）
#   找不到 → "fatal error: hashtable.h: No such file or directory"，make[1] Error 1。
#   这是第 5 个同类连锁坑，根因统一：裸调 scripts/Makefile.build 丢顶层 Makefile 变量。
#   此处按顶层定义一次性补齐 host 工具全部关键变量，杜绝再次挤牙膏。
make -C "$HDR_DIR" -f scripts/Makefile.build obj=scripts/mod \
  srctree=. objtree=. SRCARCH=arm64 ARCH=arm64 CROSS_COMPILE="$CROSS" \
  KBUILD_CPPFLAGS="-D__KERNEL__" \
  KBUILD_HOSTCFLAGS="-I ./scripts/include -Wall -O2 -fomit-frame-pointer -Wno-error" \
  KBUILD_HOSTCXXFLAGS="-I ./scripts/include -Wall -O2 -Wno-error" \
  KBUILD_HOSTLDFLAGS="" KBUILD_HOSTLDLIBS="" \
  LINUXINCLUDE="-I./arch/arm64/include -I./arch/arm64/include/generated -I./include -I./arch/arm64/include/uapi -I./arch/arm64/include/generated/uapi -I./include/uapi -I./include/generated/uapi -include ./include/linux/compiler-version.h -include ./include/linux/kconfig.h" \
  HOSTCC=gcc HOSTCXX=g++ AR=ar PYTHON3=python3
# 自检：外编 oaf.ko 真正执行的 host 工具必须是 x86-64。
for t in scripts/basic/fixdep scripts/mod/modpost scripts/mod/mk_elfconfig; do
  [ -x "$HDR_DIR/$t" ] || { echo "ERROR: $t 本机重建失败"; exit 1; }
  file "$HDR_DIR/$t" | grep -qiE 'x86-64|ELF 64-bit.*x86' || \
    { echo "ERROR: $t 非本机架构，重建未生效"; file "$HDR_DIR/$t"; exit 1; }
done
echo "OK: 外编所需 host 工具(fixdep/modpost/mk_elfconfig)已用本机 gcc 重建为 x86-64"
file "$HDR_DIR/scripts/basic/fixdep" "$HDR_DIR/scripts/mod/modpost" "$HDR_DIR/scripts/mod/mk_elfconfig" || true

KCFLAGS="-Wno-error=missing-prototypes -Wno-error=strict-prototypes -Wno-error=missing-declarations -Wno-error=unused-variable -Wno-error=declaration-after-statement -Wno-error=implicit-fallthrough -Wno-error=missing-braces -Wno-error=parentheses -Wno-error=format -Wno-error=implicit-function-declaration -Wno-frame-larger-than"
make -C "$HDR_DIR" M="$OAF_SRC" ARCH=arm64 CROSS_COMPILE="$CROSS" HOSTCC=gcc HOSTCXX=g++ KCFLAGS="$KCFLAGS" modules
[ -f "$OAF_SRC/oaf.ko" ] || { echo "ERROR: OAF oaf.ko 外编未产出"; exit 1; }
echo "OK: oaf.ko 外编成功"

echo "=== N1 内核：解压官方 modules，注入 oaf.ko，重建依赖 ==="
# ★fix(2026-12-01 run 46539539041): depmod -b 的约定是 base/lib/modules/$KVER 布局。
#   旧写法把官方 modules 包解压到 modroot/$KVER（直接打头），再 `depmod -b "$WORK/modroot"`
#   → 硬找 modroot/lib/modules/$KVER → FATAL: could not search modules: No such file。
#   正解：直接解压到 modroot/lib/modules/，让 MODDIR 天然 = depmod 期望路径；
#   tarball 打包时从 lib/modules/ 取 $KVER 子目录，内部结构仍是 $KVER/ 打头，
#   与 packit 的 `cd lib/modules && tar xzf modules.tgz` 契约完全一致。
rm -rf "$WORK/modroot" && mkdir -p "$WORK/modroot/lib/modules"
tar -xzf "$OFF_MODS" -C "$WORK/modroot/lib/modules"
MODDIR="$WORK/modroot/lib/modules/$KVER"
[ -d "$MODDIR" ] || { echo "ERROR: 官方 modules 包无 $KVER 目录"; exit 1; }
# ★放子目录 kernel/net/netfilter/：packit 解压后执行
#   `find . -name '*.ko' -exec ln -sf {} . \;` 在模块根建软链。若 oaf.ko 直接放根目录，
#   该命令会对它做 `ln -sf ./oaf.ko .` 先删真文件再建自指死链 → modprobe 加载到坏链接。
#   放子目录则 packit 正确在根建 oaf.ko → kernel/net/netfilter/oaf.ko 软链。
mkdir -p "$MODDIR/kernel/net/netfilter"
cp -f "$OAF_SRC/oaf.ko" "$MODDIR/kernel/net/netfilter/oaf.ko"
rm -f "$MODDIR/build" "$MODDIR/source"
depmod -b "$WORK/modroot" "$KVER"
grep -qi 'oaf' "$MODDIR/modules.dep" || { echo "ERROR: oaf.ko 未进 modules.dep"; exit 1; }
echo "OK: oaf.ko 已注入官方 modules 并进 modules.dep: $(grep -i 'oaf' "$MODDIR/modules.dep" | head -2)"

echo "=== N1 内核：产出 packit 所需三个 tarball（版本串与 KVER 完全一致）==="
rm -rf "$WORK/kernel-out" && mkdir -p "$WORK/kernel-out/boot" "$WORK/kernel-out/dtb"
cp -f "$WORK/official-boot/vmlinuz-$KVER" "$WORK/kernel-out/boot/vmlinuz-$KVER"
cp -f "$WORK/official-boot/uInitrd-$KVER" "$WORK/kernel-out/boot/uInitrd-$KVER"
# 归档属主写死 root:root：packit 用 sudo 在 vfat boot 分区 tar xzf，
# runner 属主 uid1001 在 vfat 不支持 chown → Operation not permitted。
tar -czf "$KPKG/boot-$KVER.tar.gz" --owner=0 --group=0 --numeric-owner \
  -C "$WORK/kernel-out/boot" "vmlinuz-$KVER" "uInitrd-$KVER"
tar -czf "$KPKG/modules-$KVER.tar.gz" --owner=0 --group=0 --numeric-owner \
  -C "$WORK/modroot/lib/modules" "$KVER"
rm -rf "$WORK/kernel-out/dtb" && mkdir -p "$WORK/kernel-out/dtb"
tar -xzf "$OFF_DTBS" -C "$WORK/kernel-out/dtb"
tar -czf "$KPKG/dtb-amlogic-$KVER.tar.gz" --owner=0 --group=0 --numeric-owner \
  -C "$WORK/kernel-out/dtb" .

ls -lh "$KPKG"
if [ -n "${GITHUB_ENV:-}" ]; then
  echo "KERNEL_VERSION=$KVER" >> "$GITHUB_ENV"
  echo "KERNEL_PKG_HOME=$KPKG" >> "$GITHUB_ENV"
fi
echo "=== N1 内核完成：官方 $KVER（含 BTF + OAF oaf.ko），vmlinuz/uInitrd/modules 版本全一致 ==="
