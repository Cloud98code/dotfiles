# dotfiles

A monochrome desktop for [Omarchy](https://omarchy.org/): black and white,
square corners, no animations, almost no transparency. Wallpapers are
grayscale mountains, Saturn and Antwerp's 19th-century railway station.
Text and syntax colors follow the base16 **Black Metal (Burzum)** palette by
[metalelf0](https://github.com/metalelf0/base16-black-metal-scheme).

This repo only changes how things look. Apps, keybindings, the launcher and
the file manager are left alone.

## Install

On an Omarchy machine:

```sh
git clone <this-repo> ~/dotfiles
~/dotfiles/install.sh
```

The script:

1. Symlinks each managed file (listed below) into `~/.config`. Any existing
   file it would replace is first moved to
   `~/.local/state/dotfiles-backup/<timestamp>/`.
2. Adds a line to `~/.bashrc`, above Omarchy's rc, that loads
   `bash/ls-colors.sh`, sets the bar
   clock to `Mon Dec 28 18:31` (patches only that key in
   `~/.config/omarchy/shell.json`) and turns off the idle screensaver. The
   screen still locks after the `idle.lock` timeout.
3. Runs `omarchy theme set black-metal-burzum`, which renders the palette into
   every app Omarchy themes.
4. Reloads Hyprland and prints any config errors.

Open Neovim once afterwards so it can download `base16-nvim`.

`./install.sh --no-apply` skips steps 3 and 4. You can run the script
again at any time; links that are already correct are skipped.

Because everything is a symlink, editing a file in this repo, or running
`git pull`, changes the live config. After a theme change, run
`omarchy theme set black-metal-burzum` again to regenerate the app configs.

## Layout

```
dotfiles/
├── install.sh                         symlink + apply
├── hypr/
│   └── looknfeel.lua                  -> ~/.config/hypr/looknfeel.lua
├── nvim/
│   └── plugin/colorscheme.lua         -> ~/.config/nvim/plugin/colorscheme.lua
├── eza/
│   └── theme.yml                      -> ~/.config/eza/theme.yml
├── bash/
│   ├── ls-colors.sh                   -> ~/.config/bash/ls-colors.sh (sourced by ~/.bashrc)
│   └── inputrc                        -> ~/.inputrc
├── starship/
│   └── starship.toml                  -> ~/.config/starship.toml
└── omarchy/themes/black-metal-burzum/ -> ~/.config/omarchy/themes/black-metal-burzum/
    ├── colors.toml                    the palette (source of truth)
    ├── shell.<section>.toml           Omarchy shell (bar/menus/lock) overrides
    ├── icons.theme                    GTK icon theme name
    ├── preview.png                    shown in the theme picker
    └── backgrounds/                   wallpapers + CREDITS.md
```

### `omarchy/themes/black-metal-burzum/` — the theme

The theme is a normal Omarchy user theme. Omarchy generates the terminal
(foot, alacritty, kitty, ghostty), btop, tmux, browser, Hyprland border and
shell-bar configs from `colors.toml`, using the templates in
`/usr/share/omarchy/default/themed/`. To change a color, change it here.

- **`colors.toml`**: the 16 base16 Burzum colors, mapped to Omarchy's color
  names and the standard base16 terminal slots. It also sets solid window
  borders: light grey (`#c1c1c1`) on the focused window, near-black
  (`#222222`) on the rest. There are two deliberate departures from the
  palette, for legibility (see [Palette](#palette)).
- **`shell.launcher.toml`, `shell.menu.toml`, `shell.tooltip.toml`,
  `shell.lock.toml`**: each one replaces a single section of the generated
  `shell.toml`. They make the launcher, tooltips and lock-screen card fully
  opaque, and make the selected menu row a bit more visible. Omarchy swaps in
  the whole section, so each file lists every key. Defaults for comparison:
  `/usr/share/omarchy/default/themed/shell.toml.tpl`.
- **`icons.theme`**: `HighContrast`, monochrome line icons that ship with
  GTK. Icons it doesn't cover fall back to Adwaita.
- **`backgrounds/`**: five high-resolution photos (two mountains, two of
  Saturn, Antwerp Central Station) converted to grayscale and downscaled to
  4K from 4.6-8K originals, so they stay sharp. Sources and the ImageMagick
  command are in `backgrounds/CREDITS.md`. Cycle through them with
  `omarchy theme bg next`. To add one, drop a 16:9-ish photo in this folder
  (process it with the command in CREDITS.md to match the others) and run
  `omarchy theme set black-metal-burzum`.

### `hypr/looknfeel.lua` — window manager

Loaded after Omarchy's defaults, so these settings win:

- `rounding = 0`: square corners. The Omarchy shell also reads this value,
  so its buttons and toggles go square as well.
- No shadows, no blur, no dimming of inactive windows.
- `animations.enabled = false`: windows, workspaces and popups appear
  instantly.
- Flat grey tab bars for grouped windows, replacing the default white text
  and gradients.
- Window opacity is `1` when focused and `0.97` when not (Omarchy's default is
  `0.985 / 0.96`). Change it to `"1 1"` for no transparency at all.
- No gaps (`gaps_in = gaps_out = 0`) and `scrolling.column_width = 0.5`, so
  tiled windows always fill the screen and the wallpaper never shows between
  or beside them. Omarchy's default width of `0.49` leaves a strip at the
  sides when two windows share a workspace.

This file replaces `~/.config/hypr/looknfeel.lua` entirely. Hardware-specific
files (`monitors.lua`, `input.lua`, `bindings.lua`, ...) are not managed here.

### `nvim/plugin/colorscheme.lua` — Neovim

Neovim loads files in `~/.config/nvim/plugin/` automatically after
`init.lua`, so this works with any `init.lua` and doesn't touch it. It:

- installs [RRethy/base16-nvim](https://github.com/RRethy/base16-nvim) with
  the built-in `vim.pack` (Neovim 0.12+), and applies the Burzum palette to
  the editor, Treesitter, LSP, diagnostics and Telescope;
- makes faint text readable: comments, unused variables and inlay hints use
  `#707070` (italic for comments), punctuation (`,` `.` `;`) uses `#888888`, and
  the visual selection uses `#3a3a3a`;
- shows function names in the foreground grey `#c1c1c1` instead of the darker
  base0D `#888888`: bold where a function is defined, regular where it's
  called;
- sets `winborder = "single"`, which gives LSP hovers, diagnostics, oil
  floats and other floating windows square borders;
- switches Telescope to square border characters, without changing any other
  Telescope option.

### `eza/theme.yml` — `ls`

Omarchy aliases `ls` to `eza`. This file only changes directories, from bold
ANSI blue (`#888888`, fainter than regular files) to bold `#ddeecc`, so they
are the brightest entries in a listing. Every other eza color comes from the
terminal palette.

### `bash/ls-colors.sh` — tab-completion colors

Omarchy's inputrc colors tab-completion lists (`colored-stats on`), but bash
takes those colors from `LS_COLORS`, which is empty by default, so every entry
came out grey. This file sets `LS_COLORS` to the same colors eza uses:
directories bold `#ddeecc`, executables bold green, source code bold yellow,
images magenta, archives red, and so on. A name then has the same color in
`ls` and in the completion list. eza also reads `LS_COLORS`, and its `ls`
output is identical with or without it.

Readline reads `LS_COLORS` only once, when it starts, and only if
`colored-stats` is already on at that moment. Two things make that happen:

- `install.sh` puts the line that sources `ls-colors.sh` in `~/.bashrc`
  right above `source "$OMARCHY_PATH/default/bash/rc"`. Omarchy's rc starts
  readline, so `LS_COLORS` has to be set before it.
- `bash/inputrc` becomes `~/.inputrc`. It includes `/etc/inputrc` (what
  readline reads when there is no `~/.inputrc`) and turns `colored-stats` on
  at startup. Omarchy's own inputrc turns it on too, but later, too late for
  readline to load the colors.

### `starship/starship.toml` — prompt

Omarchy's default prompt with one change: the working directory is shown in
full (`~/Projects/chip8-emulator--c/src`) instead of only the last two
folders. Inside a git repo, the repo's folder is bold.

## Palette

| base16 | hex | used for |
|--------|-----|----------|
| base00 | `#000000` | background |
| base01 | `#121212` | panels, cursor line |
| base02 | `#222222` | inactive borders |
| base03 | `#333333` | whitespace markers, end-of-buffer `~` |
| base04 | `#999999` | dim foreground |
| base05 | `#c1c1c1` | foreground, active border |
| base08 | `#5f8787` | ANSI red, errors (the only tint) |
| base09 / base0C | `#aaaaaa` | numbers / ANSI cyan |
| base0A | `#99bbaa` | types, search / ANSI yellow |
| base0B | `#ddeecc` | strings, directories / ANSI green |
| base0D | `#888888` | functions / ANSI blue |
| base0E | `#999999` | keywords / ANSI magenta |
| base0F | `#444444` | deprecated code |

Legibility overrides, applied the same way in the terminal and in Neovim.
On pure black, base03 and base02 are too faint for things you read all the
time:

| hex | replaces | used for |
|-----|----------|----------|
| `#707070` | base03 `#333333` | comments, unused code, ANSI bright black (eza's `-`, CLI hints, btop labels), dim UI text |
| `#3a3a3a` | base02 `#222222` | selection background (terminals, Neovim, btop) |
| `#888888` | base0F `#444444` | punctuation in Neovim |

## Uninstall

```sh
omarchy theme set "<another theme>"
rm ~/.config/omarchy/themes/black-metal-burzum \
   ~/.config/hypr/looknfeel.lua \
   ~/.config/nvim/plugin/colorscheme.lua \
   ~/.config/eza/theme.yml \
   ~/.config/bash/ls-colors.sh \
   ~/.inputrc \
   ~/.config/starship.toml
```

Also remove the `ls-colors.sh` line (and its comment) from `~/.bashrc`.

Then restore the files you want from `~/.local/state/dotfiles-backup/`, or
run `omarchy refresh config hypr/looknfeel.lua` for the Omarchy default.
