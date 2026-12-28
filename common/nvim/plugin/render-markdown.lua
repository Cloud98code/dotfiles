-- Render Markdown in the buffer: headings, code blocks, tables, lists,
-- checkboxes and callouts. The line under the cursor is shown as raw text
-- so it can be edited. :RenderMarkdown toggle switches rendering off/on.
--
-- Pure Lua, no npm. Needs the Treesitter markdown and markdown_inline
-- parsers (editor.lua installs them with nvim-treesitter).
--
-- Files in ~/.config/nvim/plugin/ are sourced automatically, in alphabetical
-- order, so this runs after editor.lua.

vim.pack.add({ "https://github.com/MeanderingProgrammer/render-markdown.nvim" })

require("render-markdown").setup({})
