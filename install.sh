#!/usr/bin/env bash
#
# Install these dotfiles on an Omarchy machine.
#
# Each entry in LINKS below is symlinked from this repo into $HOME, so editing
# a file here (or `git pull`) changes the live config. Anything that would be
# replaced is first moved to ~/.local/state/dotfiles-backup/<timestamp>/.
# Running the script again is safe: links that are already correct are skipped.
#
# Usage: ./install.sh [--no-apply]
#   --no-apply   skip switching the theme and reloading Hyprland

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME="black-metal-burzum"
BACKUP="$HOME/.local/state/dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

# repo path -> target path (relative to $HOME)
LINKS=(
  "omarchy/themes/$THEME:.config/omarchy/themes/$THEME"
  "hypr/looknfeel.lua:.config/hypr/looknfeel.lua"
  "nvim/plugin/colorscheme.lua:.config/nvim/plugin/colorscheme.lua"
  "eza/theme.yml:.config/eza/theme.yml"
  "bash/ls-colors.sh:.config/bash/ls-colors.sh"
  "starship/starship.toml:.config/starship.toml"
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

for entry in "${LINKS[@]}"; do
  link "${entry%%:*}" "${entry#*:}"
done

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

# Load LS_COLORS (colored tab completion) from ~/.bashrc. Only appends the
# line once; the rest of ~/.bashrc is left alone.
BASHRC_LINE='[[ -r ~/.config/bash/ls-colors.sh ]] && source ~/.config/bash/ls-colors.sh'
if ! grep -qxF "$BASHRC_LINE" "$HOME/.bashrc" 2>/dev/null; then
  printf '\n# dotfiles: file colors for tab completion\n%s\n' "$BASHRC_LINE" >>"$HOME/.bashrc"
  echo "set     ~/.bashrc sources ls-colors.sh"
else
  echo "ok      ~/.bashrc sources ls-colors.sh"
fi

# No idle screensaver (the screen still locks after the idle.lock timeout).
omarchy-toggle screensaver-off on
echo "ok      idle screensaver disabled"

[[ ${1:-} == "--no-apply" ]] && exit 0

# Render the theme into every themed app (terminals, bar, btop, borders...).
omarchy theme set "$THEME"

# Pick up looknfeel.lua and report any config errors.
if command -v hyprctl >/dev/null && [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then
  hyprctl reload >/dev/null
  errors="$(hyprctl configerrors)"
  if [[ -n $errors && $errors != "no errors" ]]; then
    echo "Hyprland config errors:"
    echo "$errors"
  fi
fi

echo "Done. Restart Neovim to load the colorscheme (first start installs base16-nvim)."
