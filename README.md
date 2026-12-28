# dotfiles

A monochrome desktop: black and white, square corners, no animations,
almost no transparency. Wallpapers are grayscale mountains, Saturn and
Antwerp's 19th-century railway station. Text and syntax colors follow the
base16 **Black Metal (Burzum)** palette by
[metalelf0](https://github.com/metalelf0/base16-black-metal-scheme).

Apart from the Neovim config, which is complete (plugins, keymaps, LSP), it
only changes how things look. Apps, keybindings, the launcher and the file
manager are left alone.

## Install

```sh
git clone <this-repo> ~/dotfiles
~/dotfiles/install.sh
```

The script detects the system and installs the matching layers:

| System | Layers installed |
|--------|------------------|
| Omarchy | `common/` + `omarchy/` |
| anything else (Arch, CachyOS...) | `common/` only, for now: the plain-Hyprland layer is planned |

What it does:

1. Symlinks every managed file into `$HOME` (see [Layout](#layout)). Any
   existing file it would replace is first moved to
   `~/.local/state/dotfiles-backup/<timestamp>/`.
2. Adds one line to `~/.bashrc` that loads `common/bash/ls-colors.sh`, above
   Omarchy's rc when there is one (see [Tab-completion colors](#tab-completion-colors)).
3. On Omarchy: sets the bar clock to `Mon Dec 28 18:31` (patches only that
   key in `~/.config/omarchy/shell.json`), turns off the idle screensaver (the
   screen still locks after the `idle.lock` timeout), applies the theme while
   keeping the current wallpaper, and reloads Hyprland.
4. Runs `./check.sh` and prints the result.

Open Neovim once afterwards so it can download its plugins, and open a new
terminal for the prompt and completion colors.

`./install.sh --no-apply` skips applying the theme and reloading Hyprland.
Running the script again is safe; links that are already correct are skipped.

Because everything is a symlink, editing a file in this repo, or running
`git pull`, changes the live config. Files in the Omarchy theme are copied
when a theme is applied, so after changing them run
`omarchy theme set black-metal-burzum`.

## How it's built

**One palette.** Every color lives in `palette.toml`: the 16 base16 colors
plus three legibility overrides. Nothing else in the repo contains a color
that isn't generated from it.

**Templates.** `templates/` mirrors the repo: `templates/<path>.tpl` is
rendered to `<path>` by `./generate.sh`, which replaces `{{ name }}` with the
palette color `name` (also `{{ name_strip }}` for `rrggbb`, `{{ name_rgb }}`
for `r,g,b` and `{{ name_ansi }}` for `r;g;b`). An unknown name is an error.
The generated files are committed, and each starts with a "generated, don't
edit" header.

To change a color: edit `palette.toml`, run `./generate.sh`, then
`./install.sh` (or `omarchy theme set black-metal-burzum`).

**Self-contained on Omarchy.** Omarchy normally builds each app's theme file
from its own templates. When a theme ships a finished file, Omarchy copies it
as-is instead, so this theme ships finished files for everything you see:
the four terminals, btop, window borders, the bar/menus/launcher/lock
(`shell.toml`), terminal menus (`gum_env.lua`) and the browser frame. A
change in Omarchy's templates can't change these colors. Omarchy still
generates files for apps not used here (helix, VS Code, Obsidian...) from
`colors.toml`.

**Checked.** `./check.sh` verifies the parts that still rely on Omarchy (see
[After an Omarchy update](#after-an-omarchy-update)).

## Layout

```
dotfiles/
├── palette.toml                 every color (source of truth)
├── generate.sh                  templates/ + palette.toml -> generated files
├── check.sh                     verify the install; run after Omarchy updates
├── install.sh                   detect system, link layers, apply
├── templates/                   one .tpl per generated file, same paths
│
├── common/                      portable: any distro
│   ├── nvim/plugin/colorscheme.lua   (generated) -> ~/.config/nvim/plugin/colorscheme.lua
│   ├── nvim/plugin/editor.lua                    -> ~/.config/nvim/plugin/editor.lua
│   ├── nvim/plugin/render-markdown.lua           -> ~/.config/nvim/plugin/render-markdown.lua
│   ├── nvim/nvim-pack-lock.json                  -> ~/.config/nvim/nvim-pack-lock.json
│   ├── eza/theme.yml                 (generated) -> ~/.config/eza/theme.yml
│   ├── bash/ls-colors.sh             (generated) -> ~/.config/bash/ls-colors.sh
│   ├── bash/inputrc                              -> ~/.inputrc
│   ├── starship/starship.toml                    -> ~/.config/starship.toml
│   └── wallpapers/                   images + CREDITS.md
│
└── omarchy/                     Omarchy only
    ├── theme/                   -> ~/.config/omarchy/themes/black-metal-burzum
    │   ├── colors.toml, shell.toml, foot.ini, alacritty.toml, kitty.conf,
    │   │   ghostty.conf, btop.theme, hyprland.lua, gum_env.lua,
    │   │   chromium.theme       (generated)
    │   ├── icons.theme          GTK icon theme name
    │   └── preview.png          shown in the theme picker
    ├── hypr/looknfeel.lua       -> ~/.config/hypr/looknfeel.lua
    └── tested-version           Omarchy version check.sh was last reviewed on
```

On Omarchy, `common/wallpapers` is also linked to
`~/.config/omarchy/backgrounds/black-metal-burzum`, where Omarchy looks for a
theme's extra wallpapers.

## Common layer

### Neovim — `common/nvim/`

The whole Neovim config. There is no `init.lua`: Neovim sources every file in
`~/.config/nvim/plugin/` at startup, in alphabetical order, so the config is
three drop-in files. `install.sh` moves an existing `~/.config/nvim/init.lua`
(Omarchy ships LazyVim's) to the backup, since it would load on top of them.

Plugins are installed with the built-in `vim.pack` (Neovim 0.12+) into
`~/.local/share/nvim/site/pack/core/opt/`. `nvim-pack-lock.json` pins their
versions, so another machine gets the same ones; `:lua vim.pack.update()`
updates them and rewrites the lock file in the repo through the symlink.

#### `plugin/colorscheme.lua` (generated)

Runs first. It:

- installs [RRethy/base16-nvim](https://github.com/RRethy/base16-nvim) and
  applies the palette to the editor, Treesitter, LSP, diagnostics and
  Telescope;
- makes faint text readable: comments, unused variables and inlay hints use
  `dim` (italic for comments), punctuation (`,` `.` `;`) uses `punctuation`,
  and the visual selection uses `selection`;
- shows function names in the foreground grey instead of the darker base0D:
  bold where a function is defined, regular where it's called;
- sets `winborder = "single"`, which gives LSP hovers, diagnostics, oil
  floats and other floating windows square borders.

#### `plugin/editor.lua`

Options, plugins, keymaps and LSP (`<leader>` is Space):

- [Telescope](https://github.com/nvim-telescope/telescope.nvim) with
  fzf-native and square borders: `<leader>f` files, `g` grep, `*` grep the
  word under the cursor, `b` buffers, `o` recent files, `/` search in file,
  `s`/`S` symbols in file/project, `d` diagnostics, `h` help, `r` resume;
- [oil.nvim](https://github.com/stevearc/oil.nvim): `-` opens the parent
  directory, `<leader>e` the project root in a float;
- [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter)
  (`main` branch) for highlighting and indentation, with parsers for Go, C,
  C++, Lua, Vim, Markdown, Bash, JSON, YAML, Make and CMake;
- LSP with [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) for
  `gopls` and `clangd`, built-in completion, and organize imports + format
  on save for Go;
- `<Esc>` clears the search highlight and closes floating windows,
  `<leader>q` opens the quickfix list.

#### `plugin/render-markdown.lua`

Installs [render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim)
and renders Markdown in the buffer: headings, code blocks, tables, lists,
checkboxes and callouts. The line under the cursor shows the raw text so it
can be edited, and `:RenderMarkdown toggle` turns rendering off and on. It's
pure Lua (no npm) and uses the Treesitter `markdown` and `markdown_inline`
parsers that `editor.lua` installs.

### `ls` — `common/eza/theme.yml`

Omarchy aliases `ls` to `eza`. This file only changes directories, from bold
ANSI blue (fainter than regular files) to bold base0B, so they are the
brightest entries in a listing. Every other eza color comes from the terminal
palette.

### Tab-completion colors

`common/bash/ls-colors.sh` sets `LS_COLORS` to the same colors eza uses
(directories bold base0B, executables bold green, source code bold yellow,
images magenta, archives red...), so a name has the same color in `ls` and in
the tab-completion list. eza also reads `LS_COLORS`, and its output is
identical with or without it.

Readline reads `LS_COLORS` only once, when it starts, and only if
`colored-stats` is already on at that moment:

- `install.sh` puts the line that loads `ls-colors.sh` in `~/.bashrc` right
  above `source "$OMARCHY_PATH/default/bash/rc"`, because Omarchy's rc starts
  readline.
- `common/bash/inputrc` becomes `~/.inputrc`. It includes `/etc/inputrc` (what
  readline reads when there is no `~/.inputrc`) and turns `colored-stats` on
  at startup.

### Prompt — `common/starship/starship.toml`

Omarchy's default starship prompt with one change: the working directory is
shown in full (`~/Projects/chip8-emulator--c/src`) instead of only the last
two folders. Inside a git repo, the repo's folder is bold. Colors are ANSI
names, so they follow the terminal palette.

### Wallpapers — `common/wallpapers/`

Five high-resolution photos (two mountains, two of Saturn, Antwerp Central
Station), converted to grayscale and downscaled to 4K from 4.6-8K originals.
Sources, licenses and the ImageMagick command are in `CREDITS.md`. On
Omarchy, cycle through them with `omarchy theme bg next`. To add one, process
it with the command in `CREDITS.md` and drop it in this folder.

## Omarchy layer

### Theme — `omarchy/theme/`

A normal Omarchy user theme, made of generated files (see
[How it's built](#how-its-built)). Compared with Omarchy's defaults:

- solid window borders: foreground grey on the focused window, base02 on the
  rest;
- the launcher, tooltips and lock-screen card are fully opaque, and selected
  menu/launcher rows are a little more visible (`shell.toml`);
- `icons.theme`: `HighContrast`, monochrome line icons that ship with GTK.

### Window look — `omarchy/hypr/looknfeel.lua`

Loaded by `~/.config/hypr/hyprland.lua` after Omarchy's defaults, so these
settings win:

- `rounding = 0`: square corners. The Omarchy shell also reads this value,
  so its buttons and toggles go square as well.
- No shadows, no blur, no dimming of inactive windows.
- `animations.enabled = false`: windows, workspaces and popups appear
  instantly.
- Flat grey tab bars for grouped windows.
- No gaps and `scrolling.column_width = 0.5`, so tiled windows always fill
  the screen. Omarchy's default width of `0.49` leaves a strip of wallpaper
  at the sides when two windows share a workspace.
- Window opacity is `1` when focused and `0.97` when not (Omarchy's default is
  `0.985 / 0.96`). Change it to `"1 1"` for no transparency at all.

This file replaces `~/.config/hypr/looknfeel.lua` entirely. Hardware-specific
files (`monitors.lua`, `input.lua`, `bindings.lua`...) are not managed here.

## After an Omarchy update

Run `./check.sh`. It reports:

- **FAIL** when something is not applied: a missing link, generated files out
  of date, the live theme differing from the repo (Omarchy rewrote a shipped
  file), a Hyprland setting not in effect, a terminal no longer loading the
  theme, `o.window` (used by `looknfeel.lua`) gone, the completion-colors line
  in the wrong place in `~/.bashrc`.
- **WARN** when it probably still works but needs a look: a new Omarchy
  version, new or removed settings in Omarchy's `shell.toml` compared with
  ours, a newly themed app, the `default-opacity` tag gone.

Once the output is reviewed (and anything flagged is fixed), run
`./check.sh --record` to store the new version in `omarchy/tested-version`.

What still depends on Omarchy, and why it can't be avoided: the bar, menus,
launcher, lock screen and notifications exist only on Omarchy, so their
settings file (`shell.toml`) follows Omarchy's format; the theme is applied
through Omarchy's theme system; `looknfeel.lua` adjusts Omarchy's defaults.

## Palette

`palette.toml`:

| name | hex | used for |
|------|-----|----------|
| base00 | `#000000` | background |
| base01 | `#121212` | panels, cursor line |
| base02 | `#222222` | inactive borders |
| base03 | `#333333` | whitespace markers, end-of-buffer `~` |
| base04 | `#999999` | dim foreground |
| base05 | `#c1c1c1` | foreground, active border, function names |
| base08 | `#5f8787` | ANSI red, variables, errors (the only tint) |
| base09 / base0C | `#aaaaaa` | numbers / ANSI cyan |
| base0A | `#99bbaa` | types, search / ANSI yellow |
| base0B | `#ddeecc` | strings, directories / ANSI green |
| base0D | `#888888` | ANSI blue |
| base0E | `#999999` | keywords / ANSI magenta |
| base0F | `#444444` | deprecated code |
| dim | `#707070` | replaces base03 for text: comments, unused code, ANSI bright black (eza's `-`, CLI hints, btop labels) |
| selection | `#3a3a3a` | replaces base02 as selection background |
| punctuation | `#888888` | replaces base0F for `,` `.` `;` in Neovim |

## Roadmap: plain Hyprland (Arch, CachyOS)

A `hyprland/` layer for machines without Omarchy: the same look built on the
standard Hyprland tools (Waybar, Walker or Fuzzel, hyprlock, hypridle, mako,
swaybg), styled from the same palette through new templates. Arch and
CachyOS will share it: CachyOS uses Arch's packages, so the difference that
matters is Omarchy or not.

## Uninstall

On Omarchy:

```sh
omarchy theme set "<another theme>"
rm ~/.config/omarchy/themes/black-metal-burzum \
   ~/.config/omarchy/backgrounds/black-metal-burzum \
   ~/.config/hypr/looknfeel.lua
```

Everywhere:

```sh
rm ~/.config/nvim/plugin/{colorscheme,editor,render-markdown}.lua \
   ~/.config/nvim/nvim-pack-lock.json ~/.config/eza/theme.yml \
   ~/.config/bash/ls-colors.sh ~/.inputrc ~/.config/starship.toml
```

Then remove the `ls-colors.sh` line (and its comment) from `~/.bashrc`, and
restore anything you want from `~/.local/state/dotfiles-backup/`. On Omarchy,
`omarchy refresh config hypr/looknfeel.lua` restores the default window look.
