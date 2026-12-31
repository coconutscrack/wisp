import QtQuick
import QtQuick.Layouts
import qs.config

Rectangle {
	id: root

	property string text: ""
	property string icon: ""
	property color textColor: Colors.textMuted
	property bool bold: false

	color: Colors.surface
	border.width: Config.layout.borderWidth
	border.color: Colors.border
	radius: Config.layout.radiusSmall
	implicitWidth: row.implicitWidth + Config.layout.paddingSmall
	implicitHeight: row.implicitHeight + Config.layout.paddingSmall

	RowLayout {
		id: row
		anchors.centerIn: parent
		spacing: Config.layout.spacingSmall

		Text {
			visible: root.text.length > 0
			text: root.text
			textFormat: Text.PlainText
			color: root.textColor
			font.family: Fonts.text
			font.pixelSize: Fonts.textSizeXSmall
			font.weight: root.bold ? Font.DemiBold : Font.Normal
		}

		Text {
			visible: root.icon.length > 0
			text: root.icon
			color: root.textColor
			font.family: Fonts.icon
			font.pixelSize: Fonts.textSizeSmall
			font.letterSpacing: 2
		}
	}
}
