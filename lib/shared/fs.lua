local fs = {}
local posix = require("posix")

function fs.exists(path)
    local f = io.open(path, "r")
    if f then
        f:close()
        return true
    end
    return false
end

function fs.is_dir(path)
    local attr = posix.stat(path)
    return attr and attr.type == "directory"
end

function fs.is_link(path)
    return false
end

function fs.read_file(path)
    local f = io.open(path, "r")
    if not f then
        return nil, "Cannot open file: " .. path
    end
    local content = f:read("*a")
    f:close()
    return content
end

function fs.write_file(path, content)
    local f = io.open(path, "w")
    if not f then
        return false, "Cannot write file: " .. path
    end
    f:write(content)
    f:close()
    return true
end

function fs.mkdir_p(path)
    local cmd = "mkdir -p " .. path:gsub(" ", "\\ ")
    return os.execute(cmd) == 0
end

function fs.unlink(path)
    return os.remove(path)
end

function fs.symlink(target, linkpath)
    return posix.symlink(target, linkpath)
end

function fs.read_dir(path)
    local entries = {}
    local dir = posix.opendir(path)
    if not dir then
        return nil, "Cannot open directory: " .. path
    end
    for entry in posix.dirents(dir) do
        if entry ~= "." and entry ~= ".." then
            table.insert(entries, entry)
        end
    end
    posix.closedir(dir)
    return entries
end

return fs