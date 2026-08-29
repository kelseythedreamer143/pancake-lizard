local release = {}
local fs = require("fs")
local version = require("version")
local config = require("config")

function release.determine(cfg)
    if cfg.release then
        local ver, err = version.parse(cfg.release)
        if not ver then
            error(err)
        end
        return ver
    end

    local pancake_dir = config.get_pancake_dir()
    local version_file = pancake_dir .. "/VERSION"
    if fs.exists(version_file) then
        local content = fs.read_file(version_file)
        if content then
            local ver = content:match("^(%S+)")
            if ver and version.parse(ver) then
                return ver
            end
        end
    end

    return version.latest()
end

function release.check_local(dir, expected_ver)
    if not fs.exists(dir) then
        return false
    end
    local version_file = dir .. "/version.lua"
    if not fs.exists(version_file) then
        return false
    end
    local chunk, err = loadfile(version_file)
    if not chunk then
        return false
    end
    local info = chunk()
    if not info or info.version ~= expected_ver then
        return false
    end
    return true
end

return release