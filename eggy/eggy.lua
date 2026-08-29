local eggy = {}
local log = require("log")
local x11 = require("x11")
local pam = require("pam")

local logger = log.init("eggy")

local display = nil
local lock_windows = {}
local running = false
local password_buffer = ""
local failed_attempts = 0
local emergency_mode = false

function eggy.start()
    logger.info("Starting screen locker")

    display = x11.open_display()
    if not display then
        logger.error("Failed to open display")
        return nil
    end

    eggy.setup_lock_windows()
    eggy.grab_input()

    running = true
    logger.info("Screen locker active")

    return {
        run = eggy.run,
        stop = eggy.stop,
        lock = eggy.lock,
        unlock = eggy.unlock,
    }
end

function eggy.setup_lock_windows()
    local root = x11.root_window(display)
    local screen = x11.default_screen(display)
    local ws = x11.get_screen_geometry(display)

    local win = x11.create_window(display, root, 0, 0, ws.width, ws.height, 0,
        x11.CopyFromParent, x11.InputOutput, x11.CopyFromParent,
        x11.CWBackPixel + x11.CWEventMask + x11.CWOverrideRedirect,
        {
            background_pixel = 0x1a1028,
            event_mask = x11.KeyPressMask + x11.ExposureMask + x11.ButtonPressMask,
            override_redirect = 1,
        })

    x11.map_window(display, win)
    x11.grab_keyboard(display, win)
    x11.grab_pointer(display, win)

    table.insert(lock_windows, win)
end

function eggy.grab_input()
    for _, win in ipairs(lock_windows) do
        x11.grab_keyboard(display, win)
        x11.grab_pointer(display, win)
    end
end

function eggy.run()
    local poll = require("poll")
    local x11_fd = x11.get_connection_number(display)
    poll.add(x11_fd, function()
        eggy.handle_x11_events()
    end)

    while running do
        poll.wait()
    end
end

function eggy.handle_x11_events()
    while x11.pending(display) > 0 do
        local event = x11.next_event(display)
        eggy.handle_event(event)
    end
end

function eggy.handle_event(event)
    local type = event.type
    if type == x11.KeyPress then
        eggy.handle_key_press(event)
    elseif type == x11.Expose then
        eggy.handle_expose(event)
    elseif type == x11.ButtonPress then
        eggy.handle_button_press(event)
    end
end

function eggy.handle_key_press(event)
    local keycode = event.keycode
    local keysym = x11.keycode_to_keysym(display, keycode, 0)
    local str = x11.keysym_to_string(keysym)

    if str then
        if keysym == x11.XK_Return then
            eggy.verify_password()
        elseif keysym == x11.XK_BackSpace then
            if #password_buffer > 0 then
                password_buffer = password_buffer:sub(1, -2)
            end
        elseif #str == 1 and str:match("[%g ]") then
            password_buffer = password_buffer .. str
        end
        eggy.redraw()
    end
end

function eggy.verify_password()
    local user = os.getenv("USER")
    if pam.authenticate(user, password_buffer) then
        logger.info("Authentication successful")
        eggy.unlock()
    else
        logger.warning("Authentication failed")
        failed_attempts = failed_attempts + 1
        password_buffer = ""
        if failed_attempts >= 3 then
            eggy.emergency_mode()
        end
        eggy.redraw()
    end
end

function eggy.emergency_mode()
    logger.error("Entering emergency mode - too many failed attempts")
    emergency_mode = true
end

function eggy.handle_expose(event)
    eggy.draw_lock_screen(event.window)
end

function eggy.handle_button_press(event)
    eggy.redraw()
end

function eggy.draw_lock_screen(win)
    logger.debug("Drawing lock screen on window %d", win)
end

function eggy.redraw()
    for _, win in ipairs(lock_windows) do
        x11.clear_window(display, win)
        eggy.draw_lock_screen(win)
    end
end

function eggy.lock()
    logger.info("Locking screen")
    for _, win in ipairs(lock_windows) do
        x11.map_window(display, win)
    end
    x11.grab_keyboard(display, lock_windows[1])
    x11.grab_pointer(display, lock_windows[1])
    password_buffer = ""
    failed_attempts = 0
    emergency_mode = false
end

function eggy.unlock()
    logger.info("Unlocking screen")
    for _, win in ipairs(lock_windows) do
        x11.unmap_window(display, win)
    end
    x11.ungrab_keyboard(display)
    x11.ungrab_pointer(display)
    running = false
end

function eggy.stop(locker)
    running = false
    for _, win in ipairs(lock_windows) do
        x11.destroy_window(display, win)
    end
    if display then
        x11.close_display(display)
    end
    logger.info("Screen locker stopped")
end

return eggy