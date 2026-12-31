pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs.config
import qs.services
import qs.components.ui

WidgetShell {
	id: root

	readonly property bool isCharging: Battery.state === UPowerDeviceState.Charging
		|| Battery.state === UPowerDeviceState.FullyCharged
	readonly property bool isLow: !isCharging && Battery.chargePercentage <= 20

	readonly property string stateText: {
		switch (Battery.state) {
			case UPowerDeviceState.Charging:         return "Charging";
			case UPowerDeviceState.PendingCharge:    return "Pending Charge";
			case UPowerDeviceState.Discharging:      return isLow ? "Low Battery" : "Discharging";
			case UPowerDeviceState.Empty:            return "Empty";
			case UPowerDeviceState.FullyCharged:     return "Fully Charged";
			case UPowerDeviceState.PendingDischarge: return "Pending Discharge";
			default:                                 return "Unknown";
		}
	}

	readonly property string etaText: {
		switch (Battery.state) {
			case UPowerDeviceState.Charging:
				return Battery.timeToFull === 0 ? "estimating…" : "full in " + formatDuration(Battery.timeToFull);
			case UPowerDeviceState.PendingCharge:
				return Battery.timeToFull === 0 ? "" : "full in " + formatDuration(Battery.timeToFull);
			case UPowerDeviceState.Discharging:
				return Battery.timeToEmpty === 0 ? "estimating…" : formatDuration(Battery.timeToEmpty) + " left";
			case UPowerDeviceState.PendingDischarge:
				return Battery.timeToEmpty === 0 ? "" : formatDuration(Battery.timeToEmpty) + " left";
			case UPowerDeviceState.Empty:
				return "empty";
			case UPowerDeviceState.FullyCharged:
				return "100% charged";
			default:
				return "";
		}
	}

	readonly property var profiles: [
		{ label: "Saver",    profile: PowerProfile.PowerSaver,  icon: Icons.leaf },
		{ label: "Balanced", profile: PowerProfile.Balanced,    icon: Icons.scale },
		...(PowerProfiles.hasPerformanceProfile ? [
			{ label: "Perf", profile: PowerProfile.Performance, icon: Icons.zap }
		] : [])
	]

	readonly property var stats: [
		{
			label: (Battery.state === UPowerDeviceState.Charging || Battery.state === UPowerDeviceState.PendingDischarge)
				? "CHARGE" : "DRAW",
			value: Battery.wattage.toFixed(1) + "W"
		},
		{
			label: "HEALTH",
			value: Battery.health + "%"
		},
		{
			label: "CAPACITY",
			value: UPower.displayDevice.energyCapacity.toFixed(1) + "Wh"
		}
	]

	function formatDuration(seconds) {
		let mins = Math.trunc(seconds / 60);
		const hours = Math.trunc(mins / 60);
		mins -= hours * 60;
		return hours > 0 ? hours + "h " + mins + "m" : mins + "m";
	}

	function cycleProfile(delta) {
		const count = profiles.length;
		if (count === 0) return;
		const idx = profiles.findIndex(p => p.profile === PowerProfiles.profile);
		const next = ((idx < 0 ? 0 : idx) + delta + count) % count;
		PowerProfiles.profile = profiles[next].profile;
	}

	function focusContent() {
		root.forceActiveFocus();
	}

	title: "Battery"
	icon: {
		if (isCharging) return Icons.batteryCharging;
		if (Battery.chargePercentage <= 20) return Icons.batteryLow;
		if (Battery.chargePercentage <= 60) return Icons.batteryMedium;
		return Icons.batteryFull;
	}
	bodyPadding: Config.layout.padding
	hints: [{ key: "h / l", label: "cycle profile" }]

	Component.onCompleted: Qt.callLater(() => focusContent())

	Keys.onPressed: function(event) {
		switch (event.key) {
			case Qt.Key_L:
			case Qt.Key_Right:
			case Qt.Key_J:
			case Qt.Key_Down:
			case Qt.Key_Tab:
				event.accepted = true;
				root.cycleProfile(1);
				break;
			case Qt.Key_H:
			case Qt.Key_Left:
			case Qt.Key_K:
			case Qt.Key_Up:
			case Qt.Key_Backtab:
				event.accepted = true;
				root.cycleProfile(-1);
				break;
		}
	}

	RowLayout {
		Layout.fillWidth: true
		spacing: Config.layout.spacing

		Text {
			text: Battery.chargePercentage + "%"
			color: root.isLow ? Colors.critical : Colors.text
			font.family: Fonts.text
			font.pixelSize: Fonts.clockSize + 6
			font.weight: Font.Bold
		}

		Item { Layout.fillWidth: true }

		ColumnLayout {
			spacing: 2

			Text {
				Layout.alignment: Qt.AlignRight
				text: root.stateText
				color: root.isCharging ? Colors.success : (root.isLow ? Colors.critical : Colors.text)
				font.family: Fonts.text
				font.pixelSize: Fonts.textSize
				font.weight: Font.DemiBold
			}

			Text {
				Layout.alignment: Qt.AlignRight
				visible: text.length > 0
				text: root.etaText
				color: Colors.textMuted
				font.family: Fonts.text
				font.pixelSize: Fonts.textSizeSmall
			}
		}
	}

	Rectangle {
		Layout.fillWidth: true
		implicitHeight: Config.popup.trackHeight
		radius: Config.layout.radiusSmall
		color: Colors.surface

		Rectangle {
			height: parent.height
			radius: parent.radius
			color: root.isCharging ? Colors.success : (root.isLow ? Colors.critical : Colors.text)
			width: Math.max(height, parent.width * Math.max(0, Math.min(1, Battery.chargePercentage / 100)))
		}
	}

	RowLayout {
		Layout.fillWidth: true
		spacing: Config.layout.spacingSmall

		Repeater {
			model: root.stats

			Rectangle {
				id: statTile
				required property var modelData

				Layout.fillWidth: true
				color: Colors.surface
				border.width: Config.layout.borderWidth
				border.color: Colors.border
				radius: Config.layout.radiusInner
				implicitHeight: tileCol.implicitHeight + Config.layout.paddingSmall * 2

				ColumnLayout {
					id: tileCol
					anchors.fill: parent
					anchors.margins: Config.layout.paddingSmall
					spacing: 2

					Text {
						text: statTile.modelData.label
						color: Colors.textMuted
						font.family: Fonts.text
						font.pixelSize: Fonts.textSizeSmall
					}

					Text {
						text: statTile.modelData.value
						color: Colors.text
						font.family: Fonts.text
						font.pixelSize: Fonts.textSize
						font.weight: Font.DemiBold
					}
				}
			}
		}
	}

	Rectangle {
		Layout.fillWidth: true
		implicitHeight: Config.layout.borderWidth
		color: Colors.border
	}

	Text {
		text: "POWER PROFILE"
		color: Colors.textMuted
		font.family: Fonts.text
		font.pixelSize: Fonts.textSizeSmall
	}

	RowLayout {
		Layout.fillWidth: true
		spacing: Config.layout.spacingSmall

		Repeater {
			model: root.profiles

			Rectangle {
				id: profPill
				required property var modelData

				readonly property bool active: modelData.profile === PowerProfiles.profile

				Layout.fillWidth: true
				color: active ? Colors.selection : (profMouse.containsMouse ? Colors.surfaceHover : Colors.surface)
				border.width: Config.layout.borderWidth
				border.color: active ? Colors.borderFocused : Colors.border
				radius: Config.layout.radiusInner
				implicitHeight: profCol.implicitHeight + Config.layout.paddingSmall * 2

				MouseArea {
					id: profMouse
					anchors.fill: parent
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					onClicked: PowerProfiles.profile = profPill.modelData.profile
				}

				ColumnLayout {
					id: profCol
					anchors.centerIn: parent
					spacing: Config.layout.spacingSmall

					Text {
						Layout.alignment: Qt.AlignHCenter
						text: profPill.modelData.icon
						color: profPill.active ? Colors.text : Colors.textMuted
						font.family: Fonts.icon
						font.pixelSize: Fonts.textIconSize
					}

					Text {
						Layout.alignment: Qt.AlignHCenter
						text: profPill.modelData.label
						color: profPill.active ? Colors.text : Colors.textMuted
						font.family: Fonts.text
						font.pixelSize: Fonts.textSizeSmall
						font.weight: profPill.active ? Font.DemiBold : Font.Normal
					}
				}
			}
		}
	}
}
