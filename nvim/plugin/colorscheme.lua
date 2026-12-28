-- Appearance: base16 Black Metal (Burzum), square borders.
--
-- Files in ~/.config/nvim/plugin/ are sourced automatically after init.lua,
-- so this works alongside any init.lua without editing it.
--
-- Palette: https://github.com/metalelf0/base16-black-metal-scheme
-- Engine:  https://github.com/RRethy/base16-nvim (applies a base16 palette to
--          the editor, Treesitter, LSP, diagnostics and Telescope)

vim.pack.add({ "https://github.com/RRethy/base16-nvim" })

-- Same 16 colors as the Omarchy theme (omarchy/themes/black-metal-burzum).
require("base16-colorscheme").setup({
  base00 = "#000000", -- background
  base01 = "#121212", -- statusline, cursorline, floats
  base02 = "#222222", -- visual selection (overridden below)
  base03 = "#333333", -- comments, line numbers (comments overridden below)
  base04 = "#999999", -- dark foreground (statusline text)
  base05 = "#c1c1c1", -- foreground
  base06 = "#999999", -- light foreground
  base07 = "#c1c1c1", -- lightest foreground
  base08 = "#5f8787", -- variables, tags, diff deleted
  base09 = "#aaaaaa", -- numbers, constants
  base0A = "#99bbaa", -- types, search background
  base0B = "#ddeecc", -- strings, diff inserted
  base0C = "#aaaaaa", -- escapes, regex
  base0D = "#888888", -- functions
  base0E = "#999999", -- keywords
  base0F = "#444444", -- deprecated, embedded tags
})
vim.g.colors_name = "base16-black-metal-burzum"

-- Legibility overrides. base03 (#333333) and base0F (#444444) are too faint
-- on pure black for text you read all the time, and the base02 (#222222)
-- selection is barely visible. #707070 and #3a3a3a match the "muted" and
-- "selection" colors of the Omarchy theme, so terminal and editor agree.
local dim = "#707070"
local overrides = {
  Comment = { fg = dim, italic = true },
  ["@comment"] = { link = "Comment" },
  ["@lsp.type.comment"] = { link = "Comment" },
  DiagnosticUnnecessary = { fg = dim }, -- unused variables/imports
  LspInlayHint = { fg = dim, italic = true },
  Delimiter = { fg = "#888888" }, -- , . ; (was base0F)
  ["@punctuation.delimiter"] = { link = "Delimiter" },
  Visual = { bg = "#3a3a3a" },

  -- Function names: base0D (#888888) is darker than plain text, so they got
  -- lost. Use the foreground color instead: bold where a function is defined
  -- (main, local function foo), regular where it is called (printf, hl.config).
  Function = { fg = "#c1c1c1", bold = true },
  ["@function"] = { link = "Function" },
  ["@function.method"] = { link = "Function" },
  ["@function.call"] = { fg = "#c1c1c1" },
  ["@function.method.call"] = { link = "@function.call" },
  ["@function.builtin"] = { link = "@function.call" },
}
for group, spec in pairs(overrides) do
  vim.api.nvim_set_hl(0, group, spec)
end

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
