pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Notifications
import qs.config

PopupSurface {
	id: root

	required property var entry
	required property int queueCount

	readonly property var notif: entry?.notification ?? null
	readonly property bool isCritical: notif?.urgency === NotificationUrgency.Critical

	signal dismissed()

	padding: 0
	implicitHeight: cardLayout.implicitHeight
	border.color: isCritical ? Colors.critical : Colors.border

	ColumnLayout {
		id: cardLayout
		width: parent.width
		spacing: 0

		Rectangle {
			Layout.fillWidth: true
			Layout.margins: Config.layout.borderWidth
			Layout.bottomMargin: 0
			implicitHeight: headerRow.implicitHeight + Config.layout.paddingSmall * 2
			color: root.isCritical ? Qt.alpha(Colors.critical, Config.notification.criticalHeaderAlpha) : "transparent"
			topLeftRadius: Config.layout.radiusOuter - Config.layout.borderWidth
			topRightRadius: Config.layout.radiusOuter - Config.layout.borderWidth

			RowLayout {
				id: headerRow
				anchors.fill: parent
				anchors.leftMargin: Config.layout.padding
				anchors.rightMargin: Config.layout.paddingSmall
				spacing: Config.layout.spacingSmall

				Text {
					Layout.fillWidth: true
					text: (root.notif?.appName || "Notification").toUpperCase()
					textFormat: Text.PlainText
					color: root.isCritical ? Colors.critical : Colors.textMuted
					font.family: Fonts.text
					font.pixelSize: Fonts.textSizeXSmall
					font.weight: Font.DemiBold
					font.letterSpacing: Config.notification.headerLetterSpacing
					elide: Text.ElideRight
				}

				Chip {
					visible: (root.entry?.count ?? 1) > 1
					text: "×" + (root.entry?.count ?? 1)
					bold: true
					textColor: root.isCritical ? Colors.critical : Colors.text
					color: root.isCritical ? Qt.alpha(Colors.critical, Config.notification.criticalBadgeAlpha) : Colors.surface
					border.color: root.isCritical ? Colors.critical : Colors.border
				}

				Chip {
					visible: root.queueCount > 1
					text: "+" + (root.queueCount - 1) + " more"
				}

				Text {
					text: Icons.close
					font.family: Fonts.icon
					font.pixelSize: Fonts.textSize
					color: closeMouse.containsMouse ? Colors.text : Colors.textMuted
					padding: Config.layout.spacingSmall

					MouseArea {
						id: closeMouse
						anchors.fill: parent
						hoverEnabled: true
						cursorShape: Qt.PointingHandCursor
						onClicked: root.dismissed()
					}
				}
			}
		}

		Rectangle {
			Layout.fillWidth: true
			Layout.leftMargin: Config.layout.borderWidth
			Layout.rightMargin: Config.layout.borderWidth
			implicitHeight: Config.layout.borderWidth
			color: root.isCritical ? Qt.alpha(Colors.critical, Config.notification.criticalDividerAlpha) : Colors.border
		}

		ColumnLayout {
			Layout.fillWidth: true
			Layout.margins: Config.layout.padding
			spacing: Config.layout.spacing

			RowLayout {
				Layout.fillWidth: true
				spacing: Config.layout.spacing

				Image {
					visible: (root.notif?.image ?? "").length > 0
					Layout.alignment: Qt.AlignTop
					Layout.preferredWidth: Config.notification.imageSize
					Layout.preferredHeight: Config.notification.imageSize
					source: root.notif?.image ?? ""
					fillMode: Image.PreserveAspectCrop
					asynchronous: true
				}

				ColumnLayout {
					Layout.fillWidth: true
					spacing: Config.layout.spacingSmall

					Text {
						Layout.fillWidth: true
						visible: text.length > 0
						text: root.notif?.summary ?? ""
						textFormat: Text.PlainText
						color: Colors.text
						font.family: Fonts.text
						font.pixelSize: Fonts.textSize
						font.weight: Font.DemiBold
						wrapMode: Text.Wrap
						maximumLineCount: Config.notification.summaryMaxLines
						elide: Text.ElideRight
					}

					Text {
						Layout.fillWidth: true
						visible: text.length > 0
						text: root.notif?.body ?? ""
						textFormat: Text.PlainText
						color: Colors.textMuted
						font.family: Fonts.text
						font.pixelSize: Fonts.textSizeSmall
						wrapMode: Text.Wrap
						maximumLineCount: Config.notification.bodyMaxLines
						elide: Text.ElideRight
					}
				}
			}

			RowLayout {
				Layout.fillWidth: true
				spacing: Config.layout.spacing

				RowLayout {
					spacing: Config.layout.spacingSmall
					Chip { text: "Super"; icon: Icons.backspace; textColor: Colors.text }
					Text {
						text: "hide"
						color: Colors.textMuted
						font.family: Fonts.text
						font.pixelSize: Fonts.textSizeXSmall
					}
				}

				RowLayout {
					visible: root.queueCount > 1
					spacing: Config.layout.spacingSmall
					Chip { text: "Super"; icon: Icons.shift + Icons.backspace; textColor: Colors.text }
					Text {
						text: "hide all"
						color: Colors.textMuted
						font.family: Fonts.text
						font.pixelSize: Fonts.textSizeXSmall
					}
				}

				Item { Layout.fillWidth: true }
			}
		}
	}
}
