-- Window rules. https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- Adapted from Omarchy's default/hypr/windows.lua and apps/*.lua, keeping the
-- rules for apps installed here.

o.window(".*", { suppress_event = "maximize" })

-- XWayland drag-and-drop helper windows must not take focus.
o.window({ class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false }, { no_focus = true })

-- Opacity: every window gets the "default-opacity" tag; apps where
-- transparency gets in the way remove it (below). Tagged windows are solid
-- when focused and barely see-through when not. "1 1" turns it off.
o.window(".*", { tag = "+default-opacity" })

-- Terminals (the universal copy/paste bindings send them different keys).
o.window("(foot|TUI\\..*)", { tag = "+terminal" })

-- Browsers: opaque except for a hint when unfocused.
o.window("zen", { tag = "+browser" })
o.window({ tag = "browser" }, { tag = "-default-opacity", opacity = "1.0 0.985" })

-- Video, images and editors: no transparency.
o.window("^(mpv|imv|org.kde.kdenlive|com.obsproject.Studio|com.github.PintaProject.Pinta|qemu)$", { tag = "-default-opacity", opacity = "1 1" })

-- Floating windows: centered, medium size.
o.window("^(TUI.float|imv|mpv|org.gnome.Evince|org.gnome.Calculator|xdg-desktop-portal-gtk|nwg-displays)$", { tag = "+floating-window" })
o.window({ tag = "floating-window" }, { float = true, center = true, size = { 875, 600 } })

-- File picker (yazi in foot, see ~/.config/xdg-desktop-portal-termfilechooser).
o.window({ title = "^terminal filechooser$" }, { float = true, center = true, size = { 1100, 700 } })

-- App-specific.
o.window("(Share|localsend)", { float = true, center = true })
o.window("localsend", { size = { 1100, 700 } })
o.window("com.moonlight_stream.Moonlight", { fullscreen = true, idle_inhibit = "fullscreen" })
o.window("org.telegram.desktop", { focus_on_activate = false })

-- Picture-in-picture: small, pinned, top right.
o.window({ title = "(Picture.?in.?[Pp]icture)" }, {
  tag = "-default-opacity",
  float = true,
  pin = true,
  size = { 600, 338 },
  keep_aspect_ratio = true,
  border_size = 0,
  opacity = "1 1",
  move = { "(monitor_w-window_w-40)", "(monitor_h*0.04)" },
})

-- Hide "… is sharing your screen" notification windows.
o.window({ title = ".*is sharing.*" }, { workspace = "special silent" })

-- Screenshot region picker: no fade.
hl.layer_rule({ match = { namespace = "selection" }, no_anim = true, animation = "none" })

-- Applied last, after apps above had the chance to drop the tag.
o.window({ tag = "default-opacity" }, { opacity = "1 0.97" })
