local launcher = {}
local log = require("log")

local logger = log.init("pancake-lizard")

function launcher.exec(release_dir)
    local main_lua = release_dir .. "/main.lua"
    if not require("fs").exists(main_lua) then
        logger.error("No main.lua found in release directory: %s", release_dir)
        return 1
    end

    logger.info("Executing LuaJIT with %s", main_lua)

    -- Derive libdir from the pancake-lizard executable location
    local base = arg[0]:match("^(.+)/[^/]+$") or "."
    local libdir = base .. "/../lib/pancake-lizard"
    local lua_path = libdir .. "/?.lua;" .. libdir .. "/shared/?.lua;" .. libdir .. "/pancake/?.lua;" .. libdir .. "/pancake-lizard/?.lua;" .. libdir .. "/sryup/?.lua;" .. libdir .. "/batter/?.lua;" .. libdir .. "/blueberry/?.lua;" .. libdir .. "/eggy/?.lua;" .. libdir .. "/eggshell/?.lua"
    local cmd = string.format("LUA_PATH='%s' /usr/bin/luajit %s", lua_path, main_lua)
    logger.debug("Command: %s", cmd)
    local ok = os.execute(cmd)

    if not ok then
        logger.error("LuaJIT execution failed")
        return 1
    end

    return 0
end

return launcher
