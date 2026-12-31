pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import qs.config
import qs.services
import qs.components.ui

PanelWindow {
	id: root

	readonly property var current: Notifications.popups[0] ?? null
	readonly property real peekDepth: Math.max(0, Math.min(Notifications.popups.length - 1, Config.notification.peekCount)) * Config.notification.peekOffset

	function resolveTimeout(n) {
		if (!n || n.urgency === NotificationUrgency.Critical || n.expireTimeout === 0) return 0;
		if (n.expireTimeout > 0) return Math.round(n.expireTimeout);
		return n.urgency === NotificationUrgency.Low ? Config.notification.timeoutLow : Config.notification.timeoutNormal;
	}

	function dismissCurrent() {
		Notifications.dismissPopup(root.current?.notification.id);
	}

	visible: Notifications.popups.length > 0
	color: "transparent"
	exclusionMode: ExclusionMode.Ignore
	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
	WlrLayershell.namespace: "wisp-notification-popups"
	anchors { top: true; right: true }
	margins { top: Config.popup.margin; right: Config.popup.margin }
	implicitWidth: Config.notification.width
	implicitHeight: deck.implicitHeight

	onCurrentChanged: {
		hideTimer.stop();
		const ms = resolveTimeout(root.current?.notification ?? null);
		if (ms <= 0) return;
		hideTimer.interval = ms;
		hideTimer.restart();
	}

	Timer {
		id: hideTimer
		onTriggered: root.dismissCurrent()
	}

	Item {
		id: deck
		width: parent.width
		implicitHeight: card.implicitHeight + root.peekDepth

		Repeater {
			model: Config.notification.peekCount

			Rectangle {
				required property int index
				readonly property int depth: Config.notification.peekCount - index

				visible: Notifications.popups.length > depth
				anchors.left: card.left
				anchors.right: card.right
				anchors.leftMargin: depth * Config.notification.peekInset
				anchors.rightMargin: depth * Config.notification.peekInset
				y: depth * Config.notification.peekOffset
				height: card.height
				color: Colors.surface
				border.width: Config.layout.borderWidth
				border.color: Colors.border
				radius: Config.layout.radiusOuter
			}
		}

		NotificationCard {
			id: card
			anchors.top: parent.top
			anchors.left: parent.left
			anchors.right: parent.right
			entry: root.current
			queueCount: Notifications.popups.length
			onDismissed: root.dismissCurrent()
		}
	}
}
