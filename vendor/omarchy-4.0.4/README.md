# Omarchy 4.0.4 — unmodified reference copy

Copied from `/usr/share/omarchy` (package `omarchy 4.0.4-1`,
https://github.com/basecamp/omarchy, MIT, see `LICENSE`) before updating
Omarchy, as the source for porting its Wi-Fi and Bluetooth panels to the
plain-Hyprland layer. Nothing here is installed or loaded; don't edit it, so
the port can always be diffed against the original.

- `shell/`: the shell entry point (`shell.qml`), the shared UI code
  (`Commons/`, `Ui/`), `services/`, the bar host (`plugins/bar/`) and the
  panels `network`, `bluetooth`, `clock`, `monitor`. On 4.0.4 they run on
  Arch's `quickshell 0.3.1`.
- `bin/`: the `omarchy-*` scripts those four panels call, directly or through
  another script (`omarchy-dns`'s helpers and the presentation terminal's
  `omarchy-restart-gum`/`show-*` are not included).
