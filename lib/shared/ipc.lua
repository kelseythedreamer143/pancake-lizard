local ipc = {}
local log = require("log")
local ffi = require("ffi")
local posix = require("posix")

local C = ffi.C
local logger = log.init("ipc")

local SOCKET_PATH = "/tmp/pancake-ipc-" .. os.getenv("USER")

local server_fd = nil
local clients = {}

ffi.cdef([[
    struct sockaddr_un {
        uint16_t sun_family;
        char sun_path[108];
    };
    int socket(int domain, int type, int protocol);
    int bind(int sockfd, const struct sockaddr *addr, uint32_t addrlen);
    int listen(int sockfd, int backlog);
    int accept(int sockfd, struct sockaddr *addr, uint32_t *addrlen);
    int connect(int sockfd, const struct sockaddr *addr, uint32_t addrlen);
    ssize_t send(int sockfd, const void *buf, size_t len, int flags);
    ssize_t recv(int sockfd, void *buf, size_t len, int flags);
    int close(int fd);
    int unlink(const char *pathname);
]])

local AF_UNIX = 1
local SOCK_STREAM = 1

function ipc.init()
    posix.unlink(SOCKET_PATH)

    server_fd = C.socket(AF_UNIX, SOCK_STREAM, 0)
    if server_fd < 0 then
        logger.error("Failed to create socket: %d", ffi.errno())
        return false
    end

    local addr = ffi.new("struct sockaddr_un")
    addr.sun_family = AF_UNIX
    ffi.copy(addr.sun_path, SOCKET_PATH)

    if C.bind(server_fd, ffi.cast("struct sockaddr *", addr), ffi.sizeof(addr)) < 0 then
        logger.error("Failed to bind socket: %d", ffi.errno())
        C.close(server_fd)
        return false
    end

    if C.listen(server_fd, 10) < 0 then
        logger.error("Failed to listen: %d", ffi.errno())
        C.close(server_fd)
        return false
    end

    logger.info("IPC server listening on %s", SOCKET_PATH)
    return true
end

function ipc.run_event_loop()
    local poll = require("poll")
    poll.add(server_fd, function()
        local client_fd = C.accept(server_fd, nil, nil)
        if client_fd >= 0 then
            clients[client_fd] = true
            poll.add(client_fd, function()
                ipc.handle_client(client_fd)
            end)
        end
    end)

    while true do
        poll.wait()
    end
end

function ipc.handle_client(fd)
    local buf = ffi.new("char[4096]")
    local n = C.recv(fd, buf, 4095, 0)
    if n <= 0 then
        C.close(fd)
        clients[fd] = nil
        return
    end
    buf[n] = 0
    local msg = ffi.string(buf)
    logger.debug("Received: %s", msg)

    local response = ipc.dispatch(msg)
    if response then
        C.send(fd, response, #response, 0)
    end
end

function ipc.dispatch(msg)
    return '{"status": "ok"}'
end

function ipc.send(msg)
    local fd = C.socket(AF_UNIX, SOCK_STREAM, 0)
    if fd < 0 then return nil end

    local addr = ffi.new("struct sockaddr_un")
    addr.sun_family = AF_UNIX
    ffi.copy(addr.sun_path, SOCKET_PATH)

    if C.connect(fd, ffi.cast("struct sockaddr *", addr), ffi.sizeof(addr)) < 0 then
        C.close(fd)
        return nil
    end

    C.send(fd, msg, #msg, 0)
    local buf = ffi.new("char[4096]")
    local n = C.recv(fd, buf, 4095, 0)
    C.close(fd)

    if n > 0 then
        buf[n] = 0
        return ffi.string(buf)
    end
    return nil
end

return ipc