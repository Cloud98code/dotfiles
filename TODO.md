# TODO

Open work after phase 2 (plain-Hyprland layer, `bootstrap.sh`). Tested so
far only in a QEMU VM (virtio GPU; no Wi-Fi, Bluetooth, battery or
backlight) and, for the panels, on the Omarchy laptop.

## Hardware

- [ ] **GPU drivers.** `bootstrap.sh` installs none. Add per-GPU lists
  (`packages/gpu-nvidia.txt`, `gpu-intel.txt`, `gpu-amd.txt`) picked by the
  detected hardware (`lspci`). NVIDIA also needs Hyprland environment
  variables (in `~/.config/hypr/machine.lua`, or a generated module); hybrid
  laptops (like the current one) need the iGPU as default.
- [ ] **Video acceleration.** `intel-media-driver` / `libva-mesa-driver` with
  the GPU lists; today video decoding falls back to the CPU.
- [ ] **External monitor brightness.** `ddcutil` needs the `i2c-dev` module
  loaded at boot and access for the user (i2c group or udev rule).
- [ ] **Laptop parts on real hardware.** Battery, backlight and the bar's
  brightness control, suspend on lid close, Wi-Fi in the network panel.
- [ ] **CachyOS.** Untested: its own repos and kernels, an installer that may
  set up another login manager (`bootstrap.sh` only warns), fish as the
  default shell (`common/bash/rc` doesn't apply there).
- [ ] **One full install on real hardware** (CachyOS or Arch, spare machine
  or USB drive), then `./check.sh`.

## Size (≈ 9 GiB of packages on a fresh install, plus ~4.5 GiB of caches)

- [ ] Remove the build dependencies yay leaves after AUR builds (rust, cmake,
  meson...: ~0.6 GiB), e.g. `yay -S --removemake`.
- [ ] Clear `/var/cache/pacman/pkg` (`paccache -rk1`) and `~/.cache/yay`
  at the end of `bootstrap.sh` (~4 GiB).

## Stability across releases

Roughly from most to least fragile; `check.sh` catches the first symptoms of
most of these.

- [ ] **Hyprland's Lua config** (new in 0.56: `hl.bind`, `hl.dsp.*`, window
  rule fields) can change between releases. Watch `hyprctl configerrors`.
- [ ] **The Quickshell panels**: Omarchy's code + pre-1.0 Quickshell +
  `quickshell-git` from HEAD on Qt's private APIs. Consider building a pinned
  Quickshell commit instead of HEAD.
- [ ] **Zen's theme** relies on internal CSS variables and element ids
  (Zen 1.28b); a release can rename them. The empty-tab overlay behind the
  search box is still Zen's grey.
- [ ] **AUR packages**: a broken PKGBUILD stops `bootstrap.sh` midway
  (re-running continues).
- [ ] **Omarchy layer**: the pending update (4.0.4 -> 4.6.3) is the first
  real test; run `./check.sh`, then `./check.sh --record`. Expect the Qt 6.12
  `Color` clash in Omarchy's own shell (see the README, panels section).
