-- Keyboard, mouse and touchpad. https://wiki.hypr.land/Configuring/Basics/Variables/#input

-- Keyboard layout: the one chosen at install time (/etc/vconsole.conf).
local function vconsole()
  local values = {}
  local file = io.open("/etc/vconsole.conf", "r")
  if not file then
    return values
  end
  for line in file:lines() do
    local key, value = line:match("^%s*([%w_]+)%s*=%s*\"?([^\"#]-)\"?%s*$")
    if key then
      values[key] = value
    end
  end
  file:close()
  return values
end

local console = vconsole()

hl.config({
  input = {
    kb_layout = console.XKBLAYOUT or "us",
    kb_variant = console.XKBVARIANT or "",
    -- Caps Lock is the compose key; both Shifts together give Caps Lock (a
    -- lone Shift releases it, so a misfire clears itself).
    kb_options = "compose:caps,shift:both_capslock_cancel",
    follow_mouse = 1,
    sensitivity = 0,
    repeat_rate = 40,
    repeat_delay = 250,
    numlock_by_default = true,

    touchpad = {
      natural_scroll = false,
      clickfinger_behavior = false,
      scroll_factor = 0.4,
    },
  },

  misc = {
    key_press_enables_dpms = true,
    mouse_move_enables_dpms = true,
  },
})

-- Scroll faster in the terminal.
o.window("foot", { scroll_touchpad = 1.5 })
