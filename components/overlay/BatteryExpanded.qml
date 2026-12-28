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
        font.pixelSize: Fonts.textSize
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
              return timeToFull === 0 ? " " : timeToFull;
            case UPowerDeviceState.Discharging:
              return Battery.timeToEmpty === 0 ? "estimating…" : timeToEmpty
            case UPowerDeviceState.Empty:
              return "empty"
            case UPowerDeviceState.Unknown:
              return "unknown"
            case UPowerDeviceState.FullyCharged:
              return " "
            case UPowerDeviceState.PendingDischarge:
              return timeToEmpty === 0 ? " " : timeToEmpty;
          }
        }
        color: Colors.textMuted
        font.family: Fonts.text
        font.pixelSize: Fonts.textSize
        anchors.right: parent.right
      }
    }
  }

  Item {
    width: container.width
    height: 14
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
      statVal: (Battery.health === undefined ? 0 : Battery.health.toFixed(1)) + "%"
    }
    BatteryStat {
      id: capacity
      anchors.verticalCenter: parent.verticalCenter
      statName: "Capacity"
      statVal: { UPower.displayDevice.energyCapacity.toFixed(1) + "Wh" }
    }
  }

  Item {
    id: divider
    width: container.width - container.textPadding * 2
    height: Config.batteryCard.entryHeight / 2
    Rectangle {
      width: container.width - container.textPadding * 2
      anchors.left: parent.left
      anchors.verticalCenter: parent.verticalCenter
      anchors.leftMargin: container.textPadding
      height: 1
      color: Colors.border
    }
  }

  ListView {
    id: listView
    model: powerProfiles
    width: container.width
    height: Config.batteryCard.entryHeight * 3

    ListModel {
      id: powerProfiles

      ListElement {
        profileText: "Power saver"
        profile: PowerProfile.PowerSaver
        icon: "󰌪"
      }
      ListElement {
        profileText: "Balanced"
        profile: PowerProfile.Balanced
        icon: "󰗑"
      }
      ListElement {
        profileText: "Performance"
        profile: PowerProfile.Performance
        icon: "󱐋"
      }
    }

    Component.onCompleted: {
      listView.forceActiveFocus()
    }
    Keys.onPressed: function(event) {
      switch (event.key) {
        case Qt.Key_J:
          listView.incrementCurrentIndex()
          event.accepted = true
          break
        case Qt.Key_K:
          listView.decrementCurrentIndex()
          event.accepted = true
          break
        case Qt.Key_Return:
          PowerProfiles.profile = listView.currentItem.model.profile
          event.accepted = true
      }
    }

    delegate: Item {
      id: itemWrapper
      required property var model
      required property var index
      property bool isActive: model.profile === PowerProfiles.profile
      width: container.width
      height: Config.batteryCard.entryHeight
      Rectangle {
        anchors.fill: parent
        radius: Config.card.outerRadius - Config.card.padding
        color: {
          if (itemWrapper.ListView.isCurrentItem) {
            return Colors.border
          } else {
            return "transparent"
          }
        }
        Text {
          id: icon
          text: model.icon
          x: container.textPadding
          width: font.pixelSize
          color: Colors.text
          font.family: Fonts.icon
          font.pixelSize: Fonts.textIconSize
          verticalAlignment: Text.AlignVCenter
          horizontalAlignment: Text.AlignHCenter
          anchors.verticalCenter: parent.verticalCenter
        }
        Text {
          text: "  " + model.profileText   
          width: container.width * (2/3)
          x: container.textPadding + icon.width
          color: Colors.text
          font.family: Fonts.text
          font.pixelSize: Fonts.textSize
          verticalAlignment: Text.AlignVCenter
          anchors.verticalCenter: parent.verticalCenter
          elide: Text.ElideRight
        }        
        Text {
          text: "󰄬"
          opacity: itemWrapper.isActive
          color: Colors.text
          font.family: Fonts.icon
          font.pixelSize: Fonts.textIconSize
          verticalAlignment: Text.AlignVCenter
          anchors.verticalCenter: parent.verticalCenter
          anchors.right: parent.right
          rightPadding: container.textPadding
          Behavior on opacity {
            NumberAnimation { 
              easing.type: Config.anims.fadeCurve
              duration: Config.anims.fadeDuration
            }
          }
        }        
      }     
    }
  }
}
