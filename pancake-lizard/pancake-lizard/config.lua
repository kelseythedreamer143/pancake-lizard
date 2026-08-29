local config = {}
local fs = require("fs")

local DEFAULT_CONFIG = {
    noupgrade = false,
    release = nil,
    pancake_dir = nil,
    fetch_tool = "auto",
}

local CONFIG_PATHS = {
    "/etc/pancake-lizard/config.lua",
    os.getenv("HOME") .. "/.config/pancake-lizard/config.lua",
}

function config.load()
    local cfg = {}
    for k, v in pairs(DEFAULT_CONFIG) do
        cfg[k] = v
    end

    for _, path in ipairs(CONFIG_PATHS) do
        if fs.exists(path) then
            local chunk, err = loadfile(path)
            if chunk then
                local file_cfg = chunk()
                if type(file_cfg) == "table" then
                    for k, v in pairs(file_cfg) do
                        cfg[k] = v
                    end
                end
            end
        end
    end

    if os.getenv("PANCAKE_NOUPGRADE") then
        cfg.noupgrade = true
    end
    if os.getenv("PANCAKE_RELEASE") then
        cfg.release = os.getenv("PANCAKE_RELEASE")
    end
    if os.getenv("PANCAKE_DIR") then
        cfg.pancake_dir = os.getenv("PANCAKE_DIR")
    end
    if os.getenv("PANCAKE_FETCH_TOOL") then
        cfg.fetch_tool = os.getenv("PANCAKE_FETCH_TOOL")
    end

    return cfg
end

function config.get_pancake_dir()
    local cfg = config.load()
    return cfg.pancake_dir or (os.getenv("HOME") .. "/.local/share/pancake")
end

function config.get_fetch_tool()
    local cfg = config.load()
    if cfg.fetch_tool ~= "auto" then
        return cfg.fetch_tool
    end
    if fs.exists("/usr/bin/wget") or fs.exists("/bin/wget") then
        return "wget"
    end
    if fs.exists("/usr/bin/curl") or fs.exists("/bin/curl") then
        return "curl"
    end
    return nil
end

return config