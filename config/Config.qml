pragma Singleton

import Quickshell
import QtQuick

Singleton {
  readonly property BrightnessControlsConfig brightnessControls: BrightnessControlsConfig {}
  readonly property LayoutConfig layout: LayoutConfig {}
  readonly property PopupConfig popup: PopupConfig {}
  readonly property MenuConfig menu: MenuConfig {}
  readonly property NotificationConfig notification: NotificationConfig {}
}
