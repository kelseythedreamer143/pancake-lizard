local x11 = {}
local ffi = require("ffi")

ffi.cdef([[
    typedef unsigned long XID;
    typedef XID Window;
    typedef XID Drawable;
    typedef XID Font;
    typedef XID Pixmap;
    typedef XID Cursor;
    typedef XID Colormap;
    typedef XID Atom;
    typedef XID VisualID;
    typedef XID Time;
    typedef unsigned long KeySym;

    typedef struct Display Display;
    typedef struct Screen Screen;
    typedef struct XEvent XEvent;
    typedef struct XWindowAttributes {
        int x, y;
        int width, height;
        int border_width;
        int depth;
        VisualID visual;
        int root;
        int class;
        int bit_gravity;
        int win_gravity;
        int backing_store;
        unsigned long backing_planes;
        unsigned long backing_pixel;
        int save_under;
        int map_state;
        int all_event_masks;
        int your_event_mask;
        int do_not_propagate_mask;
        int override_redirect;
        Colormap colormap;
    } XWindowAttributes;
    typedef struct XTextProperty {
        unsigned char *value;
        Atom encoding;
        int format;
        unsigned long nitems;
    } XTextProperty;
    typedef struct XClassHint {
        char *res_name;
        char *res_class;
    } XClassHint;
    typedef struct XSizeHints {
        long flags;
        int x, y;
        int width, height;
        int min_width, min_height;
        int max_width, max_height;
        int width_inc, height_inc;
        struct { int x, y; } min_aspect, max_aspect;
        int base_width, base_height;
        int win_gravity;
    } XSizeHints;
    typedef struct XWMHints {
        long flags;
        int input;
        int initial_state;
        Pixmap icon_pixmap;
        Window icon_window;
        int icon_x, icon_y;
        Pixmap icon_mask;
        XID window_group;
    } XWMHints;
    typedef struct XSetWindowAttributes {
        Pixmap background_pixmap;
        unsigned long background_pixel;
        Pixmap border_pixmap;
        unsigned long border_pixel;
        int bit_gravity;
        int win_gravity;
        int backing_store;
        unsigned long backing_planes;
        unsigned long backing_pixel;
        int save_under;
        long event_mask;
        long do_not_propagate_mask;
        int override_redirect;
        Colormap colormap;
        Cursor cursor;
    } XSetWindowAttributes;
    typedef struct XWindowChanges {
        int x, y;
        int width, height;
        int border_width;
        int sibling;
        int stack_mode;
    } XWindowChanges;
    Display* XOpenDisplay(const char*);
    int XCloseDisplay(Display*);
    Window XDefaultRootWindow(Display*);
    int XDefaultScreen(Display*);
    Screen* XDefaultScreenOfDisplay(Display*);
    int XSelectInput(Display*, Window, long);
    int XKeysymToKeycode(Display*, unsigned long);
    int XGrabKey(Display*, int, unsigned int, Window, int, int, int);
    int XNextEvent(Display*, XEvent*);
    int XGetWindowAttributes(Display*, Window, XWindowAttributes*);
    int XMapWindow(Display*, Window);
    int XUnmapWindow(Display*, Window);
    int XMoveResizeWindow(Display*, Window, int, int, unsigned int, unsigned int);
    int XConfigureWindow(Display*, Window, unsigned int, XWindowChanges*);
    int XSetInputFocus(Display*, Window, int, Time);
    int XGetInputFocus(Display*, Window*, int*);
    int XKillClient(Display*, Window);
    int XGetClassHint(Display*, Window, XClassHint*);
    int XSetClassHint(Display*, Window, XClassHint*);
    int XGetWMName(Display*, Window, XTextProperty*);
    void XFree(void*);
    Atom XInternAtom(Display*, const char*, int);
    unsigned long XKeycodeToKeysym(Display*, int, int);
    Window XCreateWindow(Display*, Window, int, int, unsigned int, unsigned int, unsigned int, int, unsigned int, VisualID, unsigned long, XSetWindowAttributes*);
    void XStoreName(Display*, Window, const char*);
    void XDestroyWindow(Display*, Window);
    int XConnectionNumber(Display*);
    int XPending(Display*);
    char *XKeysymToString(unsigned long, char*, int);
    unsigned long XStringToKeysym(const char*);
    int XGrabKeyboard(Display*, Window, int, int, int, Time);
    int XUngrabKeyboard(Display*, Time);
    int XGrabPointer(Display*, Window, int, unsigned int, int, int, Window, Cursor, Time);
    int XUngrabPointer(Display*, Time);
    void XClearWindow(Display*, Window);
    int XChangeActivePointerGrab(Display*, unsigned int, Cursor, Time);
    int XChangeProperty(Display*, Window, Atom, Atom, int, int, const unsigned char*, int);
    int XDeleteProperty(Display*, Window, Atom);
    int XGetWindowProperty(Display*, Window, Atom, long, long, int, Atom, Atom*, int*, unsigned long*, unsigned long*, unsigned char**);
    int XDisplayWidth(Display*, int);
    int XDisplayHeight(Display*, int);
]])

local C = ffi.load("X11")

local X = {}

X.NoEventMask = 0
X.KeyPressMask = 1
X.KeyReleaseMask = 2
X.ButtonPressMask = 4
X.ButtonReleaseMask = 8
X.EnterWindowMask = 16
X.LeaveWindowMask = 32
X.PointerMotionMask = 64
X.PointerMotionHintMask = 128
X.Button1Mask = 256
X.Button2Mask = 512
X.Button3Mask = 1024
X.Button4Mask = 2048
X.Button5Mask = 4096
X.ButtonMask = 65535
X.KeymapStateMask = 65536
X.ExposureMask = 131072
X.VisibilityChangeMask = 262144
X.StructureNotifyMask = 524288
X.ResizeRedirectMask = 1048576
X.SubstructureNotifyMask = 1048576
X.SubstructureRedirectMask = 2097152
X.FocusChangeMask = 4194304
X.PropertyChangeMask = 8388608
X.ColormapChangeMask = 16777216
X.OwnerGrabButtonMask = 33554432

X.KeyPress = 2
X.KeyRelease = 3
X.ButtonPress = 4
X.ButtonRelease = 5
X.MotionNotify = 6
X.EnterNotify = 7
X.LeaveNotify = 8
X.FocusIn = 9
X.FocusOut = 10
X.KeymapNotify = 11
X.Expose = 12
X.GraphicsExpose = 13
X.NoExpose = 14
X.VisibilityNotify = 15
X.CreateNotify = 16
X.DestroyNotify = 17
X.UnmapNotify = 18
X.MapNotify = 19
X.MapRequest = 20
X.ReparentNotify = 21
X.ConfigureNotify = 22
X.ConfigureRequest = 23
X.GravityNotify = 24
X.ResizeRequest = 24
X.CirculateNotify = 25
X.CirculateRequest = 26
X.PropertyNotify = 28
X.SelectionClear = 29
X.SelectionRequest = 30
X.SelectionNotify = 31
X.ColormapNotify = 32
X.ClientMessage = 33
X.MappingNotify = 34
X.GenericEvent = 35
X.LASTEvent = 36

X.ShiftMask = 1
X.LockMask = 2
X.ControlMask = 4
X.Mod1Mask = 8
X.Mod2Mask = 16
X.Mod3Mask = 32
X.Mod4Mask = 64
X.Mod5Mask = 128

X.Button1 = 1
X.Button2 = 2
X.Button3 = 3
X.Button4 = 4
X.Button5 = 5

X.RevertToNone = 0
X.RevertToPointerRoot = 1
X.RevertToParent = 2

X.CurrentTime = 0

X.XK_Return = 0xff0d
X.XK_Tab = 0xff09
X.XK_space = 0x0020
X.XK_q = 0x0071
X.XK_d = 0x0064
X.XK_b = 0x0062
X.XK_h = 0x0068
X.XK_j = 0x006a

X.CWBackPixmap = 1
X.CWBackPixel = 2
X.CWBorderPixmap = 4
X.CWBorderPixel = 8
X.CWBitGravity = 16
X.CWWinGravity = 32
X.CWBackingStore = 64
X.CWBackingPlanes = 128
X.CWBackingPixel = 256
X.CWOverrideRedirect = 512
X.CWSaveUnder = 1024
X.CWEventMask = 2048
X.CWDontPropagate = 4096
X.CWColormap = 8192
X.CWCursor = 16384

X.CopyFromParent = 0
X.InputOutput = 1
X.InputOnly = 2

X.PropModeReplace = 0
X.PropModePrepend = 1
X.PropModeAppend = 2

X.ATOM = 4
X.CARDINAL = 6

X.XK_k = 0x006b
X.XK_l = 0x006c
X.XK_1 = 0x0031
X.XK_2 = 0x0032
X.XK_3 = 0x0033
X.XK_4 = 0x0034
X.XK_5 = 0x0035
X.XK_6 = 0x0036
X.XK_7 = 0x0037
X.XK_8 = 0x0038
X.XK_9 = 0x0039

function x11.open_display(name)
    return C.XOpenDisplay(name)
end

function x11.close_display(display)
    C.XCloseDisplay(display)
end

function x11.root_window(display)
    return C.XDefaultRootWindow(display)
end

function x11.default_screen(display)
    return C.XDefaultScreen(display)
end

function x11.select_input(display, window, mask)
    C.XSelectInput(display, window, mask)
end

function x11.grab_keys(display, root)
end

function x11.grab_key(display, root, modifiers, key)
    local keycode = C.XKeysymToKeycode(display, key)
    if keycode ~= 0 then
        C.XGrabKey(display, keycode, modifiers, root, 1, 0, 1)
    end
end

function x11.next_event(display)
    local event = ffi.new("XEvent[1]")
    C.XNextEvent(display, event)
    return event[0]
end

function x11.get_window_attributes(display, window)
    local attrs = ffi.new("XWindowAttributes[1]")
    if C.XGetWindowAttributes(display, window, attrs) ~= 0 then
        return attrs[0]
    end
    return nil
end

function x11.map_window(display, window)
    C.XMapWindow(display, window)
end

function x11.unmap_window(display, window)
    C.XUnmapWindow(display, window)
end

function x11.move_resize(display, window, x, y, w, h)
    C.XMoveResizeWindow(display, window, x, y, w, h)
end

function x11.configure_window(display, window, changes)
    local mask = 0
    if changes.x then mask = bit.bor(mask, 1) end
    if changes.y then mask = bit.bor(mask, 2) end
    if changes.width then mask = bit.bor(mask, 4) end
    if changes.height then mask = bit.bor(mask, 8) end
    if changes.border_width then mask = bit.bor(mask, 16) end
    if changes.sibling then mask = bit.bor(mask, 32) end
    if changes.stack_mode then mask = bit.bor(mask, 64) end

    local xchanges = ffi.new("XWindowChanges[1]")
    xchanges[0].x = changes.x or 0
    xchanges[0].y = changes.y or 0
    xchanges[0].width = changes.width or 0
    xchanges[0].height = changes.height or 0
    xchanges[0].border_width = changes.border_width or 0
    xchanges[0].sibling = changes.sibling or 0
    xchanges[0].stack_mode = changes.stack_mode or 0
    C.XConfigureWindow(display, window, mask, xchanges)
end

function x11.set_input_focus(display, window, revert_to, time)
    C.XSetInputFocus(display, window, revert_to, time)
end

function x11.get_input_focus(display)
    local focus = ffi.new("Window[1]")
    local revert = ffi.new("int[1]")
    C.XGetInputFocus(display, focus, revert)
    return focus[0]
end

function x11.kill_client(display, window)
    C.XKillClient(display, window)
end

function x11.get_class(display, window)
    local hint = ffi.new("XClassHint[1]")
    if C.XGetClassHint(display, window, hint) ~= 0 then
        local class = ffi.string(hint[0].res_class)
        C.XFree(hint[0].res_name)
        C.XFree(hint[0].res_class)
        return class
    end
    return nil
end

function x11.get_name(display, window)
    local prop = ffi.new("XTextProperty[1]")
    if C.XGetWMName(display, window, prop) ~= 0 then
        local name = ffi.string(prop[0].value)
        C.XFree(prop[0].value)
        return name
    end
    return nil
end

function x11.get_atom(display, name)
    return C.XInternAtom(display, name, 0)
end

function x11.keycode_to_keysym(display, keycode, index)
    return C.XKeycodeToKeysym(display, keycode, index)
end

function x11.get_screen_geometry(display)
    local screen_num = C.XDefaultScreen(display)
    return {
        width = C.XDisplayWidth(display, screen_num),
        height = C.XDisplayHeight(display, screen_num),
    }
end

function x11.create_window(display, parent, x, y, w, h, border, depth, class, visual, valuemask, attrs)
    local xattrs = ffi.new("XSetWindowAttributes[1]")
    xattrs[0].background_pixel = attrs.background_pixel or 0
    xattrs[0].event_mask = attrs.event_mask or 0
    return C.XCreateWindow(display, parent, x, y, w, h, border, depth, class, visual, valuemask, xattrs)
end

function x11.store_name(display, window, name)
    C.XStoreName(display, window, name)
end

function x11.set_class(display, window, res_name, res_class)
    local hint = ffi.new("XClassHint[1]")
    hint[0].res_name = ffi.new("char[?]", #res_name + 1, res_name)
    hint[0].res_class = ffi.new("char[?]", #res_class + 1, res_class)
    C.XSetClassHint(display, window, hint)
end

function x11.destroy_window(display, window)
    C.XDestroyWindow(display, window)
end

function x11.get_connection_number(display)
    return C.XConnectionNumber(display)
end

function x11.pending(display)
    return C.XPending(display)
end

function x11.keysym_to_string(keysym)
    local buf = ffi.new("char[32]")
    local n = C.XKeysymToString(keysym, buf, 31)
    if n > 0 then
        return ffi.string(buf)
    end
    return nil
end

function x11.grab_keyboard(display, window)
    return C.XGrabKeyboard(display, window, 1, 0, 1, x11.CurrentTime)
end

function x11.ungrab_keyboard(display)
    C.XUngrabKeyboard(display, x11.CurrentTime)
end

function x11.grab_pointer(display, window)
    return C.XGrabPointer(display, window, 1, 0x1FF, 1, 1, 0, 0, x11.CurrentTime)
end

function x11.ungrab_pointer(display)
    C.XUngrabPointer(display, x11.CurrentTime)
end

function x11.clear_window(display, window)
    C.XClearWindow(display, window)
end

function x11.intern_atom(display, name)
    return C.XInternAtom(display, name, 0)
end

function x11.change_property(display, window, property, type, format, mode, data, nitems)
    return C.XChangeProperty(display, window, property, type, format, mode, ffi.cast("const unsigned char*", data), nitems)
end

function x11.delete_property(display, window, property)
    return C.XDeleteProperty(display, window, property)
end

function x11.set_wm_window_type(display, window, type_atom)
    local type_prop = x11.intern_atom(display, "_NET_WM_WINDOW_TYPE")
    local data = ffi.new("uint32_t[1]", type_atom)
    x11.change_property(display, window, type_prop, x11.ATOM, 32, x11.PropModeReplace, data, 1)
end

function x11.set_wm_desktop(display, window, desktop)
    local desktop_prop = x11.intern_atom(display, "_NET_WM_DESKTOP")
    local data = ffi.new("uint32_t[1]", desktop)
    x11.change_property(display, window, desktop_prop, x11.CARDINAL, 32, x11.PropModeReplace, data, 1)
end

function x11.set_wm_strut(display, window, strut_data)
    local strut_prop = x11.intern_atom(display, "_NET_WM_STRUT")
    local data = ffi.new("uint32_t[4]", strut_data)
    x11.change_property(display, window, strut_prop, x11.CARDINAL, 32, x11.PropModeReplace, data, 4)
end

function x11.set_wm_strut_partial(display, window, strut_data)
    local strut_prop = x11.intern_atom(display, "_NET_WM_STRUT_PARTIAL")
    local data = ffi.new("uint32_t[12]", strut_data)
    x11.change_property(display, window, strut_prop, x11.CARDINAL, 32, x11.PropModeReplace, data, 12)
end

for k, v in pairs(X) do
    x11[k] = v
end

return x11