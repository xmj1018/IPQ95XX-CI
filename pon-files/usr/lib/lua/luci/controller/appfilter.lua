-- iStoreOS quickstart 首页「家长控制」卡片跳转 /cgi-bin/luci/admin/services/appfilter
-- 但 destan19/OpenAppFilter 官方只注册 /admin/services/oaf（firstchild -> dashboard）。
-- 这里用 overlay 直接把别名 controller 写进固件 rootfs，避免依赖包 Makefile 扫描而丢失。
-- appfilter -> oaf/dashboard（OAF firstchild 的第一个子节点，序号 10）。
module("luci.controller.appfilter", package.seeall)

function index()
    entry({"admin", "services", "appfilter"},
          alias("admin", "services", "oaf", "dashboard"),
          _("家长控制"), 20).dependent = true
end
