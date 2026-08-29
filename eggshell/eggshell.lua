local eggshell = {}
local log = require("log")
local x11 = require("x11")
local ipc = require("ipc")
local ffi = require("ffi")

local logger = log.init("eggshell")

local display = nil
local bar_window = nil
local running = false
local monitor = 0
local geometry = { x = 0, y = 0, width = 1920, height = 28 }

function eggshell.start()
    logger.info("Starting desktop shell")

    display = x11.open_display()
    if not display then
        logger.error("Failed to open display")
        return nil
    end

    eggshell.setup_bar()
    eggshell.set_wm_properties()
    eggshell.register_with_wm()

    running = true
    logger.info("Desktop shell started")

    return {
        run = eggshell.run,
        stop = eggshell.stop,
    }
end

function eggshell.setup_bar()
    local root = x11.root_window(display)
    local ws = x11.get_screen_geometry(display)

    geometry.width = ws.width
    geometry.height = 28

    bar_window = x11.create_window(display, root, 0, 0, geometry.width, geometry.height, 0,
        x11.CopyFromParent, x11.InputOutput, x11.CopyFromParent,
        x11.CWBackPixel + x11.CWEventMask + x11.CWOverrideRedirect,
        {
            background_pixel = 0x1a1028,
            event_mask = x11.ExposureMask + x11.ButtonPressMask + x11.StructureNotifyMask,
            override_redirect = 1,
        })

    x11.map_window(display, bar_window)
    x11.store_name(display, bar_window, "eggshell")
    x11.set_class(display, bar_window, "eggshell", "Eggshell")

    logger.info("Bar window created: %d (%dx%d)", bar_window, geometry.width, geometry.height)
end

function eggshell.set_wm_properties()
    -- Set window type to DOCK so WM knows not to tile it
    x11.set_wm_window_type(display, bar_window, x11.intern_atom(display, "_NET_WM_WINDOW_TYPE_DOCK"))

    -- Set desktop to all (0xffffffff) so it appears on all workspaces
    x11.set_wm_desktop(display, bar_window, 0xffffffff)

    -- Set struts to reserve screen space (top 28 pixels)
    eggshell.update_struts()

    logger.debug("Set WM properties for window %d", bar_window)
end

function eggshell.update_struts()
    x11.set_wm_strut(display, bar_window, {0, 0, geometry.height, 0})
    x11.set_wm_strut_partial(display, bar_window, {0, 0, geometry.height, 0, 0, 0, 0, 0, 0, 0, geometry.width, 0})

    logger.debug("Updated struts: top=%d", geometry.height)
end

function eggshell.register_with_wm()
    local msg = string.format([[
        {
            "type": "shell_register",
            "window": %d,
            "monitor": %d,
            "geometry": { "x": %d, "y": %d, "width": %d, "height": %d },
            "reserved": { "top": %d, "bottom": 0, "left": 0, "right": 0 }
        }
    ]], bar_window, monitor, geometry.x, geometry.y, geometry.width, geometry.height, geometry.height)

    local response = ipc.send(msg)
    if response then
        logger.info("Registered with WM: %s", response)
    else
        logger.warning("Failed to register with WM")
    end
end

function eggshell.run()
    local poll = require("poll")
    local x11_fd = x11.get_connection_number(display)
    poll.add(x11_fd, function()
        eggshell.handle_x11_events()
    end)

    while running do
        poll.wait()
    end
end

function eggshell.handle_x11_events()
    while x11.pending(display) > 0 do
        local event = x11.next_event(display)
        eggshell.handle_event(event)
    end
end

function eggshell.handle_event(event)
    local type = event.type
    if type == x11.Expose then
        eggshell.draw_bar()
    elseif type == x11.ButtonPress then
        eggshell.handle_click(event)
    elseif type == x11.ConfigureNotify then
        eggshell.handle_configure(event)
    end
end

function eggshell.draw_bar()
    logger.debug("Drawing bar")
end

function eggshell.handle_click(event)
    logger.debug("Bar click at %d,%d", event.x, event.y)
end

function eggshell.handle_configure(event)
    logger.debug("Configure notify: %dx%d at %d,%d", event.width, event.height, event.x, event.y)
end

function eggshell.stop(shell)
    running = false
    if display and bar_window then
        x11.destroy_window(display, bar_window)
    end
    if display then
        x11.close_display(display)
    end
    logger.info("Desktop shell stopped")
end

return eggshell