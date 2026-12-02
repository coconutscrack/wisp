pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Networking
import Quickshell.Services.UPower

Singleton {
  readonly property bool isLaptopBattery: UPower.displayDevice.isLaptopBattery
  readonly property real chargePercentage: UPower.displayDevice.percentage
  readonly property real timeToEmpty: UPower.displayDevice.timeToEmpty
  readonly property bool isCharging: UPower.displayDevice.state == UPowerDeviceState.Charging
}
