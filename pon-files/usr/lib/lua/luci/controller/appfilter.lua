-- 与 iStoreOS 25.12.6 官方 luci-app-oaf 的 appfilter 节点实现完全一致。
-- 首页「家长控制」卡片跳 /cgi-bin/luci/admin/services/appfilter；官方做法是把它
-- 注册为一个纯重定向(call)+leaf，302 到 /admin/services/oaf（地址栏最终显示 oaf，
-- 服务菜单只高亮 OAF行为管理，不产生重复的「家长控制」菜单项）。
-- destan19 版 OAF 只注册 oaf 节点、无此重定向，故用 overlay 补上（不改 OAF 本体源码）。
module("luci.controller.appfilter", package.seeall)

function index()
    entry({"admin", "services", "appfilter"}, call("redirect_to_oaf")).leaf = true
end

function redirect_to_oaf(path, ...)
    local newargs = {}
    if path ~= nil then
        newargs = {path == "user_list" and "users" or path == "user" and "whitelist" or path == "time" and "mac_filter" or path == "advance" and "advanced" or path, ...}
    end
    luci.http.redirect(luci.dispatcher.build_url("admin", "services", "oaf", unpack(newargs)))
end
