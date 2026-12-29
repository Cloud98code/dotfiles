// Wi-Fi and Bluetooth panels from Omarchy 4.0.4 (MIT), outside Omarchy's shell.
//
// Waybar draws the bar; this shell only shows the panels, right under it, when
// asked over IPC (dot-panel, the Waybar icons and SUPER + CTRL + W / B do):
//
//   quickshell -c panels ipc call network toggle
//   quickshell -c panels ipc call bluetooth toggle
//
// Linked to ~/.config/quickshell/panels. The panels (network/, bluetooth/) and
// the UI code they share (Commons/, Ui/) are Omarchy's, with the changes
// noted in their files; colors come from theme/ (the palette's shell.toml and
// colors.toml).

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.Commons
import "network" as Network
import "bluetooth" as Bluetooth

ShellRoot {
  id: shell

  // Built once the shell has loaded: created any earlier, the panels would
  // read the Color singleton while it is still being constructed, get
  // undefined colors and never recover (Omarchy creates its widgets late too).
  Component.onCompleted: Qt.callLater(function() { panels.active = true })

  LazyLoader {
    id: panels
    active: false

    Scope {
      // The panels were written as bar widgets of Omarchy's bar and read their
      // colors, font and popup coordination from it. This stands in for it with
      // the parts they use (see plugins/bar/Bar.qml in Omarchy).
      QtObject {
        id: barStandIn

        property var shell: null
        property string position: "top"
        readonly property bool vertical: false
        readonly property int barSize: Style.bar.sizeHorizontal
        property string fontFamily: Style.font.family
        property color foreground: ShellColor.bar.text
        property color barForeground: ShellColor.bar.text
        property bool foregroundAnimationEnabled: false
        property color background: ShellColor.bar.background
        property color urgent: ShellColor.bar.active
        property var clickTargets: []

        // One panel open at a time: opening one closes the other.
        property var activePopout: null

        function requestPopout(owner) {
          if (activePopout === owner) return
          if (activePopout) {
            if ("closeForPopoutSwitch" in activePopout) activePopout.closeForPopoutSwitch()
            else if ("close" in activePopout) activePopout.close()
          }
          activePopout = owner
        }

        function releasePopout(owner) {
          if (activePopout === owner) activePopout = null
        }

        // Tab / Shift+Tab inside a panel moves to the other one.
        function switchPanelFrom(owner, direction) {
          var other = owner === network ? bluetooth : network
          owner.closeForPopoutSwitch()
          other.open()
          return true
        }

        function moduleWidgets(pluginId) { return [] }
        function targetBelongsToWindow(target, window) {
          return !!target && !!window && target.QsWindow && target.QsWindow.window === window
        }
        function run(command) { if (command) Quickshell.execDetached(["sh", "-c", command]) }
        function showTooltip(target, text) {}
        function hideTooltip(target) {}
      }

      // The panels place themselves under their bar button. These buttons sit in
      // an invisible, click-through strip as tall as Waybar, at the right end of
      // the focused monitor, so the panels open under Waybar's right side.
      PanelWindow {
        id: strip

        screen: {
          var name = Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : ""
          for (var i = 0; i < Quickshell.screens.length; i++)
            if (Quickshell.screens[i].name === name) return Quickshell.screens[i]
          return Quickshell.screens[0]
        }
        anchors {
          top: true
          left: true
          right: true
        }
        implicitHeight: Style.bar.sizeHorizontal
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        mask: Region {}
        WlrLayershell.namespace: "dotfiles-panels"
        WlrLayershell.layer: WlrLayer.Background

        Row {
          anchors.right: parent.right
          height: parent.height
          opacity: 0

          Bluetooth.Panel {
            id: bluetooth
            bar: barStandIn
            width: Style.bar.iconSlot
            height: parent.height
          }

          Network.Panel {
            id: network
            bar: barStandIn
            width: Style.bar.iconSlot
            height: parent.height
          }
        }
      }
    }
  }
}
