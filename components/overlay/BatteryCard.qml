import QtQuick
import qs.services
import qs.config
import Quickshell.Services.UPower

Card {
  visible: Battery.isLaptopBattery
  neutralComponent: batteryNeutral
  expandedComponent: batteryExpanded
  border.width: 2
  // border.color: {
  //   switch (PowerProfiles.profile) {
  //     case PowerProfile.PowerSaver:
  //       return Config.batteryCard.powerSaverColor
  //     case PowerProfile.Balanced:
  //       return Config.batteryCard.balancedColor
  //     case PowerProfile.Performance:
  //       return Config.batteryCard.performanceColor
  //   }
  // }
  border.color: "transparent"
  Component {
    id: batteryNeutral
    BatteryNeutral {}
  }
  Component {
    id: batteryExpanded
    BatteryExpanded {}
  }
}
