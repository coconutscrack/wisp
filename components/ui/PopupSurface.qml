import QtQuick
import qs.config

Rectangle {
	id: root

	property real padding: Config.layout.padding

	color: Colors.background
	border.width: Config.layout.borderWidth
	border.color: Colors.border
	radius: Config.layout.radiusOuter

	implicitWidth: inner.childrenRect.width + padding * 2
	implicitHeight: inner.childrenRect.height + padding * 2

	default property alias content: inner.data
	Item {
		id: inner

		anchors.fill: parent
		anchors.margins: root.padding
	}
}
