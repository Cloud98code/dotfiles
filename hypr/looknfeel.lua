-- Look'n'feel: monochrome, sharp, still.
--
-- Loaded by ~/.config/hypr/hyprland.lua after Omarchy's defaults
-- (/usr/share/omarchy/default/hypr/looknfeel.lua), so anything set here wins.
-- Colors are NOT set here: window border colors come from the active Omarchy
-- theme (hyprland_active_border / hyprland_inactive_border in colors.toml).
--
-- Reference: https://wiki.hypr.land/Configuring/Basics/Variables/

hl.config({
  -- https://wiki.hypr.land/Configuring/Basics/Variables/#general
  general = {
    -- Near-zero gaps: windows sit edge to edge, separated only by borders.
    gaps_in = 1,
    gaps_out = 1,
    border_size = 2,

    -- Niri-like side-scrolling layout.
    layout = "scrolling",
  },

  -- https://wiki.hypr.land/Configuring/Basics/Variables/#decoration
  decoration = {
    -- Square corners everywhere. The Omarchy shell (bar, menus, toggles)
    -- reads this value too, so its widgets follow suit.
    rounding = 0,

    -- No depth effects: flat surfaces only.
    shadow = { enabled = false },
    blur = { enabled = false },
    dim_inactive = false,
  },

  -- Tabbed/grouped windows: replace the default white text and gradient
  -- tabs with flat grey ones that match the palette.
  group = {
    groupbar = {
      gradients = false,
      text_color = "rgb(c1c1c1)",
      text_color_inactive = "rgb(444444)",
      col = {
        active = "rgb(222222)",
        inactive = "rgb(121212)",
      },
    },
  },

  -- https://wiki.hypr.land/Configuring/Basics/Variables/#animations
  -- Nothing moves: windows, workspaces and layers appear instantly.
  animations = {
    enabled = false,
  },
})

-- Window opacity.
-- Omarchy tags every window "default-opacity" and makes it 0.985 opaque when
-- focused and 0.96 when not. Override it so the focused window is solid and
-- unfocused ones only barely let the wallpaper through. Use "1 1" for no
-- transparency at all. (Browsers, video and games opt out of this tag.)
o.window({ tag = "default-opacity" }, { opacity = "1 0.97" })
