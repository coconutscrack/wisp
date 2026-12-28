pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

PanelWindow {
	id: root

	readonly property Item activeView: ShellState.menuOpen ? whichKey : widgetHost

	visible: ShellState.overlayOpen
	color: "transparent"
	exclusionMode: ExclusionMode.Ignore
	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.keyboardFocus: root.visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
	WlrLayershell.namespace: "wisp-overlay"

	anchors {
		top: true
		bottom: true
		left: true
		right: true
	}

	MouseArea {
		anchors.fill: parent
		onClicked: ShellState.close()
	}

	MouseArea {
		anchors.fill: root.activeView
	}

	function focusActive() {
		if (!root.visible) return;
		if (ShellState.menuOpen) {
			whichKey.forceActiveFocus();
		} else if (ShellState.widgetOpen) {
			widgetHost.focusWidget();
		}
	}

	onVisibleChanged: {
		if (visible) Qt.callLater(() => root.focusActive());
	}

	Connections {
		target: ShellState
		function onActiveWidgetChanged() {
			if (root.visible) Qt.callLater(() => root.focusActive());
		}
	}

	WhichKeyMenu {
		id: whichKey

		visible: ShellState.menuOpen
		focus: visible
		anchors.right: parent.right
		anchors.bottom: parent.bottom
		anchors.margins: Config.popup.margin
		Keys.onEscapePressed: ShellState.close()
		Window.onActiveChanged: if (Window.active && visible) forceActiveFocus()
	}

	WidgetHost {
		id: widgetHost

		visible: ShellState.widgetOpen
		focus: visible
		width: ShellState.centeredWidget ? Config.menu.centeredWidth : Config.menu.widgetWidth
		x: ShellState.centeredWidget ? Math.round((parent.width - width) / 2) : parent.width - width - Config.popup.margin
		y: ShellState.centeredWidget ? Math.round((parent.height - height) / 2) : parent.height - height - Config.popup.margin
		Keys.onEscapePressed: ShellState.close()
		Window.onActiveChanged: if (Window.active && visible) focusWidget()
	}
}
