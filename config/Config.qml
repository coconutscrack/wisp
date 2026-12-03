pragma Singleton

import Quickshell
import QtQuick

Singleton {
  readonly property AnimsConfig anims: AnimsConfig {}
  readonly property FrameConfig frame: FrameConfig {}
  readonly property WorkspacesConfig workspaces: WorkspacesConfig {}
  readonly property ClockConfig clock: ClockConfig {}
  readonly property VolumeControlsConfig volumeControls: VolumeControlsConfig {}
  readonly property BrightnessControlsConfig brightnessControls: BrightnessControlsConfig {}
  readonly property CardConfig card: CardConfig {}
  readonly property WifiCardConfig wifiCard: WifiCardConfig {}
  readonly property BluetoothCardConfig bluetoothCard: BluetoothCardConfig {}
  readonly property PowerCardConfig powerCard: PowerCardConfig {}
  readonly property BatteryCardConfig batteryCard: BatteryCardConfig {}
}
