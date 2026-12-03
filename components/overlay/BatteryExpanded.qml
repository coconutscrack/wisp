import Quickshell
import QtQuick
import QtQml.Models
import qs.services
import qs.config
import Quickshell.Services.UPower

Column {
  id: container
  width: Config.batteryCard.expandedWidth - textPadding * 2
  property real textPadding: Config.batteryCard.entryHeight / 2
  topPadding: textPadding

  Item {
    width: container.width
    height: percentageText.height
    Text {
      id: percentageText
      text: `${Battery.chargePercentage}%` 
      color: Colors.text
      font.family: Fonts.text
      font.pixelSize: 36
      font.bold: true
      leftPadding: container.textPadding
      anchors.left: parent.left
      anchors.verticalCenter: parent.verticalCenter
      elide: Text.ElideRight
    }
    Column {
      anchors.rightMargin: container.textPadding
      anchors.verticalCenter: parent.verticalCenter
      anchors.right: parent.right
      Text {
        text: {
          switch (Battery.state) {
            case UPowerDeviceState.Charging:
              return "Charging"
            case UPowerDeviceState.PendingCharge:
              return "Pending Charge"
            case UPowerDeviceState.Discharging:
              return "Discharging"
            case UPowerDeviceState.Empty:
              return "Empty"
            case UPowerDeviceState.Unknown:
              return "Unknown"
            case UPowerDeviceState.FullyCharged:
              return "Fully Charged"
            case UPowerDeviceState.PendingDischarge:
              return "Pending Discharge"
          }
        }
        color: Colors.textMuted
        font.family: Fonts.text
        font.pixelSize: 14
        anchors.right: parent.right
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
            return Battery.timeToFull === 0 ? "estimating…" : timeToFull
            case UPowerDeviceState.PendingCharge:
              return timeToEmpty
            case UPowerDeviceState.Discharging:
              return Battery.timeToEmpty === 0 ? "estimating…" : timeToEmpty
            case UPowerDeviceState.Empty:
              return "empty"
            case UPowerDeviceState.Unknown:
              return "unknown"
            case UPowerDeviceState.FullyCharged:
              return " "
            case UPowerDeviceState.PendingDischarge:
              return timeToFull
          }
        }
        color: Colors.textMuted
        font.family: Fonts.text
        font.pixelSize: 14
        anchors.right: parent.right
      }
    }
  }

  Item {
    width: container.width
    height: 18
    Rectangle {
      width: parent.width - (2 * container.textPadding)
      height: parent.height / 2
      anchors.centerIn: parent
      color: Colors.surface
      radius: height / 2
      Rectangle {
        width: { Math.max(parent.width * (Battery.chargePercentage / 100), height) }
        height: parent.height
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        color: Colors.text
        radius: height / 2
      }
    }
  }

  Row {
    height: { Math.max(changeRate.height, health.height, capacity.height) * 1.4 }
    width: container.width
    spacing: container.textPadding
    leftPadding: container.textPadding
    BatteryStat {
      id: changeRate
      anchors.verticalCenter: parent.verticalCenter
      statName: {
        if (Battery.state === UPowerDeviceState.Charging || Battery.state === UPowerDeviceState.PendingDischarge) {
            return "Charge"
        } else {
          return "Draw"
        }
      }
      statVal: UPower.displayDevice.changeRate.toFixed(1) + "W"
    }
    BatteryStat {
      id: health
      anchors.verticalCenter: parent.verticalCenter
      statName: "Health"
      statVal: Battery.health.toFixed(1) + "%"
    }
    BatteryStat {
      id: capacity
      anchors.verticalCenter: parent.verticalCenter
      statName: "Capacity"
      statVal: { UPower.displayDevice.energyCapacity.toFixed(1) + "Wh" }
    }
  }

  Rectangle {
    width: container.width - container.textPadding * 2
    anchors.left: parent.left
    anchors.leftMargin: container.textPadding
    height: 1
    color: Colors.border
  }
  ListView {
    model: powerProfiles
    ListModel {
      id: powerProfiles

      ListElement {
        profile: "Power saver"
        icon: "󰌾"
      }
      ListElement {
        profile: "Balanced"
        icon: "󰽥"
      }
      ListElement {
        action: "Performance"
        icon: "󰍃"
      }
    }

    delegate: Item {
      required property var model
      required property var index
      Rectangle {
        width: container.width
        height: Config.batteryCard.expandedWidth
        Text {
            
        }        

        Text {
          
        }
      }     
    }
  }
}
