pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import qs.config
import qs.services
import qs.components.ui

WidgetShell {
	id: root

	function relativeTime(ts) {
		const s = Math.max(0, Math.floor(((Time.date.getTime() || Date.now()) - ts) / 1000));
		return s < 60 ? "now" : s < 3600 ? Math.floor(s / 60) + "m" : s < 86400 ? Math.floor(s / 3600) + "h" : Math.floor(s / 86400) + "d";
	}

	function focusContent() { alertList.forceActiveFocus(); }

	title: "Alerts"
	icon: StateStore.dnd ? Icons.bellOff : Icons.bell
	headerMeta: Notifications.count > 0 ? String(Notifications.count) : ""
	status: StateStore.dnd ? "DND" : "On"
	statusColor: StateStore.dnd ? Colors.critical : Colors.success
	statusClickable: true
	bodyPadding: Config.layout.paddingSmall
	hints: Notifications.count > 0
		? [{ icon: Icons.arrowUpDown, label: "nav" }, { key: "x", label: "dismiss" }, { key: "X", label: "clear" }, { key: "t", label: "dnd" }]
		: [{ key: "t", label: "dnd" }]

	onStatusClicked: Notifications.toggleDnd()
	Component.onCompleted: Qt.callLater(() => focusContent())

	Keys.onPressed: function(event) {
		if (event.key === Qt.Key_T) {
			event.accepted = true;
			Notifications.toggleDnd();
		} else if (event.key === Qt.Key_X) {
			event.accepted = true;
			if (event.modifiers & Qt.ShiftModifier) Notifications.clearAll();
			else Notifications.dismiss(Notifications.history[alertList.currentIndex]?.notification.id);
		}
	}

	KeyList {
		id: alertList
		Layout.fillWidth: true
		implicitHeight: count === 0 ? Config.layout.rowHeight : Math.min(contentHeight, Config.notification.alertsMaxHeight)
		emptyText: StateStore.dnd ? "No notifications (DND)" : "No notifications"
		highlight: Item {}
		model: ScriptModel { values: Notifications.history }

		delegate: Rectangle {
			id: row
			required property var modelData
			required property int index

			readonly property var notif: modelData.notification
			readonly property bool isSelected: ListView.isCurrentItem
			readonly property bool isCritical: notif.urgency === NotificationUrgency.Critical

			width: alertList.width
			implicitHeight: rowCol.implicitHeight + Config.layout.paddingSmall * 2
			radius: Config.layout.radiusInner
			color: isSelected ? Colors.selection
				: isCritical ? Qt.alpha(Colors.critical, Config.notification.criticalHeaderAlpha)
				: rowMouse.containsMouse ? Colors.surfaceHover : "transparent"
			border.width: isCritical ? Config.layout.borderWidth : 0
			border.color: Colors.critical

			MouseArea {
				id: rowMouse
				anchors.fill: parent
				hoverEnabled: true
				acceptedButtons: Qt.RightButton
				onEntered: alertList.currentIndex = row.index
				onClicked: Notifications.dismiss(row.notif.id)
			}

			ColumnLayout {
				id: rowCol
				anchors.fill: parent
				anchors.margins: Config.layout.paddingSmall
				spacing: Config.layout.spacingSmall

				RowLayout {
					Layout.fillWidth: true
					spacing: Config.layout.spacingSmall

					Text {
						Layout.fillWidth: true
						text: (row.notif.appName || "Notification").toUpperCase()
						textFormat: Text.PlainText
						color: row.isCritical ? Colors.critical : Colors.textMuted
						font { family: Fonts.text; pixelSize: Fonts.textSizeXSmall; weight: Font.DemiBold; letterSpacing: Config.notification.headerLetterSpacing }
						elide: Text.ElideRight
					}

					Chip {
						visible: row.modelData.count > 1
						text: "×" + row.modelData.count
						bold: true
						textColor: row.isCritical ? Colors.critical : Colors.text
						color: row.isCritical ? Qt.alpha(Colors.critical, Config.notification.criticalBadgeAlpha) : Colors.surface
						border.color: row.isCritical ? Colors.critical : Colors.border
					}

					Text {
						text: root.relativeTime(row.modelData.arrivalTimestamp)
						color: Colors.textMuted
						font { family: Fonts.text; pixelSize: Fonts.textSizeXSmall }
					}
				}

				Text {
					Layout.fillWidth: true
					visible: text.length > 0
					text: row.notif.summary
					textFormat: Text.PlainText
					color: Colors.text
					font { family: Fonts.text; pixelSize: Fonts.textSize; weight: Font.DemiBold }
					wrapMode: Text.Wrap
					maximumLineCount: row.isSelected ? Config.notification.summaryMaxLines : 1
					elide: Text.ElideRight
				}

				Text {
					Layout.fillWidth: true
					visible: text.length > 0
					text: row.notif.body
					textFormat: Text.PlainText
					color: Colors.textMuted
					font { family: Fonts.text; pixelSize: Fonts.textSizeSmall }
					wrapMode: Text.Wrap
					maximumLineCount: row.isSelected ? 0x7fffffff : 1
					elide: row.isSelected ? Text.ElideNone : Text.ElideRight
				}
			}
		}
	}
}
