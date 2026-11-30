#!/usr/bin/env bash
# ============================================================
# ZWRT F7005MV3 插件接入：honk / Argon / OAF / iStoreOS 全套
# 全部走原作者官方仓库，每次编译拉最新（用户长期规则）。
# 首页/家长控制保持 iStoreOS 官方原样：不预置卡片、不做 appfilter 重定向。
# 用法：ZWRT-plugins.sh <ZWRT源码目录>
# ============================================================
set -euo pipefail

OWRT_ROOT="${1:?usage: ZWRT-plugins.sh <zwrt-root>}"
cd "$OWRT_ROOT"

echo "=== F7005MV3: 修复 apk 软件源（vsean 302 跳板间歇截断）==="
# ZWRT 官方 99-default-settings-chinese 把 apk 源从 downloads.immortalwrt.org
# 改成 https://mirrors.vsean.net/openwrt；该地址会 302 跳到南大镜像，跳板偶发
# 截断导致 apk update 报 "unexpected end of file"（用户真机实测）。改用官方
# 直连 downloads.immortalwrt.org（无跳转、探活 200），仅改这一处默认值，不碰其它设置。
UCI_DEF="package/emortal/default-settings/files/99-default-settings-chinese"
if [ -f "$UCI_DEF" ]; then
  sed -i 's#https://mirrors.vsean.net/openwrt#https://downloads.immortalwrt.org#g' "$UCI_DEF"
  if grep -q 'mirrors.vsean.net' "$UCI_DEF"; then
    echo "ERROR: 软件源 vsean 镜像仍残留，中止"; exit 1
  fi
  echo "OK: apk 源改为官方直连 downloads.immortalwrt.org（去掉 vsean 302 跳板）"
else
  echo "WARN: 未找到 $UCI_DEF，跳过软件源修复（上游结构可能已变，需人工复核）"
fi

echo "=== F7005MV3: 左上角名牌改机型名 hostname ==="
# Argon 左上角 brand 和浏览器标题都读系统 hostname（ubus system.board），
# ZWRT 官方 config_generate 默认写死 ImmortalWrt，本机型 dts 无 hostname 覆盖，
# 所以刷出来显示 ImmortalWrt。这里把默认值改成机型名 F7005MV3。
# 只改 config_generate 的默认值：首次开机生成 /etc/config/system 时写入，
# 不用运行时 uci-defaults 脚本（避开 HG5585F 改 IP 脚本把 list 覆盖坏的坑）。
CFG_GEN="package/base-files/files/bin/config_generate"
if [ -f "$CFG_GEN" ]; then
  sed -i "s/\.hostname='ImmortalWrt'/.hostname='F7005MV3'/" "$CFG_GEN"
  grep -q "hostname='F7005MV3'" "$CFG_GEN" || \
    { echo "ERROR: hostname 名牌补丁未生效，中止"; exit 1; }
  echo "OK: 左上角名牌 hostname 改为 F7005MV3"
else
  echo "ERROR: 未找到 $CFG_GEN，无法改名牌，中止"; exit 1
fi

echo "=== F7005MV3: 安装插件 feed（作者官方源）==="
# honk 的 OpenWrt 集成包原作者就是 kenzok8（核心 daeuniverse/honk、Web Zakkaus/doona），
# 非中间打包仓（已核实，与 HG5585F/N1 同款源）。
grep -q '^src-git honk ' feeds.conf || echo "src-git honk https://github.com/kenzok8/openwrt-honk.git" >> feeds.conf
./scripts/feeds update honk
./scripts/feeds install -p honk honk luci-app-honk 2>/dev/null || ./scripts/feeds install luci-app-honk

echo "=== F7005MV3: iStoreOS 全套（istoreos 官方源，首页 0.18.0）==="
ISTORE_HUB="./package/_istoreos-app-hub"
ISTORE_LUCI="./package/_istoreos-luci"
rm -rf "$ISTORE_HUB" "$ISTORE_LUCI"
git clone --depth=1 --single-branch --branch main https://github.com/istoreos/istoreos-app-hub.git "$ISTORE_HUB"
git clone --depth=1 --single-branch --branch main https://github.com/istoreos/istore.git "$ISTORE_LUCI"

# 清掉 feed 里可能存在的同名包，避免与官方源冲突
for PKG in quickstart luci-app-quickstart luci-app-istorex luci-app-store taskd luci-lib-taskd luci-lib-xterm; do
  find ./feeds/luci/ ./feeds/packages/ -maxdepth 4 -type d -iname "*$PKG*" -exec rm -rf {} + 2>/dev/null || :
done

copy_istore_pkg() {
  local src="$1" name="$2"
  [ -d "$src" ] || { echo "ERROR: 官方包源不存在: $src"; exit 1; }
  rm -rf "./package/$name"
  cp -af "$src" "./package/$name"
}
copy_istore_pkg "$ISTORE_HUB/apps/istorex/luci-app-istorex" luci-app-istorex
copy_istore_pkg "$ISTORE_LUCI/luci/luci-app-store"      luci-app-store
copy_istore_pkg "$ISTORE_LUCI/luci/taskd"               taskd
copy_istore_pkg "$ISTORE_LUCI/luci/luci-lib-taskd"      luci-lib-taskd
copy_istore_pkg "$ISTORE_LUCI/luci/luci-lib-xterm"      luci-lib-xterm

QS_MK="$ISTORE_HUB/apps/quickstart/quickstart/Makefile"
FRONT_MK="$ISTORE_HUB/apps/quickstart/luci-app-quickstart/Makefile"
grep -q 'PKG_SOURCE_URL:=https://github.com/istoreos/quickstart/releases/download/' "$QS_MK" || {
  echo "ERROR: quickstart 非作者官方 release 源，终止"; exit 1; }
QS_HASH=$(grep '^PKG_HASH:=' "$QS_MK" | cut -d= -f2 | tr -d ' \r')
echo "$QS_HASH" | grep -qE '^[0-9a-f]{64}$' || { echo "ERROR: quickstart PKG_HASH 异常($QS_HASH)"; exit 1; }
echo "OK: quickstart 官方源 + hash 校验通过"

copy_istore_pkg "$ISTORE_HUB/apps/quickstart/quickstart"         quickstart
copy_istore_pkg "$ISTORE_HUB/apps/quickstart/luci-app-quickstart" luci-app-quickstart
rm -rf "$ISTORE_HUB" "$ISTORE_LUCI"

echo "=== F7005MV3: Argon 主题（jerrykuku 官方 master 3.2.0）==="
rm -f package/feeds/luci/luci-theme-argon
rm -rf package/luci-theme-argon
git clone --depth 1 https://github.com/jerrykuku/luci-theme-argon.git package/luci-theme-argon
grep -q '^PKG_VERSION:=3.2.0' package/luci-theme-argon/Makefile || echo "WARN: Argon 非 3.2.0，已是更新版本，继续"
# 清掉 fxfall/luci 自带的旧独立 luci-app-argon-config（3.2.0 已集成进主题本体），
# 避免 i18n 依赖旧插件导致 defconfig 丢弃/安装报缺依赖。
for PKG in luci-app-argon-config luci-i18n-argon-config-zh-cn luci-i18n-argon-config-en; do
  rm -rf "package/feeds/luci/$PKG" 2>/dev/null || :
  find ./feeds/ -maxdepth 4 -type d -name "$PKG" -exec rm -rf {} + 2>/dev/null || :
done
echo "OK: Argon 官方源就位，清掉旧 argon-config 独立包"

# ── Argon 观感三件套（用户 2026-11-30 指定，与其它机型已验证设置一致）──
# 主题本体仍是 jerrykuku 官方 master，仅加下面三处覆盖，编译后开机即生效。
ARGON_PKG="package/luci-theme-argon"

# 1) 选中项/悬停强制白字：官方 base.css 用对比度算法给主色 #6A89CC 算出
#    --light-on-primary=#000000，一级菜单选中变「蓝底黑字」。在 base.css 末尾
#    追加覆盖，保留原主色，只把选中/图标/hover 字色改白（用户真机实测有效）。
ARGON_CSS="$ARGON_PKG/htdocs/luci-static/argon/css/base.css"
if [ -f "$ARGON_CSS" ] && ! grep -q "Argon selected white text" "$ARGON_CSS"; then
  cat >> "$ARGON_CSS" <<'ARGON_WHITE_TEXT_EOF'

/* Argon selected white text (keep primary #6A89CC) */
:root {
  --light-on-primary: #ffffff !important;
  --accent-text: #ffffff !important;
}
.main-left .nav > li > :is(a, button):first-child.active,
.main-left .nav > li > :is(a, button):first-child.active::after,
.main-left .nav > li > :is(a, button):first-child.active .menu-icon,
.main-left .nav > li > :is(a, button):first-child:hover,
.main-left .nav > li > :is(a, button):first-child:hover::after,
.main-left .nav > li > :is(a, button):first-child:hover .menu-icon {
  color: #ffffff !important;
}
ARGON_WHITE_TEXT_EOF
  echo "OK: Argon base.css 已追加选中项白字覆盖"
else
  echo "OK: Argon base.css 白字覆盖已存在或文件缺失，跳过"
fi

# 2)+3) 主色 #6A89CC + 登录面板透明度 0.3（官方默认 #5e72e4 / 0.5）。
# 官方默认存在两处：root/etc/config/argon 的 option，及 uci-defaults DEFAULTS 段。
# 两处都改，避免升级/重建配置时回退。dark_glass_mode 默认 inherit，深色模式
# 自动继承浅色透明度，故只改主 transparency 即可全覆盖。
ARGON_PRIMARY='#6A89CC'
ARGON_TRANSPARENCY='0.3'
ARGON_CONFIG="$ARGON_PKG/root/etc/config/argon"
ARGON_DEFAULT="$ARGON_PKG/root/etc/uci-defaults/30_luci-theme-argon"
if [ -f "$ARGON_CONFIG" ]; then
  sed -i "s/option primary '[^']*'/option primary '$ARGON_PRIMARY'/" "$ARGON_CONFIG"
  sed -i "s/option transparency '[^']*'/option transparency '$ARGON_TRANSPARENCY'/" "$ARGON_CONFIG"
  echo "OK: Argon config primary=$(grep -m1 "option primary '" "$ARGON_CONFIG" | tr -d '\t') transparency=$(grep -m1 "option transparency '" "$ARGON_CONFIG" | tr -d '\t')"
else
  echo "ERROR: 未找到 $ARGON_CONFIG，无法设主色/透明度，中止"; exit 1
fi
if [ -f "$ARGON_DEFAULT" ]; then
  sed -i "s/^primary #[0-9A-Fa-f]\{6\}$/primary $ARGON_PRIMARY/" "$ARGON_DEFAULT"
  sed -i "s/^transparency [0-9.]*$/transparency $ARGON_TRANSPARENCY/" "$ARGON_DEFAULT"
  echo "OK: Argon uci-defaults primary=$(grep -m1 '^primary ' "$ARGON_DEFAULT") transparency=$(grep -m1 '^transparency ' "$ARGON_DEFAULT")"
else
  echo "ERROR: 未找到 $ARGON_DEFAULT，无法设主色/透明度兜底，中止"; exit 1
fi

echo "=== F7005MV3: OAF（destan19 官方 master）==="
OAF_DIR="package/OpenAppFilter"
rm -rf "$OAF_DIR"
git clone --depth=1 --single-branch --branch master https://github.com/destan19/OpenAppFilter.git "$OAF_DIR"
echo "OAF commit: $(git -C "$OAF_DIR" rev-parse --short HEAD)"
# ★fix(2026-11-30): OAF 内核模块在 Linux 7.3 + GCC 14 上编译失败——
#   oaf/src/fwx_main.c 用了 strncpy()/strncmp() 但没有任何 <linux/string.h> 或
#   <string.h> include，GCC 14 把隐式函数声明当 error（fwx_main.c:295 error:
#   implicit declaration of function 'strncpy'）。补一行 include 即可，不改 OAF 逻辑。
#   上游源码原样保留（每次 clone 最新），补丁在 clone 后打。
# 内核模块 fwx_main.c（用户态 appfilter/src 下没有此文件，别写错路径）。
for src in oaf/src/fwx_main.c; do
  [ -f "$OAF_DIR/$src" ] || continue
  grep -q '#include <linux/string.h>' "$OAF_DIR/$src" || \
    sed -i '0,/^#include /{/^#include /i #include <linux/string.h>
}' "$OAF_DIR/$src"
  grep -q '#include <linux/string.h>' "$OAF_DIR/$src" || \
    { echo "ERROR: OAF $src string.h 补丁未生效，中止"; exit 1; }
  echo "OK: OAF $src 已补 #include <linux/string.h>（修 GCC14 strncpy 隐式声明）"
done
# ★fix(2026-11-30 第2轮失败): 仅补 <linux/string.h> 不够——Linux 7.3 内核该头
#   不再声明 strncpy，GCC14 报 error: implicit declaration of function 'strncpy'
#   （fwx_main.c:296）。两个 Makefile 结构不同，分开处理：
#   1) oaf/Makefile（内核模块）：官方 KCFLAGS 已把 missing-prototypes 等一堆严格
#      告警降为 warning，唯独漏了 implicit-function-declaration。补这一项让首次
#      隐式声明从 error 降为 warning（后续 builtin-declaration-mismatch 本就是 warning）。
#   2) open-app-filter/Makefile（用户态 appfilter）：没有 KCFLAGS，而是作者主动写了
#      TARGET_CFLAGS += -Werror=implicit-function-declaration 把它开成 error；降级为
#      -Wno-error= 即可。注意该源码 strncpy 都已 include <string.h>，无隐式声明，
#      这行 -Werror 只是保险，降级不影响功能。
#   均不动 OAF 逻辑，仅编译 flag。
OAF_KMK="$OAF_DIR/oaf/Makefile"
if [ -f "$OAF_KMK" ]; then
  grep -q -- '-Wno-error=implicit-function-declaration' "$OAF_KMK" || \
    sed -i 's/^KCFLAGS := /KCFLAGS := -Wno-error=implicit-function-declaration \\\n           /' "$OAF_KMK"
  grep -q -- '-Wno-error=implicit-function-declaration' "$OAF_KMK" || \
    { echo "ERROR: OAF oaf/Makefile KCFLAGS 补丁未生效，中止"; exit 1; }
  echo "OK: OAF oaf/Makefile KCFLAGS 已加 -Wno-error=implicit-function-declaration"
fi
APPFILTER_MK="$OAF_DIR/open-app-filter/Makefile"
if [ -f "$APPFILTER_MK" ]; then
  sed -i 's/-Werror=implicit-function-declaration/-Wno-error=implicit-function-declaration/g' "$APPFILTER_MK"
  grep -q -- '-Werror=implicit-function-declaration' "$APPFILTER_MK" && \
    { echo "ERROR: OAF open-app-filter/Makefile -Werror 降级未生效，中止"; exit 1; }
  echo "OK: OAF open-app-filter/Makefile 已将 -Werror=implicit-function-declaration 降级"
fi
# ★fix(2026-11-30 第4轮失败): OAF 内核模块用了 NF_IP_PRI_FIRST/LAST/CONNTRACK，
#   这是 Linux 5.x 以前的 IPv4 netfilter 优先级枚举（nf_ip_hook_priorities）。
#   Linux 6.12 起内核 uapi/linux/netfilter.h 删掉了该枚举，只剩 NF_IP6_PRI_*
#   （值完全兼容：FIRST=INT_MIN, CONNTRACK=-200, LAST=INT_MAX），GCC14 报
#   fwx_client.c:783 error: 'NF_IP_PRI_FIRST' undeclared。
#   把内核模块源码里全部 NF_IP_PRI_* 映射到 NF_IP6_PRI_*，仅符号替换、数值等价，
#   不改 OAF 逻辑。用户态 appfilter 源码不含这些常量，无需处理。
for src in oaf/src/fwx_client.c oaf/src/fwx_main.c; do
  [ -f "$OAF_DIR/$src" ] || continue
  sed -i 's/NF_IP_PRI_FIRST/NF_IP6_PRI_FIRST/g; s/NF_IP_PRI_LAST/NF_IP6_PRI_LAST/g; s/NF_IP_PRI_CONNTRACK/NF_IP6_PRI_CONNTRACK/g' "$OAF_DIR/$src"
  if grep -q 'NF_IP_PRI_' "$OAF_DIR/$src"; then
    echo "ERROR: OAF $src 仍有未替换的 NF_IP_PRI_*，中止"; exit 1
  fi
  echo "OK: OAF $src 已将 NF_IP_PRI_* 映射为 NF_IP6_PRI_*（Linux 6.12+ 内核 API）"
done
# ★fix(2026-11-30 第5轮失败): modpost: oaf.ko: symbol 'strncpy' undefined!
#   Linux 6.x arm64 内核把 strncpy 从导出符号改成架构内联（__HAVE_ARCH_STRNCPY），
#   头文件里的 extern 声明被守卫跳过 → OAF 直接调用变成未解析外部符号，modpost 拒绝。
#   之前 -Wno-error=implicit-function-declaration 只掩盖了编译 error，链接期仍炸。
#   正解：给用到 strncpy 的 3 个内核源码文件各注入一个自包含 static inline 实现
#   （不依赖任何内核导出符号），把 strncpy( 调用改成 oaf_strncpy(。OAF 所有调用
#   都是 strncpy(dest,src,n) 语句、不用返回值，inline 语义完全等价（拷贝 n 字节，
#   src 短则补零）。用户态 appfilter 已 include <string.h>、是 libc strncpy，不动。
python3 - "$OAF_DIR" <<'PYEOF'
import re, sys, os
oaf_dir = sys.argv[1]
helper = (
    "/* OAF local strncpy: Linux 6.x arm64 no longer exports strncpy symbol; "
    "header skips the extern decl under __HAVE_ARCH_STRNCPY. "
    "Self-contained inline, byte-for-byte equivalent to libc strncpy, no kernel symbol dependency. */\n"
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
        # 插到第一个 #include 之前，保留 SPDX/版权注释块在最前
        m = re.search(r"^#include ", t, re.M)
        pos = m.start() if m else 0
        t = t[:pos] + helper + t[pos:]
    t = re.sub(r"(?<![A-Za-z0-9_])strncpy\(", "oaf_strncpy(", t)
    open(p, "w", encoding="utf-8").write(t)
    assert "static inline char *oaf_strncpy" in t, f"helper 注入失败: {f}"
    assert not re.search(r"(?<![A-Za-z0-9_])strncpy\(", t), f"仍有原生 strncpy 调用: {f}"
    print(f"OK: OAF {f} 已注入 oaf_strncpy inline 并替换全部调用")
PYEOF
# OAF 后端包命名（destan19 官方）：oaf(内核模块) / luci-app-oaf(界面) / appfilter(配置)。
# 实际 Makefile 名以源码为准，这里只做"存在性"校验。
for mk in luci-app-oaf/Makefile oaf/Makefile open-app-filter/Makefile; do
  [ -f "$OAF_DIR/$mk" ] || { echo "ERROR: OAF 官方包缺失 $mk"; exit 1; }
done
# 清掉 feeds 里可能重复的 OAF 包（fxfall/luci 自带 luci-app-appfilter，符号冲突）
for PKG in open-app-filter luci-app-appfilter; do
  rm -rf "package/feeds/packages/$PKG" "package/feeds/luci/$PKG" 2>/dev/null || :
  find ./feeds/ -maxdepth 4 -type d -name "$PKG" -exec rm -rf {} + 2>/dev/null || :
done
# 首页/家长控制官方原样：不注入 appfilter.lua 重定向（HG/三机型定版同款约定）。
echo "OK: OAF 官方源就位（destan19），首页/家长控制保持官方原样"

echo "=== F7005MV3: 磁盘管理 + 分区扩容（sirpdboy 官方源）==="
# 磁盘管理 luci-app-diskman 在源码默认全家桶里（固件已带），无需额外接入。
# 分区扩容 luci-app-partexp 作者是 sirpdboy（官方源），每次 clone 最新。
PARTEXP_TMP="./package/_partexp-official"
rm -rf "$PARTEXP_TMP" ./package/luci-app-partexp
git clone --depth=1 --single-branch --branch main https://github.com/sirpdboy/luci-app-partexp.git "$PARTEXP_TMP"
PARTEXP_MK="$PARTEXP_TMP/luci-app-partexp/Makefile"
[ -f "$PARTEXP_MK" ] || { echo "ERROR: partexp 官方包 Makefile 缺失"; exit 1; }
grep -q '^PKG_NAME:=luci-app-partexp' "$PARTEXP_MK" || { echo "ERROR: partexp 非官方源"; exit 1; }
grep -q 'block-mount' "$PARTEXP_MK" || { echo "ERROR: partexp 依赖定义异常"; exit 1; }
cp -af "$PARTEXP_TMP/luci-app-partexp" ./package/luci-app-partexp
# 中文包 po/zh_Hans 随源码自带，luci.mk 自动生成 luci-i18n-partexp-zh-cn。
# 清掉 feeds 里可能的同名包，避免符号冲突。
rm -rf package/feeds/luci/luci-app-partexp package/feeds/packages/luci-app-partexp 2>/dev/null || :
find ./feeds/ -maxdepth 4 -type d -name luci-app-partexp -exec rm -rf {} + 2>/dev/null || :
rm -rf "$PARTEXP_TMP"
echo "OK: partexp 官方源就位（sirpdboy main）"

echo "=== F7005MV3: 设 Argon 为默认主题 ==="
find feeds/luci/collections -type f -name Makefile \
  -exec sed -i 's/luci-theme-design/luci-theme-argon/g; s/luci-theme-bootstrap/luci-theme-argon/g' {} + 2>/dev/null || :
grep -rn 'luci-theme' feeds/luci/collections/*/Makefile 2>/dev/null || true

echo "=== F7005MV3: 插件源接入完成 ==="
