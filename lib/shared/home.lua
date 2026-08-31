local home = {}
local posix = require("posix")
local fs = require("fs")

function home.get_current_uid()
    return posix.getuid()
end

function home.get_passwd_uid(uid)
    local pwd = posix.getpwuid(uid)
    if pwd and pwd.pw_dir then
        return pwd.pw_dir
    end
    return nil
end

function home.get_passwd_user(username)
    local pwd = posix.getpwnam(username)
    if pwd and pwd.pw_dir then
        return pwd.pw_dir
    end
    return nil
end

function home.resolve_home(home_arg)
    if home_arg then
        if not fs.exists(home_arg) then
            return nil, "home directory does not exist: " .. home_arg
        end
        return home_arg
    end

    local uid = home.get_current_uid()
    local passwd_home = home.get_passwd_uid(uid)
    if passwd_home then
        return passwd_home
    end

    local env_home = os.getenv("HOME")
    if env_home and fs.exists(env_home) then
        return env_home
    end

    return nil, "could not determine home directory"
end

function home.config_dir(home_dir, tool)
    return home_dir .. "/.config/pancake-lizard/" .. tool
end

function home.script_path(home_dir, tool)
    return home.config_dir(home_dir, tool) .. "/" .. tool .. ".lua"
end

function home.ensure_config_dirs(home_dir)
    local tools = {"pancake", "pancake-lizard", "sryup", "batter", "blueberry", "eggy", "eggshell"}
    for _, tool in ipairs(tools) do
        local dir = home.config_dir(home_dir, tool)
        fs.mkdir_p(dir)
    end
end

return home