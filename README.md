# dotfiles

A monochrome desktop: black and white, square corners, no animations,
almost no transparency. Wallpapers are grayscale mountains, Saturn and
Antwerp's 19th-century railway station. Text and syntax colors follow the
base16 **Black Metal (Burzum)** palette by
[metalelf0](https://github.com/metalelf0/base16-black-metal-scheme).

It works two ways:

- **On Omarchy**, it only changes how things look (plus the full Neovim
  config). Apps, keybindings, the launcher and the file manager are
  Omarchy's.
- **On any other Arch-based system with Hyprland** (Arch, CachyOS...), it
  installs everything: the programs, a complete Hyprland desktop with
  Omarchy's key bindings and its Wi-Fi and Bluetooth panels, and the same
  look.

## Install

On Omarchy:

```sh
git clone <this-repo> ~/dotfiles
~/dotfiles/install.sh       # the look only
~/dotfiles/bootstrap.sh     # or: also the programs Omarchy doesn't ship
```

On a new Arch-based system (installed with Hyprland, or with nothing but a
user that can `sudo`):

```sh
git clone <this-repo> ~/dotfiles
~/dotfiles/bootstrap.sh
```

then reboot: the login screen starts Hyprland.

| System | Script | Layers installed |
|--------|--------|------------------|
| Omarchy | `install.sh`, or `bootstrap.sh` for the programs too | `common/` + `omarchy/` |
| Arch, CachyOS... with Hyprland | `bootstrap.sh` (runs `install.sh`) | `common/` + `hyprland/` |
| anything else | `install.sh` | `common/` only |

### `bootstrap.sh`

Sets up a fresh system, then runs `install.sh`. It refuses to run as root.

On Omarchy, which sets up the desktop and the system itself, it only adds
the programs from the lists that Omarchy doesn't ship: it skips
`desktop.txt` (the desktop Omarchy's shell replaces) and the lines marked
`[not on Omarchy]` (`quickshell-git`, `localsend-bin`: Omarchy has its own),
and steps 2 to 6 below except the browser and folders. Updates go through
`omarchy update` there (it also runs Omarchy's migrations), so the script
stops if any are pending instead of upgrading the system. Omarchy's own
apps you don't use (Chromium, Nautilus...) stay installed.

1. Installs every package in `packages/*.txt` with pacman (`-Syu`: Arch
   doesn't support partial upgrades), then yay and `packages/aur.txt`.
   AUR packages are built without `-debug` packages
   (`~/.config/pacman/makepkg.conf`).
2. Enables the services: NetworkManager, bluetooth, cups, docker, avahi,
   power-profiles-daemon, ufw, thermald (Intel only), and adds you to the
   `docker` group. They are only enabled, and start at the next boot:
   step 1 may have installed a new kernel, and the running one then has no
   modules left on disk (docker and ufw would fail to start).
3. Firewall, as on Omarchy: nothing in except LocalSend (port 53317) and
   DNS from docker containers; `ufw-docker` stops docker from bypassing
   ufw. Rules already in place are skipped.
4. mDNS (`.local` names: printers, other machines) in `/etc/nsswitch.conf`.
5. Login screen: greetd + tuigreet (see [Login](#login)), with the GNOME
   keyring unlocked by the login password.
6. Dark GTK theme, HighContrast icons, Zen as the default browser,
   `~/Downloads` and the other user folders.
7. Claude Code, with its own installer (it updates itself).

It warns when another login manager or another network service
(systemd-networkd, iwd) is enabled, instead of changing them. Running it
again is safe: everything already in place is skipped.

### `install.sh`

1. Symlinks every managed file into `$HOME` (see [Layout](#layout)). Any
   existing file it would replace is first moved to
   `~/.local/state/dotfiles-backup/<timestamp>/`.
2. Adds the line that loads `common/bash/ls-colors.sh` to `~/.bashrc`, above
   Omarchy's rc when there is one (see [Tab-completion colors](#tab-completion-colors)).
   Without Omarchy it also adds the line that loads `common/bash/rc`.
3. Links the Zen theme into Zen's profile (see [Zen](#zen-browser--commonzen-generated)).
4. On Omarchy: links the yazi file picker when it is installed (see
   [File picker](#file-picker)), sets the bar clock to `Mon Dec 28 18:31` (patches only that
   key in `~/.config/omarchy/shell.json`), turns off the idle screensaver (the
   screen still locks after the `idle.lock` timeout), applies the theme while
   keeping the current wallpaper, and reloads Hyprland. On plain Hyprland:
   sets btop's theme and reloads Hyprland.
5. Runs `./check.sh` and prints the result.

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

**Package lists.** `packages/*.txt` list every program, one per line, `#`
for comments: `base` (system, services, hardware support), `desktop`
(Hyprland and its tools, fonts), `cli`, `dev`, `apps`, and `aur`. Only
`bootstrap.sh` reads them; to add a program, add a line and run it again.

**Self-contained on Omarchy.** Omarchy normally builds each app's theme file
from its own templates. When a theme ships a finished file, Omarchy copies it
as-is instead, so this theme ships finished files for everything you see:
the four terminals, btop, window borders, the bar/menus/launcher/lock
(`shell.toml`), terminal menus (`gum_env.lua`) and the browser frame. A
change in Omarchy's templates can't change these colors. Omarchy still
generates files for apps not used here (helix, VS Code, Obsidian...) from
`colors.toml`.

**One set of theme files.** Some files in `omarchy/theme/` are used on plain
Hyprland too: foot's colors, btop's theme, and `colors.toml`/`shell.toml`
for the Wi-Fi and Bluetooth panels.

**Checked.** `./check.sh` verifies the install on both kinds of system (see
[Checking](#checking)).

## Layout

```
dotfiles/
├── palette.toml                 every color (source of truth)
├── generate.sh                  templates/ + palette.toml -> generated files
├── check.sh                     verify the install
├── install.sh                   detect system, link layers, apply
├── bootstrap.sh                 new machine: packages, system setup, install.sh
├── packages/                    base, desktop, cli, dev, apps, aur (.txt)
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
│   ├── bash/rc, bash/readline                    -> ~/.config/bash/rc (non-Omarchy)
│   ├── starship/starship.toml                    -> ~/.config/starship.toml
│   ├── yazi/theme.toml               (generated) -> ~/.config/yazi/theme.toml
│   ├── zen/user.js, zen/userChrome.css (generated) -> the Zen profile
│   └── wallpapers/                   images + CREDITS.md
│
├── omarchy/                     Omarchy only
│   ├── theme/                   -> ~/.config/omarchy/themes/black-metal-burzum
│   │   ├── colors.toml, shell.toml, foot.ini, alacritty.toml, kitty.conf,
│   │   │   ghostty.conf, btop.theme, hyprland.lua, gum_env.lua,
│   │   │   chromium.theme       (generated)
│   │   ├── icons.theme          GTK icon theme name
│   │   └── preview.png          shown in the theme picker
│   ├── hypr/looknfeel.lua       -> ~/.config/hypr/looknfeel.lua
│   └── tested-version           Omarchy version check.sh was last reviewed on
│
├── hyprland/                    Hyprland without Omarchy
│   ├── hypr/hyprland.lua        -> ~/.config/hypr/hyprland.lua
│   ├── hypr/dotfiles/           -> ~/.config/hypr/dotfiles (modules; colors.lua generated)
│   ├── hypr/hypridle.conf, hyprlock.conf (generated) -> ~/.config/hypr/
│   ├── waybar/, fuzzel/, mako/, swayosd/ (generated) -> ~/.config/<app>/
│   ├── foot/foot.ini            -> ~/.config/foot/foot.ini
│   ├── fontconfig/fonts.conf    -> ~/.config/fontconfig/fonts.conf
│   ├── quickshell/              -> ~/.config/quickshell/panels (Wi-Fi, Bluetooth)
│   ├── bin/                     -> ~/.local/share/dotfiles/bin (dot-* scripts)
│   ├── uwsm/env                 -> ~/.config/uwsm/env
│   ├── greetd/                  copied to /etc by bootstrap.sh
│   ├── xdg-desktop-portal*/     file dialogs through yazi
│   └── applications/            WhatsApp and YouTube in Zen
│
└── vendor/omarchy-4.0.4/        unmodified copy of the Omarchy code the
                                 panels were ported from (MIT), for diffing
```

On Omarchy, `common/wallpapers` is also linked to
`~/.config/omarchy/backgrounds/black-metal-burzum`, where Omarchy looks for a
theme's extra wallpapers. On plain Hyprland it is linked to
`~/.local/share/dotfiles/wallpapers`, and foot's colors and btop's theme are
linked from `omarchy/theme/` (`~/.config/foot/colors.ini`,
`~/.config/btop/themes/current.theme`).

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

`ls` is `eza` (an alias from Omarchy's rc, or from `common/bash/rc`). This
file only changes directories, from bold ANSI blue (fainter than regular
files) to bold base0B, so they are the brightest entries in a listing. Every
other eza color comes from the terminal palette.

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
  readline (elsewhere, above the line that loads `common/bash/rc`, which does
  too).
- `common/bash/inputrc` becomes `~/.inputrc`. It includes `/etc/inputrc` (what
  readline reads when there is no `~/.inputrc`) and turns `colored-stats` on
  at startup.

### Bash without Omarchy — `common/bash/rc`

The parts of Omarchy's bash setup these dotfiles rely on, loaded only where
Omarchy isn't: `~/.local/bin` in `PATH`, `EDITOR=nvim`, man pages through
bat, history settings, bash-completion, Omarchy's aliases for the tools
installed here (`ls`/`lt` with eza, `ff`, `n`, `g`, `d`, `t`...), `cd`
through zoxide, the starship prompt, fzf's completion and key bindings, and
Omarchy's readline settings (`common/bash/readline`: Tab cycles through
completions, arrows search history).

### Prompt — `common/starship/starship.toml`

Omarchy's default starship prompt with one change: the working directory is
shown in full (`~/Projects/chip8-emulator--c/src`) instead of only the last
two folders. Inside a git repo, the repo's folder is bold. Colors are ANSI
names, so they follow the terminal palette.

### yazi — `common/yazi/theme.toml` (generated)

The file manager (SUPER + SHIFT + F on plain Hyprland). Greys from the
palette instead of yazi's blue, green and magenta; file colors as in
`LS_COLORS`; icons keep their shapes from yazi's preset but not its colors,
so an icon has its file's color, as in eza.

### Zen browser — `common/zen/` (generated)

Linked into the profile Zen opens (the folder named in
`~/.config/zen/profiles.ini`); if Zen was never started, `install.sh`
starts it headless for a moment to create one.

- `user.js`: loads `userChrome.css`, square corners, no gaps between the
  sidebar and the page, no acrylic, reduced motion, dark with the palette's
  grey as accent, a black background for pages that don't set one, and file
  dialogs through the desktop portal (yazi on plain Hyprland).
- `userChrome.css`: palette colors instead of Zen's workspace gradient and
  grain, square corners everywhere, palette notifications and search box.
  Zen's JavaScript sets the gradient on `#zen-browser-background` and
  `#zen-toolbar-background`, so it is overridden there. Variable names are
  from Zen 1.28b; a Zen update can rename them.

Zen reads both only at startup: quit it completely (all windows) after a
change.

### Wallpapers — `common/wallpapers/`

Five high-resolution photos (two mountains, two of Saturn, Antwerp Central
Station), converted to grayscale and downscaled to 4K from 4.6-8K originals.
Sources, licenses and the ImageMagick command are in `CREDITS.md`. On
Omarchy, cycle through them with `omarchy theme bg next`; on plain Hyprland
with SUPER + CTRL + SPACE. To add one, process it with the command in
`CREDITS.md` and drop it in this folder.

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

It also floats the yazi file picker (below).

This file replaces `~/.config/hypr/looknfeel.lua` entirely. Hardware-specific
files (`monitors.lua`, `input.lua`, `bindings.lua`...) are not managed here.

### File picker

Open and save dialogs can be yazi in a floating foot window, as on plain
Hyprland (the same files: `hyprland/xdg-desktop-portal/` and
`hyprland/xdg-desktop-portal-termfilechooser/`). The dotfiles don't install
programs on Omarchy, so this needs:

```sh
sudo pacman -S yazi
yay -S xdg-desktop-portal-termfilechooser
./install.sh
```

`install.sh` links the portal config only when both are installed: it sends
every file dialog to that backend, so without it no dialog would open. Apps
use it when they ask the desktop portal for a file (Zen does, through
`user.js`); others keep their own dialog.

## Hyprland layer

The whole desktop for systems without Omarchy, built on standard Hyprland
tools and styled from the palette: the same look and the same key bindings
as the Omarchy setup.

### Hyprland — `hyprland/hypr/`

`hyprland.lua` loads the modules in `dotfiles/`, written in the style of
Omarchy's defaults (`o.bind`, `o.window`):

- `looknfeel.lua`: the same look as on Omarchy (scrolling layout, no gaps,
  square, no animations, no blur or shadows, flat tabs); `colors.lua`
  (generated) has the border and tab colors.
- `windows.lua`: Omarchy's window rules for the apps installed here;
  opacity `1` focused, `0.97` unfocused, except browsers, video and image
  editors.
- `input.lua`: keyboard layout from `/etc/vconsole.conf`, Caps Lock as
  compose, both Shifts for Caps Lock, Omarchy's repeat rate, no click-finger
  on the touchpad.
- `envs.lua`, `autostart.lua`: Wayland environment; Waybar, Mako, hypridle,
  hyprsunset, swayosd, the panels, the polkit agent, the wallpaper,
  clipboard history and USB automount at login.
- `bindings.lua`: see below.

Two files stay on the machine, outside the repo, and are loaded when
present: `~/.config/hypr/monitors.lua` (written by nwg-displays, SUPER +
SHIFT + M) and `~/.config/hypr/machine.lua` (anything else specific to the
machine, e.g. GPU environment variables).

`hypridle.conf` locks after 5 minutes (as on Omarchy) and turns the screen
off 30 s later; `hyprlock.conf` (generated) shows the current wallpaper,
lightly blurred and darkened, the time and a square password field.

### Key bindings — `hypr/dotfiles/bindings.lua`

Omarchy's bindings (4.0.4), with its `omarchy-*` commands replaced by plain
tools or the `dot-*` scripts. SUPER + K lists them all, searchable. The main
ones:

| Keys | Action |
|------|--------|
| SUPER + SPACE | app launcher (Fuzzel) |
| SUPER + RETURN | terminal (foot); + ALT: tmux |
| SUPER + SHIFT + B / RETURN | Zen; + ALT: private window |
| SUPER + SHIFT + F | yazi |
| SUPER + SHIFT + N | Neovim |
| SUPER + ESCAPE | lock, suspend, log out, reboot, shut down |
| SUPER + CTRL + W / B | Wi-Fi / Bluetooth panel |
| SUPER + CTRL + A / D / T | audio mixer / displays / btop |
| SUPER + CTRL + V | clipboard history |
| SUPER + CTRL + L / I / N | lock / idle lock on-off / night light |
| SUPER + comma | dismiss a notification (+ SHIFT: all, + CTRL: silence) |
| PRINT | screenshot of a region (+ SHIFT: the screen), copied and saved |
| ALT + PRINT | start / stop screen recording |
| SUPER + CTRL + PRINT | copy the text in a region (OCR) |
| SUPER + C / V / X | copy / paste / cut, in terminals too |

Window, workspace, group and monitor bindings are Omarchy's unchanged.
Left out, because they depend on Omarchy or on apps not installed here: the
Omarchy, theme and toggle menus, the emoji picker, web apps other than
WhatsApp and YouTube, reminders, transcoding, sharing, the transparency and
gap toggles, monitor scaling, the laptop-display toggles, window pop-out
and width memory, workspace layout switching and "close all windows".

### Bar, launcher, notifications

- **Waybar** (`waybar/`, generated): workspaces on the left; date and time
  (the month's calendar in the tooltip), weather and night light in the
  center; Bluetooth, Wi-Fi, sound, screen and battery on the right. Black,
  26 px, monospace 12 px, square: the Omarchy bar with this theme. Clicking
  Wi-Fi or Bluetooth opens their panels, sound opens wiremix, the screen
  icon opens nwg-displays; SUPER + SHIFT + SPACE hides the bar.
- **Weather**: wttr.in, located by IP, or the place written in
  `~/.config/dotfiles/weather-location` (e.g. `Paris`).
- **Fuzzel** (`fuzzel/`, generated): the launcher and every picker; no
  icons, the selected row inverted.
- **Mako** (`mako/`, generated): notifications, top right; a
  do-not-disturb mode for SUPER + CTRL + comma.
- **swayosd** (`swayosd/`, generated): the volume and brightness pop-up.
- **foot** (`foot/foot.ini`): Omarchy's foot settings, colors from
  `omarchy/theme/foot.ini`.
- **Fonts** (`fontconfig/fonts.conf`): monospace is JetBrains Mono Nerd
  Font, sans-serif and serif Liberation, as on Omarchy.

### Wi-Fi and Bluetooth panels — `hyprland/quickshell/`

Omarchy's own panels (4.0.4, MIT), running beside Waybar: a small Quickshell
config, linked to `~/.config/quickshell/panels` and started with the
session. `dot-panel network|bluetooth` opens one over IPC (`quickshell -c
panels ipc call network toggle`); the Waybar icons and SUPER + CTRL + W / B
use it, and it starts the shell if it isn't running.

- `shell.qml` stands in for Omarchy's bar, with the parts the panels use:
  colors and font, one panel open at a time, Tab to switch panel. The panels
  anchor to an invisible, click-through strip over Waybar, so they open
  right under its right end.
- `network/`, `bluetooth/`, `Commons/`, `Ui/`: Omarchy's code, changed only
  where noted in the files. Colors come from `theme/` (a link to
  `omarchy/theme`: the palette's `shell.toml` and `colors.toml`).
- Omarchy's `Color` singleton is renamed `ShellColor`: since Qt 6.12,
  QtQuick has its own `Color` type, which wins over it and leaves every
  color undefined.
- The network panel has no QR-code, speed-test or DNS switch: they depend on
  other Omarchy plugins or on a script that changes the system's DNS as
  root.
- The `omarchy-*` scripts the panels run are ported as `hyprland/bin/dot-*`
  (`dot-network-status`, `dot-network-band`, `dot-bluetooth-power`,
  `dot-bluetooth-device`, `dot-audio-output-set-default`).

Quickshell comes from the AUR (`quickshell-git`, built against the
installed Qt): it uses Qt's private APIs and must be rebuilt after a Qt
update. Its pacman hook prints a warning when that's needed (`./check.sh`
checks it too); rebuild with `yay -S quickshell-git`.

### Scripts — `hyprland/bin/`

Linked to `~/.local/share/dotfiles/bin`, which `uwsm/env` puts in the
session's `PATH` (with `~/.local/bin`):

| Script | Does |
|--------|------|
| `dot-screenshot [region\|screen]` | screenshot to `~/Pictures/Screenshots` and the clipboard; the notification's Edit opens it in satty |
| `dot-screenrecord` | record the focused monitor to `~/Videos`, or stop |
| `dot-ocr` | copy the text in a region of the screen (tesseract) |
| `dot-clipboard` | pick from the clipboard history (cliphist) |
| `dot-menu-system` | lock, suspend, log out, reboot, shut down |
| `dot-keybindings` | the key bindings, searchable |
| `dot-wallpaper restore\|next` | the wallpaper (swaybg); remembered in `~/.local/state/dotfiles/` |
| `dot-toggle-idle`, `dot-toggle-nightlight`, `dot-toggle-silence` | idle lock, night light (4000 K), notifications |
| `dot-weather` | the bar's weather |
| `dot-panel` | open the Wi-Fi or Bluetooth panel |

### Login

greetd with tuigreet: a text prompt on the console in greys, with the time,
the last user remembered and the password shown as `*`; it starts Hyprland
through uwsm. `bootstrap.sh` copies `hyprland/greetd/` to `/etc` (the
greeter can't read `$HOME`): the greetd config, a drop-in that starts the
greeter after the boot messages on a clean console, and a sysctl file that
keeps kernel warnings (such as the firewall's `[UFW BLOCK]` lines) off the
console. They stay in the journal: `journalctl -k`.

### Session and desktop integration

- `uwsm/env`: `PATH` (the `dot-*` scripts and `~/.local/bin`), and Qt apps
  following the dark GTK theme.
- `xdg-desktop-portal/`, `xdg-desktop-portal-termfilechooser/`: open and
  save dialogs show yazi in a floating foot window instead of the GTK file
  chooser.
- `applications/`: WhatsApp and YouTube launchers that open in Zen.

## Checking

Run `./check.sh` after `git pull`, after changing the palette or a
template, and after a system or Omarchy update. It reports **ok**, **info**,
**WARN** (probably still works, have a look) and **FAIL** (not applied), and
exits with 1 on any FAIL.

Everywhere: the generated files are up to date, every common link is in
place, `~/.bashrc` loads the completion colors early enough.

On plain Hyprland: every link `install.sh` makes, every package in
`packages/`, the services, the programs of the session and the panels,
Quickshell against the installed Qt, the live Hyprland look, and the Zen
profile links.

On Omarchy it also reports:

- **FAIL** when something is not applied: a missing link, the live theme
  differing from the repo (Omarchy rewrote a shipped file), a Hyprland
  setting not in effect, a terminal no longer loading the theme, `o.window`
  (used by `looknfeel.lua`) gone, the completion-colors line in the wrong
  place in `~/.bashrc`.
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

## Uninstall

On Omarchy:

```sh
omarchy theme set "<another theme>"
rm ~/.config/omarchy/themes/black-metal-burzum \
   ~/.config/omarchy/backgrounds/black-metal-burzum \
   ~/.config/hypr/looknfeel.lua
```

On plain Hyprland, remove the links listed in `HYPRLAND_LINKS` at the top
of `install.sh` (each is `repo path:target under $HOME`), and the line that
loads `~/.config/bash/rc` from `~/.bashrc`. The packages, services,
firewall rules and `/etc/greetd` files set up by `bootstrap.sh` stay.

Everywhere:

```sh
rm ~/.config/nvim/plugin/{colorscheme,editor,render-markdown}.lua \
   ~/.config/nvim/nvim-pack-lock.json ~/.config/eza/theme.yml \
   ~/.config/bash/ls-colors.sh ~/.config/bash/rc ~/.inputrc \
   ~/.config/starship.toml ~/.config/yazi/theme.toml
```

plus `user.js` and `chrome/userChrome.css` in the Zen profile, if Zen is
installed. Then remove the `ls-colors.sh` line (and its comment) from
`~/.bashrc`, and restore anything you want from
`~/.local/state/dotfiles-backup/`. On Omarchy,
`omarchy refresh config hypr/looknfeel.lua` restores the default window look.
