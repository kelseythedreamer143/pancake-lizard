local fetch = {}
local log = require("log")
local config = require("config")

local logger = log.init("pancake-lizard")

local RELEASE_BASE_URL = "https://releases.pancake-lizard.org"

function fetch.fetch_release(ver, dest_dir)
    local tool = config.get_fetch_tool()
    if not tool then
        return nil, "No fetch tool available (wget or curl required)"
    end

    local url = RELEASE_BASE_URL .. "/" .. ver .. ".tar.gz"
    local tmp_file = "/tmp/pancake-" .. ver .. ".tar.gz"

    logger.info("Downloading %s using %s", url, tool)

    local cmd
    if tool == "wget" then
        cmd = string.format("wget -q -O %s %s", tmp_file, url)
    else
        cmd = string.format("curl -s -L -o %s %s", tmp_file, url)
    end

    local ok = os.execute(cmd)
    if not ok then
        return nil, "Download failed"
    end

    logger.info("Extracting to %s", dest_dir)
    local fs = require("fs")
    fs.mkdir_p(dest_dir)

    local extract_cmd = string.format("tar -xzf %s -C %s", tmp_file, dest_dir)
    ok = os.execute(extract_cmd)
    os.remove(tmp_file)

    if not ok then
        return nil, "Extraction failed"
    end

    return true
end

return fetch