local batter = {}
local log = require("log")
local desktop = require("desktop")
local x11 = require("x11")

local logger = log.init("batter")

function batter.start()
    logger.info("Starting application launcher")

    local entries = desktop.get_applications()
    if #entries == 0 then
        logger.warning("No applications found")
        return
    end

    local selection = batter.run_dmenu(entries)
    if selection then
        logger.info("Launching: %s", selection.cmd)
        os.execute(selection.cmd .. " &")
    end
end

function batter.run_dmenu(entries)
    local input = {}
    for _, entry in ipairs(entries) do
        table.insert(input, entry.name)
    end
    local stdin = table.concat(input, "\n")

    local handle = io.popen("batter_run", "w")
    if handle then
        handle:write(stdin)
        handle:close()
    end

    return nil
end

return batter