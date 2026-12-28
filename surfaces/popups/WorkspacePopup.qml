pragma ComponentBehavior: Bound

import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import Quickshell
import qs.config
import qs.services
import qs.components.ui

PanelWindow {
	id: root

	property bool open: false
	readonly property var workspaces: Hyprland.workspaces.values.filter((ws) => ws.id > 0 && (ws.focused || ws.toplevels.values.length > 0)).sort((a, b) => a.id - b.id)

	mask: Region {}
	visible: root.open
	color: "transparent"
	exclusionMode: ExclusionMode.Ignore
	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
	WlrLayershell.namespace: "wisp-workspace-popup"
	anchors {
		top: true
		left: true
		right: true
	}
	margins.top: Config.popup.margin
	implicitHeight: Config.popup.pillHeight

	Connections {
		target: FocusedWorkspace

		function onWsIdChanged() {
			if (FocusedWorkspace.wsId <= 0) return
			root.open = true
			hideTimer.restart()
		}
	}

	Timer {
		id: hideTimer
		interval: Config.popup.timeout
		onTriggered: root.open = false
	}

	PopupSurface {
		id: surface

		anchors.horizontalCenter: parent.horizontalCenter
		padding: Config.layout.paddingSmall
		height: parent.height

		Row {
			spacing: Config.layout.spacingSmall
			height: parent.height
			Repeater {
				model: root.workspaces

				Rectangle {
					required property HyprlandWorkspace modelData
					
					implicitWidth:  Math.max(implicitHeight, label.implicitWidth + Config.layout.padding) 
					implicitHeight: parent.height

					radius: Config.layout.radiusInner
					
					color: modelData.focused ? Colors.selection : "transparent"

					Text{
						id: label

						text: modelData.id
						font.family: Fonts.text
						font.pixelSize: Fonts.textSize
						font.weight: modelData.focused ? Font.DemiBold : Font.Normal
						color: {
							if (modelData.focused) return Colors.text;
							if (modelData.urgent) return Colors.critical;
							return Colors.textMuted;
						}
						anchors.centerIn: parent
					}
				}
			}
		}
	}
}
