import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services

FocusScope {
	id: root
	
	implicitWidth: Config.menu.widgetWidth
	implicitHeight: layout.implicitHeight

	property string title
	property string icon
	property string headerMeta: ""
	property string status
	property color statusColor: Colors.textMuted
	property bool statusClickable: false
	property var hints: []
	property string escLabel: "close"
	property real bodyPadding: Config.layout.padding
	default property alias content: body.data
	property alias headerContent: customHeader.data

	signal statusClicked()

	component HintItem: Row {
		id: hintItem
		property string key: ""
		property string icon: ""
		required property string label

		spacing: Config.layout.spacingSmall
		Rectangle {
			id: keycap

			color: Colors.surface
			anchors.verticalCenter: parent.verticalCenter
			border.width: Config.layout.borderWidth
			border.color: Colors.border
			radius: Config.layout.radiusSmall
			implicitHeight: keyRow.implicitHeight + Config.layout.paddingSmall
			implicitWidth: keyRow.implicitWidth + Config.layout.padding

			RowLayout {
				id: keyRow
				anchors.centerIn: parent
				spacing: Config.layout.spacingSmall

				Text {
					visible: hintItem.key.length > 0
					text: hintItem.key
					color: Colors.text
					font.family: Fonts.text
					font.pixelSize: Fonts.textSizeSmall
				}

				Text {
					visible: hintItem.icon.length > 0
					text: hintItem.icon
					color: Colors.text
					font.family: Fonts.icon
					font.pixelSize: Fonts.textSize
				}
			}
		}
		Text {
			id: labelText

			text: hintItem.label
			color: Colors.textMuted
			font.family: Fonts.text
			font.pixelSize: Fonts.textSizeSmall
			anchors.verticalCenter: parent.verticalCenter
		}
	}

	Keys.onEscapePressed: function(event) {
		event.accepted = true;
		ShellState.close();
	}

	PopupSurface {
		id: surface

		focus: true

		padding: 0
		anchors.fill: parent
		ColumnLayout {
			id: layout

			width: parent.width
			spacing: 0

			ColumnLayout {
				id: customHeader				
				Layout.fillWidth: true
				visible: customHeader.children.length > 0
			}

			RowLayout {
				id: header

				visible: customHeader.children.length === 0
				Layout.fillWidth: true
				Layout.margins: Config.layout.padding
				spacing: Config.layout.spacing

				Text {
					text: root.icon
					visible: root.icon.length > 0

					font.family: Fonts.icon
					font.pixelSize: Fonts.textIconSize
					color: Colors.text
				}

				Text {
					text: root.title
					font.family: Fonts.text
					font.pixelSize: Fonts.textSize
					color: Colors.text
					Layout.fillWidth: true
				}

				Text {
					text: root.headerMeta
					visible: root.headerMeta.length > 0
					color: Colors.textMuted
					font.family: Fonts.text
					font.pixelSize: Fonts.textSizeSmall
				}

				Rectangle {
					implicitWidth: statusText.implicitWidth + Config.layout.paddingSmall * 2
					implicitHeight: statusText.implicitHeight + Config.layout.spacingSmall * 2
					visible: root.status.length > 0
					color: statusMouse.containsMouse && root.statusClickable ? Colors.surfaceHover : Colors.surface
					border.color: root.statusColor
					border.width: Config.layout.borderWidth
					radius: Config.layout.radiusSmall

					MouseArea {
						id: statusMouse

						anchors.fill: parent
						enabled: root.statusClickable
						hoverEnabled: root.statusClickable
						cursorShape: root.statusClickable ? Qt.PointingHandCursor : Qt.ArrowCursor
						onClicked: root.statusClicked()
					}

					Text {
						id: statusText
						
						text: root.status
						anchors.centerIn: parent
						color: root.statusColor
						font.family: Fonts.text
						font.pixelSize: Fonts.textSizeSmall

					}
				}

			}
			Rectangle {
				id: topDivider

				Layout.fillWidth: true
				implicitHeight: Config.layout.borderWidth
				color: Colors.border
			}

			ColumnLayout {
				id: body
				Layout.fillWidth: true
				spacing: Config.layout.spacing
				Layout.margins: root.bodyPadding
			}				

			Rectangle {
				id: bottomDivider

				Layout.fillWidth: true
				implicitHeight: Config.layout.borderWidth
				color: Colors.border
			}

			RowLayout {
				Layout.fillWidth: true
				Layout.margins: Config.layout.padding
				spacing: Config.layout.spacing

				Flow {
					Layout.fillWidth: true
					spacing: Config.layout.spacing

					Repeater {
						model: root.hints

						delegate: HintItem {
							required property var modelData
							key: modelData.key ?? ""
							icon: modelData.icon ?? ""
							label: modelData.label
						}
					}
				}

				HintItem {
					Layout.alignment: Qt.AlignTop
					key: "Esc"
					label: root.escLabel
				}
			}
		}
	}
}
