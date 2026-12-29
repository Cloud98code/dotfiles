#!/usr/bin/env bash
#
# Set up a fresh Arch-based system (Arch, CachyOS...) with Hyprland: install
# every program in packages/, configure the system, then run install.sh for
# the dotfiles. Omarchy installs its own programs, so it's refused there.
#
# Steps:
#   1. packages/{base,desktop,cli,dev,apps}.txt with pacman (also upgrades
#      the system: Arch doesn't support partial upgrades)
#   2. yay, if missing, then packages/aur.txt
#   3. services, docker group, firewall, login screen, mDNS host names
#   4. dark mode and icon theme for GTK/Qt apps, Zen as the default browser
#   5. Claude Code (official installer, updates itself)
#   6. ./install.sh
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
  echo "Omarchy detected: it installs its own programs. Run ./install.sh instead." >&2
  exit 1
fi

# Package names from a list: drop comments and blank lines.
packages() { sed 's/#.*//' "$REPO/packages/$1.txt" | xargs; }

step() { printf '\n== %s\n' "$*"; }

# --- 1. packages -------------------------------------------------------------

step "packages"
# shellcheck disable=SC2046  # word splitting is the point
sudo pacman -Syu --needed $(packages base) $(packages desktop) $(packages cli) \
  $(packages dev) $(packages apps)

# --- 2. AUR ------------------------------------------------------------------

step "AUR"
if ! command -v yay >/dev/null; then
  tmp="$(mktemp -d)"
  git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
  (cd "$tmp/yay-bin" && makepkg -si --noconfirm)
  rm -rf "$tmp"
fi
# shellcheck disable=SC2046
yay -S --needed $(packages aur)

# --- 3. system ---------------------------------------------------------------

step "services"
services=(NetworkManager bluetooth cups docker avahi-daemon power-profiles-daemon)
grep -q GenuineIntel /proc/cpuinfo && services+=(thermald)
for s in "${services[@]}"; do
  if systemctl is-enabled --quiet "$s" 2>/dev/null; then
    echo "ok      $s"
  else
    # NetworkManager is only enabled, not started: starting it next to
    # another network service would drop the connection mid-install.
    if [[ $s == NetworkManager ]]; then
      sudo systemctl enable "$s"
    else
      sudo systemctl enable --now "$s"
    fi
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
# containers to the host; ufw-docker stops docker from bypassing ufw.
sudo ufw default deny incoming >/dev/null
sudo ufw default allow outgoing >/dev/null
sudo ufw allow 53317/udp >/dev/null
sudo ufw allow 53317/tcp >/dev/null
sudo ufw allow in proto udp from 172.16.0.0/12 to 172.17.0.1 port 53 comment 'allow-docker-dns' >/dev/null
sudo ufw allow in proto udp from 192.168.0.0/16 to 172.17.0.1 port 53 comment 'allow-docker-dns' >/dev/null
sudo ufw --force enable >/dev/null
sudo systemctl enable --now ufw >/dev/null 2>&1
sudo ufw-docker install >/dev/null
echo "ok      ufw on: deny incoming, allow LocalSend and docker DNS, ufw-docker rules"

# Resolve .local names (printers, other machines) through avahi.
if grep -q '^hosts:.*mdns_minimal' /etc/nsswitch.conf; then
  echo "ok      mDNS host names"
else
  sudo sed -i '/^hosts:/ s/\(resolve\|dns\)/mdns_minimal [NOTFOUND=return] \1/' /etc/nsswitch.conf
  echo "set     mDNS host names in /etc/nsswitch.conf"
fi

step "login screen"
# greetd + tuigreet. The greeter runs as its own user, so the config is
# copied, not linked.
if cmp -s "$REPO/hyprland/greetd/config.toml" /etc/greetd/config.toml; then
  echo "ok      /etc/greetd/config.toml"
else
  sudo install -m644 "$REPO/hyprland/greetd/config.toml" /etc/greetd/config.toml
  echo "set     /etc/greetd/config.toml"
fi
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
  sudo systemctl enable greetd
  echo "enable  greetd (starts at next boot)"
fi

# --- 4. look and defaults ----------------------------------------------------

step "dark mode, icons, default browser"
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

xdg-mime default zen.desktop x-scheme-handler/http x-scheme-handler/https text/html
echo "ok      Zen is the default browser"

xdg-user-dirs-update
echo "ok      ~/Downloads, ~/Pictures..."

# --- 5. Claude Code ----------------------------------------------------------

step "Claude Code"
if command -v claude >/dev/null; then
  echo "ok      claude (updates itself)"
else
  curl -fsSL https://claude.ai/install.sh | bash
fi

# --- 6. dotfiles -------------------------------------------------------------

step "dotfiles"
"$REPO/install.sh"

echo
echo "Reboot to start Hyprland from the login screen."
