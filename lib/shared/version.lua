local version = {}

local RELEASES = {
    ["0.1"] = { codename = "cp-violation", date = "2026-08-28" },
}

local DEFAULT_VERSION = "0.1"

function version.parse(input)
    if not input then
        return DEFAULT_VERSION
    end

    if RELEASES[input] then
        return input
    end

    for ver, data in pairs(RELEASES) do
        if data.codename:lower() == input:lower() then
            return ver
        end
    end

    return nil, "Unknown version or codename: " .. input
end

function version.full()
    local ver = DEFAULT_VERSION
    local data = RELEASES[ver]
    return string.format("pancake-lizard %s — %s (prerelease build)", ver, data.codename)
end

function version.info(ver)
    ver = ver or DEFAULT_VERSION
    local data = RELEASES[ver]
    if not data then
        return nil
    end
    return {
        version = ver,
        codename = data.codename,
        date = data.date,
    }
end

function version.list()
    local list = {}
    for ver, data in pairs(RELEASES) do
        table.insert(list, { version = ver, codename = data.codename, date = data.date })
    end
    table.sort(list, function(a, b) return a.version > b.version end)
    return list
end

function version.latest()
    return DEFAULT_VERSION
end

return version