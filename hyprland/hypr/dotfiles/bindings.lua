-- Key bindings: Omarchy's (default/hypr/bindings/*.lua, 4.0.4), with its
-- omarchy-* commands replaced by plain tools or the dot-* scripts in
-- hyprland/bin. SUPER + K lists them all.

-- Applications -----------------------------------------------------------------

o.bind("SUPER + RETURN", "Terminal", o.launch("foot"))
o.bind("SUPER + ALT + RETURN", "Tmux", o.launch("foot -e bash -c 'tmux attach || tmux new -s Work'"))
o.bind("SUPER + SHIFT + RETURN", "Browser", o.launch("zen-browser"))
o.bind("SUPER + SHIFT + B", "Browser", o.launch("zen-browser"))
o.bind("SUPER + SHIFT + ALT + B", "Browser (private)", o.launch("zen-browser --private-window"))
o.bind("SUPER + SHIFT + F", "File manager", o.launch("foot -e yazi"))
o.bind("SUPER + SHIFT + N", "Editor", o.launch("foot -e nvim"))
o.bind("SUPER + SHIFT + D", "Docker", o.tui("lazydocker"))
o.bind("SUPER + SHIFT + O", "Obsidian", o.launch("obsidian"))
o.bind("SUPER + SHIFT + M", "Displays", o.launch("nwg-displays"))
o.bind("SUPER + SHIFT + Y", "YouTube", o.launch("zen-browser --new-window https://youtube.com/"))
o.bind("SUPER + SHIFT + ALT + G", "WhatsApp", o.launch("zen-browser --new-window https://web.whatsapp.com/"))
o.bind("SUPER + CTRL + Q", "Calculator", o.launch("gnome-calculator"))
o.bind("XF86Calculator", "Calculator", o.launch("gnome-calculator"))

-- Launcher and menus ---------------------------------------------------------------

o.bind("SUPER + SPACE", "App launcher", "pkill -x fuzzel || " .. o.launch("fuzzel"))
o.bind("SUPER + ALT + SPACE", "App launcher", "pkill -x fuzzel || " .. o.launch("fuzzel"))
o.bind("SUPER + ESCAPE", "System menu", "dot-menu-system")
o.bind("XF86PowerOff", "System menu", "dot-menu-system", { locked = true })
o.bind("SUPER + K", "Key bindings", "dot-keybindings")
o.bind("SUPER + CTRL + V", "Clipboard history", "dot-clipboard")
o.bind("SUPER + CTRL + SPACE", "Next wallpaper", "dot-wallpaper next")
o.bind("SUPER + SHIFT + SPACE", "Toggle top bar", "pkill -SIGUSR1 waybar")

-- Panels: Wi-Fi and Bluetooth come with the Quickshell port; until then, TUIs.
o.bind("SUPER + CTRL + A", "Audio", o.tui("wiremix"))
o.bind("SUPER + CTRL + W", "Network", o.tui("nmtui"))
o.bind("SUPER + CTRL + B", "Bluetooth", o.tui("bluetoothctl"))
o.bind("SUPER + CTRL + D", "Displays", o.launch("nwg-displays"))
o.bind("SUPER + CTRL + T", "Activity", o.tui("btop"))

-- Notifications (mako) -------------------------------------------------------------

o.bind("SUPER + comma", "Dismiss last notification", "makoctl dismiss")
o.bind("SUPER + SHIFT + comma", "Dismiss all notifications", "makoctl dismiss --all")
o.bind("SUPER + CTRL + comma", "Toggle silencing notifications", "dot-toggle-silence")
o.bind("SUPER + ALT + comma", "Invoke last notification", "makoctl invoke")
o.bind("SUPER + SHIFT + ALT + comma", "Restore last notification", "makoctl restore")

-- System ---------------------------------------------------------------------------

o.bind("SUPER + CTRL + L", "Lock system", "loginctl lock-session")
o.bind("SUPER + CTRL + I", "Toggle locking on idle", "dot-toggle-idle")
o.bind("SUPER + CTRL + N", "Toggle nightlight", "dot-toggle-nightlight")

-- Capture --------------------------------------------------------------------------

o.bind("PRINT", "Screenshot", "dot-screenshot")
o.bind("SHIFT + PRINT", "Screenshot of the whole screen", "dot-screenshot screen")
o.bind("ALT + PRINT", "Screen recording", "dot-screenrecord")
o.bind("SUPER + PRINT", "Color picker", "pkill hyprpicker || hyprpicker -a")
o.bind("SUPER + CTRL + PRINT", "Extract text (OCR) from screenshot", "dot-ocr")

o.bind("SUPER + CTRL + Z", "Zoom in", function()
  local zoom = hl.get_config("cursor.zoom_factor") or 1
  hl.config({ cursor = { zoom_factor = zoom + 1 } })
end)
o.bind("SUPER + CTRL + ALT + Z", "Reset zoom", function()
  hl.config({ cursor = { zoom_factor = 1 } })
end)

-- Clipboard ------------------------------------------------------------------------
-- SUPER + C / V / X copy, paste and cut everywhere: Ctrl+C/V/X, or
-- Ctrl+Insert / Shift+Insert in terminals (where Ctrl+C interrupts).
-- Omarchy's implementation: the keys are sent as a down/up pair 50 ms apart
-- (https://github.com/hyprwm/Hyprland/discussions/14099).

local function send_shortcut(mods, key)
  return function()
    hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))
    hl.timer(function()
      hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "up" }))
    end, { timeout = 50, type = "oneshot" })
  end
end

local function in_terminal()
  local window = hl.get_active_window()
  for _, tag in ipairs(window and window.tags or {}) do
    if tag:gsub("%*$", "") == "terminal" then
      return true
    end
  end
  return false
end

local function universal(mods, key, terminal_mods, terminal_key)
  return function()
    if in_terminal() then
      send_shortcut(terminal_mods, terminal_key)()
    else
      send_shortcut(mods, key)()
    end
  end
end

o.bind("SUPER + C", "Universal copy", universal("CTRL", "C", "CTRL", "Insert"))
o.bind("SUPER + V", "Universal paste", universal("CTRL", "V", "SHIFT", "Insert"))
o.bind("SUPER + X", "Universal cut", send_shortcut("CTRL", "X"))

-- Volume, brightness, media --------------------------------------------------------
-- swayosd-client shows the level on screen while changing it.

local held = { locked = true, repeating = true }
o.bind("XF86AudioRaiseVolume", "Volume up", "swayosd-client --output-volume raise", held)
o.bind("XF86AudioLowerVolume", "Volume down", "swayosd-client --output-volume lower", held)
o.bind("ALT + XF86AudioRaiseVolume", "Volume up precise", "swayosd-client --output-volume +1", held)
o.bind("ALT + XF86AudioLowerVolume", "Volume down precise", "swayosd-client --output-volume -1", held)
o.bind("XF86AudioMute", "Mute", "swayosd-client --output-volume mute-toggle", { locked = true })
o.bind("XF86AudioMicMute", "Mute microphone", "swayosd-client --input-volume mute-toggle", { locked = true })
o.bind("XF86MonBrightnessUp", "Brightness up", "swayosd-client --brightness +5", held)
o.bind("XF86MonBrightnessDown", "Brightness down", "swayosd-client --brightness -5", held)
o.bind("ALT + XF86MonBrightnessUp", "Brightness up precise", "swayosd-client --brightness +1", held)
o.bind("ALT + XF86MonBrightnessDown", "Brightness down precise", "swayosd-client --brightness -1", held)
o.bind("SHIFT + XF86MonBrightnessUp", "Brightness maximum", "swayosd-client --brightness 100", held)
o.bind("SHIFT + XF86MonBrightnessDown", "Brightness minimum", "swayosd-client --brightness 1", held)
o.bind("XF86KbdBrightnessUp", "Keyboard brightness up", "brightnessctl --device='*::kbd_backlight' set +33%", held)
o.bind("XF86KbdBrightnessDown", "Keyboard brightness down", "brightnessctl --device='*::kbd_backlight' set 33%-", held)

o.bind("XF86AudioNext", "Next track", "playerctl next", { locked = true })
o.bind("ALT + XF86AudioPlay", "Next track", "playerctl next", { locked = true })
o.bind("XF86AudioPause", "Pause", "playerctl play-pause", { locked = true })
o.bind("XF86AudioPlay", "Play", "playerctl play-pause", { locked = true })
o.bind("XF86AudioPrev", "Previous track", "playerctl previous", { locked = true })
o.bind("ALT + SHIFT + XF86AudioPlay", "Previous track", "playerctl previous", { locked = true })
o.bind("XF86Eject", "Eject media", "eject", { locked = true })

-- Windows --------------------------------------------------------------------------

o.bind("SUPER + W", "Close window", hl.dsp.window.close())
o.bind("SUPER + J", "Toggle window split", hl.dsp.layout("togglesplit"))
o.bind("SUPER + P", "Pseudo window", hl.dsp.window.pseudo())
o.bind("SUPER + T", "Toggle window floating/tiling", hl.dsp.window.float({ action = "toggle" }))
o.bind("SUPER + F", "Full screen", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
o.bind("SUPER + ALT + F", "Full width", hl.dsp.window.fullscreen({ mode = "maximized" }))

o.bind("SUPER + LEFT", "Focus on left window", hl.dsp.focus({ direction = "l" }))
o.bind("SUPER + RIGHT", "Focus on right window", hl.dsp.focus({ direction = "r" }))
o.bind("SUPER + UP", "Focus on above window", hl.dsp.focus({ direction = "u" }))
o.bind("SUPER + DOWN", "Focus on below window", hl.dsp.focus({ direction = "d" }))

o.bind("SUPER + SHIFT + LEFT", "Swap window to the left", hl.dsp.window.swap({ direction = "l" }))
o.bind("SUPER + SHIFT + RIGHT", "Swap window to the right", hl.dsp.window.swap({ direction = "r" }))
o.bind("SUPER + SHIFT + UP", "Swap window up", hl.dsp.window.swap({ direction = "u" }))
o.bind("SUPER + SHIFT + DOWN", "Swap window down", hl.dsp.window.swap({ direction = "d" }))

o.bind("ALT + TAB", "Focus on next window", hl.dsp.window.cycle_next())
o.bind("ALT + SHIFT + TAB", "Focus on previous window", hl.dsp.window.cycle_next({ next = false }))
o.bind("ALT + TAB", "Reveal active window on top", hl.dsp.window.bring_to_top())
o.bind("ALT + SHIFT + TAB", "Reveal active window on top", hl.dsp.window.bring_to_top())

-- Resize: SUPER + minus / equal, with SHIFT for height; ALT = a little, CTRL = a lot.
for _, step in ipairs({ { "", 100 }, { "ALT + ", 25 }, { "CTRL + ", 300 } }) do
  local mods, px = step[1], step[2]
  o.bind("SUPER + " .. mods .. "code:20", "Expand window left", hl.dsp.window.resize({ x = -px, y = 0, relative = true }))
  o.bind("SUPER + " .. mods .. "code:21", "Shrink window left", hl.dsp.window.resize({ x = px, y = 0, relative = true }))
  o.bind("SUPER + SHIFT + " .. mods .. "code:20", "Shrink window up", hl.dsp.window.resize({ x = 0, y = -px, relative = true }))
  o.bind("SUPER + SHIFT + " .. mods .. "code:21", "Expand window down", hl.dsp.window.resize({ x = 0, y = px, relative = true }))
end

o.bind("SUPER + mouse:272", "Move window", hl.dsp.window.drag(), { mouse = true })
o.bind("SUPER + mouse:273", "Resize window", hl.dsp.window.resize(), { mouse = true })

-- Workspaces -----------------------------------------------------------------------

for workspace = 1, 10 do
  local key = "code:" .. tostring(workspace + 9)
  o.bind("SUPER + " .. key, "Switch to workspace " .. workspace, hl.dsp.focus({ workspace = tostring(workspace) }))
  o.bind("SUPER + SHIFT + " .. key, "Move window to workspace " .. workspace, hl.dsp.window.move({ workspace = tostring(workspace) }))
  o.bind("SUPER + SHIFT + ALT + " .. key, "Move window silently to workspace " .. workspace, hl.dsp.window.move({ workspace = tostring(workspace), follow = false }))
end

o.bind("SUPER + S", "Toggle scratchpad", hl.dsp.workspace.toggle_special("scratchpad"))
o.bind("SUPER + ALT + S", "Move window to scratchpad", hl.dsp.window.move({ workspace = "special:scratchpad", follow = false }))

o.bind("SUPER + TAB", "Next workspace", hl.dsp.focus({ workspace = "e+1" }))
o.bind("SUPER + SHIFT + TAB", "Previous workspace", hl.dsp.focus({ workspace = "e-1" }))
o.bind("SUPER + CTRL + TAB", "Former workspace", hl.dsp.focus({ workspace = "previous" }))
o.bind("SUPER + mouse_down", "Scroll active workspace forward", hl.dsp.focus({ workspace = "e+1" }))
o.bind("SUPER + mouse_up", "Scroll active workspace backward", hl.dsp.focus({ workspace = "e-1" }))

-- Monitors -------------------------------------------------------------------------

o.bind("SUPER + SHIFT + ALT + LEFT", "Move workspace to left monitor", hl.dsp.workspace.move({ monitor = "l" }))
o.bind("SUPER + SHIFT + ALT + RIGHT", "Move workspace to right monitor", hl.dsp.workspace.move({ monitor = "r" }))
o.bind("SUPER + SHIFT + ALT + UP", "Move workspace to up monitor", hl.dsp.workspace.move({ monitor = "u" }))
o.bind("SUPER + SHIFT + ALT + DOWN", "Move workspace to down monitor", hl.dsp.workspace.move({ monitor = "d" }))
o.bind("CTRL + ALT + TAB", "Focus on next monitor", hl.dsp.focus({ monitor = "+1" }))
o.bind("CTRL + ALT + SHIFT + TAB", "Focus on previous monitor", hl.dsp.focus({ monitor = "-1" }))

-- Groups (tabbed windows) ----------------------------------------------------------

o.bind("SUPER + G", "Toggle window grouping", hl.dsp.group.toggle())
o.bind("SUPER + ALT + G", "Move active window out of group", hl.dsp.window.move({ out_of_group = true }))
o.bind("SUPER + ALT + LEFT", "Move window to group on left", hl.dsp.window.move({ into_group = "l" }))
o.bind("SUPER + ALT + RIGHT", "Move window to group on right", hl.dsp.window.move({ into_group = "r" }))
o.bind("SUPER + ALT + UP", "Move window to group on top", hl.dsp.window.move({ into_group = "u" }))
o.bind("SUPER + ALT + DOWN", "Move window to group on bottom", hl.dsp.window.move({ into_group = "d" }))
o.bind("SUPER + ALT + TAB", "Next window in group", hl.dsp.group.next())
o.bind("SUPER + ALT + SHIFT + TAB", "Previous window in group", hl.dsp.group.prev())
o.bind("SUPER + CTRL + LEFT", "Move grouped window focus left", hl.dsp.group.prev())
o.bind("SUPER + CTRL + RIGHT", "Move grouped window focus right", hl.dsp.group.next())
o.bind("SUPER + ALT + mouse_down", "Next window in group", hl.dsp.group.next())
o.bind("SUPER + ALT + mouse_up", "Previous window in group", hl.dsp.group.prev())
for index = 1, 5 do
  o.bind("SUPER + ALT + code:" .. tostring(index + 9), "Switch to group window " .. index, hl.dsp.group.active({ index = index }))
end
