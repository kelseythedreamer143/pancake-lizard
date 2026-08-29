local desktop = {}
local log = require("log")
local fs = require("fs")

local logger = log.init("batter")

local DESKTOP_DIRS = {
    "/usr/share/applications",
    "/usr/local/share/applications",
    os.getenv("HOME") .. "/.local/share/applications",
}

function desktop.get_applications()
    local apps = {}
    local seen = {}

    for _, dir in ipairs(DESKTOP_DIRS) do
        if fs.exists(dir) then
            local files = fs.read_dir(dir)
            if files then
                for _, file in ipairs(files) do
                    if file:match("%.desktop$") then
                        local entry = desktop.parse(dir .. "/" .. file)
                        if entry and not entry.Hidden and not entry.NoDisplay then
                            local key = entry.Exec or entry.Name
                            if not seen[key] then
                                seen[key] = true
                                table.insert(apps, entry)
                            end
                        end
                    end
                end
            end
        end
    end

    table.sort(apps, function(a, b)
        return (a.Name or ""):lower() < (b.Name or ""):lower()
    end)

    return apps
end

function desktop.parse(path)
    local content = fs.read_file(path)
    if not content then return nil end

    local entry = {}
    local in_desktop = false

    for line in content:gmatch("[^\r\n]+") do
        line = line:match("^%s*(.-)%s*$")
        if line == "[Desktop Entry]" then
            in_desktop = true
        elseif in_desktop and line:match("^%[") then
            in_desktop = false
        elseif in_desktop then
            local key, val = line:match("^([^=]+)=(.*)$")
            if key and val then
                key = key:match("^%s*(.-)%s*$")
                val = val:match("^%s*(.-)%s*$")
                entry[key] = val
            end
        end
    end

    if not entry.Type or entry.Type ~= "Application" then
        return nil
    end

    if entry.Exec then
        entry.cmd = desktop.parse_exec(entry.Exec)
    end

    return entry
end

function desktop.parse_exec(exec)
    return exec:gsub("%%[fFuU]", ""):gsub("%%[iIcCk]", ""):match("^%s*(.-)%s*$")
end

return desktop