pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.services

Singleton {
	id: root

	NotificationServer {
		keepOnReload: true
		persistenceSupported: true
		bodySupported: true
		actionsSupported: true
		imageSupported: true

		onNotification: function(notification) {
			const newEntry =	{
			  notification, 
				arrivalTimestamp: Date.now()
			};
			
			if (!notification.transient) root.history = [ newEntry, ...root.history ];
			if (!StateStore.dnd || notification.urgency === NotificationUrgency.Critical) {
				root.popups = [ newEntry, ...root.popups ].slice(0, 4);
			}

			notification.closed.connect(
				(reason) => {
					if (reason !== NotificationCloseReason.Expired) {
						root.history = root.history.filter((entry) => entry.notification.id !== notification.id);
					}
					root.popups = root.popups.filter((entry) => entry.notification.id !== notification.id);
				}
			)

			notification.tracked = true;
		}
	}

	property var history: []
	property var popups: []
	readonly property int count: history.length

	function dismissPopup(id) {
		root.popups = root.popups.filter((entry) => entry.notification.id !== id);
	}

	function dismiss(id) {
		const entry = root.history.find((entry) => entry.notification.id === id) ?? root.popups.find((entry) => entry.notification.id === id);
		entry?.notification.dismiss();
		root.history = root.history.filter((entry) => entry.notification.id !== id);
		root.popups = root.popups.filter((entry) => entry.notification.id !== id);
	}

	function clearAll() {
		const tmpHistory = root.history;
		const tmpPopups = root.popups.filter((entry) =>entry.notification.transient);

		root.history = [];
		root.popups = [];	

		tmpHistory.forEach((entry) => entry.notification.dismiss());
		tmpPopups.forEach((entry) => entry.notification.dismiss());
	}

	function toggleDnd() {
		StateStore.dnd = !StateStore.dnd
	}
}
