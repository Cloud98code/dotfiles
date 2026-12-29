#!/usr/bin/env bash
#
# Verify that the dotfiles are installed and still work as intended.
#
# Run it after `git pull`, after editing palette.toml or a template, and above
# all after an Omarchy update: it reports the places where this repo relies
# on Omarchy behaviour that an update could change.
#
#   ok    as expected
#   info  worth knowing, nothing to fix
#   WARN  probably still works, but have a look
#   FAIL  broken: something is not applied
#
# Exit status is 1 if anything FAILs.
#
# Usage: ./check.sh [--record]
#   --record   after reviewing the output on a new Omarchy version, store
#              that version in omarchy/tested-version

set -uo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME="black-metal-burzum"
OMARCHY_PATH="${OMARCHY_PATH:-/usr/share/omarchy}"
LIVE="$HOME/.local/state/omarchy/current/theme"
FAILS=0

ok() { printf 'ok    %s\n' "$*"; }
info() { printf 'info  %s\n' "$*"; }
warn() { printf 'WARN  %s\n' "$*"; }
fail() { printf 'FAIL  %s\n' "$*"; FAILS=$((FAILS + 1)); }

check_link() {
  local src="$REPO/$1" dst="$HOME/$2"
  if [[ -L $dst && $(readlink "$dst") == "$src" ]]; then
    ok "~/$2 -> $1"
  else
    fail "~/$2 is not linked to $1 (run ./install.sh)"
  fi
}

# Live Hyprland options: opt prints one, expect compares it.
opt() { hyprctl getoption "$1" -j 2>/dev/null | jq -r 'del(.option, .set) | to_entries[0].value | tostring'; }
expect() {
  local value
  value="$(opt "$1")"
  # Compare numerically when both are numbers (Hyprland prints 0.500000).
  if [[ $value == "$2" ]] || awk -v a="$value" -v b="$2" 'BEGIN { exit !(a ~ /^[0-9.]+$/ && b ~ /^[0-9.]+$/ && a + 0 == b + 0) }'; then
    ok "$1 = $2"
  else
    fail "$1 is \"$value\", expected \"$2\""
  fi
}

# The look both Hyprland layers set (omarchy/hypr/looknfeel.lua,
# hyprland/hypr/dotfiles/looknfeel.lua).
check_hyprland_live() {
  if ! command -v hyprctl >/dev/null || [[ -z ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then
    info "not inside Hyprland: skipping live option checks"
    return
  fi
  local errors
  errors="$(hyprctl configerrors 2>/dev/null)"
  if [[ -z ${errors//[[:space:]]/} || $errors == "no errors" ]]; then ok "no Hyprland config errors"; else fail "Hyprland config errors: $errors"; fi
  expect decoration:rounding 0
  expect animations:enabled false
  expect decoration:blur:enabled false
  expect general:gaps_in "0 0 0 0"
  expect general:gaps_out "0 0 0 0"
  expect scrolling:column_width 0.5
}

# --- common ------------------------------------------------------------------

echo "== repo"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
if "$REPO/generate.sh" "$tmp" 2>"$tmp/err"; then
  stale=""
  while IFS= read -r -d '' f; do
    rel="${f#"$tmp"/}"
    cmp -s "$f" "$REPO/$rel" || stale+=" $rel"
  done < <(find "$tmp" -type f ! -name err -print0)
  if [[ -z $stale ]]; then
    ok "generated files match palette.toml and templates/"
  else
    fail "out of date (run ./generate.sh):$stale"
  fi
else
  fail "generate.sh failed: $(cat "$tmp/err")"
fi

echo "== common"
# The same list install.sh links (COMMON_LINKS), read from it.
while IFS= read -r entry; do
  check_link "${entry%%:*}" "${entry#*:}"
done < <(sed -n '/^COMMON_LINKS=(/,/^)/{s/^ *"\(.*\)"$/\1/p}' "$REPO/install.sh")
for f in init.lua init.vim; do
  [[ -e $HOME/.config/nvim/$f ]] && fail "~/.config/nvim/$f exists and loads on top of the plugin/ files (run ./install.sh)"
done

BASHRC_LINE='[[ -r ~/.config/bash/ls-colors.sh ]] && source ~/.config/bash/ls-colors.sh'
OMARCHY_RC_LINE='source "$OMARCHY_PATH/default/bash/rc"'
if ! grep -qxF "$BASHRC_LINE" "$HOME/.bashrc" 2>/dev/null; then
  fail "~/.bashrc does not load ls-colors.sh (run ./install.sh)"
elif grep -qxF "$OMARCHY_RC_LINE" "$HOME/.bashrc" &&
  [[ $(grep -B1 -xF "$OMARCHY_RC_LINE" "$HOME/.bashrc" | head -1) != "$BASHRC_LINE" ]]; then
  fail "~/.bashrc loads ls-colors.sh after the Omarchy rc: completion colors won't apply (run ./install.sh)"
else
  ok "~/.bashrc loads ls-colors.sh early enough for readline"
fi

# --- hyprland ----------------------------------------------------------------

if [[ ! -d $OMARCHY_PATH ]] && command -v Hyprland >/dev/null; then
  echo "== hyprland: links"
  # The same list install.sh links (HYPRLAND_LINKS), read from it.
  while IFS= read -r entry; do
    check_link "${entry%%:*}" "${entry#*:}"
  done < <(sed -n '/^HYPRLAND_LINKS=(/,/^)/{s/^ *"\(.*\)"$/\1/p}' "$REPO/install.sh")
  RC_LINE='[[ -r ~/.config/bash/rc ]] && source ~/.config/bash/rc'
  if grep -A2 -xF "$BASHRC_LINE" "$HOME/.bashrc" 2>/dev/null | grep -qxF "$RC_LINE"; then
    ok "~/.bashrc loads bash/rc after ls-colors.sh"
  else
    fail "~/.bashrc does not load bash/rc after ls-colors.sh (run ./install.sh)"
  fi

  echo "== hyprland: packages"
  missing=""
  for list in "$REPO"/packages/*.txt; do
    for pkg in $(sed 's/#.*//' "$list"); do
      pacman -Q "$pkg" >/dev/null 2>&1 || missing+=" $pkg"
    done
  done
  if [[ -z $missing ]]; then ok "every package in packages/ is installed"; else warn "not installed (run ./bootstrap.sh):$missing"; fi

  # Quickshell uses Qt's private APIs; a Qt update needs a rebuild.
  if command -v quickshell >/dev/null; then
    compat="$(quickshell --private-check-compat 2>&1)"
    if [[ -z $compat ]]; then ok "Quickshell matches the installed Qt"; else fail "Quickshell needs a rebuild after a Qt update: yay -S quickshell-git"; fi
  fi

  echo "== hyprland: services"
  services=(NetworkManager bluetooth cups docker avahi-daemon power-profiles-daemon ufw greetd)
  grep -q GenuineIntel /proc/cpuinfo && services+=(thermald)
  for service in "${services[@]}"; do
    if systemctl is-enabled --quiet "$service" 2>/dev/null; then ok "$service enabled"; else fail "$service not enabled (run ./bootstrap.sh)"; fi
  done

  echo "== hyprland: session"
  if [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then
    for program in waybar mako hypridle hyprsunset swayosd-server swaybg; do
      if pgrep -x "$program" >/dev/null; then ok "$program running"; else warn "$program not running (started by hyprland/hypr/dotfiles/autostart.lua)"; fi
    done
    targets="$(quickshell -c panels ipc show 2>/dev/null)"
    if [[ $targets == *"target network"* && $targets == *"target bluetooth"* ]]; then
      ok "Wi-Fi and Bluetooth panels running"
    else
      warn "Wi-Fi and Bluetooth panels not running (quickshell -c panels; dot-panel starts them too)"
    fi
  fi
  check_hyprland_live

  if command -v zen-browser >/dev/null; then
    echo "== hyprland: zen"
    profile="$(awk -F= '/^\[Install/ { i = 1; next } /^\[/ { i = 0 } i && $1 == "Default" { print $2; exit }' "$HOME/.config/zen/profiles.ini" 2>/dev/null)"
    if [[ -n $profile ]]; then
      check_link common/zen/user.js ".config/zen/$profile/user.js"
      check_link common/zen/userChrome.css ".config/zen/$profile/chrome/userChrome.css"
    else
      warn "no Zen profile yet: open Zen once, then run ./install.sh"
    fi
  fi

  exit $((FAILS > 0))
fi

# --- omarchy -----------------------------------------------------------------

if [[ ! -d $OMARCHY_PATH ]] || ! command -v omarchy >/dev/null; then
  echo "== omarchy"
  info "Omarchy not installed: skipping the Omarchy checks"
  exit $((FAILS > 0))
fi

echo "== omarchy: version"
version="$(omarchy version 2>/dev/null | head -1)"
tested="$(cat "$REPO/omarchy/tested-version" 2>/dev/null || true)"
if [[ ${1:-} == "--record" ]]; then
  echo "$version" >"$REPO/omarchy/tested-version"
  ok "recorded Omarchy $version as tested"
elif [[ $version == "$tested" ]]; then
  ok "Omarchy $version (the version this repo was last verified on)"
else
  warn "Omarchy is $version, last verified on ${tested:-unknown}: review this output, then run ./check.sh --record"
fi

echo "== omarchy: links"
check_link omarchy/theme ".config/omarchy/themes/$THEME"
check_link common/wallpapers ".config/omarchy/backgrounds/$THEME"
check_link omarchy/hypr/looknfeel.lua .config/hypr/looknfeel.lua

if pacman -Q xdg-desktop-portal-termfilechooser >/dev/null 2>&1 && command -v yazi >/dev/null; then
  check_link hyprland/xdg-desktop-portal/hyprland-portals.conf .config/xdg-desktop-portal/hyprland-portals.conf
  check_link hyprland/xdg-desktop-portal-termfilechooser/config .config/xdg-desktop-portal-termfilechooser/config
else
  info "yazi file picker not set up (needs yazi and xdg-desktop-portal-termfilechooser)"
fi

echo "== omarchy: theme"
current="$(omarchy theme current 2>/dev/null)"
if [[ $current == "Black Metal Burzum" ]]; then
  ok "active theme: $current"
else
  fail "active theme is \"$current\" (run: omarchy theme set $THEME)"
fi

# Omarchy must use the shipped files unchanged. If an update starts
# rewriting them, the live copy differs from the repo.
mismatched=0
for f in "$REPO"/omarchy/theme/*; do
  name="$(basename "$f")"
  [[ $name == preview.png || $name == tested-version ]] && continue
  if [[ ! -e $LIVE/$name ]]; then
    fail "theme file $name is not in the live theme (run: omarchy theme set $THEME)"
    mismatched=1
  elif ! cmp -s "$f" "$LIVE/$name"; then
    fail "live $name differs from the repo: Omarchy rewrote it, or the theme needs re-applying"
    mismatched=1
  fi
done
(( mismatched )) || ok "live theme files match the repo"

# Apps Omarchy themes from its own templates because we ship no file for them.
# A new name here means a newly themed app; ship a template for it if you use it.
uncovered=""
for tpl in "$OMARCHY_PATH"/default/themed/*.tpl; do
  name="$(basename "$tpl" .tpl)"
  [[ -e $REPO/omarchy/theme/$name ]] || uncovered+=" $name"
done
known=" claude.json helix.toml hermes.yaml hyprland-preview-share-picker.css keyboard.rgb neovim.lua obsidian.css pi.json t3code.json vscode-theme.json"
new=""
for name in $uncovered; do [[ $known == *" $name"* ]] || new+=" $name"; done
if [[ -n $new ]]; then
  warn "Omarchy now themes more apps from its own templates:$new"
else
  info "left to Omarchy's templates (apps not used here):$uncovered"
fi

# shell.toml is shipped whole, so new settings Omarchy adds are not in it.
toml_keys() {
  awk '/^\[[^]]+\]/ { s = $0; gsub(/[][]/, "", s); next }
       /^[A-Za-z0-9_-]+[[:space:]]*=/ { k = $1; sub(/=.*/, "", k); print s "." k }' "$1" | sort -u
}
if [[ -f $OMARCHY_PATH/default/themed/shell.toml.tpl ]]; then
  added="$(comm -23 <(toml_keys "$OMARCHY_PATH/default/themed/shell.toml.tpl") <(toml_keys "$REPO/templates/omarchy/theme/shell.toml.tpl") | tr '\n' ' ')"
  removed="$(comm -13 <(toml_keys "$OMARCHY_PATH/default/themed/shell.toml.tpl") <(toml_keys "$REPO/templates/omarchy/theme/shell.toml.tpl") | tr '\n' ' ')"
  [[ -z $added && -z $removed ]] && ok "shell.toml has the same settings as Omarchy's template"
  [[ -n $added ]] && warn "Omarchy's shell.toml has new settings missing from ours: $added"
  [[ -n $removed ]] && warn "settings in our shell.toml that Omarchy no longer has: $removed"
else
  warn "Omarchy's shell.toml template is gone: the shell config format may have changed"
fi

echo "== omarchy: terminals load the theme"
check_include() {
  local file="$1" pattern="$2" name="$3"
  [[ -f $file ]] || return 0
  if grep -qE "$pattern" "$file"; then
    ok "$name includes the theme colors"
  else
    fail "$name no longer includes ~/.local/state/omarchy/current/theme (colors won't apply)"
  fi
}
check_include "$HOME/.config/foot/foot.ini" 'include=.*omarchy/current/theme/foot\.ini' foot
check_include "$HOME/.config/alacritty/alacritty.toml" 'omarchy/current/theme/alacritty\.toml' alacritty
check_include "$HOME/.config/kitty/kitty.conf" 'include .*omarchy/current/theme/kitty\.conf' kitty
check_include "$HOME/.config/ghostty/config" 'omarchy/current/theme/ghostty\.conf' ghostty

echo "== omarchy: hyprland"
check_hyprland_live

# looknfeel.lua overrides Omarchy's opacity rule through Omarchy's helper
# and tag; if either disappears, that override silently stops mattering.
if grep -qE 'function o\.window|o\.window *=' "$OMARCHY_PATH"/default/hypr/*.lua 2>/dev/null; then
  ok "Omarchy still provides o.window (used by looknfeel.lua)"
else
  fail "Omarchy no longer defines o.window: update the opacity rule in omarchy/hypr/looknfeel.lua"
fi
if grep -q 'default-opacity' "$OMARCHY_PATH/default/hypr/windows.lua" 2>/dev/null; then
  ok "Omarchy still uses the default-opacity tag (overridden in looknfeel.lua)"
else
  warn "Omarchy's default-opacity tag is gone: check window opacity and looknfeel.lua"
fi

echo "== omarchy: shell and bash"
if [[ $(jq -r '[.bar.layout[][]? | select(.id == "omarchy.clock") | .format][0] // empty' "$HOME/.config/omarchy/shell.json" 2>/dev/null) == "ddd MMM d HH:mm" ]]; then
  ok "bar clock format"
else
  fail "bar clock format not set (run ./install.sh)"
fi
if omarchy-toggle-enabled screensaver-off 2>/dev/null; then
  ok "idle screensaver disabled"
else
  fail "idle screensaver is enabled (run ./install.sh)"
fi
if grep -qxF "$OMARCHY_RC_LINE" "$HOME/.bashrc" 2>/dev/null; then
  ok "~/.bashrc still sources the Omarchy rc the way install.sh expects"
else
  warn "~/.bashrc no longer has Omarchy's rc line: check where ls-colors.sh is loaded"
fi

exit $((FAILS > 0))
