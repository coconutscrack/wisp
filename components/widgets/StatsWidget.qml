pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components.ui

WidgetShell {
	id: root

	readonly property string uptimeText: {
		let s = "";
		if (Time.uptimeHours > 0) s += Time.uptimeHours + "h ";
		s += Time.uptimeMinutes + "m";
		if (Time.uptimeHours === 0) s += " " + Time.uptimeSeconds + "s";
		return s;
	}

	function focusContent() {
		root.forceActiveFocus();
	}

	title: "Stats"
	icon: Icons.cpu
	headerMeta: SystemStats.hostname.length > 0
		? SystemStats.user + "@" + SystemStats.hostname
		: SystemStats.user
	bodyPadding: Config.layout.padding
	hints: [{ key: "r", label: "refresh" }]

	Component.onCompleted: {
		SystemStats.refresh();
		Qt.callLater(() => focusContent());
	}

	Keys.onPressed: function(event) {
		if (event.key === Qt.Key_R) {
			event.accepted = true;
			SystemStats.refresh();
		}
	}

	component SectionLabel: Text {
		color: Colors.textMuted
		font.family: Fonts.text
		font.pixelSize: Fonts.textSizeSmall
	}

	component StatRow: RowLayout {
		id: row
		required property string label
		required property string value
		property string sub: ""
		property color valueColor: Colors.text

		Layout.fillWidth: true
		spacing: Config.layout.spacingSmall

		Text {
			text: row.label
			color: Colors.textMuted
			font.family: Fonts.text
			font.pixelSize: Fonts.textSize
		}

		Item { Layout.fillWidth: true }

		Text {
			text: row.value
			color: row.valueColor
			font.family: Fonts.text
			font.pixelSize: Fonts.textSize
			font.weight: Font.DemiBold
		}

		Text {
			visible: row.sub.length > 0
			text: row.sub
			color: Colors.textMuted
			font.family: Fonts.text
			font.pixelSize: Fonts.textSizeSmall
		}
	}

	SectionLabel { text: "RESOURCES" }

	StatRow {
		label: "CPU"
		value: SystemStats.cpuPercent + "%"
		valueColor: SystemStats.cpuPercent >= 85 ? Colors.critical : Colors.text
	}

	StatRow {
		label: "Memory"
		value: SystemStats.memUsedGb.toFixed(1) + " / " + SystemStats.memTotalGb.toFixed(1) + " GB"
		sub: "(" + SystemStats.memPercent + "%)"
		valueColor: SystemStats.memPercent >= 85 ? Colors.warning : Colors.text
	}

	StatRow {
		label: "Temp"
		value: SystemStats.tempC + "\u00b0C"
		valueColor: SystemStats.tempC >= 80 ? Colors.critical : Colors.text
	}

	StatRow {
		label: "Disk /"
		value: SystemStats.diskUsedGb.toFixed(1) + " / " + SystemStats.diskTotalGb.toFixed(1) + " GB"
		sub: "(" + SystemStats.diskPercent + "%)"
		valueColor: SystemStats.diskPercent >= 85 ? Colors.warning : Colors.text
	}

	Rectangle {
		Layout.fillWidth: true
		implicitHeight: Config.layout.borderWidth
		color: Colors.border
	}

	SectionLabel { text: "SYSTEM" }

	StatRow {
		label: "User"
		value: SystemStats.user
	}

	StatRow {
		label: "Distro"
		value: SystemStats.distro
	}

	StatRow {
		label: "WM"
		value: SystemStats.wm
	}

	StatRow {
		label: "Kernel"
		value: SystemStats.kernel
	}

	StatRow {
		label: "Uptime"
		value: root.uptimeText
	}

	StatRow {
		visible: SystemStats.loadAvg.length > 0
		label: "Load"
		value: SystemStats.loadAvg
	}
}
