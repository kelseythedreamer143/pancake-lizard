local logs = {}
local log = require("log")
local fs = require("fs")

local logger = log.init("pancake")

local LOG_DIR = os.getenv("PANCAKE_LOG_DIR") or (os.getenv("HOME") .. "/.local/share/pancake/logs")

function logs.show()
    if not fs.exists(LOG_DIR) then
        logger.warning("Log directory does not exist: %s", LOG_DIR)
        return 0
    end

    local entries = fs.read_dir(LOG_DIR)
    if not entries or #entries == 0 then
        print("No logs found")
        return 0
    end

    table.sort(entries, function(a, b) return a > b end)

    for _, file in ipairs(entries) do
        local path = LOG_DIR .. "/" .. file
        local content = fs.read_file(path)
        if content then
            print("=== " .. file .. " ===")
            print(content)
        end
    end
    return 0
end

function logs.get_log_dir()
    return LOG_DIR
end

return logs