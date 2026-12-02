import Quickshell
import QtQuick
import qs.services
import qs.config

Card {
  visible: Battery.isLaptopBattery
  neutralComponent: batteryNeutral
  expandedComponent: batteryExpanded
  border.width: 2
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
