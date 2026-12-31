pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components.ui

WidgetShell {
	id: root

	property int armedIndex: -1

	readonly property var actions: [
		{ key: "l", label: "Lock",      icon: Icons.lock,      confirm: true, run: () => Power.lock() },
		{ key: "s", label: "Suspend",   icon: Icons.moon,      confirm: true, run: () => Power.suspend() },
		{ key: "o", label: "Log out",   icon: Icons.logOut,    confirm: true, run: () => Power.logout() },
		{ key: "r", label: "Reboot",    icon: Icons.rotateCcw, confirm: true, run: () => Power.reboot() },
		{ key: "p", label: "Shut down", icon: Icons.power,     confirm: true, run: () => Power.shutdown() }
	]

	readonly property string uptimeText: {
		let s = "up";
		if (Time.uptimeHours > 0) s += " " + Time.uptimeHours + "h";
		s += " " + Time.uptimeMinutes + "m";
		if (Time.uptimeHours === 0) s += " " + Time.uptimeSeconds + "s";
		return s;
	}

	function disarm() {
		disarmTimer.stop();
		armedIndex = -1;
	}

	function trigger(index) {
		const action = actions[index];
		if (!action) return;
		actionList.currentIndex = index;

		if (!action.confirm) {
			disarm();
			ShellState.close();
			action.run();
			return;
		}

		if (armedIndex === index) {
			disarm();
			ShellState.close();
			action.run();
		} else {
			armedIndex = index;
			disarmTimer.restart();
		}
	}

	function focusContent() {
		actionList.forceActiveFocus();
	}

	title: "Power"
	icon: Icons.power
	headerMeta: uptimeText
	bodyPadding: Config.layout.paddingSmall
	escLabel: armedIndex !== -1 ? "cancel" : "close"

	hints: {
		if (armedIndex !== -1) {
			const a = actions[armedIndex];
			return [{ key: a.key + " /", icon: Icons.enter, label: "confirm " + a.label.toLowerCase() }];
		}
		return [
			{ icon: Icons.arrowUpDown, label: "nav" },
			{ key: "key /", icon: Icons.enter, label: "select" }
		];
	}

	Component.onCompleted: Qt.callLater(() => focusContent())

	Timer {
		id: disarmTimer
		interval: 4000
		onTriggered: root.armedIndex = -1
	}

	Keys.onEscapePressed: function(event) {
		if (root.armedIndex !== -1) {
			event.accepted = true;
			root.disarm();
		}
	}

	Keys.onPressed: function(event) {
		if (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) return;
		const ch = event.text.toLowerCase();
		if (ch.length !== 1) return;

		const idx = root.actions.findIndex(a => a.key === ch);
		if (idx === -1) return;

		event.accepted = true;
		root.trigger(idx);
	}

	KeyList {
		id: actionList

		readonly property real sepHeight: Config.layout.padding

		Layout.fillWidth: true
		maxVisible: 5
		model: root.actions
		highlight: Item {}
		implicitHeight: root.actions.length * Config.layout.rowHeight
			+ sepHeight
			+ (root.actions.length - 1) * spacing

		onCurrentIndexChanged: {
			if (root.armedIndex !== -1 && root.armedIndex !== currentIndex) {
				root.disarm();
			}
		}

		onActivated: function(index) {
			root.trigger(index);
		}

		delegate: ColumnLayout {
			id: actItem
			required property var modelData
			required property int index

			readonly property bool isSelected: ListView.isCurrentItem
			readonly property bool isArmed: root.armedIndex === index

			width: actionList.width
			spacing: 0

			Item {
				visible: actItem.index === 2
				Layout.fillWidth: true
				implicitHeight: actionList.sepHeight

				Rectangle {
					anchors.left: parent.left
					anchors.right: parent.right
					anchors.verticalCenter: parent.verticalCenter
					height: Config.layout.borderWidth
					color: Colors.border
				}
			}

			Rectangle {
				Layout.fillWidth: true
				implicitHeight: Config.layout.rowHeight
				radius: Config.layout.radiusInner
				color: {
					if (actItem.isArmed) return Qt.alpha(Colors.critical, 0.14);
					if (actItem.isSelected) return Colors.selection;
					if (rowMouse.containsMouse) return Colors.surfaceHover;
					return "transparent";
				}
				border.width: actItem.isArmed ? Config.layout.borderWidth : 0
				border.color: Colors.critical

				MouseArea {
					id: rowMouse
					anchors.fill: parent
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					onEntered: actionList.currentIndex = actItem.index
					onClicked: root.trigger(actItem.index)
				}

				RowLayout {
					anchors.fill: parent
					anchors.leftMargin: Config.layout.paddingSmall
					anchors.rightMargin: Config.layout.paddingSmall
					spacing: Config.layout.spacing

					Rectangle {
						Layout.preferredWidth: Fonts.textIconSize + Config.layout.spacingSmall
						Layout.preferredHeight: Fonts.textIconSize + Config.layout.spacingSmall
						color: Colors.surface
						border.width: Config.layout.borderWidth
						border.color: actItem.isArmed ? Colors.critical : Colors.border
						radius: Config.layout.radiusSmall

						Text {
							anchors.centerIn: parent
							text: actItem.modelData.key
							color: actItem.isArmed ? Colors.critical : Colors.text
							font.family: Fonts.text
							font.pixelSize: Fonts.textSizeSmall
							font.weight: Font.DemiBold
						}
					}

					Text {
						text: actItem.modelData.icon
						color: actItem.isArmed ? Colors.critical : Colors.text
						font.family: Fonts.icon
						font.pixelSize: Fonts.textIconSize
					}

					Text {
						Layout.fillWidth: true
						elide: Text.ElideRight
						text: actItem.isArmed ? actItem.modelData.label + " now?" : actItem.modelData.label
						color: actItem.isArmed ? Colors.critical : Colors.text
						font.family: Fonts.text
						font.pixelSize: Fonts.textSize
						font.weight: actItem.isArmed ? Font.DemiBold : Font.Normal
					}

					Rectangle {
						visible: actItem.isArmed
						color: Colors.critical
						radius: Config.layout.radiusSmall
						implicitWidth: confRow.implicitWidth + Config.layout.padding
						implicitHeight: confRow.implicitHeight + Config.layout.spacingSmall

						RowLayout {
							id: confRow
							anchors.centerIn: parent
							spacing: Config.layout.spacingSmall

							Text {
								text: actItem.modelData.key + " /"
								color: Colors.background
								font.family: Fonts.text
								font.pixelSize: Fonts.textSizeSmall
								font.weight: Font.DemiBold
							}

							Text {
								text: Icons.enter
								color: Colors.background
								font.family: Fonts.icon
								font.pixelSize: Fonts.textSize
							}

							Text {
								text: "confirm"
								color: Colors.background
								font.family: Fonts.text
								font.pixelSize: Fonts.textSizeSmall
								font.weight: Font.DemiBold
							}
						}
					}
				}
			}
		}
	}
}
