pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking
import qs.config
import qs.services
import qs.components.ui

WidgetShell {
	id: root

	property var pskNetwork: null

	readonly property var availableNetworks: {
		if (!Wifi.scannedNetworks) return [];
		return [...Wifi.scannedNetworks.values]
			.filter(nw => nw && !nw.connected && nw.name.length > 0)
			.sort((a, b) => {
				if (a.known !== b.known) return a.known ? -1 : 1;
				return b.signalStrength - a.signalStrength;
			});
	}

	readonly property bool canToggleRadio: Wifi.device !== null && Wifi.hardwareEnabled

	function isSecured(nw) {
		return nw.security !== WifiSecurityType.Open && nw.security !== WifiSecurityType.Owe;
	}

	function requiresPsk(nw) {
		return nw.security === WifiSecurityType.WpaPsk
			|| nw.security === WifiSecurityType.Wpa2Psk
			|| nw.security === WifiSecurityType.Sae;
	}

	function isConnectable(nw) {
		return nw.known || !isSecured(nw);
	}

	function activateNetwork(nw) {
		if (!nw) return;
		if (isConnectable(nw)) {
			nw.connect();
		} else if (requiresPsk(nw)) {
			openPsk(nw);
		}
	}

	function openPsk(nw) {
		pskNetwork = nw;
		pskField.clear();
		Qt.callLater(() => pskField.focusInput());
	}

	function submitPsk() {
		if (!pskNetwork) return;
		const psk = pskField.text;
		if (psk.length === 0) return;
		pskNetwork.connectWithPsk(psk);
		cancelPsk();
	}

	function cancelPsk() {
		pskField.clear();
		pskNetwork = null;
		Qt.callLater(() => focusContent());
	}

	function focusContent() {
		if (pskNetwork) {
			pskField.focusInput();
		} else if (Wifi.enabled) {
			netList.forceActiveFocus();
		} else {
			root.forceActiveFocus();
		}
	}

	title: "Wi-Fi"
	icon: Wifi.enabled ? Icons.wifi : Icons.wifiOff
	headerMeta: Wifi.enabled && Wifi.isScanning ? "scanning..." : ""
	status: Wifi.enabled ? "On" : "Off"
	statusColor: Wifi.enabled ? Colors.success : Colors.textMuted
	statusClickable: canToggleRadio
	bodyPadding: Config.layout.paddingSmall
	onStatusClicked: Wifi.toggle()

	hints: {
		if (!Wifi.enabled) return canToggleRadio ? [{ key: "t", label: "enable" }] : [];
		if (pskNetwork) return [{ icon: Icons.enter, label: "connect" }];
		const list = [{ icon: Icons.enter, label: "connect" }];
		if (Wifi.connectedNetwork) list.push({ key: "d", label: "disconnect" });
		list.push({ key: "x", label: "forget" }, { key: "t", label: "toggle" });
		return list;
	}

	Component.onCompleted: {
		if (Wifi.enabled) Wifi.scan();
		Qt.callLater(() => focusContent());
	}

	Component.onDestruction: Wifi.stopScan()

	Connections {
		target: Wifi
		function onEnabledChanged() {
			if (Wifi.enabled) {
				Wifi.scan();
			} else {
				root.pskNetwork = null;
				Wifi.stopScan();
			}
			Qt.callLater(() => root.focusContent());
		}
	}

	Keys.onPressed: function(event) {
		if (root.pskNetwork !== null) return;

		switch (event.key) {
			case Qt.Key_T:
				if (root.canToggleRadio) {
					event.accepted = true;
					Wifi.toggle();
				}
				break;
			case Qt.Key_D:
				if (Wifi.connectedNetwork) {
					event.accepted = true;
					Wifi.connectedNetwork.disconnect();
				}
				break;
			case Qt.Key_X: {
				const nw = root.availableNetworks[netList.currentIndex];
				if (nw && nw.known) {
					event.accepted = true;
					nw.forget();
				}
				break;
			}
		}
	}

	component SignalBars: RowLayout {
		id: bars
		required property real strength
		property bool connected: false

		readonly property int level: strength >= 0.66 ? 3 : (strength >= 0.33 ? 2 : 1)
		spacing: 2

		Repeater {
			model: 3

			Rectangle {
				required property int index
				readonly property bool lit: index < bars.level

				Layout.preferredWidth: 3
				Layout.preferredHeight: 5 + index * 4
				Layout.alignment: Qt.AlignBottom
				radius: 1
				color: lit ? (bars.connected ? Colors.success : Colors.text) : Colors.selection
			}
		}
	}

	Rectangle {
		Layout.fillWidth: true
		visible: Wifi.enabled && Wifi.connectedNetwork !== null
		color: Colors.surface
		border.width: Config.layout.borderWidth
		border.color: Colors.border
		radius: Config.layout.radiusInner
		implicitHeight: connRow.implicitHeight + Config.layout.paddingSmall * 2

		RowLayout {
			id: connRow
			anchors.fill: parent
			anchors.margins: Config.layout.paddingSmall
			spacing: Config.layout.spacing

			SignalBars {
				strength: Wifi.connectedNetwork?.signalStrength ?? 0
				connected: true
			}

			ColumnLayout {
				Layout.fillWidth: true
				spacing: 2

				Text {
					Layout.fillWidth: true
					text: Wifi.connectedNetwork?.name ?? ""
					elide: Text.ElideRight
					color: Colors.text
					font.family: Fonts.text
					font.pixelSize: Fonts.textSize
					font.weight: Font.DemiBold
				}

				Text {
					text: "Connected"
					color: Colors.success
					font.family: Fonts.text
					font.pixelSize: Fonts.textSizeSmall
				}
			}

			Rectangle {
				color: discMouse.containsMouse ? Colors.surfaceHover : Colors.background
				border.width: Config.layout.borderWidth
				border.color: discMouse.containsMouse ? Colors.critical : Colors.border
				radius: Config.layout.radiusSmall
				implicitWidth: discText.implicitWidth + Config.layout.padding
				implicitHeight: discText.implicitHeight + Config.layout.paddingSmall

				MouseArea {
					id: discMouse
					anchors.fill: parent
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					onClicked: Wifi.connectedNetwork?.disconnect()
				}

				Text {
					id: discText
					anchors.centerIn: parent
					text: "Disconnect"
					color: discMouse.containsMouse ? Colors.critical : Colors.textMuted
					font.family: Fonts.text
					font.pixelSize: Fonts.textSizeSmall
				}
			}
		}
	}

	RowLayout {
		Layout.fillWidth: true
		Layout.leftMargin: Config.layout.paddingSmall
		Layout.rightMargin: Config.layout.paddingSmall
		visible: Wifi.enabled

		Text {
			text: "AVAILABLE NETWORKS"
			color: Colors.textMuted
			font.family: Fonts.text
			font.pixelSize: Fonts.textSizeSmall
			Layout.fillWidth: true
		}

		Text {
			text: root.availableNetworks.length
			color: Colors.textMuted
			font.family: Fonts.text
			font.pixelSize: Fonts.textSizeSmall
		}
	}

	KeyList {
		id: netList

		Layout.fillWidth: true
		visible: Wifi.enabled
		maxVisible: 6
		model: ScriptModel {
			values: root.availableNetworks
		}
		emptyText: Wifi.isScanning ? "Scanning..." : "No networks found"
		onActivated: function(index) {
			root.activateNetwork(root.availableNetworks[index]);
		}

		delegate: Item {
			id: netItem
			required property var modelData
			required property int index

			readonly property bool isConnecting: modelData.state === ConnectionState.Connecting
			readonly property bool secured: root.isSecured(modelData)

			width: netList.width
			height: Config.layout.rowHeight

			Connections {
				target: netItem.modelData
				function onConnectionFailed(reason) {
					if (!root.requiresPsk(netItem.modelData)) return;
					netList.currentIndex = netItem.index;
					root.openPsk(netItem.modelData);
				}
			}

			MouseArea {
				anchors.fill: parent
				hoverEnabled: true
				cursorShape: Qt.PointingHandCursor
				onEntered: netList.currentIndex = netItem.index
				onClicked: root.activateNetwork(netItem.modelData)
			}

			RowLayout {
				anchors.fill: parent
				anchors.leftMargin: Config.layout.paddingSmall
				anchors.rightMargin: Config.layout.paddingSmall
				spacing: Config.layout.spacing

				SignalBars {
					strength: netItem.modelData.signalStrength
				}

				Text {
					Layout.fillWidth: true
					text: netItem.modelData.name
					elide: Text.ElideRight
					color: Colors.text
					font.family: Fonts.text
					font.pixelSize: Fonts.textSize
				}

				Rectangle {
					visible: netItem.isConnecting || netItem.modelData.known
					color: Colors.surface
					border.width: Config.layout.borderWidth
					border.color: Colors.border
					radius: Config.layout.radiusSmall
					implicitWidth: tagText.implicitWidth + Config.layout.paddingSmall
					implicitHeight: tagText.implicitHeight + Config.layout.spacingSmall

					Text {
						id: tagText
						anchors.centerIn: parent
						text: netItem.isConnecting ? "connecting..." : "saved"
						color: netItem.isConnecting ? Colors.accent : Colors.textMuted
						font.family: Fonts.text
						font.pixelSize: Fonts.textSizeSmall
					}
				}

				Text {
					visible: netItem.secured
					text: Icons.lock
					color: Colors.textMuted
					font.family: Fonts.icon
					font.pixelSize: Fonts.textSize
				}
			}
		}
	}

	ColumnLayout {
		Layout.fillWidth: true
		visible: Wifi.enabled && root.pskNetwork !== null
		spacing: Config.layout.spacingSmall

		RowLayout {
			Layout.fillWidth: true
			Layout.leftMargin: Config.layout.spacingSmall
			Layout.rightMargin: Config.layout.spacingSmall

			Text {
				Layout.fillWidth: true
				elide: Text.ElideRight
				text: "Password for " + (root.pskNetwork?.name ?? "")
				color: Colors.textMuted
				font.family: Fonts.text
				font.pixelSize: Fonts.textSizeSmall
			}

			Text {
				text: Icons.close
				color: closePskMouse.containsMouse ? Colors.text : Colors.textMuted
				font.family: Fonts.icon
				font.pixelSize: Fonts.textSize

				MouseArea {
					id: closePskMouse
					anchors.fill: parent
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					onClicked: root.cancelPsk()
				}
			}
		}

		TextField {
			id: pskField

			Layout.fillWidth: true
			icon: Icons.lock
			placeholder: "Enter password..."
			echoMode: TextInput.Password
			onAccepted: root.submitPsk()
			onCancelled: root.cancelPsk()
		}
	}

	ColumnLayout {
		Layout.fillWidth: true
		Layout.topMargin: Config.layout.padding * 2
		Layout.bottomMargin: Config.layout.padding * 2
		visible: !Wifi.enabled
		spacing: Config.layout.spacing

		Text {
			Layout.alignment: Qt.AlignHCenter
			text: Icons.wifiOff
			color: Colors.textMuted
			font.family: Fonts.icon
			font.pixelSize: Fonts.clockSize
		}

		Text {
			Layout.alignment: Qt.AlignHCenter
			text: {
				if (Wifi.device === null) return "No Wi-Fi adapter found";
				if (!Wifi.hardwareEnabled) return "Wi-Fi disabled by hardware switch";
				return "Wi-Fi is turned off";
			}
			color: Colors.text
			font.family: Fonts.text
			font.pixelSize: Fonts.textSize
			font.weight: Font.DemiBold
		}

		Rectangle {
			Layout.alignment: Qt.AlignHCenter
			visible: root.canToggleRadio
			color: enableMouse.containsMouse ? Colors.selection : Colors.surface
			border.width: Config.layout.borderWidth
			border.color: enableMouse.containsMouse ? Colors.accent : Colors.border
			radius: Config.layout.radiusInner
			implicitWidth: enableText.implicitWidth + Config.layout.padding * 2
			implicitHeight: enableText.implicitHeight + Config.layout.padding

			MouseArea {
				id: enableMouse
				anchors.fill: parent
				hoverEnabled: true
				cursorShape: Qt.PointingHandCursor
				onClicked: Wifi.toggle()
			}

			Text {
				id: enableText
				anchors.centerIn: parent
				text: "Enable Wi-Fi"
				color: Colors.text
				font.family: Fonts.text
				font.pixelSize: Fonts.textSizeSmall
			}
		}
	}
}
