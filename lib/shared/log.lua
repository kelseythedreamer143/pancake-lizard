local log = {}

local LEVELS = {
    debug = 1,
    info = 2,
    warning = 3,
    error = 4,
}

local current_level = LEVELS.info
local log_file = nil

local function init(component, level, file)
    if level then
        current_level = LEVELS[level] or LEVELS.info
    end
    if file then
        log_file = io.open(file, "a")
    end
    return setmetatable({ component = component }, {
        __index = function(_, k)
            if LEVELS[k] then
                return function(...)
                    if LEVELS[k] >= current_level then
                        local msg = string.format(...)
                        local line = string.format("[%s] %s", component, msg)
                        io.stderr:write(line .. "\n")
                        if log_file then
                            log_file:write(os.date("[%Y-%m-%d %H:%M:%S] ") .. line .. "\n")
                            log_file:flush()
                        end
                    end
                end
            end
            return log[k]
        end
    })
end

function log.init(component, level, file)
    return init(component, level, file)
end

function log.set_level(level)
    current_level = LEVELS[level] or LEVELS.info
end

function log.set_file(file)
    if log_file then
        log_file:close()
    end
    log_file = file and io.open(file, "a") or nil
end

return log