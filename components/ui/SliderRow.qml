import QtQuick
import QtQuick.Layouts
import qs.config

RowLayout {
	id: root
	
	property string icon
	property color iconColor: Colors.text
	property color fillColor: Colors.text
	property real value: 0
	property string label: Math.round(value * 100) + "%"
	
	spacing: Config.layout.spacing

	TextMetrics {
		id: labelMetrics
		font.family: Fonts.text
		font.pixelSize: Fonts.textSizeSmall
		text: "100%"
	}

	Text {
		text: root.icon
		visible: root.icon.length > 0
		color: root.iconColor
		font.family: Fonts.icon
		font.pixelSize: Fonts.textIconSize
	}

	Rectangle {
		Layout.fillWidth: true
		implicitHeight: Config.popup.trackHeight
		radius: Config.layout.radiusSmall
		color: Colors.surface

		Rectangle {
			height: parent.height
			width: Math.max(0, Math.min(1, root.value)) * parent.width
			radius: parent.radius
			color: root.fillColor
		}
	}

	Text {
		text: root.label
		font.family: Fonts.text
		font.pixelSize: Fonts.textSizeSmall
		color: Colors.textMuted
		horizontalAlignment: Text.AlignRight
		Layout.minimumWidth: labelMetrics.width
	}
}
