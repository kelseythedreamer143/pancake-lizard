local ffi = require("ffi")

local libc = ffi.load("c")

ffi.cdef([[
    typedef unsigned int mode_t;
    typedef long ssize_t;
    typedef long off_t;
    typedef unsigned int uid_t;
    typedef unsigned int gid_t;
    typedef int pid_t;
    struct stat {
        int st_dev;
        int st_ino;
        int st_mode;
        int st_nlink;
        int st_uid;
        int st_gid;
        int st_rdev;
        off_t st_size;
        long st_blksize;
        long st_blocks;
        long st_atime;
        long st_atimensec;
        long st_mtime;
        long st_mtimensec;
        long st_ctime;
        long st_ctimensec;
    };
    int lstat(const char *path, struct stat *buf);
    int stat(const char *path, struct stat *buf);
    int mkdir(const char *path, mode_t mode);
    int unlink(const char *path);
    int symlink(const char *target, const char *linkpath);
    int rmdir(const char *path);
    char *getcwd(char *buf, size_t size);
    uid_t getuid(void);
    uid_t geteuid(void);

    typedef struct passwd {
        char *pw_name;
        char *pw_passwd;
        uid_t pw_uid;
        gid_t pw_gid;
        char *pw_gecos;
        char *pw_dir;
        char *pw_shell;
    } passwd;
    struct passwd *getpwuid(uid_t uid);
    struct passwd *getpwnam(const char *name);

    typedef struct DIR DIR;
    DIR *opendir(const char *name);
    struct dirent {
        long d_ino;
        off_t d_off;
        unsigned short d_reclen;
        unsigned char d_type;
        char d_name[256];
    };
    struct dirent *readdir(DIR *dirp);
    int closedir(DIR *dirp);
    int readlink(const char *path, char *buf, size_t bufsiz);
    pid_t fork(void);
    pid_t waitpid(pid_t pid, int *status, int options);
    int setenv(const char *name, const char *value, int overwrite);
    int unsetenv(const char *name);
    int execvp(const char *file, char *const argv[]);
]])

local C = libc
local posix = {}

function posix.stat(path)
    local st = ffi.new("struct stat")
    if C.lstat(path, st) == -1 then
        return nil, ffi.errno()
    end
    local mode = st.st_mode
    local type
    if bit.band(mode, 0xF000) == 0x4000 then type = "directory"
    elseif bit.band(mode, 0xF000) == 0x8000 then type = "file"
    elseif bit.band(mode, 0xF000) == 0xA000 then type = "link"
    else type = "other" end
    return {
        type = type,
        mode = mode,
        size = tonumber(st.st_size),
        mtime = tonumber(st.st_mtime),
        ctime = tonumber(st.st_ctime),
    }
end

function posix.mkdir(path, mode)
    if C.mkdir(path, mode or 0x1ED) == -1 then
        return nil, ffi.errno()
    end
    return true
end

function posix.unlink(path)
    if C.unlink(path) == -1 then
        return nil, ffi.errno()
    end
    return true
end

function posix.symlink(target, linkpath)
    if C.symlink(target, linkpath) == -1 then
        return nil, ffi.errno()
    end
    return true
end

function posix.readlink(path)
    local buf = ffi.new("char[4096]")
    local n = C.readlink(path, buf, 4095)
    if n < 0 then
        return nil, ffi.errno()
    end
    return ffi.string(buf, n)
end

function posix.opendir(path)
    local dir = C.opendir(path)
    if dir == nil then
        return nil, ffi.errno()
    end
    return dir
end

function posix.dirents(dir)
    return function()
        local ent = C.readdir(dir)
        if ent == nil then return nil end
        return ffi.string(ent.d_name)
    end
end

function posix.closedir(dir)
    C.closedir(dir)
end

function posix.getuid()
    return tonumber(C.getuid())
end

function posix.geteuid()
    return tonumber(C.geteuid())
end

function posix.getpwuid(uid)
    local pwd = C.getpwuid(uid)
    if pwd == nil then
        return nil
    end
    return {
        pw_name = ffi.string(pwd.pw_name),
        pw_passwd = ffi.string(pwd.pw_passwd),
        pw_uid = tonumber(pwd.pw_uid),
        pw_gid = tonumber(pwd.pw_gid),
        pw_gecos = ffi.string(pwd.pw_gecos),
        pw_dir = ffi.string(pwd.pw_dir),
        pw_shell = ffi.string(pwd.pw_shell),
    }
end

function posix.getpwnam(name)
    local pwd = C.getpwnam(name)
    if pwd == nil then
        return nil
    end
    return {
        pw_name = ffi.string(pwd.pw_name),
        pw_passwd = ffi.string(pwd.pw_passwd),
        pw_uid = tonumber(pwd.pw_uid),
        pw_gid = tonumber(pwd.pw_gid),
        pw_gecos = ffi.string(pwd.pw_gecos),
        pw_dir = ffi.string(pwd.pw_dir),
        pw_shell = ffi.string(pwd.pw_shell),
    }
end

function posix.fork()
    return tonumber(C.fork())
end

function posix.waitpid(pid)
    local status = ffi.new("int[1]")
    local ret = C.waitpid(pid, status, 0)
    if ret == -1 then
        return nil, ffi.errno()
    end
    return tonumber(status[0])
end

function posix.setenv(name, value, overwrite)
    return C.setenv(name, value, overwrite or 1) == 0
end

function posix.unsetenv(name)
    return C.unsetenv(name) == 0
end

function posix.execvp(file, argv)
    local argc = #argv
    local argv_c = ffi.new("char*[?]", argc + 1)
    local argv_strings = {}
    for i, arg in ipairs(argv) do
        local cstr = ffi.new("char[?]", #arg + 1)
        ffi.copy(cstr, arg)
        argv_strings[i] = cstr
        argv_c[i-1] = cstr
    end
    argv_c[argc] = nil
    return C.execvp(file, argv_c)
end

return posix