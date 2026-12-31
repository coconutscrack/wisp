pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Hyprland
import qs.services

Singleton {
	id: root

	property var history: []
	property var popups: []
	readonly property int count: history.length

	function isSame(oldNotif, newNotif) {
		return oldNotif.appName === newNotif.appName
			&& oldNotif.summary === newNotif.summary
			&& oldNotif.body === newNotif.body;
	}

	function untrackIfOrphan(notif) {
		if (!notif) return;
		const inHistory = root.history.some((e) => e.notification.id === notif.id);
		const inPopups = root.popups.some((e) => e.notification.id === notif.id);
		if (!inHistory && !inPopups) notif.tracked = false;
	}

	function dismissPopup(id) {
		const entry = root.popups.find((e) => e.notification.id === id);
		if (!entry) return;
		root.popups = root.popups.filter((e) => e.notification.id !== id);
		root.untrackIfOrphan(entry.notification);
	}

	function clearPopups() {
		const prev = root.popups;
		root.popups = [];
		prev.forEach((e) => root.untrackIfOrphan(e.notification));
	}

	function dismiss(id) {
		const entry = root.history.find((entry) => entry.notification.id === id)
			?? root.popups.find((entry) => entry.notification.id === id);
		entry?.notification.dismiss();
		root.history = root.history.filter((entry) => entry.notification.id !== id);
		root.popups = root.popups.filter((entry) => entry.notification.id !== id);
	}

	function clearAll() {
		const tmpHistory = root.history;
		const tmpPopups = root.popups.filter((entry) => !tmpHistory.some((h) => h.notification.id === entry.notification.id));

		root.history = [];
		root.popups = [];

		tmpHistory.forEach((entry) => entry.notification.dismiss());
		tmpPopups.forEach((entry) => entry.notification.dismiss());
	}

	function toggleDnd() {
		StateStore.dnd = !StateStore.dnd;
	}

	NotificationServer {
		keepOnReload: true
		persistenceSupported: true
		bodySupported: true
		imageSupported: true

		onNotification: function(notification) {
			const keepInHistory = !notification.transient;
			const showPopup = !notification.lastGeneration && (!StateStore.dnd || notification.urgency === NotificationUrgency.Critical);
			if (!keepInHistory && !showPopup) return;

			const newEntry = {
				notification,
				arrivalTimestamp: Date.now(),
				count: 1
			};

			const latestHistory = root.history[0];
			const latestPopup = root.popups[0];
			let replacedHistory = null;
			let replacedPopup = null;

			if (keepInHistory) {
				if (latestHistory && root.isSame(latestHistory.notification, notification)) {
					const updatedEntry = Object.assign({}, newEntry, { count: latestHistory.count + 1 });
					root.history = [updatedEntry, ...root.history.slice(1)];
					replacedHistory = latestHistory.notification;
				} else {
					root.history = [newEntry, ...root.history];
				}
			}

			if (showPopup) {
				if (latestPopup && root.isSame(latestPopup.notification, notification)) {
					const updatedEntry = Object.assign({}, newEntry, { count: latestPopup.count + 1 });
					root.popups = [updatedEntry, ...root.popups.slice(1)];
					replacedPopup = latestPopup.notification;
				} else {
					root.popups = [newEntry, ...root.popups];
				}
			}

			root.untrackIfOrphan(replacedHistory);
			if (replacedPopup !== replacedHistory) root.untrackIfOrphan(replacedPopup);

			notification.closed.connect((reason) => {
				if (reason !== NotificationCloseReason.Expired) {
					root.history = root.history.filter((entry) => entry.notification.id !== notification.id);
				}
				root.popups = root.popups.filter((entry) => entry.notification.id !== notification.id);
			});

			notification.tracked = true;
		}
	}

	GlobalShortcut {
		name: "dismiss-notification"
		onPressed: {
			if (root.popups.length > 0) root.dismissPopup(root.popups[0].notification.id);
		}
	}

	GlobalShortcut {
		name: "dismiss-all-notifications"
		onPressed: root.clearPopups()
	}
}
