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
#   --no-apply   only create the links; don't switch theme or reload Hyprland

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME="black-metal-marduk"
BACKUP="$HOME/.local/state/dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

# repo path -> target path (relative to $HOME)
LINKS=(
  "omarchy/themes/$THEME:.config/omarchy/themes/$THEME"
  "hypr/looknfeel.lua:.config/hypr/looknfeel.lua"
  "nvim/plugin/colorscheme.lua:.config/nvim/plugin/colorscheme.lua"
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
