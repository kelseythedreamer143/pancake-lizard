local blueberry = {}
local log = require("log")
local pty = require("pty")
local x11 = require("x11")

local logger = log.init("blueberry")

local display = nil
local window = nil
local pty_fd = nil
local pid = nil
local running = false

function blueberry.start()
    logger.info("Starting terminal")

    display = x11.open_display()
    if not display then
        logger.error("Failed to open display")
        return nil
    end

    pty_fd, pid = pty.open()
    if not pty_fd then
        logger.error("Failed to open PTY")
        return nil
    end

    blueberry.setup_window()
    blueberry.setup_pty()

    running = true
    logger.info("Terminal started (PID: %d)", pid)

    return {
        run = blueberry.run,
        stop = blueberry.stop,
    }
end

function blueberry.setup_window()
    local screen = x11.default_screen(display)
    local root = x11.root_window(display)
    local ws = x11.get_screen_geometry(display)

    local width = 800
    local height = 600
    local x = (ws.width - width) / 2
    local y = (ws.height - height) / 2

    window = x11.create_window(display, root, x, y, width, height, 1,
        x11.CopyFromParent, x11.InputOutput, x11.CopyFromParent,
        x11.CWBackPixel + x11.CWEventMask,
        { background_pixel = 0x1a1028, event_mask = x11.ExposureMask + x11.KeyPressMask + x11.StructureNotifyMask })

    x11.map_window(display, window)
    x11.store_name(display, window, "blueberry")
end

function blueberry.setup_pty()
    local term = os.getenv("TERM") or "xterm-256color"
    pty.set_term(pty_fd, term)
    pty.set_size(pty_fd, 80, 24)
end

function blueberry.run()
    local poll = require("poll")
    poll.add(pty_fd, function()
        blueberry.handle_pty_output()
    end)

    local x11_fd = x11.get_connection_number(display)
    poll.add(x11_fd, function()
        blueberry.handle_x11_events()
    end)

    while running do
        poll.wait()
    end
end

function blueberry.handle_pty_output()
    local data = pty.read(pty_fd)
    if data then
        logger.debug("PTY output: %d bytes", #data)
    else
        logger.info("PTY closed")
        running = false
    end
end

function blueberry.handle_x11_events()
    while x11.pending(display) > 0 do
        local event = x11.next_event(display)
        blueberry.handle_event(event)
    end
end

function blueberry.handle_event(event)
    local type = event.type
    if type == x11.KeyPress then
        blueberry.handle_key_press(event)
    elseif type == x11.ConfigureNotify then
        blueberry.handle_resize(event)
    elseif type == x11.Expose then
        blueberry.handle_expose(event)
    end
end

function blueberry.handle_key_press(event)
    local keycode = event.keycode
    local keysym = x11.keycode_to_keysym(display, keycode, 0)
    local state = event.state

    local str = x11.keysym_to_string(keysym)
    if str then
        pty.write(pty_fd, str)
    end
end

function blueberry.handle_resize(event)
    logger.debug("Resize: %dx%d", event.width, event.height)
end

function blueberry.handle_expose(event)
end

function blueberry.stop(term)
    running = false
    if pid then
        pty.close(pty_fd, pid)
    end
    if display and window then
        x11.destroy_window(display, window)
    end
    if display then
        x11.close_display(display)
    end
    logger.info("Terminal stopped")
end

return blueberry