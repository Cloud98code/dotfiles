-- Started with the session. Each runs in its own systemd scope (uwsm-app).

hl.on("hyprland.start", function()
  -- Hand the session's environment to systemd and D-Bus, so apps they start
  -- (portals, notifications) see the same one.
  hl.exec_cmd("dbus-update-activation-environment --systemd --all")

  hl.exec_cmd(o.launch("waybar"))
  hl.exec_cmd(o.launch("mako"))
  hl.exec_cmd(o.launch("hypridle"))
  hl.exec_cmd(o.launch("hyprsunset --identity"))
  hl.exec_cmd(o.launch("swayosd-server"))
  hl.exec_cmd(o.launch("quickshell -c panels"))
  hl.exec_cmd("systemctl --user start hyprpolkitagent")
  hl.exec_cmd("dot-wallpaper restore")

  -- Clipboard history (SUPER + CTRL + V): text and images.
  hl.exec_cmd(o.launch("wl-paste --type text --watch cliphist store"))
  hl.exec_cmd(o.launch("wl-paste --type image --watch cliphist store"))

  -- Mount USB drives when plugged in.
  hl.exec_cmd(o.launch("udiskie --automount --no-notify --no-tray"))
end)
