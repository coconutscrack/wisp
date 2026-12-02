import Quickshell
import QtQuick
import qs.services
import qs.config

Column {
  spacing: 6
  Text {
    text: {
      if (Battery.isCharging) return "󰂄"
      if (Battery.chargePercentage <= 1/10) {
        return "󰁺"
      } else if (Battery.chargePercentage <= 2/10) {
        return "󰁻"
      } else if (Battery.chargePercentage <= 3/10) {
        return "󰁼"
      } else if (Battery.chargePercentage <= 4/10) {
        return "󰁽"
      } else if (Battery.chargePercentage <= 5/10) {
        return "󰁾"
      } else if (Battery.chargePercentage <= 6/10) {
        return "󰁿"
      } else if (Battery.chargePercentage <= 7/10) {
        return "󰂀"
      } else if (Battery.chargePercentage <= 8/10) {
        return "󰂁"
      } else if (Battery.chargePercentage <= 9/10) {
        return "󰂂"
      } else if (Battery.chargePercentage <= 10/10) {
        return "󰁹"
      }
    }
    color: Colors.text
    font.family: Fonts.icon
    font.pixelSize: 36
    font.bold: false
    anchors.horizontalCenter: parent.horizontalCenter
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
  }
  Text {
    text: "Battery"
    font.family: Fonts.text
    font.pixelSize: 24
    anchors.horizontalCenter: parent.horizontalCenter
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    color: Colors.text
  }
  Text {
    text: {
      if (Battery.chargePercentage * 100 == 100) {
        return "Full"
      }
      let s = `${Battery.chargePercentage * 100}% • ${Battery.timeToEmpty}s`;
      return s
    }
    color: Colors.text
    font.family: Fonts.text
    font.pixelSize: 12
    anchors.horizontalCenter: parent.horizontalCenter
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
  }
}
