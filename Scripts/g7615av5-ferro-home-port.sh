#!/usr/bin/env bash
# ============================================================
# G7615AV5 —— 移植 FerroOS(ZWRT-G100S-17N3) 的旗舰首页 + 白蓝主题
# 来源：https://github.com/Heroicus/ZWRT-G100S-17N3  (main, 作者官方 fork)
#   - luci-app-zte-home  : "网络总览"首页(光链路拓扑/流量曲线/硬件状态/接口/应用)
#   - luci-theme-zwrt    : 白蓝主题壳(左侧菜单/logo/ucode 模板)
# 数据层：FerroOS 用 zte-rs(Rust核心)+zte.pon.home(C rpcd 读 shm)，绑死 G100 平台，
#   AV5 不能直接编。这里改为自带一个 rpcd Lua 适配脚本，用系统现有数据源喂出
#   同名 ubus 对象 zte.pon.home 的 home 方法，字段与 FerroOS 前端对齐。
# OTA(luci.zte-ota) 是 FerroOS 签名固件专用，AV5 用不上 → 前端自动降级隐藏。
# 不动内核/无线/PON 驱动/网络，只加前端包 + 一个 rpcd 脚本。
# 用法：g7615av5-ferro-home-port.sh <ZWRT源码目录>
# ============================================================
set -e
OWRT_ROOT="${1:?usage: g7615av5-ferro-home-port.sh <zwrt-root>}"
FERRO_REPO="https://github.com/Heroicus/ZWRT-G100S-17N3.git"

echo "=== G7615AV5: 移植 FerroOS 旗舰首页 + 白蓝主题 ==="

# ---------- 1) clone FerroOS 官方 fork（浅克隆，取前端两包） ----------
TMP="$OWRT_ROOT/.ferro-port-tmp"
rm -rf "$TMP"
git clone --depth 1 --single-branch --branch main "$FERRO_REPO" "$TMP/ferro" \
  || { echo "ERROR: 克隆 FerroOS 源失败"; exit 1; }
echo "  FerroOS commit: $(git -C "$TMP/ferro" rev-parse --short HEAD)"

# Feeds 里可能已有同名主题软链，先清掉避免冲突
rm -f "$OWRT_ROOT/package/feeds/luci/luci-theme-zwrt"

# ---------- 2) 拷贝 luci-theme-zwrt (白蓝主题壳) ----------
THEME_DST="$OWRT_ROOT/package/ferro/luci-theme-zwrt"
mkdir -p "$(dirname "$THEME_DST")"
rm -rf "$THEME_DST"
cp -a "$TMP/ferro/package/zte/luci-theme-zwrt" "$THEME_DST"
grep -q 'PKG_NAME:=luci-theme-zwrt' "$THEME_DST/Makefile" \
  || { echo "ERROR: luci-theme-zwrt Makefile 异常"; exit 1; }

# --- 关键兼容性修复：AV5 底座的 ucode 引擎不支持 (?:...) 非捕获组 ---
# FerroOS(G100S) 主题 header.ut 的版本号正则用了 /(?:...)/，AV5(ZWRT 25.12)
# 的 ucode 解析到 '(?:' 会抛 "Repetition not preceded by valid expression"，
# 导致 header→sysauth 渲染失败，整个 LuCI 登录页 500（刷机后无法登录）。
# 改为普通捕获组 '('（功能等价，取值仍用 mv[1]）。对主题内所有 .ut/.uc 通用处理。
THEME_UT="$THEME_DST/ucode/template"
if [ -d "$THEME_UT" ]; then
  FIXED=0
  while IFS= read -r uf; do
    if grep -qF '(?:' "$uf"; then
      python3 - "$uf" <<'PYEOF'
import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
open(p, 'w', encoding='utf-8').write(s.replace('(?:', '('))
PYEOF
      FIXED=$((FIXED+1))
      echo "  FIX: 非捕获组 -> 捕获组: ${uf#$THEME_DST/}"
    fi
  done < <(find "$THEME_UT" -type f \( -name '*.ut' -o -name '*.uc' \))
  echo "  OK: ucode 正则兼容性修复 $FIXED 个文件"
fi
echo "  OK: luci-theme-zwrt (白蓝主题) 就位"

# ---------- 3) 拷贝 luci-app-zte-home (旗舰首页) ----------
HOME_DST="$OWRT_ROOT/package/ferro/luci-app-zte-home"
rm -rf "$HOME_DST"
cp -a "$TMP/ferro/package/zte/luci-app-zte-home" "$HOME_DST"
# 去掉对 FerroOS 专有包的依赖：zte-pon-tools/zte-core 保留(AV5 有)，
# 但 Makefile 里 LUCI_DEPENDS 若含 FerroOS 专有则改为 AV5 现有包。
sed -i 's/+luci-base +rpcd +zte-pon-tools +zte-core/+luci-base +rpcd +ferro-home-rpcd/g' "$HOME_DST/Makefile"
grep -q 'PKG_NAME:=luci-app-zte-home' "$HOME_DST/Makefile" \
  || { echo "ERROR: luci-app-zte-home Makefile 异常"; exit 1; }
echo "  OK: luci-app-zte-home (网络总览首页) 就位"

# ---------- 3a) 首页按钮路由重映射：FerroOS 专有路由 -> AV5 实际存在的对等页 ----------
# FerroOS 首页 ROUTE_META 里若干按钮指向 admin/ont/* 等专有路由，AV5(fxfall/ZWRT)
# 底座没有这些页面，直接点击会跳到 404。这里把它们重映射到 AV5 已编译进固件的
# 功能对等页面（均已核实 menu.d 注册 + config 勾选），保证每个按钮点了都有响应：
#   光猫配置   admin/ont/config       -> admin/network/zte-pon/config   (luci-app-zte-pon=y)
#   硬件加速   admin/ont/npu          -> admin/network/zte-sqm          (luci-app-zte-sqm=y, NPU Smart SQM)
#   无缝漫游   admin/ont/roam         -> admin/network/zte-mesh         (luci-app-zte-mesh=y)
#   诊断维护   admin/ont/diagnostics  -> admin/network/zte-pon/diagnostics(luci-app-zte-pon=y)
#   应用流量   admin/status/apps      -> admin/services/prism           (luci-app-prism=y, 应用过滤/流量)
#   文件共享   admin/services/ksmbd   -> admin/system/mounts             (luci-mod-system 基础页, 挂载点/存储；
#                                       AV5 未编 ksmbd-server, 原页会 404, 指向基础存储页保证有响应)
HOME_JS="$HOME_DST/htdocs/luci-static/resources/view/zte-home/index.js"
python3 - "$HOME_JS" <<'PYEOF'
import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
remap = {
    "admin/ont/config":      "admin/network/zte-pon/config",
    "admin/ont/npu":         "admin/network/zte-sqm",
    "admin/ont/roam":        "admin/network/zte-mesh",
    "admin/ont/diagnostics": "admin/network/zte-pon/diagnostics",
    "admin/status/apps":     "admin/services/prism",
    "admin/services/ksmbd":  "admin/system/mounts",
}
changed = []
for old, new in remap.items():
    q = "'" + old + "'"
    if q in s:
        s = s.replace(q, "'" + new + "'")
        changed.append(old + " -> " + new)
open(p, 'w', encoding='utf-8').write(s)
print("  OK: 按钮路由重映射 %d 条:" % len(changed))
for c in changed:
    print("      " + c)
# 兜底校验：不得残留任何 admin/ont/* 死链
if "admin/ont/" in s:
    print("  WARN: 仍有未映射的 admin/ont/* 引用，请人工核对")
PYEOF

# ---------- 3b) 活动应用彩色图标资源 (sprite.webp + apps.json) ----------
# FerroOS 首页 applyAppsData() 用 staticResource('zte-app-icons/apps.json') 和
# zte-app-icons/sprite.webp 加载 99 个彩色 App 图标(雪碧图 10x10)。
# 原版这两个文件藏在 luci-app-zte-sqm 包里；AV5 不编 SQM 包，若不带过来，
# 右下角"活动应用"那排图标会 100% 加载失败(空白/破图)。
# 目标路径同为 /www/luci-static/resources/zte-app-icons/，拷进首页包即可。
ICON_SRC="$TMP/ferro/package/zte/luci-app-zte-sqm/htdocs/luci-static/resources/zte-app-icons"
ICON_DST="$HOME_DST/htdocs/luci-static/resources/zte-app-icons"
[ -f "$ICON_SRC/sprite.webp" ] && [ -f "$ICON_SRC/apps.json" ] \
  || { echo "ERROR: FerroOS 活动应用图标资源缺失(sprite.webp/apps.json)"; exit 1; }
rm -rf "$ICON_DST"
cp -a "$ICON_SRC" "$ICON_DST"
echo "  OK: zte-app-icons (活动应用彩色图标 sprite.webp+apps.json) 就位"

# ---------- 4) rpcd 数据适配层：提供 zte.pon.home / home ----------
ADAPT_DST="$OWRT_ROOT/package/ferro/ferro-home-rpcd"
mkdir -p "$ADAPT_DST/files/usr/libexec/rpcd" \
         "$ADAPT_DST/files/usr/share/rpcd/acl.d" \
         "$ADAPT_DST/root/etc/uci-defaults"

cat > "$ADAPT_DST/Makefile" <<'MAKEOF'
include $(TOPDIR)/rules.mk
PKG_NAME:=ferro-home-rpcd
PKG_VERSION:=1.0
PKG_RELEASE:=1
PKG_LICENSE:=GPL-2.0-only
include $(INCLUDE_DIR)/package.mk

define Package/ferro-home-rpcd
  SECTION:=luci
  CATEGORY:=LuCI
  TITLE:=FerroOS homepage data adapter (zte.pon.home)
  DEPENDS:=+rpcd +rpcd-mod-file +luci-base
  PKGARCH:=all
endef

define Build/Compile
endef

define Package/ferro-home-rpcd/install
	$(INSTALL_DIR) $(1)/usr/libexec/rpcd
	$(INSTALL_BIN) ./files/usr/libexec/rpcd/zte.pon $(1)/usr/libexec/rpcd/zte.pon
	$(INSTALL_DIR) $(1)/usr/share/rpcd/acl.d
	$(INSTALL_DATA) ./files/usr/share/rpcd/acl.d/zte.pon.json $(1)/usr/share/rpcd/acl.d/zte.pon.json
	$(INSTALL_DIR) $(1)/etc/uci-defaults
	$(INSTALL_BIN) ./root/etc/uci-defaults/99-ferro-home $(1)/etc/uci-defaults/99-ferro-home
endef

$(eval $(call BuildPackage,ferro-home-rpcd))
MAKEOF

cat > "$ADAPT_DST/files/usr/libexec/rpcd/zte.pon" <<'LUAF'
#!/usr/bin/lua
-- FerroOS 首页数据适配层 (AV5)
-- 提供 ubus 对象 zte.pon 的 home 方法，字段对齐 FerroOS luci-app-zte-home。
-- 数据源全部来自 AV5 现有系统：/proc, /sys, ubus(system/network/wireless)。
local sys = require "luci.sys"
local util = require "luci.util"
local fs = require "nixio.fs"

local function readf(path, default)
    local f = io.open(path, "r")
    if not f then return default end
    local s = f:read("*l"); f:close()
    if s == nil then return default end
    return s
end
local function numf(path, default)
    local s = readf(path, nil)
    if not s then return default end
    local n = tonumber(s); return n or default
end
local function trim(s) return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", "")) end

-- 读 /proc/uptime
local function uptime_sec()
    local f = io.open("/proc/uptime", "r")
    if not f then return 0 end
    local s = f:read("*l"); f:close()
    local n = tonumber((s or ""):match("^(%d+)")) or 0
    return n
end

-- 内存
local function meminfo()
    local r = { total_kb=0, avail_kb=0, free_kb=0, buffers_kb=0, cached_kb=0, used_kb=0, used_pct=0 }
    local f = io.open("/proc/meminfo", "r"); if not f then return r end
    for line in f:lines() do
        local k, v = line:match("^(%a[%a%d_]*):%s*(%d+)")
        if k and v then
            local kb = tonumber(v) or 0
            if k == "MemTotal" then r.total_kb = kb
            elseif k == "MemAvailable" then r.avail_kb = kb
            elseif k == "MemFree" then r.free_kb = kb
            elseif k == "Buffers" then r.buffers_kb = kb
            elseif k == "Cached" then r.cached_kb = kb end
        end
    end
    f:close()
    r.used_kb = math.max(0, r.total_kb - r.avail_kb)
    if r.total_kb > 0 then r.used_pct = math.floor(r.used_kb * 100 / r.total_kb) end
    return r
end

-- CPU 频率/负载
local function cpuinfo()
    local cur = numf("/sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq",
             numf("/sys/devices/system/cpu/cpufreq/policy0/scaling_cur_freq", 0))
    local mn = numf("/sys/devices/system/cpu/cpu0/cpufreq/scaling_min_freq",
            numf("/sys/devices/system/cpu/cpufreq/policy0/scaling_min_freq", 0))
    local mx = numf("/sys/devices/system/cpu/cpu0/cpufreq/scaling_max_freq",
            numf("/sys/devices/system/cpu/cpufreq/policy0/scaling_max_freq", 0))
    local gov = trim(readf("/sys/devices/system/cpu/cpu0/cpufreq/scaling_governor",
                  readf("/sys/devices/system/cpu/cpufreq/policy0/scaling_governor", "")))
    local l1, l5, l15 = "0.00", "0.00", "0.00"
    local f = io.open("/proc/loadavg", "r")
    if f then
        local s = f:read("*l"); f:close()
        if s then l1, l5, l15 = s:match("^(%d+%.%d+)%s+(%d+%.%d+)%s+(%d+%.%d+)") end
    end
    return { cpu0_khz=cur, cpu1_khz=cur, min_khz=mn, max_khz=mx, governor=gov,
             cpu0_pct=0, cpu1_pct=0, total_pct=0, sirq_pct=0, irq_pct=0,
             usr_pct=0, sys_pct=0, load1=l1 or "0.00", load5=l5 or "0.00", load15=l15 or "0.00" }
end

-- 温度
local function thermal()
    local mdeg = numf("/sys/class/thermal/thermal_zone0/temp", nil)
    local r = {}
    if mdeg and mdeg > -100000 and mdeg < 200000 then r.soc_c = mdeg / 1000.0 end
    return r
end

-- PON 状态：优先用 zte-ponctl / zte-pon-debug (AV5 自带)
local function poninfo()
    local r = { present=0, mode="", state="", state_num=0, olt_vendor="", vendor="",
                onu_id="", eqd=0, service_ready=0 }
    -- 通过 zte-ponctl 抓状态(若存在)；字段名按实际输出尽力解析
    local out = sys.exec("zte-ponctl status 2>/dev/null")
    if out and out ~= "" then
        local st = out:match("[Ss]tate%s*[:=]%s*(%S+)")
        if st then r.state = st end
        if out:match("O5") then r.state_num = 5; r.service_ready = 1 end
        if out:match("O4") then r.state_num = 4 end
        if out:match("O3") then r.state_num = 3 end
        if out:match("O2") then r.state_num = 2 end
        if out:match("O1") then r.state_num = 1 end
        local rx = out:match("[Rr][Xx]%s*[Pp]ower%s*[:=]%s*(%-?%d+%.?%d*)")
        if rx then r.rx_dbm = tonumber(rx) end
        local tx = out:match("[Tt][Xx]%s*[Pp]ower%s*[:=]%s*(%-?%d+%.?%d*)")
        if tx then r.tx_dbm = tonumber(tx) end
        local bias = out:match("[Bb]ias%s*[:=]%s*(%d+%.?%d*)")
        if bias then r.bias_ma = tonumber(bias) end
    end
    -- pon 网口存在即视为光模块在位
    if fs.access("/sys/class/net/pon") then r.present = 1 end
    return r
end

-- 物理网口
local function ports()
    local arr = {}
    local caps = { pon="10G/2.5G", lan1="2.5G", lan2="1G", lan3="1G", lan4="1G", lan5="1G" }
    for _, name in ipairs({"pon","lan1","lan2","lan3","lan4","lan5"}) do
        local base = "/sys/class/net/" .. name .. "/"
        if fs.access(base) then
            local up = numf(base .. "carrier", 0) == 1 and 1 or 0
            arr[#arr+1] = {
                name = name, cap = caps[name] or "1G", up = up,
                speed = up == 1 and numf(base .. "speed", 0) or 0,
                duplex = trim(readf(base .. "duplex", "unknown")),
                rx_bytes = numf(base .. "statistics/rx_bytes", 0),
                tx_bytes = numf(base .. "statistics/tx_bytes", 0),
            }
        end
    end
    return arr
end

-- WAN 流量：取 pppoe-wan / wan
local function waninfo()
    local r = { ifname="", up=0, rx_bytes=0, tx_bytes=0 }
    for _, name in ipairs({"pppoe-wan","wan"}) do
        local base = "/sys/class/net/" .. name .. "/"
        if fs.access(base) then
            r.ifname = name
            r.up = numf(base .. "carrier", 0) == 1 and 1 or 0
            r.rx_bytes = numf(base .. "statistics/rx_bytes", 0)
            r.tx_bytes = numf(base .. "statistics/tx_bytes", 0)
            break
        end
    end
    return r
end

-- 无线：从 wifi-iface 配置判断 2.4G/5G 是否启用
local function wifiinfo()
    local r = { woe_enabled=0, mode="", stas=0, ap5_up=0, ap24_up=0 }
    local ok, radios = pcall(function()
        return util.ubus("network.wireless", "status", {})
    end)
    if ok and type(radios) == "table" then
        for _, detail in pairs(radios) do
            local band = detail.band or (detail.config and detail.config.band) or ""
            local ifs = detail.interfaces or {}
            if #ifs > 0 then
                if band == "2g" then r.ap24_up = 1
                elseif band == "5g" or band == "6g" then r.ap5_up = 1 end
            end
        end
    end
    return r
end

-- 活动应用数据：
-- FerroOS 由 NPU 硬件 DPI(zte-sqm-ctl) 定时写 /var/run/zte-home-stats.json，
-- 快照契约: {available,total_apps,clients,apps:[{id,cat_id,name,bytes,hits,active_sec,dev_count,devs}]}。
-- AV5 的 ZWRT 底座没有该 DPI 引擎 → 读不到就诚实降级(available=false,
-- 前端显示"暂无活跃应用")，绝不伪造具体 App 流量。若设备上将来有任何
-- DPI 来源写入同路径兼容快照，则按 FerroOS 契约原样透传给首页。
local function appinfo()
    local r = { available=false, total_apps=0, clients=0, apps={} }
    local f = io.open("/var/run/zte-home-stats.json", "r")
    if not f then return r end
    local txt = f:read("*a"); f:close()
    if not txt or #txt < 2 or #txt > 16384 then return r end
    local okc, jsonc = pcall(require, "luci.jsonc")
    if not okc then return r end
    local okp, obj = pcall(jsonc.parse, txt)
    if not okp or type(obj) ~= "table" or obj.available ~= true
       or type(obj.apps) ~= "table" or #obj.apps == 0 then return r end
    r.available = true
    r.total_apps = tonumber(obj.total_apps) or #obj.apps
    r.clients = tonumber(obj.clients) or 0
    for _, a in ipairs(obj.apps) do
        if type(a) == "table" then
            r.apps[#r.apps+1] = {
                id = tonumber(a.id) or 0,
                cat_id = tonumber(a.cat_id) or 0,
                name = tostring(a.name or "应用"),
                bytes = tonumber(a.bytes) or 0,
                hits = tonumber(a.hits) or 0,
                active_sec = tonumber(a.active_sec) or 0,
                dev_count = tonumber(a.dev_count) or 0,
                devs = (type(a.devs) == "table") and a.devs or {},
            }
        end
    end
    return r
end

local function home()
    local m = meminfo()
    local c = cpuinfo()
    local p = poninfo()
    local f = io.open("/proc/uptime", "r")
    local up = 0
    if f then local s=f:read("*l"); f:close(); up = tonumber((s or ""):match("^(%d+)")) or 0 end

    return {
        ok = true,
        ts_ms = math.floor(up * 1000),
        device = {
            compatible = trim(readf("/proc/device-tree/compatible", "")),
            model = trim(readf("/proc/device-tree/model", "")),
            os = "ZWRT / OpenWrt",
            kernel = trim(readf("/proc/sys/kernel/osrelease", "")),
            uptime_sec = up,
        },
        cpu = c,
        memory = m,
        thermal = thermal(),
        pon = p,
        npu = { offload_enabled=0, hw_offload_enabled=0, fullcone=0 },
        wifi = wifiinfo(),
        wan = waninfo(),
        ports = ports(),
        usb = { mounted=0 },
        clients = { total=0, wired=0, wireless=0, list={} },
        apps = appinfo(),
        update_summary = { available=false },
    }
end

local methods = {
    home = { call = function() return home() end },
}

local package = "zte.pon"
return {
    call = function(_, method, args)
        local m = methods[method]
        if not m then return -32601, { message = "Method not found" } end
        local ok, res = pcall(m.call, args)
        if not ok then return -32000, { message = tostring(res) } end
        return 0, res
    end,
    list = {
        home = {},
    },
}
LUAF
chmod +x "$ADAPT_DST/files/usr/libexec/rpcd/zte.pon"

cat > "$ADAPT_DST/files/usr/share/rpcd/acl.d/zte.pon.json" <<'ACLF'
{
  "zte-pon-home": {
    "description": "FerroOS homepage telemetry (AV5 adapter)",
    "read": {
      "ubus": { "zte.pon": [ "home" ] }
    }
  }
}
ACLF

cat > "$ADAPT_DST/root/etc/uci-defaults/99-ferro-home" <<'DEFS'
#!/bin/sh
# 设置 FerroOS 白蓝主题为默认；名牌/logo 完全沿用 FerroOS 官方主题原样
# (左上角 logo 是主题内置的 zwrt-brand-logo SVG + logo.svg favicon，随包带入)
[ -e /etc/config/zwrt ] || cat > /etc/config/zwrt <<'EOF'
config settings 'theme'
	option name 'zwrt'
EOF
# 首页默认主题指向 zwrt（不动 system.hostname，保持 FerroOS 官方名牌）
[ -f /etc/config/luci ] && {
	uci -q get luci.core.theme >/dev/null 2>&1 || uci set luci.core.theme=zwrt
	uci -q get luci.main.theme >/dev/null 2>&1 || uci set luci.main.theme=zwrt
	uci commit luci
}
exit 0
DEFS
chmod +x "$ADAPT_DST/root/etc/uci-defaults/99-ferro-home"

echo "  OK: ferro-home-rpcd (zte.pon.home 数据适配) 就位"

# ---------- 5) 清理 ----------
rm -rf "$TMP" && echo "  cleaned tmp"
echo "=== G7615AV5: FerroOS 首页+主题移植完成（前端原版 + rpcd 适配层）==="
