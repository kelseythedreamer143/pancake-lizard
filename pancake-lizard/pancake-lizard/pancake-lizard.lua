#!/usr/bin/env luajit

local base = arg[0]:match("^(.+)/[^/]+$") or "."
local libdir = base .. "/../lib/pancake-lizard"
package.path = libdir .. "/shared/?.lua;" .. libdir .. "/pancake/?.lua;" .. libdir .. "/pancake-lizard/?.lua;" .. libdir .. "/sryup/?.lua;" .. libdir .. "/batter/?.lua;" .. libdir .. "/blueberry/?.lua;" .. libdir .. "/eggy/?.lua;" .. libdir .. "/eggshell/?.lua;" .. libdir .. "/?.lua;" .. package.path

local log = require("log")
local config = require("config")
local release = require("release")
local fetch = require("fetch")
local launcher = require("launcher")

local logger = log.init("pancake-lizard")

local function main()
    logger.info("Starting Pancake-Lizard")

    local cfg = config.load()
    logger.debug("Config loaded: noupgrade=%s", tostring(cfg.noupgrade))

    local ver = release.determine(cfg)
    logger.info("Target release: %s", ver)

    local pancake_dir = config.get_pancake_dir()
    local release_dir = pancake_dir .. "/releases/" .. ver

    if not release.check_local(release_dir, ver) then
        if cfg.noupgrade then
            logger.error("Release %s not found and noupgrade is enabled", ver)
            return 1
        end
        logger.info("Fetching release %s", ver)
        local ok, err = fetch.fetch_release(ver, release_dir)
        if not ok then
            logger.error("Failed to fetch release: %s", err)
            return 1
        end
    end

    logger.info("Launching Pancake %s", ver)
    return launcher.exec(release_dir)
end

local ok, err = xpcall(main, debug.traceback)
if not ok then
    logger.error("%s", err)
    os.exit(1)
end
os.exit(err or 0)