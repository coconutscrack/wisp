import QtQuick
import QtQuick.Layouts
import qs.config

Rectangle {
	id: root
	
	property string icon
	property bool flat: false
	property string placeholder
	property alias text: field.text
	property alias echoMode: field.echoMode
	readonly property alias input: field

	signal accepted()
	signal cancelled()

	function focusInput() {
		field.forceActiveFocus()
	}
	function clear() {
		field.clear()
	}

	color: flat ? "transparent" : Colors.surface
	radius: Config.layout.radiusInner
	border.width: flat ? 0 : Config.layout.borderWidth
	border.color: field.activeFocus? Colors.borderFocused : Colors.border
	implicitHeight: root.flat ? Math.max(iconText.implicitHeight, field.implicitHeight) : Config.layout.rowHeight
	clip: true

	MouseArea {
		anchors.fill: parent
		cursorShape: Qt.IBeamCursor
		onClicked: field.forceActiveFocus()
	}

	RowLayout {
		anchors.fill: parent
		anchors.leftMargin: root.flat ? 0 : Config.layout.padding
		anchors.rightMargin: root.flat ? 0 : Config.layout.padding
		spacing: Config.layout.spacing

		Text {
			id: iconText

			text: root.icon

			visible: root.icon.length > 0
			color: Colors.textMuted
			font.family: Fonts.icon
			font.pixelSize: Fonts.textIconSize
		}

		TextInput {
			id: field

			Layout.fillWidth: true
			Layout.fillHeight: true
			verticalAlignment: TextInput.AlignVCenter
			clip: true
			color: Colors.text
			selectionColor: Colors.selection
			selectedTextColor: Colors.text
			selectByMouse: true
			font.family: Fonts.text
			font.pixelSize: Fonts.textSize
			onAccepted: root.accepted()
			Keys.onEscapePressed: function(event) {
				event.accepted = true
					root.cancelled()
			}

			Text {
				id: placeholderText
		
				text: root.placeholder
				color: Colors.textMuted
				font.family: Fonts.text
				font.pixelSize: Fonts.textSize
				anchors.fill: field
				verticalAlignment: Text.AlignVCenter
				elide: Text.ElideRight
				visible: field.text.length === 0 && root.placeholder.length > 0
			}
		}
	}
}
