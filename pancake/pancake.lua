#!/usr/bin/env luajit

local base = arg[0]:match("^(.+)/[^/]+$") or "."
local libdir = base .. "/../lib/pancake-lizard"
package.path = libdir .. "/shared/?.lua;" .. libdir .. "/pancake/?.lua;" .. libdir .. "/pancake-lizard/?.lua;" .. libdir .. "/sryup/?.lua;" .. libdir .. "/batter/?.lua;" .. libdir .. "/blueberry/?.lua;" .. libdir .. "/eggy/?.lua;" .. libdir .. "/eggshell/?.lua;" .. libdir .. "/?.lua;" .. package.path

local argparse = require("argparse")
local log = require("log")
local version = require("version")
local init = require("init")
local logs = require("logs")

local function main()
    local parser = argparse("pancake", "Pancake-Lizard CLI")
    parser:flag("--version", "Show version and exit")
    parser:option("--init", "Initialize release by version or codename"):args(1)
    parser:flag("--logs", "Show combined Pancake logs")
    parser:flag("--restart", "Restart Pancake")
    parser:flag("--kill", "Kill Pancake")

    local args = parser:parse()

    if args.version then
        print(version.full())
        return 0
    end

    if args.init then
        return init.run(args.init)
    end

    if args.logs then
        return logs.show()
    end

    if args.restart then
        local logger = log.init("pancake"); logger.info("Restart requested")
        return 0
    end

    if args.kill then
        local logger = log.init("pancake"); logger.info("Kill requested")
        return 0
    end

    parser:print_help()
    return 0
end

local ok, err = xpcall(main, debug.traceback)
if not ok then
    local logger = log.init("pancake")
    logger.error("%s", err)
    os.exit(1)
end
os.exit(0)