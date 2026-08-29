local pam = {}
local ffi = require("ffi")

ffi.cdef([[
    typedef struct pam_handle pam_handle_t;
    typedef int (*pam_conv_func)(int, const struct pam_message**, struct pam_response**, void*);
    struct pam_message {
        int msg_style;
        const char *msg;
    };
    struct pam_response {
        char *resp;
        int resp_retcode;
    };
    struct pam_conv {
        pam_conv_func conv;
        void *appdata_ptr;
    };
    int pam_start(const char *service, const char *user, const struct pam_conv *conv, pam_handle_t **pamh);
    int pam_end(pam_handle_t *pamh, int status);
    int pam_authenticate(pam_handle_t *pamh, int flags);
    int pam_acct_mgmt(pam_handle_t *pamh, int flags);
]])

local C = ffi.load("pam")
local PAM_SUCCESS = 0
local PAM_PROMPT_ECHO_OFF = 3

local function conv_func(num_msg, msg, resp, appdata_ptr)
    local password = ffi.cast("char*", appdata_ptr)
    resp = ffi.new("struct pam_response[1]")
    resp[0].resp = ffi.new("char[?]", #password + 1, password)
    resp[0].resp_retcode = 0
    return PAM_SUCCESS
end

local conv = ffi.new("struct pam_conv", { conv_func, nil })

function pam.authenticate(user, password)
    local pamh = ffi.new("pam_handle_t*[1]")
    conv.appdata_ptr = ffi.cast("void*", password)
    local ret = C.pam_start("system-auth", user, conv, pamh)
    if ret ~= PAM_SUCCESS then
        return false
    end

    ret = C.pam_authenticate(pamh[0], 0)
    if ret == PAM_SUCCESS then
        ret = C.pam_acct_mgmt(pamh[0], 0)
    end

    C.pam_end(pamh[0], ret)
    return ret == PAM_SUCCESS
end

return pam