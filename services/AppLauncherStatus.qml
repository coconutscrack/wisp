pragma Singleton

import Quickshell
import Quickshell.Hyprland
import QtQuick

Singleton {
	id: root
  property bool open: false

  GlobalShortcut {
    name: "toggle-applauncher"
    onPressed: {
      root.open = !root.open
    }
  }
}
