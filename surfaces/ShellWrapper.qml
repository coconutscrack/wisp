import Quickshell
import QtQuick
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.services
import qs.surfaces.popups

Scope {
  id: root

  readonly property var focusedScreen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name)

  Overlay {
    visible: ShellState.overlayOpen
    WlrLayershell.layer: WlrLayer.Overlay
    screen: root.focusedScreen
    Connections {
      target: FocusedWorkspace
      function onWsIdChanged() {
        ShellState.close()
      }
    }
  }

  LauncherModal { screen: root.focusedScreen }
  NotificationPopups { screen: root.focusedScreen }

  Variants {
    model: Quickshell.screens

    Scope {
      required property var modelData

      SliderPopup { screen: modelData }
      WorkspacePopup { screen: modelData }
    }
  }
}
