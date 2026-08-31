local pty = {}
local ffi = require("ffi")
local posix = require("posix")

ffi.cdef([[
    typedef int pid_t;
    typedef long ssize_t;
    int openpty(int *amaster, int *aslave, char *name, const struct termios *termp, const struct winsize *winp);
    int forkpty(int *amaster, char *name, const struct termios *termp, const struct winsize *winp);
    int posix_openpt(int flags);
    int grantpt(int fd);
    int unlockpt(int fd);
    char *ptsname(int fd);
    int tcgetattr(int fd, struct termios *termios_p);
    int tcsetattr(int fd, int optional_actions, const struct termios *termios_p);
    int ioctl(int fd, unsigned long request, ...);
    pid_t fork(void);
    int execvp(const char *file, char *const argv[]);
    int waitpid(pid_t pid, int *wstatus, int options);
    int kill(pid_t pid, int sig);
    int close(int fd);
    ssize_t read(int fd, void *buf, size_t count);
    ssize_t write(int fd, const void *buf, size_t count);
    pid_t setsid(void);
    int dup2(int oldfd, int newfd);
    void _exit(int status);

    struct termios {
        unsigned long c_iflag;
        unsigned long c_oflag;
        unsigned long c_cflag;
        unsigned long c_lflag;
        unsigned char c_cc[32];
    };
    struct winsize {
        unsigned short ws_row;
        unsigned short ws_col;
        unsigned short ws_xpixel;
        unsigned short ws_ypixel;
    };
]])

local C = ffi.C
local TIOCSWINSZ = 0x5414
local TCSAFLUSH = 2

function pty.open()
    local master = ffi.new("int[1]")
    local slave = ffi.new("int[1]")
    if C.openpty(master, slave, nil, nil, nil) < 0 then
        return nil, "openpty failed: " .. ffi.errno()
    end

    local pid = C.fork()
    if pid < 0 then
        C.close(master[0])
        C.close(slave[0])
        return nil, "fork failed: " .. ffi.errno()
    end

    if pid == 0 then
        C.close(master[0])
        C.setsid()
        C.ioctl(slave[0], 0x540E, 0)
        C.dup2(slave[0], 0)
        C.dup2(slave[0], 1)
        C.dup2(slave[0], 2)
        if slave[0] > 2 then C.close(slave[0]) end

        local shell = os.getenv("SHELL") or "/bin/sh"
        local argv = ffi.new("char*[3]", { shell, "-l", nil })
        C.execvp(shell, argv)
        C._exit(1)
    end

    C.close(slave[0])
    return master[0], pid
end

function pty.read(fd)
    local buf = ffi.new("char[4096]")
    local n = C.read(fd, buf, 4095)
    if n > 0 then
        return ffi.string(buf, n)
    elseif n == 0 then
        return nil
    else
        return nil, ffi.errno()
    end
end

function pty.write(fd, data)
    return C.write(fd, data, #data)
end

function pty.set_term(fd, term)
end

function pty.set_size(fd, cols, rows)
    local ws = ffi.new("struct winsize")
    ws.ws_col = cols
    ws.ws_row = rows
    ws.ws_xpixel = 0
    ws.ws_ypixel = 0
    C.ioctl(fd, TIOCSWINSZ, ws)
end

function pty.close(fd, pid)
    C.close(fd)
    C.kill(pid, 15)
    C.waitpid(pid, nil, 0)
end

return pty