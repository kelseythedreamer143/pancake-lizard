local poll = {}
local ffi = require("ffi")

ffi.cdef([[
    struct pollfd {
        int fd;
        short events;
        short revents;
    };
    int poll(struct pollfd *fds, unsigned long nfds, int timeout);
]])

local POLLIN = 0x001
local POLLOUT = 0x004
local POLLERR = 0x008
local POLLHUP = 0x010

local fds = {}
local callbacks = {}

function poll.add(fd, callback)
    table.insert(fds, { fd = fd, events = POLLIN })
    callbacks[fd] = callback
end

function poll.remove(fd)
    for i, v in ipairs(fds) do
        if v.fd == fd then
            table.remove(fds, i)
            callbacks[fd] = nil
            break
        end
    end
end

function poll.wait(timeout)
    timeout = timeout or -1
    local pfds = ffi.new("struct pollfd[?]", #fds)
    for i, v in ipairs(fds) do
        pfds[i-1].fd = v.fd
        pfds[i-1].events = v.events
    end

    local n = ffi.C.poll(pfds, #fds, timeout)
    if n < 0 then
        return nil, ffi.errno()
    end

    for i = 0, #fds - 1 do
        if pfds[i].revents ~= 0 then
            local fd = pfds[i].fd
            local cb = callbacks[fd]
            if cb then
                if bit.band(pfds[i].revents, POLLIN) ~= 0 then
                    cb()
                end
                if bit.band(pfds[i].revents, POLLHUP + POLLERR) ~= 0 then
                    poll.remove(fd)
                end
            end
        end
    end
    return n
end

return poll