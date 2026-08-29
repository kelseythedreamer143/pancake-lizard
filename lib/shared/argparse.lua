local argparse = {}

function argparse(name, description)
    local self = {
        name = name,
        description = description,
        flags = {},
        options = {},
        commands = {},
    }

    function self:flag(long, desc)
        local names = {}
        for n in long:gmatch("%S+") do
            table.insert(names, n)
        end
        local short = names[1]:match("^%-%.(.)$")
        local long_name = names[1]:match("^%-%-(.+)$") or names[1]
        self.flags[long_name] = { short = short, desc = desc }
        return self
    end

    function self:option(long, desc)
        local names = {}
        for n in long:gmatch("%S+") do
            table.insert(names, n)
        end
        local short = names[1]:match("^%-%.(.)$")
        local long_name = names[1]:match("^%-%-(.+)$") or names[1]
        self.options[long_name] = { short = short, desc = desc, args = 1 }
        return self
    end

    function self:args(n)
        if self._last_option then
            self.options[self._last_option].args = n
        end
        return self
    end

    function self:parse(argv)
        argv = argv or arg
        local result = {}
        local i = 1
        while i <= #argv do
            local a = argv[i]
            if a:match("^%-%-") then
                local name = a:sub(3)
                if self.flags[name] then
                    result[name] = true
                elseif self.options[name] then
                    local opt = self.options[name]
                    local vals = {}
                    for j = 1, opt.args do
                        i = i + 1
                        if i <= #argv then
                            table.insert(vals, argv[i])
                        end
                    end
                    result[name] = #vals == 1 and vals[1] or vals
                else
                    error("Unknown option: --" .. name)
                end
            elseif a:match("^%-") then
                local name = a:sub(2)
                if self.flags[name] then
                    result[name] = true
                elseif self.options[name] then
                    local opt = self.options[name]
                    local vals = {}
                    for j = 1, opt.args do
                        i = i + 1
                        if i <= #argv then
                            table.insert(vals, argv[i])
                        end
                    end
                    result[name] = #vals == 1 and vals[1] or vals
                else
                    error("Unknown option: -" .. name)
                end
            else
                table.insert(result, a)
            end
            i = i + 1
        end
        return result
    end

    function self:print_help()
        print(self.name .. " - " .. self.description)
        print("")
        print("Usage: " .. self.name .. " [options]")
        print("")
        print("Options:")
        for name, opt in pairs(self.options) do
            local s = opt.short and "-" .. opt.short .. ", " or "    "
            print("  " .. s .. "--" .. name .. (opt.args > 1 and " <arg>..." or opt.args == 1 and " <arg>" or ""))
            print("      " .. opt.desc)
        end
        for name, flag in pairs(self.flags) do
            local s = flag.short and "-" .. flag.short .. ", " or "    "
            print("  " .. s .. "--" .. name)
            print("      " .. flag.desc)
        end
    end

    return self
end

return argparse