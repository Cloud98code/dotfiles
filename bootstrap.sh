#!/usr/bin/env bash
#
# Set up a fresh Arch-based system: install every program in packages/,
# configure the system, then run install.sh for the dotfiles.
#
# Steps:
#   1. packages/{base,desktop,cli,dev,apps}.txt with pacman (also upgrades
#      the system: Arch doesn't support partial upgrades)
#   2. yay, if missing, then packages/aur.txt
#   3. services, docker group, firewall, mDNS host names, login screen
#   4. dark mode and icon theme for GTK/Qt apps
#   5. Zen as the default browser, user folders
#   6. Claude Code (official installer, updates itself)
#   7. ./install.sh
#
# On Omarchy, which sets up the desktop and the system itself, only the
# programs it doesn't ship are added: desktop.txt and the lines marked
# "[not on Omarchy]" are skipped, and so are steps 3 and 4. System updates
# go through `omarchy update` there (it also runs Omarchy's migrations), so
# the script stops if any are pending instead of upgrading.
#
# Running it again is safe: installed packages are skipped and every setting
# is only changed when it differs.
#
# Usage: ./bootstrap.sh

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ $EUID -eq 0 ]]; then
  echo "Run as your user, not root: sudo is used where needed." >&2
  exit 1
fi
if ! command -v pacman >/dev/null; then
  echo "pacman not found: this script is for Arch-based systems." >&2
  exit 1
fi
if [[ -d ${OMARCHY_PATH:-/usr/share/omarchy} ]] && command -v omarchy >/dev/null; then
  SYSTEM=omarchy
else
  SYSTEM=hyprland
fi
echo "system: $SYSTEM"

# Package names from a list: drop comments and blank lines, and on Omarchy
# the lines marked [not on Omarchy].
packages() {
  if [[ $SYSTEM == omarchy ]]; then
    grep -vF '[not on Omarchy]' "$REPO/packages/$1.txt" | sed 's/#.*//' | xargs
  else
    sed 's/#.*//' "$REPO/packages/$1.txt" | xargs
  fi
}

step() { printf '\n== %s\n' "$*"; }

# Copy a repo file to a system path. System files are read by root or other
# users (greetd's greeter can't read $HOME), so they're copied, not linked.
system_file() {
  local src="$REPO/$1" dst="$2"
  if cmp -s "$src" "$dst"; then
    echo "ok      $dst"
  else
    sudo install -Dm644 "$src" "$dst"
    echo "set     $dst"
  fi
}

# --- 1. packages -------------------------------------------------------------

step "packages"
if [[ $SYSTEM == omarchy ]]; then
  if updates="$(checkupdates 2>/dev/null)" && [[ -n $updates ]]; then
    echo "$(wc -l <<<"$updates") system updates pending: run \`omarchy update\` first, then this script again." >&2
    exit 1
  fi
  # shellcheck disable=SC2046  # word splitting is the point
  sudo pacman -S --needed $(packages base) $(packages cli) $(packages dev) $(packages apps)
else
  # shellcheck disable=SC2046
  sudo pacman -Syu --needed $(packages base) $(packages desktop) $(packages cli) \
    $(packages dev) $(packages apps)
fi

# --- 2. AUR ------------------------------------------------------------------

step "AUR"
# Don't build a -debug package next to every AUR package.
MAKEPKG_CONF="$HOME/.config/pacman/makepkg.conf"
if grep -qxF 'OPTIONS+=(!debug)' "$MAKEPKG_CONF" 2>/dev/null; then
  echo "ok      makepkg: no debug packages"
else
  mkdir -p "$(dirname "$MAKEPKG_CONF")"
  echo 'OPTIONS+=(!debug)' >>"$MAKEPKG_CONF"
  echo "set     makepkg: no debug packages ($MAKEPKG_CONF)"
fi
if ! command -v yay >/dev/null; then
  tmp="$(mktemp -d)"
  git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
  (cd "$tmp/yay-bin" && makepkg -si --noconfirm)
  rm -rf "$tmp"
fi
# shellcheck disable=SC2046
yay -S --needed $(packages aur)

# Steps 3 and 4: Omarchy does its own.
if [[ $SYSTEM == hyprland ]]; then

  # --- 3. system ---------------------------------------------------------------

  step "services"
  # Only enabled, not started: they start at the reboot that ends the setup.
  # Starting them now can fail (step 1 may have installed a new kernel, so the
  # running one has no modules left on disk) or drop the network
  # (NetworkManager next to another network service).
  services=(NetworkManager bluetooth cups docker avahi-daemon power-profiles-daemon ufw)
  grep -q GenuineIntel /proc/cpuinfo && services+=(thermald)
  for s in "${services[@]}"; do
    if systemctl is-enabled --quiet "$s" 2>/dev/null; then
      echo "ok      $s"
    else
      sudo systemctl enable --quiet "$s"
      echo "enable  $s"
    fi
  done
  for s in systemd-networkd iwd; do
    if systemctl is-enabled --quiet "$s" 2>/dev/null; then
      echo "WARN    $s is enabled and will fight NetworkManager: disable it, then reboot"
    fi
  done

  if id -nG "$USER" | grep -qw docker; then
    echo "ok      $USER in docker group"
  else
    sudo usermod -aG docker "$USER"
    echo "set     $USER in docker group (log out and in to apply)"
  fi

  step "firewall"
  # Same rules as Omarchy: nothing in except LocalSend and DNS from docker
  # containers to the host; ufw-docker stops docker from bypassing ufw. Only
  # ufw's config is written (an active ufw reloads on every change, so rules
  # already there are skipped); the firewall comes up at the next boot.
  grep -qx 'DEFAULT_INPUT_POLICY="DROP"' /etc/default/ufw || sudo ufw default deny incoming >/dev/null
  grep -qx 'DEFAULT_OUTPUT_POLICY="ACCEPT"' /etc/default/ufw || sudo ufw default allow outgoing >/dev/null
  # Written the way `ufw show added` prints them, so they can be compared.
  ufw_rules=(
    "allow 53317/udp"
    "allow 53317/tcp"
    "allow from 172.16.0.0/12 to 172.17.0.1 port 53 proto udp comment allow-docker-dns"
    "allow from 192.168.0.0/16 to 172.17.0.1 port 53 proto udp comment allow-docker-dns"
  )
  added="$(sudo ufw show added | tr -d "'")"
  for rule in "${ufw_rules[@]}"; do
    # shellcheck disable=SC2086  # the rule is split into ufw's arguments
    grep -qxF "ufw $rule" <<<"$added" || sudo ufw $rule >/dev/null
  done
  sudo sed -i 's/^ENABLED=.*/ENABLED=yes/' /etc/ufw/ufw.conf
  # ufw-docker refuses to run unless ufw is active. As Omarchy's installer
  # does, run a copy whose PATH finds a stand-in ufw that reports "active";
  # ufw-docker only edits /etc/ufw/after.rules (when its block is missing).
  shim="$(mktemp -d)"
  printf '%s\n' '#!/bin/bash' \
    'if [[ ${1:-} == status ]]; then echo "Status: active"; exit 0; fi' \
    'exec /usr/bin/ufw "$@"' >"$shim/ufw"
  sed "0,/^PATH=/s#^PATH=.*#PATH=\"$shim:/usr/bin:/usr/sbin\"#" "$(command -v ufw-docker)" >"$shim/ufw-docker"
  chmod 755 "$shim/ufw" "$shim/ufw-docker"
  sudo "$shim/ufw-docker" install >/dev/null
  rm -rf "$shim"
  echo "ok      ufw: deny incoming, allow LocalSend and docker DNS, ufw-docker rules"

  # Resolve .local names (printers, other machines) through avahi.
  if grep -q '^hosts:.*mdns_minimal' /etc/nsswitch.conf; then
    echo "ok      mDNS host names"
  else
    sudo sed -i '/^hosts:/ s/\(resolve\|dns\)/mdns_minimal [NOTFOUND=return] \1/' /etc/nsswitch.conf
    echo "set     mDNS host names in /etc/nsswitch.conf"
  fi

  step "login screen"
  # greetd + tuigreet.
  system_file hyprland/greetd/config.toml /etc/greetd/config.toml
  system_file hyprland/greetd/greetd.service.conf /etc/systemd/system/greetd.service.d/tty.conf
  sudo systemctl daemon-reload
  system_file hyprland/greetd/quiet-console.conf /etc/sysctl.d/20-quiet-console.conf
  # Unlock the GNOME keyring with the login password.
  if grep -q pam_gnome_keyring /etc/pam.d/greetd; then
    echo "ok      keyring unlocked at login"
  else
    printf '%s\n' 'auth       optional     pam_gnome_keyring.so' \
      'session    optional     pam_gnome_keyring.so auto_start' | sudo tee -a /etc/pam.d/greetd >/dev/null
    echo "set     keyring unlocked at login (/etc/pam.d/greetd)"
  fi
  dm="$(readlink /etc/systemd/system/display-manager.service 2>/dev/null || true)"
  if [[ $dm == */greetd.service ]]; then
    echo "ok      greetd"
  elif [[ -n $dm ]]; then
    echo "WARN    another login manager is enabled ($(basename "$dm")): disable it, then: sudo systemctl enable greetd"
  else
    sudo systemctl enable --quiet greetd
    echo "enable  greetd"
  fi

  # --- 4. look ---------------------------------------------------------------

  step "dark mode, icons"
  # gsettings needs a session bus; outside a graphical session, start one.
  gset() {
    if [[ -n ${DBUS_SESSION_BUS_ADDRESS:-} ]]; then
      gsettings set "$@"
    else
      dbus-run-session -- gsettings set "$@"
    fi
  }
  gset org.gnome.desktop.interface color-scheme prefer-dark
  gset org.gnome.desktop.interface gtk-theme Adwaita-dark
  gset org.gnome.desktop.interface icon-theme "$(cat "$REPO/omarchy/theme/icons.theme")"
  echo "ok      dark GTK theme, $(cat "$REPO/omarchy/theme/icons.theme") icons (Qt follows GTK: hyprland/uwsm/env)"
fi

# --- 5. defaults -------------------------------------------------------------

step "default browser, user folders"
xdg-mime default zen.desktop x-scheme-handler/http x-scheme-handler/https text/html
echo "ok      Zen is the default browser"

xdg-user-dirs-update
echo "ok      ~/Downloads, ~/Pictures..."

# --- 6. Claude Code ----------------------------------------------------------

step "Claude Code"
if command -v claude >/dev/null; then
  echo "ok      claude (updates itself)"
else
  curl -fsSL https://claude.ai/install.sh | bash
fi

# --- 7. dotfiles -------------------------------------------------------------

step "dotfiles"
"$REPO/install.sh"

echo
echo "Reboot to start Hyprland from the login screen."
