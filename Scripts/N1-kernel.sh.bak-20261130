#!/usr/bin/env bash
# ============================================================
# 编译 N1（Amlogic S905D）专用 Flippy 内核包：
#   - 源码：unifreq/linux-6.12.y（Flippy 官方，每次拉最新）
#   - 配置：unifreq/arm64-kernel-configs（作者官方 config，取最新 6.12 flippy）
#   - 开启 honk 所需 BTF/eBPF(cls_bpf+act_bpf)/veth/nft-queue
#   - 把 OAF（destan19/OpenAppFilter 官方）netfilter 模块编进模块包
#   产物：KERNEL_PKG_HOME 下 boot-<ver>.tar.gz / modules-<ver>.tar.gz /
#         dtb-amlogic-<ver>.tar.gz，供 unifreq/openwrt_packit 直接打包。
# 用法：N1-kernel.sh <工作目录> <内核包输出目录>
# ============================================================
set -euo pipefail

WORK="${1:?usage: N1-kernel.sh <work-dir> <kernel-pkg-home>}"
KPKG="${2:?usage: N1-kernel.sh <work-dir> <kernel-pkg-home>}"
mkdir -p "$WORK" "$KPKG"
cd "$WORK"

# x86_64 runner 上交叉编译 arm64 内核（对齐 Flippy kernel_scripts/*.env）
export ARCH=arm64
export CROSS_COMPILE=aarch64-linux-gnu-
# 对齐 Flippy kernel_scripts/*.env：显式 CC 需带 CROSS_COMPILE 前缀，
# 否则内核 Makefile 会用 x86 本机 gcc（显式 CC 不会被自动加前缀）。
export CC=aarch64-linux-gnu-gcc
export LD=aarch64-linux-gnu-ld.bfd

echo "=== N1 内核：clone Flippy 官方最新源码 ==="
rm -rf linux configs OpenAppFilter
git clone --depth=1 --single-branch https://github.com/unifreq/linux-6.12.y.git linux
git clone --depth=1 --single-branch https://github.com/unifreq/arm64-kernel-configs.git configs
git clone --depth=1 --single-branch --branch master https://github.com/destan19/OpenAppFilter.git OpenAppFilter
echo "linux    commit: $(git -C linux rev-parse --short HEAD)"
echo "configs  commit: $(git -C configs rev-parse --short HEAD)"
echo "OAF      commit: $(git -C OpenAppFilter rev-parse --short HEAD)"

# 取 configs/mainline/6.12 下版本号最高的 config-*-flippy-*（跳过 enable-ebpf 变体，
# 因为本脚本下面显式开启 eBPF 全套，避免两份配置打架）。
BASE_CFG=$(find configs/mainline/6.12 -maxdepth 1 -type f -name 'config-*-flippy-*' \
  ! -name '*ebpf*' | sort -V | tail -1)
[ -n "$BASE_CFG" ] || { echo "ERROR: 找不到 Flippy 6.12 内核 config"; exit 1; }
echo "使用内核基线配置: $BASE_CFG"

cd linux
cp "$OLDPWD/$BASE_CFG" .config

echo "=== N1 内核：开启 honk(BTF/eBPF) + OAF 所需选项 ==="
# DEBUG_INFO_BTF 依赖 DEBUG_INFO；dwarves(pahole) 由 workflow 安装
scripts/config --enable DEBUG_INFO
scripts/config --disable DEBUG_INFO_REDUCED
scripts/config --enable DEBUG_INFO_BTF
scripts/config --enable BPF_SYSCALL
scripts/config --enable BPF_EVENTS
scripts/config --enable CGROUP_BPF
scripts/config --enable BPF_JIT
# honk 的 hook 链：sched-bpf / veth / nft-queue 必须是模块，否则 rootfs 里的
# kmod 被 packit 丢弃后用户态起不来。
# 注意：内核 6.12 里没有 NET_SCH_BPF 这个符号（OpenWrt kmod-sched-bpf 实际装的
# 就是 cls_bpf.ko + act_bpf.ko）。旧脚本 set-val NET_SCH_BPF m 会被 olddefconfig
# 静默丢弃、硬校验必然失败。正确符号是 NET_CLS_BPF / NET_ACT_BPF。
scripts/config --set-val NET_CLS_BPF m
scripts/config --set-val NET_ACT_BPF m
scripts/config --set-val VETH m
scripts/config --set-val NFT_QUEUE m
scripts/config --set-val NETFILTER_NETLINK_QUEUE m
# OAF 依赖 conntrack / reject
scripts/config --set-val NF_CONNTRACK m
scripts/config --set-val NFT_REJECT m
# zram-swap（HG 共有）用户态进 rootfs，模块必须进内核包（rootfs 的 kmod 会被 packit 丢弃）
scripts/config --set-val ZRAM m
scripts/config --set-val ZSMALLOC m
make olddefconfig

# 硬校验：BTF 是 honk 启动前提，被 olddefconfig 关掉就中止，不出假固件。
grep -q '^CONFIG_DEBUG_INFO_BTF=y' .config || { echo "ERROR: BTF 未生效，honk 无法启动"; exit 1; }
grep -q '^CONFIG_BPF_SYSCALL=y' .config || { echo "ERROR: BPF syscall 未生效"; exit 1; }
grep -q '^CONFIG_NET_CLS_BPF=m' .config || { echo "ERROR: cls_bpf 模块未生效"; exit 1; }
grep -q '^CONFIG_NET_ACT_BPF=m' .config || { echo "ERROR: act_bpf 模块未生效"; exit 1; }
grep -q '^CONFIG_ZRAM=m' .config || { echo "ERROR: zram 模块未生效（zram-swap 会不可用）"; exit 1; }

KVER=$(make -s kernelrelease)
[ -n "$KVER" ] || { echo "ERROR: 无法读取内核版本"; exit 1; }
echo "内核版本: $KVER"

echo "=== N1 内核：编译 Image / modules / dtbs ==="
make -j"$(nproc)" Image modules dtbs

echo "=== N1 内核：编译 OAF netfilter 模块（外部模块方式）==="
OAF_SRC="$WORK/OpenAppFilter/oaf/src"
[ -f "$OAF_SRC/Makefile" ] || { echo "ERROR: OAF 内核模块源码缺失"; exit 1; }
KCFLAGS="-Wno-error=missing-prototypes -Wno-error=strict-prototypes -Wno-error=missing-declarations -Wno-error=unused-variable -Wno-error=declaration-after-statement -Wno-error=implicit-fallthrough -Wno-error=missing-braces -Wno-error=parentheses -Wno-error=format -Wno-frame-larger-than"
make -C . M="$OAF_SRC" KCFLAGS="$KCFLAGS" modules
[ -f "$OAF_SRC/oaf.ko" ] || { echo "ERROR: OAF 内核模块编译未产出 oaf.ko"; exit 1; }

echo "=== N1 内核：安装模块 + 注入 oaf.ko + 生成依赖 ==="
MODROOT="$WORK/modroot"
rm -rf "$MODROOT"
mkdir -p "$MODROOT"
make modules_install INSTALL_MOD_PATH="$MODROOT"
MODDIR="$MODROOT/lib/modules/$KVER"
[ -d "$MODDIR" ] || { echo "ERROR: modules_install 未生成 $MODDIR"; exit 1; }
cp -f "$OAF_SRC/oaf.ko" "$MODDIR/oaf.ko"
rm -f "$MODDIR/build" "$MODDIR/source"
depmod -b "$MODROOT" "$KVER"
# 注意：oaf.ko 放在模块根目录（非 kernel/ 子目录），不同 kmod 版本 depmod 写入
# modules.dep 的 key 可能是 "oaf.ko:" 或 "/oaf.ko:"，旧校验写死 '^oaf:'（无 .ko）
# 永远匹配不上，导致编译好的 oaf.ko 被误判失败。改为宽松匹配并打印实际行做证据。
[ -f "$MODDIR/oaf.ko" ] || { echo "ERROR: oaf.ko 未安装到模块目录"; exit 1; }
grep -qi 'oaf' "$MODDIR/modules.dep" || { echo "ERROR: oaf.ko 未进入 modules.dep"; exit 1; }
echo "OK      oaf.ko 已进 modules.dep，实际记录: $(grep -i 'oaf' "$MODDIR/modules.dep" | head -3)"

echo "=== N1 内核：从 ophub/kernel 官方同系列包取 uInitrd ==="
# uInitrd 由 Flippy 官方 initramfs 生成，含 EMMC/btrfs 挂载逻辑，
# 自编内核复用它即可；vmlinuz/dtb 用我们刚编的（带 BTF + OAF）。
# 修复 2026-11-29：原写法 `curl | python3 - <<'PY'` 让管道与 heredoc 抢 stdin，
#   json.load(sys.stdin) 读到空串必报 JSONDecodeError（curl: 23），编译必挂。
#   改为 curl 先落文件再解析；并按数值排序优先取 6.12 系列（与自编 6.12 内核同系列，
#   否则字符串排序会把 '6.6.x' 误当成最大版本）。
REL_JSON="$WORK/ophub-kernel-releases.json"
# 修复 2026-11-29（run 46248435938 403）：GitHub Actions 共享 runner 出口 IP 匿名请求
#   api.github.com 限额仅 60 次/小时，撞上限流就返 403（curl 22）。用 Actions 自带
#   GITHUB_TOKEN 认证可提到 5000 次/小时；再加 User-Agent 与重试兜底，彻底消除 403。
API_HDRS=(-H 'Accept: application/vnd.github+json' -H 'User-Agent: N1-CI-kernel-build')
if [ -n "${GITHUB_TOKEN:-}" ]; then
  API_HDRS+=(-H "Authorization: Bearer $GITHUB_TOKEN")
fi
curl --retry 3 --retry-delay 2 --retry-all-errors -fsSL \
  "${API_HDRS[@]}" \
  "https://api.github.com/repos/ophub/kernel/releases" -o "$REL_JSON" || {
  echo "ERROR: 拉取 ophub/kernel releases 失败"; exit 1; }
[ -s "$REL_JSON" ] || { echo "ERROR: ophub/kernel releases 返回空"; exit 1; }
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
echo "官方 uInitrd 版本: $OFF_VER（自编内核 $KVER）"
OFF_TGZ="$WORK/official-kernel-$OFF_VER.tar.gz"
curl -fsSL "https://github.com/ophub/kernel/releases/download/kernel_flippy/$OFF_VER.tar.gz" -o "$OFF_TGZ" || {
  echo "ERROR: 下载官方 kernel tar.gz 失败: $OFF_VER"; exit 1; }
rm -rf "$WORK/official-kernel" && mkdir -p "$WORK/official-kernel"
tar -xzf "$OFF_TGZ" -C "$WORK/official-kernel"
# 官方文件名带后缀（如 boot-6.12.119-flippy-95+o.tar.gz / uInitrd-6.12.119-flippy-95+o），
# 不是精确的 boot-$OFF_VER.tar.gz；改用前缀模糊匹配，避免精确名找不到而中止。
OFF_BOOT=$(find "$WORK/official-kernel" -name "boot-$OFF_VER*.tar.gz" | head -1)
[ -n "$OFF_BOOT" ] || { echo "ERROR: 官方内核包里没有 boot-$OFF_VER*.tar.gz"; exit 1; }
echo "官方 boot 包: $(basename "$OFF_BOOT")"
rm -rf "$WORK/official-boot" && mkdir -p "$WORK/official-boot"
tar -xzf "$OFF_BOOT" -C "$WORK/official-boot"
OFF_UINITRD=$(find "$WORK/official-boot" -name "uInitrd-$OFF_VER*" -type f | head -1)
[ -n "$OFF_UINITRD" ] || { echo "ERROR: 官方 boot 包里没有 uInitrd-$OFF_VER*"; exit 1; }
echo "官方 uInitrd: $(basename "$OFF_UINITRD")"

echo "=== N1 内核：生成 packit 所需三个 tarball ==="
rm -rf "$WORK/kernel-out" && mkdir -p "$WORK/kernel-out/boot" "$WORK/kernel-out/modules"
cp -f arch/arm64/boot/Image "$WORK/kernel-out/boot/vmlinuz-$KVER"
cp -f "$OFF_UINITRD" "$WORK/kernel-out/boot/uInitrd-$KVER"
cp -af "$MODDIR" "$WORK/kernel-out/modules/$KVER"
# ★属主写死 root:root（2026-11-29 fix）：packit 用 sudo 在 vfat boot 分区里
#   `tar xzf` 解包，GNU tar 以 root 运行默认恢复归档属主；runner 创建的文件属主是
#   uid 1001，vfat 不支持 chown → "Cannot change ownership to uid 1001 ... Operation not permitted"，
#   打包步骤必挂。归档属主写成 0:0 后 chown 到 root 被允许，boot 分区解包通过。
tar -czf "$KPKG/boot-$KVER.tar.gz" --owner=0 --group=0 --numeric-owner \
  -C "$WORK/kernel-out/boot" "vmlinuz-$KVER" "uInitrd-$KVER"
tar -czf "$KPKG/modules-$KVER.tar.gz" --owner=0 --group=0 --numeric-owner \
  -C "$WORK/kernel-out/modules" "$KVER"
DTB_LIST=$(find arch/arm64/boot/dts/amlogic -maxdepth 1 -name '*.dtb' -printf '%f ')
[ -n "$DTB_LIST" ] || { echo "ERROR: 未编出 Amlogic dtb"; exit 1; }
tar -czf "$KPKG/dtb-amlogic-$KVER.tar.gz" --owner=0 --group=0 --numeric-owner \
  -C arch/arm64/boot/dts/amlogic $DTB_LIST

if [ -n "${GITHUB_ENV:-}" ]; then
  echo "KERNEL_VERSION=$KVER" >> "$GITHUB_ENV"
  echo "KERNEL_PKG_HOME=$KPKG" >> "$GITHUB_ENV"
fi
echo "=== N1 内核完成：$KVER（含 BTF + OAF oaf.ko）==="
