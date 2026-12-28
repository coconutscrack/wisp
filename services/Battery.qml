pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower

Singleton {
  readonly property bool isLaptopBattery: UPower.displayDevice.isLaptopBattery
  readonly property real chargePercentage: { Math.round(UPower.displayDevice.percentage * 100) }
  readonly property real timeToEmpty: UPower.displayDevice.timeToEmpty
  readonly property real timeToFull: UPower.displayDevice.timeToFull
  readonly property int state: UPower.displayDevice.state
  readonly property real wattage: UPower.displayDevice.changeRate
  readonly property int health: {
    return UPower.devices.values.find((d) => d.isLaptopBattery)?.healthPercentage ?? 0
  }

  Connections {
    target: UPower
    function onOnBatteryChanged() {
      PowerProfiles.profile = UPower.onBattery ? PowerProfile.PowerSaver : PowerProfile.Balanced
    }
  }
}
