-- Hyprland config for Arch-based systems without Omarchy.
--
-- Linked to ~/.config/hypr/hyprland.lua; the modules it loads are in
-- ~/.config/hypr/dotfiles/ (linked to this repo's hyprland/hypr/dotfiles/).
-- Two optional files stay on the machine, outside the repo:
--   ~/.config/hypr/monitors.lua   monitor layout (written by nwg-displays)
--   ~/.config/hypr/machine.lua    anything else specific to this machine
--
-- Reference: https://wiki.hypr.land/Configuring/

local home = os.getenv("HOME")
local config_dir = home .. "/.config/hypr"

-- `hyprctl reload` keeps Lua modules loaded; forget them so edits apply.
for module in pairs(package.loaded) do
  if module:match("^dotfiles%.") or module == "monitors" or module == "machine" then
    package.loaded[module] = nil
  end
end
package.path = config_dir .. "/?.lua;" .. package.path

require("dotfiles.helpers")
require("dotfiles.envs")
require("dotfiles.input")
require("dotfiles.looknfeel")
require("dotfiles.colors")
require("dotfiles.windows")
require("dotfiles.bindings")
require("dotfiles.autostart")

for _, module in ipairs({ "monitors", "machine" }) do
  local file = io.open(config_dir .. "/" .. module .. ".lua", "r")
  if file then
    file:close()
    require(module)
  end
end
