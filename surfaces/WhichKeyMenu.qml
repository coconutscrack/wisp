pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Quickshell.Services.UPower
import qs.config
import qs.services
import qs.components.ui

WidgetShell {
	id: root

	readonly property MprisPlayer activePlayer: Mpris.players.values.find(player => player.isPlaying) ?? Mpris.players.values[0] ?? null
	readonly property var telemetry: [
		...(Battery.isLaptopBattery ? [{
			label: "BAT",
			valueText: Battery.chargePercentage + "%",
			ratio: Battery.chargePercentage / 100,
			fillColor: Battery.chargePercentage <= 20 ? Colors.critical : Colors.text
		}] : []),
		{
			label: "CPU",
			valueText: SystemStats.cpuPercent + "%",
			ratio: SystemStats.cpuPercent / 100,
			fillColor: SystemStats.cpuPercent >= 85 ? Colors.critical : Colors.text
		},
		{
			label: "RAM",
			valueText: SystemStats.memPercent + "%",
			ratio: SystemStats.memPercent / 100,
			fillColor: SystemStats.memPercent >= 85 ? Colors.warning : Colors.text
		},
		{
			label: "TMP",
			valueText: SystemStats.tempC + "\u00b0",
			ratio: Math.min(1, SystemStats.tempC / 100),
			fillColor: SystemStats.tempC >= 80 ? Colors.critical : Colors.text
		}
	]
	readonly property var entries: [
		{
			key: "w",
			label: "Wi-Fi",
			icon: Wifi.enabled ? Icons.wifi: Icons.wifiOff,
			status: Wifi.connectedNetwork?.name ?? (Wifi.enabled ? "On" : "Off"),
			active: Wifi.connectedNetwork !== null,
			widget: ShellState.Widget.Wifi
		},
		{
			key: "b",
			label: "Bluetooth",
			icon: BluetoothService.enabled ? Icons.bluetooth : Icons.bluetoothOff,
			status: BluetoothService.connectedDevices[0]?.name ?? (BluetoothService.enabled ? "On" : "Off"),
			active: BluetoothService.connectedDevices.length > 0,
			widget: ShellState.Widget.Bluetooth
		},
		...(Battery.isLaptopBattery ? [{
			key: "e",
			label: "Battery",
			icon: Icons.battery,
			status: PowerProfiles.profile === PowerProfile.PowerSaver
				? "Saver"
				: (PowerProfiles.profile === PowerProfile.Performance ? "Perf" : "Balanced"),
			active: false,
			widget: ShellState.Widget.Battery
		}] : []),
		{
			key: "p",
			label: "Power",
			icon: Icons.power,
			status: "",
			active: false,
			widget: ShellState.Widget.Power
		},
		{
			key: "t",
			label: "Theme",
			icon: Icons.palette,
			status: Theme.current.metadata.name,
			active: false,
			widget: ShellState.Widget.Theme
		},
		{
			key: "i",
			label: "Wallpaper",
			icon: Icons.image,
			status: "",
			active: false,
			widget: ShellState.Widget.Wallpaper
		},
		{
			key: "d",
			label: "Todo",
			icon: Icons.todo,
			status: "",
			active: false,
			widget: ShellState.Widget.Todo
		},
		{
			key: "n",
			label: "Alerts",
			icon: StateStore.dnd ? Icons.bellOff : Icons.bell,
			status: StateStore.dnd ? "DND" : (Notifications.count > 0 ? String(Notifications.count) : "On"),
			active: !StateStore.dnd,
			widget: ShellState.Widget.Alerts
		},
		{
			key: "m",
			label: "Media",
			icon: Icons.music,
			status: root.activePlayer ? (root.activePlayer.isPlaying ? "Playing" : "Paused") : "Silent",
			active: root.activePlayer?.isPlaying ?? false,
			widget: ShellState.Widget.Media
		},
		{
			key: "s",
			label: "Stats",
			icon: Icons.cpu,
			status: "",
			active: false,
			widget: ShellState.Widget.Stats
		}
	]

	width: Config.menu.menuWidth
	bodyPadding: Config.layout.paddingSmall

	Keys.onPressed: function(event) {
		if (event.key === Qt.Key_Space) {
			if (root.activePlayer?.canTogglePlaying) {
				root.activePlayer.togglePlaying();
			}
			event.accepted = true;
			return;
		}

		if (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) return;

		const eventChar = event.text.toLowerCase();
		if (eventChar.length !== 1) return;

		const entry = root.entries.find(e => e.key === eventChar);
		if (!entry) return;

		event.accepted = true;
		ShellState.openWidget(entry.widget);
	}

	headerContent: ColumnLayout {
		Layout.fillWidth: true
		Layout.margins: Config.layout.padding
		spacing: Config.layout.spacing

		RowLayout {
			Layout.fillWidth: true

			Text {
				text: Qt.formatDateTime(Time.date, "hh:mm")
				color: Colors.text
				font.family: Fonts.text
				font.pixelSize: Fonts.clockSize
				font.weight: Font.Bold
			}

			Item {
				Layout.fillWidth: true
			}

			Text {
				text: Qt.formatDateTime(Time.date, "ddd d MMM")
				color: Colors.textMuted
				font.family: Fonts.text
				font.pixelSize: Fonts.textSizeSmall
				Layout.alignment: Qt.AlignBottom
			}
		}

		RowLayout {
			Layout.fillWidth: true
			spacing: Config.layout.spacingSmall

			Repeater {
				model: root.telemetry

				Rectangle {
					id: tile
					required property var modelData

					Layout.fillWidth: true
					color: Colors.surface
					radius: Config.layout.radiusSmall
					implicitHeight: tileCol.implicitHeight + Config.layout.paddingSmall * 2

					ColumnLayout {
						id: tileCol
						anchors.fill: parent
						anchors.margins: Config.layout.paddingSmall
						spacing: Config.layout.spacingSmall

						RowLayout {
							Layout.fillWidth: true

							Text {
								text: tile.modelData.label
								color: Colors.textMuted
								font.family: Fonts.text
								font.pixelSize: Fonts.textSizeSmall
							}

							Item {
								Layout.fillWidth: true
							}

							Text {
								text: tile.modelData.valueText
								color: tile.modelData.fillColor
								font.family: Fonts.text
								font.pixelSize: Fonts.textSizeSmall
								font.weight: Font.DemiBold
							}
						}

						Rectangle {
							Layout.fillWidth: true
							implicitHeight: 3
							radius: 2
							color: Colors.selection

							Rectangle {
								height: parent.height
								radius: parent.radius
								color: tile.modelData.fillColor
								width: parent.width * Math.max(0, Math.min(1, tile.modelData.ratio))
							}
						}
					}
				}
			}
		}

		Rectangle {
			Layout.fillWidth: true
			visible: root.activePlayer !== null
			color: npMouse.containsMouse ? Colors.surfaceHover : Colors.surface
			border.width: Config.layout.borderWidth
			border.color: Colors.border
			radius: Config.layout.radiusInner
			implicitHeight: npRow.implicitHeight + Config.layout.paddingSmall * 2

			MouseArea {
				id: npMouse
				anchors.fill: parent
				hoverEnabled: true
				cursorShape: Qt.PointingHandCursor
				onClicked: {
					if (root.activePlayer?.canTogglePlaying) {
						root.activePlayer.togglePlaying();
					}
				}
			}

			RowLayout {
				id: npRow
				anchors.fill: parent
				anchors.leftMargin: Config.layout.paddingSmall
				anchors.rightMargin: Config.layout.paddingSmall
				spacing: Config.layout.spacing

				Text {
					text: root.activePlayer?.isPlaying ? Icons.play : Icons.pause
					color: root.activePlayer?.isPlaying ? Colors.accent : Colors.textMuted
					font.family: Fonts.icon
					font.pixelSize: Fonts.textIconSize
				}

				Text {
					Layout.fillWidth: true
					elide: Text.ElideRight
					color: root.activePlayer?.isPlaying ? Colors.text : Colors.textMuted
					font.family: Fonts.text
					font.pixelSize: Fonts.textSizeSmall
					text: {
						const p = root.activePlayer;
						if (!p) return "";
						return p.trackArtist ? p.trackArtist + " — " + p.trackTitle : p.trackTitle;
					}
				}

				Rectangle {
					color: Colors.background
					border.width: Config.layout.borderWidth
					border.color: Colors.border
					radius: Config.layout.radiusSmall
					implicitWidth: spaceText.implicitWidth + Config.layout.paddingSmall
					implicitHeight: spaceText.implicitHeight + Config.layout.spacingSmall

					Text {
						id: spaceText
						text: "Space"
						anchors.centerIn: parent
						color: root.activePlayer?.isPlaying ? Colors.text : Colors.textMuted
						font.family: Fonts.text
						font.pixelSize: Fonts.textSizeSmall
					}
				}
			}
		}
	}

	ColumnLayout {
		Layout.fillWidth: true
		spacing: Config.layout.spacingSmall

		Repeater {
			model: root.entries

			Rectangle {
				id: row
				required property var modelData

				Layout.fillWidth: true
				implicitHeight: Config.menu.rowHeight
				radius: Config.layout.radiusInner
				color: rowMouse.containsMouse ? Colors.surfaceHover : "transparent"

				MouseArea {
					id: rowMouse
					anchors.fill: parent
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					onClicked: ShellState.openWidget(row.modelData.widget)
				}

				RowLayout {
					anchors.fill: parent
					anchors.leftMargin: Config.layout.paddingSmall
					anchors.rightMargin: Config.layout.paddingSmall
					spacing: Config.layout.spacing

					Rectangle {
						Layout.preferredWidth: Fonts.textIconSize + Config.layout.spacingSmall
						Layout.preferredHeight: Fonts.textIconSize + Config.layout.spacingSmall
						color: Colors.surface
						border.width: Config.layout.borderWidth
						border.color: Colors.border
						radius: Config.layout.radiusSmall

						Text {
							anchors.centerIn: parent
							text: row.modelData.key
							color: Colors.text
							font.family: Fonts.text
							font.pixelSize: Fonts.textSizeSmall
							font.weight: Font.DemiBold
						}
					}

					Text {
						text: row.modelData.icon
						color: Colors.text
						font.family: Fonts.icon
						font.pixelSize: Fonts.textIconSize
					}

					Text {
						text: row.modelData.label
						color: Colors.text
						font.family: Fonts.text
						font.pixelSize: Fonts.textSize
					}

					Text {
						Layout.fillWidth: true
						horizontalAlignment: Text.AlignRight
						elide: Text.ElideRight
						text: row.modelData.status
						color: row.modelData.active ? Colors.success : Colors.textMuted
						font.family: Fonts.text
						font.pixelSize: Fonts.textSizeSmall
					}
				}
			}
		}
	}
}
