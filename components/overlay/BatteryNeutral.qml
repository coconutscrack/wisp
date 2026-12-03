import Quickshell
import QtQuick
import qs.services
import qs.config
import Quickshell.Services.UPower

Column {
  spacing: 6
  Text {
    text: {
      if (Battery.state === UPowerDeviceState.Charging) {
        return "󰂄"
      }

      if (Battery.chargePercentage <= 10) {
        return "󰁺"
      } else if (Battery.chargePercentage <= 20) {
        return "󰁻"
      } else if (Battery.chargePercentage <= 30) {
        return "󰁼"
      } else if (Battery.chargePercentage <= 40) {
        return "󰁽"
      } else if (Battery.chargePercentage <= 50) {
        return "󰁾"
      } else if (Battery.chargePercentage <= 60) {
        return "󰁿"
      } else if (Battery.chargePercentage <= 70) {
        return "󰂀"
      } else if (Battery.chargePercentage <= 80) {
        return "󰂁"
      } else if (Battery.chargePercentage <= 90) {
        return "󰂂"
      } else if (Battery.chargePercentage <= 100) {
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
      let percentage = `${Battery.chargePercentage}%`
      let timeToFull = "full in " + parseSecondsToString(Battery.timeToFull);
      let timeToEmpty = parseSecondsToString(Battery.timeToEmpty) + " left"

      function parseSecondsToString(s) {
        let m = Math.trunc(s / 60)
        let h = Math.trunc(m / 60)
        m -= h * 60
        let str = "";
        if (h !== 0) str += (h + "h ");
        str += (m + "m");
        return str
      }
      
      switch (Battery.state) {
        case UPowerDeviceState.Charging:
          return Battery.timeToFull === 0 ? percentage + ' • ' + "estimating…" : percentage + ' • ' + timeToFull
        case UPowerDeviceState.PendingCharge:
          return percentage
        case UPowerDeviceState.Discharging:
          return Battery.timeToEmpty === 0 ? percentage + ' • ' + "estimating…" : percentage + ' • ' + timeToEmpty
        case UPowerDeviceState.Empty:
          return "empty"
        case UPowerDeviceState.Unknown:
          return percentage
        case UPowerDeviceState.FullyCharged:
          return "full"
        case UPowerDeviceState.PendingDischarge:
          return percentage
      }
    }
    color: Colors.text
    font.family: Fonts.text
    font.pixelSize: 12
    anchors.horizontalCenter: parent.horizontalCenter
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
  }
}
