local dispatcher = {}
local home = require("home")
local log = require("log")

local logger = log.init("dispatcher")

function dispatcher.get_libdir()
    local base = arg[0]:match("^(.+)/[^/]+$") or "."
    return base .. "/../lib/pancake-lizard"
end

function dispatcher.build_lua_path(tool, libdir)
    libdir = libdir or dispatcher.get_libdir()
    local paths = {
        libdir .. "/shared/?.lua",
        libdir .. "/" .. tool .. "/?.lua",
        libdir .. "/?.lua",
    }
    return table.concat(paths, ";") .. ";" .. (os.getenv("LUA_PATH") or "")
end

function dispatcher.parse_args(argv)
    local result = {
        home = nil,
        help = false,
        tool_args = {},
    }
    
    local i = 1
    while i <= #argv do
        local arg = argv[i]
        if arg == "--help" or arg == "-h" then
            result.help = true
        elseif arg:match("^--home=") then
            result.home = arg:sub(8)
        elseif arg == "--home" then
            i = i + 1
            if i <= #argv then
                result.home = argv[i]
            else
                return nil, "--home requires a path argument"
            end
        elseif arg == "--" then
            i = i + 1
            while i <= #argv do
                table.insert(result.tool_args, argv[i])
                i = i + 1
            end
            break
        else
            table.insert(result.tool_args, arg)
        end
        i = i + 1
    end
    
    return result
end

function dispatcher.find_luajit()
    local paths = {"/usr/bin/luajit", "/usr/local/bin/luajit", "/bin/luajit"}
    for _, path in ipairs(paths) do
        local f = io.open(path, "r")
        if f then
            f:close()
            return path
        end
    end
    return "luajit"
end

function dispatcher.resolve_config(home_dir, tool)
    local config_dir = home.config_dir(home_dir, tool)
    local script_path = home.script_path(home_dir, tool)
    
    if not require("fs").exists(script_path) then
        return nil, string.format("configuration script not found:\n  %s", script_path)
    end
    
    return script_path
end

function dispatcher.exec_script(luajit, script_path, tool_args, env, tool)
    local cmd_args = {luajit, script_path}
    for _, arg in ipairs(tool_args) do
        table.insert(cmd_args, arg)
    end
    
    logger.debug("Executing: %s", table.concat(cmd_args, " "))
    
    local posix = require("posix")
    local pid = posix.fork()
    if pid == 0 then
        if env then
            for k, v in pairs(env) do
                posix.setenv(k, v, true)
            end
        end
        -- Set LUA_PATH for the child process so it can find system modules
        local lua_path = dispatcher.build_lua_path(tool)
        posix.setenv("LUA_PATH", lua_path, true)
        -- Use execvp to preserve argument boundaries
        posix.execvp(luajit, cmd_args)
        -- If execvp returns, it failed
        os.exit(1)
    elseif pid and pid > 0 then
        local status = posix.waitpid(pid)
        return status or 0
    else
        -- Fork failed, fallback to os.execute
        local full_cmd = table.concat(cmd_args, " ")
        return os.execute(full_cmd) and 0 or 1
    end
end

function dispatcher.run(tool, argv, extra_env)
    local parsed, err = dispatcher.parse_args(argv)
    if not parsed then
        io.stderr:write("error: " .. err .. "\n")
        return 1
    end
    
    if parsed.help then
        dispatcher.print_help(tool)
        return 0
    end
    
    local target_home, err = home.resolve_home(parsed.home)
    if not target_home then
        io.stderr:write("error: " .. err .. "\n")
        return 1
    end
    
    local script_path, err = dispatcher.resolve_config(target_home, tool)
    if not script_path then
        io.stderr:write("error: " .. err .. "\n")
        return 1
    end
    
    local luajit = dispatcher.find_luajit()
    local env = {
        PANCAKE_LIZARD_HOME = target_home,
        PANCAKE_LIZARD_TOOL = tool,
    }
    if extra_env then
        for k, v in pairs(extra_env) do
            env[k] = v
        end
    end
    
    return dispatcher.exec_script(luajit, script_path, parsed.tool_args, env, tool)
end

function dispatcher.print_help(tool)
    print(string.format("Usage: %s [options] [arguments...]", tool))
    print("")
    print("Options:")
    print("  --home=PATH     Use PATH as the target user's home directory")
    print("  --home PATH     Use PATH as the target user's home directory")
    print("  --help, -h      Show this help message")
    print("")
    print(string.format("The actual %s implementation is loaded from:", tool))
    print(string.format("  <home>/.config/pancake-lizard/%s/%s.lua", tool, tool))
    print("")
    print("All arguments after dispatcher options are forwarded to the Lua script.")
end

return dispatcher