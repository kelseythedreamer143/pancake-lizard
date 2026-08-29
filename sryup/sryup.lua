local sryup = {}
local log = require("log")
local x11 = require("x11")
local ipc = require("ipc")

local logger = log.init("sryup")

local display = nil
local root = nil
local screen = nil
local running = false
local windows = {}
local tags = {}
local current_tag = 1
local layouts = {}
local layout_idx = 1

local MODKEY = x11.Mod4Mask

function sryup.start()
    logger.info("Connecting to X server")
    display = x11.open_display()
    if not display then
        logger.error("Failed to open display")
        return nil
    end

    root = x11.root_window(display)
    screen = x11.default_screen(display)

    logger.info("Setting up window manager")
    x11.select_input(display, root, x11.SubstructureRedirectMask + x11.SubstructureNotifyMask + x11.KeyPressMask)
    x11.grab_keys(display, root)

    sryup.setup_tags()
    sryup.setup_layouts()
    sryup.setup_keybinds()

    running = true
    logger.info("Window manager started")

    return {
        display = display,
        run = sryup.run,
        stop = sryup.stop,
    }
end

function sryup.setup_tags()
    for i = 1, 9 do
        tags[i] = { name = tostring(i), windows = {}, layout = 1, mfact = 0.55 }
    end
end

function sryup.setup_layouts()
    layouts = {
        { name = "[]=", func = sryup.layout_tile },
        { name = "[M]", func = sryup.layout_monocle },
        { name = "><>", func = sryup.layout_floating },
    }
end

function sryup.setup_keybinds()
    local keys = {
        { MODKEY, x11.XK_Return, sryup.spawn_terminal },
        { MODKEY, x11.XK_d, sryup.spawn_launcher },
        { MODKEY, x11.XK_b, sryup.toggle_bar },
        { MODKEY + x11.ShiftMask, x11.XK_q, sryup.kill_client },
        { MODKEY, x11.XK_j, function() sryup.focus_stack(1) end },
        { MODKEY, x11.XK_k, function() sryup.focus_stack(-1) end },
        { MODKEY, x11.XK_h, function() sryup.set_mfact(-0.05) end },
        { MODKEY, x11.XK_l, function() sryup.set_mfact(0.05) end },
        { MODKEY + x11.ShiftMask, x11.XK_h, function() sryup.move_stack(-1) end },
        { MODKEY + x11.ShiftMask, x11.XK_l, function() sryup.move_stack(1) end },
        { MODKEY, x11.XK_space, sryup.cycle_layout },
        { MODKEY + x11.ShiftMask, x11.XK_space, sryup.toggle_floating },
        { MODKEY, x11.XK_Tab, sryup.view_prev_tag },
        { MODKEY, x11.XK_1, function() sryup.view_tag(1) end },
        { MODKEY, x11.XK_2, function() sryup.view_tag(2) end },
        { MODKEY, x11.XK_3, function() sryup.view_tag(3) end },
        { MODKEY, x11.XK_4, function() sryup.view_tag(4) end },
        { MODKEY, x11.XK_5, function() sryup.view_tag(5) end },
        { MODKEY, x11.XK_6, function() sryup.view_tag(6) end },
        { MODKEY, x11.XK_7, function() sryup.view_tag(7) end },
        { MODKEY, x11.XK_8, function() sryup.view_tag(8) end },
        { MODKEY, x11.XK_9, function() sryup.view_tag(9) end },
        { MODKEY + x11.ShiftMask, x11.XK_1, function() sryup.tag_window(1) end },
        { MODKEY + x11.ShiftMask, x11.XK_2, function() sryup.tag_window(2) end },
        { MODKEY + x11.ShiftMask, x11.XK_3, function() sryup.tag_window(3) end },
        { MODKEY + x11.ShiftMask, x11.XK_4, function() sryup.tag_window(4) end },
        { MODKEY + x11.ShiftMask, x11.XK_5, function() sryup.tag_window(5) end },
        { MODKEY + x11.ShiftMask, x11.XK_6, function() sryup.tag_window(6) end },
        { MODKEY + x11.ShiftMask, x11.XK_7, function() sryup.tag_window(7) end },
        { MODKEY + x11.ShiftMask, x11.XK_8, function() sryup.tag_window(8) end },
        { MODKEY + x11.ShiftMask, x11.XK_9, function() sryup.tag_window(9) end },
        { MODKEY + x11.ControlMask, x11.XK_q, sryup.quit },
    }

    for _, k in ipairs(keys) do
        x11.grab_key(display, root, k[1], k[2])
    end
end

function sryup.run()
    logger.info("Entering event loop")
    while running do
        local event = x11.next_event(display)
        if event then
            sryup.handle_event(event)
        end
    end
end

function sryup.handle_event(event)
    local type = event.type
    if type == x11.MapRequest then
        sryup.handle_map_request(event)
    elseif type == x11.UnmapNotify then
        sryup.handle_unmap_notify(event)
    elseif type == x11.DestroyNotify then
        sryup.handle_destroy_notify(event)
    elseif type == x11.ConfigureRequest then
        sryup.handle_configure_request(event)
    elseif type == x11.KeyPress then
        sryup.handle_key_press(event)
    elseif type == x11.ButtonPress then
        sryup.handle_button_press(event)
    elseif type == x11.MotionNotify then
        sryup.handle_motion_notify(event)
    elseif type == x11.EnterNotify then
        sryup.handle_enter_notify(event)
    elseif type == x11.ClientMessage then
        sryup.handle_client_message(event)
    end
end

function sryup.handle_map_request(event)
    local win = event.window
    local attrs = x11.get_window_attributes(display, win)
    if not attrs or attrs.override_redirect then
        return
    end

    if sryup.is_shell(win) then
        logger.info("Shell window detected: %d", win)
        ipc.send('{"type": "shell_register", "window": ' .. win .. '}')
        return
    end

    x11.select_input(display, win, x11.EnterWindowMask + x11.FocusChangeMask + x11.PropertyChangeMask)
    x11.map_window(display, win)

    local tag = tags[current_tag]
    table.insert(tag.windows, win)
    windows[win] = { tag = current_tag, floating = false, geom = nil }

    sryup.arrange(current_tag)
    x11.set_input_focus(display, win, x11.RevertToPointerRoot, x11.CurrentTime)
end

function sryup.is_shell(win)
    local class = x11.get_class(display, win)
    if class and class:find("eggshell") then
        return true
    end
    local name = x11.get_name(display, win)
    if name and name:find("eggshell") then
        return true
    end
    return false
end

function sryup.handle_unmap_notify(event)
    local win = event.window
    if windows[win] then
        sryup.remove_window(win)
    end
end

function sryup.handle_destroy_notify(event)
    sryup.handle_unmap_notify(event)
end

function sryup.handle_configure_request(event)
    local win = event.window
    local changes = event.changes
    if windows[win] and not windows[win].floating then
        changes.x = changes.x or 0
        changes.y = changes.y or 0
    end
    x11.configure_window(display, win, changes)
end

function sryup.handle_key_press(event)
    local keycode = event.keycode
    local state = event.state
    local keysym = x11.keycode_to_keysym(display, keycode, 0)

    for _, k in ipairs(sryup.get_keybinds()) do
        if k[1] == state and k[2] == keysym then
            k[3]()
            return
        end
    end
end

function sryup.get_keybinds()
    return {
        { MODKEY, x11.XK_Return, sryup.spawn_terminal },
        { MODKEY, x11.XK_d, sryup.spawn_launcher },
        { MODKEY, x11.XK_b, sryup.toggle_bar },
        { MODKEY + x11.ShiftMask, x11.XK_q, sryup.kill_client },
        { MODKEY, x11.XK_j, function() sryup.focus_stack(1) end },
        { MODKEY, x11.XK_k, function() sryup.focus_stack(-1) end },
        { MODKEY, x11.XK_h, function() sryup.set_mfact(-0.05) end },
        { MODKEY, x11.XK_l, function() sryup.set_mfact(0.05) end },
        { MODKEY + x11.ShiftMask, x11.XK_h, function() sryup.move_stack(-1) end },
        { MODKEY + x11.ShiftMask, x11.XK_l, function() sryup.move_stack(1) end },
        { MODKEY, x11.XK_space, sryup.cycle_layout },
        { MODKEY + x11.ShiftMask, x11.XK_space, sryup.toggle_floating },
        { MODKEY, x11.XK_Tab, sryup.view_prev_tag },
        { MODKEY + x11.ControlMask, x11.XK_q, sryup.quit },
    }
end

function sryup.handle_button_press(event)
end

function sryup.handle_motion_notify(event)
end

function sryup.handle_enter_notify(event)
    local win = event.window
    if windows[win] then
        x11.set_input_focus(display, win, x11.RevertToPointerRoot, x11.CurrentTime)
    end
end

function sryup.handle_client_message(event)
    if event.message_type == x11.get_atom(display, "WM_PROTOCOLS") then
        local protocol = event.data.l[1]
        if protocol == x11.get_atom(display, "WM_DELETE_WINDOW") then
            sryup.kill_client(event.window)
        end
    end
end

function sryup.spawn_terminal()
    os.execute("blueberry &")
end

function sryup.spawn_launcher()
    os.execute("batter &")
end

function sryup.toggle_bar()
    logger.info("Toggle bar not yet implemented")
end

function sryup.kill_client(win)
    win = win or sryup.get_focused_window()
    if win then
        x11.kill_client(display, win)
    end
end

function sryup.get_focused_window()
    local focus = x11.get_input_focus(display)
    return focus
end

function sryup.focus_stack(dir)
    local tag = tags[current_tag]
    if #tag.windows == 0 then return end
    local focused = sryup.get_focused_window()
    local idx = 1
    for i, w in ipairs(tag.windows) do
        if w == focused then idx = i break end
    end
    idx = idx + dir
    if idx < 1 then idx = #tag.windows end
    if idx > #tag.windows then idx = 1 end
    x11.set_input_focus(display, tag.windows[idx], x11.RevertToPointerRoot, x11.CurrentTime)
end

function sryup.set_mfact(delta)
    tags[current_tag].mfact = math.max(0.1, math.min(0.9, tags[current_tag].mfact + delta))
    sryup.arrange(current_tag)
end

function sryup.move_stack(dir)
end

function sryup.cycle_layout()
    layout_idx = layout_idx + 1
    if layout_idx > #layouts then layout_idx = 1 end
    tags[current_tag].layout = layout_idx
    sryup.arrange(current_tag)
end

function sryup.toggle_floating()
    local win = sryup.get_focused_window()
    if win and windows[win] then
        windows[win].floating = not windows[win].floating
        sryup.arrange(current_tag)
    end
end

function sryup.view_tag(tag)
    if tag >= 1 and tag <= 9 then
        current_tag = tag
        sryup.arrange(current_tag)
    end
end

function sryup.view_prev_tag()
end

function sryup.tag_window(tag)
    local win = sryup.get_focused_window()
    if win and windows[win] then
        local old_tag = windows[win].tag
        for i, w in ipairs(tags[old_tag].windows) do
            if w == win then table.remove(tags[old_tag].windows, i) break end
        end
        windows[win].tag = tag
        table.insert(tags[tag].windows, win)
        sryup.arrange(current_tag)
    end
end

function sryup.remove_window(win)
    local info = windows[win]
    if info then
        local tag = tags[info.tag]
        for i, w in ipairs(tag.windows) do
            if w == win then table.remove(tag.windows, i) break end
        end
        windows[win] = nil
        sryup.arrange(info.tag)
    end
end

function sryup.arrange(tag_num)
    local tag = tags[tag_num]
    local layout = layouts[tag.layout or 1]
    if layout and layout.func then
        layout.func(tag)
    end
end

function sryup.layout_tile(tag)
    local ws = x11.get_screen_geometry(display)
    local n = #tag.windows
    if n == 0 then return end
    if n == 1 then
        x11.move_resize(display, tag.windows[1], 0, 0, ws.width, ws.height)
        return
    end

    local mfact = tag.mfact or 0.55
    local master_w = math.floor(ws.width * mfact)
    local stack_w = ws.width - master_w

    x11.move_resize(display, tag.windows[1], 0, 0, master_w, ws.height)

    local stack_h = math.floor(ws.height / (n - 1))
    for i = 2, n do
        local y = (i - 2) * stack_h
        local h = (i == n) and (ws.height - y) or stack_h
        x11.move_resize(display, tag.windows[i], master_w, y, stack_w, h)
    end
end

function sryup.layout_monocle(tag)
    local ws = x11.get_screen_geometry(display)
    for _, win in ipairs(tag.windows) do
        x11.move_resize(display, win, 0, 0, ws.width, ws.height)
    end
end

function sryup.layout_floating(tag)
end

function sryup.quit()
    running = false
end

function sryup.stop(wm)
    running = false
    if display then
        x11.close_display(display)
        display = nil
    end
    logger.info("Window manager stopped")
end

return sryup