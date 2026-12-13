pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Networking
import QtQuick
import qs.services
import qs.config

ListView {
  id: listView

  model: ScriptModel {
    id: sModel
    values: {
      if (Wifi.scannedNetworks == undefined) return undefined
      return [... Wifi.scannedNetworks.values].sort(listView.sectionizeNetworks)
    }
  }

  function sectionizeNetworks(a, b) {
    return compareNetworkRank(a, b) ? compareNetworkRank(a, b) : compareSignalStrength(a, b)
  }

  function compareSignalStrength(a, b) {
    return b.signalStrength - a.signalStrength
  }

  function compareNetworkRank(a, b) {
    return networkRank(a) - networkRank(b)
  }

  function networkRank(nw) {
    if (!nw || nw.connected == null) return null
    if (nw.connected) return 1
    if (nw.known) return 2
    return 3
  }

  property real padding: Config.wifiCard.entryHeight / 2
  property var pskNetwork

  clip: true

  spacing: 0
  width: Config.wifiCard.expandedWidth
  height: (Config.wifiCard.numNetworksShown * Config.wifiCard.entryHeight)

  Component.onCompleted: {
    Wifi.scan()
    listView.forceActiveFocus()
  }
  Component.onDestruction: Wifi.stopScan()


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
      case Qt.Key_X:
        listView.currentItem.modelData.forget();
        event.accepted = true;
        break
      case Qt.Key_Return:
        event.accepted = true
        if (currentItem == null) break
        if (currentItem.modelData.connected || currentItem.modelData.state == ConnectionState.Connecting) {
          currentItem.modelData.disconnect()
          break
        }
        if (currentItem.connectable) {
          currentItem.modelData.connect()
          break
        }
        if (currentItem.requiresPsk) {
          listView.pskNetwork = currentItem.modelData
          break
        }
        break
    }
  }

  delegate: Column {
    id: itemWrapper
    required property var modelData
    required property int index
    property bool requiresPsk: modelData.security == WifiSecurityType.WpaPsk || modelData.security == WifiSecurityType.Wpa2Psk
    property bool connectable: modelData.known || modelData.security == WifiSecurityType.Open || modelData.security == WifiSecurityType.Owe

    width: listView.width

    Rectangle {
      visible: index == 0 || compareNetworkRank(sModel.values[index - 1], modelData)
      width: listView.width
      height: listView.height / Config.wifiCard.numNetworksShown
      color: "transparent"
      Text {
        text: { 
          switch (networkRank(modelData)) {
            case 1: return "Connected"
            case 2: return "Known"
            case 3: return "Other networks"
          }
        }
        width: listView.width
        color: Colors.textMuted
        font.family: Fonts.text
        font.pixelSize: parent.height / 3
        verticalAlignment: Text.AlignBottom
        anchors.left: parent.left
        anchors.bottomMargin: 5
        anchors.bottom: parent.bottom
        leftPadding: listView.padding
        elide: Text.ElideRight
      }
      Text {
        visible: Wifi.isScanning && networkRank(modelData) == 3
        text: "scanning..."
        color: Colors.textMuted
        font.family: Fonts.text
        font.pixelSize: parent.height / 3
        verticalAlignment: Text.AlignBottom
        anchors.right: parent.right
        anchors.bottomMargin: 5
        anchors.bottom: parent.bottom
        rightPadding: listView.padding
      }
    }

    Rectangle {
      radius: Config.card.outerRadius - Config.card.padding
      width: listView.width
      height: listView.height / Config.wifiCard.numNetworksShown
      color: {
        if (itemWrapper.ListView.isCurrentItem) {
          if (pskInput.visible) return Colors.background
          return Colors.border
        } else {
          return "transparent"
        }
      }
      Text {
        id: signalStrengthIcon
        width: listView.width / 10
        text: {
          let icon = "󰢾"
          if (modelData.signalStrength < 1/3) {
            icon = "󰢼"
          } else if (modelData.signalStrength < 2/3) {
            icon = "󰢽"
          }
          return icon
        }
        color: Colors.text
        font.family: Fonts.icon
        font.pixelSize: 18
        verticalAlignment: Text.AlignVCenter
        anchors.verticalCenter: parent.verticalCenter
        leftPadding: listView.padding
      }
      Text {
        id: networkName
        x: signalStrengthIcon.width
        visible: !pskInput.visible
        text: modelData.name
        width: listView.width * (2/3)
        color: Colors.text
        font.family: Fonts.icon
        font.pixelSize: 14
        font.bold: modelData.state == ConnectionState.Connected
        verticalAlignment: Text.AlignVCenter
        anchors.verticalCenter: parent.verticalCenter
        leftPadding: listView.padding
        elide: Text.ElideRight
      }

      TextInput {
        id: pskInput

        visible: itemWrapper.modelData == listView.pskNetwork
        onVisibleChanged: {
          if (visible) forceActiveFocus()
        }

        Connections {
            target: itemWrapper.modelData

            function onConnectionFailed(reason) {
                if (!itemWrapper.requiresPsk) return;
                listView.currentIndex = itemWrapper.index
                listView.pskNetwork = itemWrapper.modelData
                // show notification for reason.
            }
        }

        x: signalStrengthIcon.width
        width: listView.width * (2/3)
        verticalAlignment: Text.AlignVCenter
        anchors.verticalCenter: parent.verticalCenter
        leftPadding: listView.padding

        echoMode: TextInput.Password
        passwordCharacter: "*"

        color: Colors.text
        font.family: Fonts.text
        font.pixelSize: 14

        function closeInputBox() {
          clear()
          listView.pskNetwork = undefined
          focus = false
          listView.forceActiveFocus()
        }
        Keys.onReturnPressed: {
          itemWrapper.modelData.connectWithPsk(text)
          closeInputBox()
        }
        Keys.onEscapePressed: {
          closeInputBox()
        }
      }
      Text {
        id: networkInfoIcons
        text: {
          let iconString = "";
          if (modelData.state == ConnectionState.Connected) iconString += "󰄬  "
          if (modelData.state == ConnectionState.Connecting) iconString += "󰇘  "
          if (modelData.security != WifiSecurityType.Open) iconString += "󰌾  "
          return iconString.trim()
        }
        color: Colors.text
        font.family: Fonts.icon
        font.pixelSize: 14
        verticalAlignment: Text.AlignVCenter
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        rightPadding: listView.padding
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
