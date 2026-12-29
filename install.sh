#!/usr/bin/env bash
#
# Install these dotfiles.
#
# The repo has layers:
#   common/     portable: Neovim, prompt, eza, bash, wallpapers
#   omarchy/    Omarchy only: theme, window look on top of Omarchy's defaults
#   hyprland/   Hyprland without Omarchy (Arch, CachyOS): the whole desktop
#
# common/ is always installed, plus omarchy/ on Omarchy or hyprland/ where
# Hyprland is installed without it. On a new machine, run bootstrap.sh
# instead: it installs the programs first, then runs this script.
#
# Every managed file is symlinked from the repo into $HOME, so editing a file
# here (or `git pull`) changes the live config. Anything that would be
# replaced is first moved to ~/.local/state/dotfiles-backup/<timestamp>/.
# Running the script again is safe: links that are already correct are skipped.
#
# Usage: ./install.sh [--no-apply]
#   --no-apply   skip switching the Omarchy theme and reloading Hyprland

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME="black-metal-burzum"
BACKUP="$HOME/.local/state/dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
APPLY=true
[[ ${1:-} == "--no-apply" ]] && APPLY=false

if [[ -d ${OMARCHY_PATH:-/usr/share/omarchy} ]] && command -v omarchy >/dev/null; then
  SYSTEM=omarchy
elif command -v Hyprland >/dev/null; then
  SYSTEM=hyprland
else
  SYSTEM=other
fi

# repo path -> target path (relative to $HOME)
COMMON_LINKS=(
  "common/nvim/plugin/colorscheme.lua:.config/nvim/plugin/colorscheme.lua"
  "common/nvim/plugin/editor.lua:.config/nvim/plugin/editor.lua"
  "common/nvim/plugin/render-markdown.lua:.config/nvim/plugin/render-markdown.lua"
  "common/nvim/nvim-pack-lock.json:.config/nvim/nvim-pack-lock.json"
  "common/eza/theme.yml:.config/eza/theme.yml"
  "common/bash/ls-colors.sh:.config/bash/ls-colors.sh"
  "common/bash/inputrc:.inputrc"
  "common/bash/rc:.config/bash/rc"
  "common/starship/starship.toml:.config/starship.toml"
  "common/yazi/theme.toml:.config/yazi/theme.toml"
)
HYPRLAND_LINKS=(
  "hyprland/hypr/hyprland.lua:.config/hypr/hyprland.lua"
  "hyprland/hypr/dotfiles:.config/hypr/dotfiles"
  "hyprland/hypr/hypridle.conf:.config/hypr/hypridle.conf"
  "hyprland/hypr/hyprlock.conf:.config/hypr/hyprlock.conf"
  "hyprland/waybar/config.jsonc:.config/waybar/config.jsonc"
  "hyprland/waybar/style.css:.config/waybar/style.css"
  "hyprland/fuzzel/fuzzel.ini:.config/fuzzel/fuzzel.ini"
  "hyprland/mako/config:.config/mako/config"
  "hyprland/swayosd/style.css:.config/swayosd/style.css"
  "hyprland/fontconfig/fonts.conf:.config/fontconfig/fonts.conf"
  "hyprland/foot/foot.ini:.config/foot/foot.ini"
  "omarchy/theme/foot.ini:.config/foot/colors.ini"
  "omarchy/theme/btop.theme:.config/btop/themes/current.theme"
  "hyprland/bin:.local/share/dotfiles/bin"
  "hyprland/quickshell:.config/quickshell/panels"
  "common/wallpapers:.local/share/dotfiles/wallpapers"
  "hyprland/uwsm/env:.config/uwsm/env"
  "hyprland/xdg-desktop-portal/hyprland-portals.conf:.config/xdg-desktop-portal/hyprland-portals.conf"
  "hyprland/xdg-desktop-portal-termfilechooser/config:.config/xdg-desktop-portal-termfilechooser/config"
  "hyprland/applications/WhatsApp.desktop:.local/share/applications/WhatsApp.desktop"
  "hyprland/applications/YouTube.desktop:.local/share/applications/YouTube.desktop"
)
OMARCHY_LINKS=(
  "omarchy/theme:.config/omarchy/themes/$THEME"
  "common/wallpapers:.config/omarchy/backgrounds/$THEME"
  "omarchy/hypr/looknfeel.lua:.config/hypr/looknfeel.lua"
)

link() {
  local src="$REPO/$1" dst="$HOME/$2"

  if [[ -L $dst && $(readlink "$dst") == "$src" ]]; then
    echo "ok      ~/$2"
    return
  fi

  if [[ -e $dst || -L $dst ]]; then
    mkdir -p "$BACKUP/$(dirname "$2")"
    mv "$dst" "$BACKUP/$2"
    echo "backup  ~/$2 -> $BACKUP/$2"
  fi

  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  echo "link    ~/$2"
}

echo "system: $SYSTEM"

# --- common ------------------------------------------------------------------

for entry in "${COMMON_LINKS[@]}"; do
  link "${entry%%:*}" "${entry#*:}"
done

# The Neovim config is the files in ~/.config/nvim/plugin/; an init.lua or
# init.vim (Omarchy ships LazyVim's) would load on top of them, so move it to
# the backup.
for f in init.lua init.vim; do
  if [[ -e $HOME/.config/nvim/$f || -L $HOME/.config/nvim/$f ]]; then
    mkdir -p "$BACKUP/.config/nvim"
    mv "$HOME/.config/nvim/$f" "$BACKUP/.config/nvim/$f"
    echo "backup  ~/.config/nvim/$f -> $BACKUP/.config/nvim/$f"
  fi
done

# Zen browser: user.js and chrome/userChrome.css belong in the profile, a
# folder with a random name listed in ~/.config/zen/profiles.ini. The one Zen
# opens is the [Install...] section's Default, else the profile marked
# Default=1. With no profile yet (Zen never opened), Zen is started headless
# for a moment to create it.
ZEN_INI="$HOME/.config/zen/profiles.ini"
zen_profile() {
  local path
  [[ -f $ZEN_INI ]] || return 1
  path="$(awk -F= '/^\[Install/ { i = 1; next } /^\[/ { i = 0 } i && $1 == "Default" { print $2; exit }' "$ZEN_INI")"
  [[ -n $path ]] || path="$(awk -F= '/^\[Profile/ { p = "" } $1 == "Path" { p = $2 } $1 == "Default" && $2 == "1" { print p; exit }' "$ZEN_INI")"
  [[ -n $path ]] && printf '%s\n' "$path"
}
if command -v zen-browser >/dev/null; then
  if ! zen_profile >/dev/null; then
    timeout 15 zen-browser --headless about:blank >/dev/null 2>&1 || true
  fi
  if profile="$(zen_profile)"; then
    link "common/zen/user.js" ".config/zen/$profile/user.js"
    link "common/zen/userChrome.css" ".config/zen/$profile/chrome/userChrome.css"
  else
    echo "skip    Zen theme: no Zen profile (open Zen once, then run install.sh again)"
  fi
fi

# Load LS_COLORS (colored tab completion) from ~/.bashrc. Readline reads
# LS_COLORS only once, when it starts, so the line must run before anything
# that starts readline. On Omarchy that is its rc, so the line goes right
# above `source "$OMARCHY_PATH/default/bash/rc"`; elsewhere it is appended.
# Any copy of the line in the wrong place is moved; the rest is left alone.
BASHRC="$HOME/.bashrc"
BASHRC_LINE='[[ -r ~/.config/bash/ls-colors.sh ]] && source ~/.config/bash/ls-colors.sh'
BASHRC_COMMENT='# dotfiles: file colors for tab completion (must come before the Omarchy rc)'
OMARCHY_RC_LINE='source "$OMARCHY_PATH/default/bash/rc"'
touch "$BASHRC"
if grep -qxF "$OMARCHY_RC_LINE" "$BASHRC"; then
  [[ $(grep -B1 -xF "$OMARCHY_RC_LINE" "$BASHRC" | head -1) == "$BASHRC_LINE" ]] && in_place=yes || in_place=no
else
  grep -qxF "$BASHRC_LINE" "$BASHRC" && in_place=yes || in_place=no
fi
if [[ $in_place == yes ]]; then
  echo "ok      ~/.bashrc loads ls-colors.sh"
else
  tmp="$(mktemp)"
  grep -vxF -e "$BASHRC_LINE" -e "$BASHRC_COMMENT" -e '# dotfiles: file colors for tab completion' "$BASHRC" |
    awk -v rc="$OMARCHY_RC_LINE" -v line="$BASHRC_LINE" -v comment="$BASHRC_COMMENT" '
      $0 == rc && !done { print comment; print line; done = 1 }
      { print }
      END { if (!done) { print ""; print comment; print line } }
    ' >"$tmp"
  cat "$tmp" >"$BASHRC" && rm "$tmp"
  echo "set     ~/.bashrc loads ls-colors.sh"
fi

# Without Omarchy, its bash setup (prompt, zoxide, aliases...) is missing:
# load common/bash/rc, after the ls-colors.sh line (rc starts readline).
if [[ $SYSTEM != omarchy ]]; then
  RC_LINE='[[ -r ~/.config/bash/rc ]] && source ~/.config/bash/rc'
  RC_COMMENT='# dotfiles: prompt, aliases, completion (must come after ls-colors.sh)'
  if grep -A2 -xF "$BASHRC_LINE" "$BASHRC" | grep -qxF "$RC_LINE"; then
    echo "ok      ~/.bashrc loads bash/rc"
  else
    tmp="$(mktemp)"
    grep -vxF -e "$RC_LINE" -e "$RC_COMMENT" "$BASHRC" >"$tmp" || true
    printf '%s\n' "$RC_COMMENT" "$RC_LINE" >>"$tmp"
    cat "$tmp" >"$BASHRC" && rm "$tmp"
    echo "set     ~/.bashrc loads bash/rc"
  fi
fi

# --- hyprland ----------------------------------------------------------------

if [[ $SYSTEM == hyprland ]]; then
  for entry in "${HYPRLAND_LINKS[@]}"; do
    link "${entry%%:*}" "${entry#*:}"
  done
  # btop reads its theme name from btop.conf, which it writes itself:
  # only that key is set (to the "current" theme linked above, as on Omarchy).
  BTOP_CONF="$HOME/.config/btop/btop.conf"
  if grep -qx 'color_theme = "current"' "$BTOP_CONF" 2>/dev/null; then
    echo "ok      btop theme"
  elif grep -q '^color_theme' "$BTOP_CONF" 2>/dev/null; then
    sed -i 's/^color_theme = .*/color_theme = "current"/' "$BTOP_CONF"
    echo "set     btop theme"
  else
    echo 'color_theme = "current"' >>"$BTOP_CONF"
    echo "set     btop theme"
  fi

  if $APPLY && command -v hyprctl >/dev/null && [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then
    hyprctl reload >/dev/null
  fi
  echo
  "$REPO/check.sh" || true
  echo
  echo "Open Neovim once to download its plugins; log out and back in to start the session with the new config."
  exit 0
fi

# --- omarchy -----------------------------------------------------------------

if [[ $SYSTEM != omarchy ]]; then
  echo "No Omarchy or Hyprland found: installed common/ only."
  exit 0
fi

for entry in "${OMARCHY_LINKS[@]}"; do
  link "${entry%%:*}" "${entry#*:}"
done

# yazi as the file picker, as on plain Hyprland (same portal config). Only
# when yazi and its portal backend are installed: the config sends every
# open/save dialog to that backend, so without it no dialog would open.
if pacman -Q xdg-desktop-portal-termfilechooser >/dev/null 2>&1 && command -v yazi >/dev/null; then
  portal_before="$(readlink "$HOME/.config/xdg-desktop-portal/hyprland-portals.conf" 2>/dev/null || true)"
  link hyprland/xdg-desktop-portal/hyprland-portals.conf .config/xdg-desktop-portal/hyprland-portals.conf
  link hyprland/xdg-desktop-portal-termfilechooser/config .config/xdg-desktop-portal-termfilechooser/config
  # The portal reads its config at start: restart it the first time.
  if [[ $portal_before != "$REPO/hyprland/xdg-desktop-portal/hyprland-portals.conf" ]]; then
    systemctl --user try-restart xdg-desktop-portal.service 2>/dev/null || true
  fi
else
  echo "skip    yazi file picker: install yazi and xdg-desktop-portal-termfilechooser (AUR), then run install.sh again"
fi

# Bar clock: "Mon Dec 28 18:31". shell.json also holds machine-specific bar
# widgets, so it isn't symlinked; only the clock format is patched in place.
SHELL_JSON="$HOME/.config/omarchy/shell.json"
CLOCK_FORMAT="ddd MMM d HH:mm"
if [[ -f $SHELL_JSON ]] && command -v jq >/dev/null; then
  current="$(jq -r '[.bar.layout[][]? | select(.id == "omarchy.clock") | .format][0] // empty' "$SHELL_JSON")"
  if [[ $current != "$CLOCK_FORMAT" ]]; then
    tmp="$(mktemp)"
    jq --arg f "$CLOCK_FORMAT" '(.bar.layout[][]? | select(.id == "omarchy.clock")).format = $f' "$SHELL_JSON" >"$tmp"
    cat "$tmp" >"$SHELL_JSON" && rm "$tmp"
    echo "set     bar clock format to \"$CLOCK_FORMAT\""
  else
    echo "ok      bar clock format"
  fi
fi

# No idle screensaver (the screen still locks after the idle.lock timeout).
omarchy-toggle screensaver-off on
echo "ok      idle screensaver disabled"

if $APPLY; then
  # Applying a theme picks a wallpaper; keep the current one if it's ours.
  background="$(basename "$(readlink "$HOME/.local/state/omarchy/current/background" 2>/dev/null || true)")"

  # Copy the theme into place. Omarchy uses the finished files shipped in
  # omarchy/theme/ as-is and only generates files for apps they don't cover.
  omarchy theme set "$THEME"

  if [[ -n $background && -f $HOME/.config/omarchy/backgrounds/$THEME/$background ]]; then
    omarchy theme bg set "$HOME/.config/omarchy/backgrounds/$THEME/$background" >/dev/null 2>&1 || true
  fi

  if command -v hyprctl >/dev/null && [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then
    hyprctl reload >/dev/null
  fi
fi

echo
"$REPO/check.sh" || true
echo
echo "Open Neovim once to download its plugins; open a new terminal for the prompt and completion colors."
