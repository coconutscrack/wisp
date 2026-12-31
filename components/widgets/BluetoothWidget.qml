pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import qs.config
import qs.services
import qs.components.ui

WidgetShell {
	id: root

	readonly property var devices: {
		if (!BluetoothService.discoveredDevices) return [];
		return [...BluetoothService.discoveredDevices.values]
			.filter(dev => dev && dev.name.length > 0)
			.sort((a, b) => {
				const rankDiff = deviceRank(a) - deviceRank(b);
				return rankDiff !== 0 ? rankDiff : a.name.localeCompare(b.name);
			});
	}

	readonly property var selectedDevice: devices[devList.currentIndex] ?? null
	readonly property bool canToggleAdapter: BluetoothService.adapter !== null
		&& BluetoothService.displayStatus !== BluetoothService.Status.Blocked

	function deviceRank(dev) {
		if (!dev) return 3;
		if (dev.connected) return 1;
		if (dev.paired) return 2;
		return 3;
	}

	function sectionLabel(rank) {
		switch (rank) {
			case 1: return "CONNECTED";
			case 2: return "PAIRED";
			default: return "NEARBY";
		}
	}

	function deviceIcon(iconName) {
		switch (iconName) {
			case "audio-headset":    return Icons.headset;
			case "audio-headphones": return Icons.headphones;
			case "audio-card":
			case "audio-speakers":   return Icons.speaker;
			case "input-keyboard":   return Icons.keyboard;
			case "input-mouse":      return Icons.mouse;
			case "input-gaming":     return Icons.gamepad;
			case "phone":            return Icons.smartphone;
			case "computer":         return Icons.laptop;
			default:                 return Icons.bluetooth;
		}
	}

	function activateDevice(dev) {
		if (!dev) return;
		if (dev.pairing) {
			dev.cancelPair();
		} else if (dev.connected) {
			dev.disconnect();
		} else if (dev.paired) {
			dev.connect();
		} else {
			dev.pair();
		}
	}

	function focusContent() {
		if (BluetoothService.enabled) {
			devList.forceActiveFocus();
		} else {
			root.forceActiveFocus();
		}
	}

	title: "Bluetooth"
	icon: BluetoothService.enabled ? Icons.bluetooth : Icons.bluetoothOff
	headerMeta: BluetoothService.enabled && BluetoothService.isScanning ? "scanning..." : ""
	status: BluetoothService.enabled ? "On" : "Off"
	statusColor: BluetoothService.enabled ? Colors.success : Colors.textMuted
	statusClickable: canToggleAdapter
	bodyPadding: Config.layout.paddingSmall
	onStatusClicked: BluetoothService.toggle()

	hints: {
		if (!BluetoothService.enabled) {
			return canToggleAdapter ? [{ key: "t", label: "enable" }] : [];
		}
		const list = [];
		const dev = selectedDevice;
		if (dev) {
			const action = dev.pairing ? "cancel"
				: dev.connected ? "disconnect"
				: dev.paired ? "connect"
				: "pair";
			list.push({ icon: Icons.enter, label: action });
			if (dev.paired) list.push({ key: "x", label: "forget" });
		}
		if (canToggleAdapter) list.push({ key: "t", label: "toggle" });
		return list;
	}

	Component.onCompleted: {
		if (BluetoothService.enabled) BluetoothService.scan();
		Qt.callLater(() => focusContent());
	}

	Component.onDestruction: BluetoothService.stopScan()

	Connections {
		target: BluetoothService
		function onEnabledChanged() {
			if (BluetoothService.enabled) {
				BluetoothService.scan();
			} else {
				BluetoothService.stopScan();
			}
			Qt.callLater(() => root.focusContent());
		}
	}

	Keys.onPressed: function(event) {
		switch (event.key) {
			case Qt.Key_T:
				if (root.canToggleAdapter) {
					event.accepted = true;
					BluetoothService.toggle();
				}
				break;
			case Qt.Key_X: {
				const dev = root.selectedDevice;
				if (dev && dev.paired) {
					event.accepted = true;
					dev.forget();
				}
				break;
			}
		}
	}

	component MiniBattery: RowLayout {
		id: bat
		required property real level

		readonly property int percent: Math.round(Math.max(0, Math.min(1, level)) * 100)
		readonly property color barColor: percent <= 20 ? Colors.critical
			: percent <= 45 ? Colors.warning
			: Colors.success

		spacing: Config.layout.spacingSmall

		Rectangle {
			Layout.preferredWidth: 20
			Layout.preferredHeight: 8
			radius: 2
			color: Colors.surface
			border.width: Config.layout.borderWidth
			border.color: Colors.border

			Rectangle {
				anchors.left: parent.left
				anchors.top: parent.top
				anchors.bottom: parent.bottom
				anchors.margins: 1.5
				radius: 1
				color: bat.barColor
				width: Math.max(2, (parent.width - 3) * (bat.percent / 100))
			}
		}

		Text {
			text: bat.percent + "%"
			color: bat.percent <= 20 ? Colors.critical : Colors.textMuted
			font.family: Fonts.text
			font.pixelSize: Fonts.textSizeSmall
		}
	}

	KeyList {
		id: devList

		readonly property real sectionHeight: Fonts.textSizeSmall + Config.layout.paddingSmall
		readonly property int visibleSections: {
			const limit = Math.min(root.devices.length, maxVisible);
			let sections = 0;
			let prev = -1;
			for (let i = 0; i < limit; i++) {
				const r = root.deviceRank(root.devices[i]);
				if (r !== prev) {
					sections++;
					prev = r;
				}
			}
			return sections;
		}

		Layout.fillWidth: true
		visible: BluetoothService.enabled
		maxVisible: 7
		model: ScriptModel {
			values: root.devices
		}
		emptyText: BluetoothService.isScanning ? "Scanning..." : "No devices found"
		highlight: Item {}
		implicitHeight: {
			if (count === 0) return emptyText.length > 0 ? Config.layout.rowHeight : 0;
			const rows = Math.min(count, maxVisible);
			return rows * Config.layout.rowHeight
				+ visibleSections * sectionHeight
				+ (rows - 1) * spacing;
		}
		onActivated: function(index) {
			root.activateDevice(root.devices[index]);
		}

		delegate: ColumnLayout {
			id: devItem
			required property var modelData
			required property int index

			readonly property int rank: root.deviceRank(modelData)
			readonly property bool showHeader: index === 0
				|| root.deviceRank(root.devices[index - 1]) !== rank
			readonly property bool isSelected: ListView.isCurrentItem
			readonly property bool isConnected: modelData.connected
			readonly property bool isPairing: modelData.pairing
			readonly property bool isConnecting: modelData.state === BluetoothDeviceState.Connecting
			readonly property bool isDisconnecting: modelData.state === BluetoothDeviceState.Disconnecting
			readonly property bool isBusy: isPairing || isConnecting || isDisconnecting

			width: devList.width
			spacing: 0

			Connections {
				target: devItem.modelData
				function onPairedChanged() {
					if (devItem.modelData.paired) devItem.modelData.connect();
				}
			}

			Item {
				visible: devItem.showHeader
				Layout.fillWidth: true
				implicitHeight: devList.sectionHeight

				RowLayout {
					anchors.fill: parent
					anchors.leftMargin: Config.layout.paddingSmall
					anchors.rightMargin: Config.layout.paddingSmall

					Text {
						Layout.fillWidth: true
						text: root.sectionLabel(devItem.rank)
						color: Colors.textMuted
						font.family: Fonts.text
						font.pixelSize: Fonts.textSizeSmall
					}
				}
			}

			Rectangle {
				Layout.fillWidth: true
				implicitHeight: Config.layout.rowHeight
				radius: Config.layout.radiusInner
				color: devItem.isSelected ? Colors.selection
					: (rowMouse.containsMouse ? Colors.surfaceHover : "transparent")

				MouseArea {
					id: rowMouse
					anchors.fill: parent
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					onEntered: devList.currentIndex = devItem.index
					onClicked: root.activateDevice(devItem.modelData)
				}

				RowLayout {
					anchors.fill: parent
					anchors.leftMargin: Config.layout.paddingSmall
					anchors.rightMargin: Config.layout.paddingSmall
					spacing: Config.layout.spacing

					Rectangle {
						visible: devItem.isConnected
						Layout.preferredWidth: 6
						Layout.preferredHeight: 6
						radius: 3
						color: Colors.success
					}

					Text {
						text: root.deviceIcon(devItem.modelData.icon)
						color: Colors.text
						font.family: Fonts.icon
						font.pixelSize: Fonts.textIconSize
					}

					Text {
						Layout.fillWidth: true
						text: devItem.modelData.name
						elide: Text.ElideRight
						color: Colors.text
						font.family: Fonts.text
						font.pixelSize: Fonts.textSize
						font.weight: devItem.isConnected ? Font.DemiBold : Font.Normal
					}

					MiniBattery {
						visible: devItem.modelData.batteryAvailable && !devItem.isSelected && !devItem.isBusy
						level: devItem.modelData.battery
					}

					Rectangle {
						visible: devItem.isBusy || devItem.isSelected || (devItem.modelData.paired && !devItem.isConnected)
						color: devItem.isSelected ? Colors.background : Colors.surface
						border.width: Config.layout.borderWidth
						border.color: {
							if (devItem.isPairing) return Colors.warning;
							if (devItem.isSelected && devItem.isConnected) return Colors.critical;
							return Colors.border;
						}
						radius: Config.layout.radiusSmall
						implicitWidth: tagText.implicitWidth + Config.layout.paddingSmall
						implicitHeight: tagText.implicitHeight + Config.layout.spacingSmall

						Text {
							id: tagText
							anchors.centerIn: parent
							text: {
								if (devItem.isPairing) return devItem.isSelected ? "Cancel" : "pairing...";
								if (devItem.isConnecting) return "connecting...";
								if (devItem.isDisconnecting) return "disconnecting...";
								if (devItem.isSelected) {
									if (devItem.isConnected) return "Disconnect";
									if (devItem.modelData.paired) return "Connect";
									return "Pair";
								}
								return "paired";
							}
							color: {
								if (devItem.isPairing) return Colors.warning;
								if (devItem.isConnecting) return Colors.accent;
								if (devItem.isDisconnecting) return Colors.textMuted;
								if (devItem.isSelected) return devItem.isConnected ? Colors.critical : Colors.text;
								return Colors.textMuted;
							}
							font.family: Fonts.text
							font.pixelSize: Fonts.textSizeSmall
						}
					}
				}
			}
		}
	}

	ColumnLayout {
		Layout.fillWidth: true
		Layout.topMargin: Config.layout.padding * 2
		Layout.bottomMargin: Config.layout.padding * 2
		visible: !BluetoothService.enabled
		spacing: Config.layout.spacing

		Text {
			Layout.alignment: Qt.AlignHCenter
			text: Icons.bluetoothOff
			color: Colors.textMuted
			font.family: Fonts.icon
			font.pixelSize: Fonts.clockSize
		}

		Text {
			Layout.alignment: Qt.AlignHCenter
			text: {
				if (BluetoothService.displayStatus === BluetoothService.Status.NoDevice) {
					return "No Bluetooth adapter found";
				}
				if (BluetoothService.displayStatus === BluetoothService.Status.Blocked) {
					return "Bluetooth adapter is blocked";
				}
				return "Bluetooth is turned off";
			}
			color: Colors.text
			font.family: Fonts.text
			font.pixelSize: Fonts.textSize
			font.weight: Font.DemiBold
		}

		Rectangle {
			Layout.alignment: Qt.AlignHCenter
			visible: root.canToggleAdapter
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
				onClicked: BluetoothService.toggle()
			}

			Text {
				id: enableText
				anchors.centerIn: parent
				text: "Enable Bluetooth"
				color: Colors.text
				font.family: Fonts.text
				font.pixelSize: Fonts.textSizeSmall
			}
		}
	}
}
