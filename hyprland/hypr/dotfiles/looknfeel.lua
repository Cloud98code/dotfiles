-- Look and feel: monochrome, sharp, still. Same as omarchy/hypr/looknfeel.lua
-- on top of Omarchy's defaults; colors are in colors.lua (generated).
-- https://wiki.hypr.land/Configuring/Basics/Variables/

hl.config({
  general = {
    -- No gaps: windows fill the screen edge to edge, separated only by their
    -- borders.
    gaps_in = 0,
    gaps_out = 0,
    border_size = 2,
    resize_on_border = false,
    allow_tearing = false,
    -- Niri-like side-scrolling layout.
    layout = "scrolling",
  },

  -- Two columns fill the screen exactly (a single column is full width).
  scrolling = { column_width = 0.5 },

  dwindle = {
    preserve_split = true,
    force_split = 2,
  },

  master = { new_status = "master" },

  -- Square corners, flat surfaces.
  decoration = {
    rounding = 0,
    shadow = { enabled = false },
    blur = { enabled = false },
    dim_inactive = false,
  },

  -- Flat tabs for grouped windows.
  group = {
    groupbar = {
      font_size = 12,
      font_family = "monospace",
      font_weight_active = "ultraheavy",
      font_weight_inactive = "normal",
      indicator_height = 1,
      indicator_gap = 5,
      height = 22,
      gaps_in = 5,
      gaps_out = 0,
      gradients = false,
    },
  },

  -- Nothing moves: windows, workspaces and layers appear instantly.
  animations = { enabled = false },

  misc = {
    disable_hyprland_logo = true,
    disable_splash_rendering = true,
    disable_scale_notification = true,
    focus_on_activate = true,
    anr_missed_pings = 3,
    on_focus_under_fullscreen = 1,
    initial_workspace_tracking = 0,
  },

  cursor = {
    hide_on_key_press = true,
    warp_on_change_workspace = 1,
  },

  binds = { hide_special_on_workspace_change = true },
})
