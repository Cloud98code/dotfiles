-- Appearance: base16 Black Metal (Marduk), square borders.
--
-- Files in ~/.config/nvim/plugin/ are sourced automatically after init.lua,
-- so this works alongside any init.lua without editing it.
--
-- Palette: https://github.com/metalelf0/base16-black-metal-scheme
-- Engine:  https://github.com/RRethy/base16-nvim (applies a base16 palette to
--          the editor, Treesitter, LSP, diagnostics and Telescope)

vim.pack.add({ "https://github.com/RRethy/base16-nvim" })

-- Same 16 colors as the Omarchy theme (omarchy/themes/black-metal-marduk).
require("base16-colorscheme").setup({
  base00 = "#000000", -- background
  base01 = "#121212", -- statusline, cursorline, floats
  base02 = "#222222", -- visual selection
  base03 = "#333333", -- comments, line numbers
  base04 = "#999999", -- dark foreground (statusline text)
  base05 = "#c1c1c1", -- foreground
  base06 = "#999999", -- light foreground
  base07 = "#c1c1c1", -- lightest foreground
  base08 = "#5f8787", -- variables, tags, diff deleted
  base09 = "#aaaaaa", -- numbers, constants
  base0A = "#626b67", -- types, search background
  base0B = "#a5aaa7", -- strings, diff inserted
  base0C = "#aaaaaa", -- escapes, regex
  base0D = "#888888", -- functions
  base0E = "#999999", -- keywords
  base0F = "#444444", -- deprecated, embedded tags
})
vim.g.colors_name = "base16-black-metal-marduk"

-- Sharp corners: every floating window (LSP hover, diagnostics, oil float...)
-- gets a single-line square border instead of none/rounded.
vim.o.winborder = "single"

-- Telescope draws its own borders (rounded by default). set_defaults() only
-- adds this key, leaving whatever init.lua passed to telescope.setup() intact.
local ok, telescope_config = pcall(require, "telescope.config")
if ok then
  telescope_config.set_defaults({
    borderchars = { "─", "│", "─", "│", "┌", "┐", "┘", "└" },
  })
end
