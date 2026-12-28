-- Editor: options, plugins, keymaps and LSP. Telescope + LSP + Treesitter +
-- oil.nvim.
--
-- There is no init.lua: Neovim sources every file in ~/.config/nvim/plugin/
-- in alphabetical order, so this runs after colorscheme.lua and before
-- render-markdown.lua.

vim.g.mapleader = " "
vim.g.maplocalleader = " "

--------------------------------------------------------------------------------
-- Options
--------------------------------------------------------------------------------
local o = vim.opt
o.number = true
o.relativenumber = true
o.signcolumn = "yes"         -- keep a column for diagnostics so text doesn't shift
o.ignorecase = true
o.smartcase = true           -- case-sensitive search only if you type a capital
o.undofile = true            -- persistent undo across sessions
o.clipboard = "unnamedplus"  -- yank/paste uses the system clipboard
o.splitright = true
o.splitbelow = true
o.scrolloff = 8
o.cursorline = true
o.termguicolors = true
o.completeopt = { "menuone", "noselect", "popup" }
o.tabstop = 4                -- a <Tab> character displays as 4 columns
o.shiftwidth = 4             -- >>, <<, and auto-indent use 4 columns
o.softtabstop = 4            -- <Tab>/<BS> in insert mode move by 4
o.expandtab = true           -- insert spaces instead of tab characters

--------------------------------------------------------------------------------
-- Plugins (built-in vim.pack; plugins live in ~/.local/share/nvim/site/pack)
-- :lua vim.pack.update()  to update them
--------------------------------------------------------------------------------

-- Build steps after install/update (must be defined before vim.pack.add)
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if kind == "delete" then return end
    if name == "telescope-fzf-native.nvim" then
      vim.system({ "make" }, { cwd = ev.data.path }):wait()
    elseif name == "nvim-treesitter" and kind == "update" then
      vim.cmd("TSUpdate")
    end
  end,
})

vim.pack.add({
  "https://github.com/nvim-lua/plenary.nvim",
  "https://github.com/nvim-telescope/telescope.nvim",
  "https://github.com/nvim-telescope/telescope-fzf-native.nvim",
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/stevearc/oil.nvim",
})

--------------------------------------------------------------------------------
-- Telescope: fuzzy find files, text, buffers, symbols
-- Inside a picker: <C-q> sends all results to the quickfix list
--------------------------------------------------------------------------------
local telescope = require("telescope")
telescope.setup({
  defaults = {
    -- Square corners, like every other floating window (see winborder in
    -- colorscheme.lua).
    borderchars = { "─", "│", "─", "│", "┌", "┐", "┘", "└" },
  },
})
pcall(telescope.load_extension, "fzf")

local tb = require("telescope.builtin")
local map = vim.keymap.set
map("n", "<leader>f", tb.find_files, { desc = "Find files" })
map("n", "<leader>g", tb.live_grep, { desc = "Grep project" })
map("n", "<leader>*", tb.grep_string, { desc = "Grep word under cursor" })
map("n", "<leader>b", tb.buffers, { desc = "Open buffers" })
map("n", "<leader>o", tb.oldfiles, { desc = "Recent files" })
map("n", "<leader>/", tb.current_buffer_fuzzy_find, { desc = "Search in file" })
map("n", "<leader>s", tb.lsp_document_symbols, { desc = "Symbols in file" })
map("n", "<leader>S", tb.lsp_dynamic_workspace_symbols, { desc = "Symbols in project" })
map("n", "<leader>d", tb.diagnostics, { desc = "Diagnostics" })
map("n", "<leader>h", tb.help_tags, { desc = "Help" })
map("n", "<leader>r", tb.resume, { desc = "Resume last picker" })

--------------------------------------------------------------------------------
-- oil.nvim: edit directories like buffers (dd, p, cw, then :w to apply)
--------------------------------------------------------------------------------
require("oil").setup({
  view_options = { show_hidden = true },
  keymaps = { ["q"] = { "actions.close", mode = "n" } },
})
map("n", "-", "<cmd>Oil<cr>", { desc = "Open parent directory" })
map("n", "<leader>e", function()
  require("oil").open_float(vim.fs.root(0, ".git") or vim.fn.getcwd())
end, { desc = "Explore project root" })

--------------------------------------------------------------------------------
-- Treesitter: syntax tree for highlighting and indentation
--------------------------------------------------------------------------------
local ts_langs = { "go", "gomod", "gosum", "c", "cpp", "lua", "vim", "vimdoc",
  "markdown", "bash", "json", "yaml", "make", "cmake" }
require("nvim-treesitter").install(ts_langs)

vim.api.nvim_create_autocmd("FileType", {
  callback = function(ev)
    if pcall(vim.treesitter.start, ev.buf) then
      -- Built-in cindent handles C/C++ better than the experimental treesitter indenter
      if ev.match == "c" or ev.match == "cpp" then return end
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

--------------------------------------------------------------------------------
-- LSP: gopls (Go) and clangd (C/C++)
-- Built-in keymaps (Neovim 0.11+):
--   K       hover docs              grn  rename
--   grr     references              gra  code action
--   gri     implementation          gO   document symbols
--   <C-]>   go to definition        [d ]d  prev/next diagnostic
--   <C-w>d  show diagnostic float   <C-s> (insert) signature help
--------------------------------------------------------------------------------
vim.lsp.config("clangd", {
  cmd = { "clangd", "--background-index", "--clang-tidy" },
})
vim.lsp.enable({ "gopls", "clangd" })

vim.diagnostic.config({ virtual_text = true, severity_sort = true })

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client and client:supports_method("textDocument/completion") then
      -- Auto-opens on server trigger chars (. -> ::); <C-e> in insert mode toggles it manually
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
      map("i", "<C-e>", function()
        if vim.fn.pumvisible() == 1 then
          vim.api.nvim_feedkeys(vim.keycode("<C-e>"), "n", false)
        else
          vim.lsp.completion.get()
        end
      end, { buffer = ev.buf, desc = "Toggle completion menu" })
    end
    local opts = { buffer = ev.buf }
    map("n", "gd", vim.lsp.buf.definition, opts)
    map("n", "gD", vim.lsp.buf.declaration, opts)
    map("n", "grt", vim.lsp.buf.type_definition, opts)
  end,
})

-- Go: organize imports + format on save (like goimports)
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = "*.go",
  callback = function()
    local params = vim.lsp.util.make_range_params(0, "utf-8")
    params.context = { only = { "source.organizeImports" } }
    local res = vim.lsp.buf_request_sync(0, "textDocument/codeAction", params, 1000)
    for cid, r in pairs(res or {}) do
      for _, action in pairs(r.result or {}) do
        if action.edit then
          local enc = (vim.lsp.get_client_by_id(cid) or {}).offset_encoding or "utf-16"
          vim.lsp.util.apply_workspace_edit(action.edit, enc)
        end
      end
    end
    vim.lsp.buf.format({ async = false })
  end,
})

--------------------------------------------------------------------------------
-- Small quality-of-life keymaps
--------------------------------------------------------------------------------
-- <Esc>: clear search highlight and close floating windows (K hover, diagnostics)
map("n", "<Esc>", function()
  vim.cmd("nohlsearch")
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_config(win).relative ~= "" then
      vim.api.nvim_win_close(win, false)
    end
  end
end)
map("n", "<leader>q", "<cmd>copen<cr>", { desc = "Open quickfix" })
