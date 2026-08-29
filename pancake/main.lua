#!/usr/bin/env luajit

local log = require("log")
local sryup = require("sryup")
local batter = require("batter")
local blueberry = require("blueberry")
local eggy = require("eggy")
local eggshell = require("eggshell")
local ipc = require("ipc")

local logger = log.init("pancake")

local function main()
    logger.info("Starting Pancake desktop")

    ipc.init()

    logger.info("Starting window manager (sryup)")
    local wm = sryup.start()
    if not wm then
        logger.error("Failed to start sryup")
        return 1
    end

    logger.info("Starting desktop shell (eggshell)")
    local shell = eggshell.start()
    if not shell then
        logger.error("Failed to start eggshell")
        return 1
    end

    logger.info("Starting screen locker (eggy)")
    local locker = eggy.start()
    if not locker then
        logger.error("Failed to start eggy")
        return 1
    end

    logger.info("Pancake desktop running")
    logger.info("Press Mod+Shift+Q to quit")

    ipc.run_event_loop()

    logger.info("Shutting down")
    eggshell.stop(shell)
    eggy.stop(locker)
    sryup.stop(wm)

    return 0
end

local ok, err = xpcall(main, debug.traceback)
if not ok then
    logger.error("%s", err)
    os.exit(1)
end
os.exit(err or 0)