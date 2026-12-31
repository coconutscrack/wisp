pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.components.ui
import qs.config
import qs.services

WidgetShell {
	id: root

	title: "Theme"
	icon: Icons.palette
	bodyPadding: Config.layout.paddingSmall
	status: Theme.isDark ? "Dark" : "Light"
	statusColor: Colors.text
	statusClickable: true
	onStatusClicked: Theme.toggleMode()
	hints: [
		{ icon: Icons.arrowUpDown, label: "nav" },
		{ icon: Icons.enter, label: "apply" },
		...(Theme.current.metadata.pair === undefined ? [] : [{ key: "m", label: "flip" }]) ]

	function focusContent() {
		themeList.forceActiveFocus();
	}

	function syncSelection() {
		themeList.currentIndex = Math.max(0, Theme.themeIds.indexOf(Theme.currentId));
		themeList.positionViewAtIndex(themeList.currentIndex, ListView.Contain);
	}

	Component.onCompleted: {
		syncSelection();
		Qt.callLater(() => focusContent());
	}

	Connections {
		target: Theme
		function onCurrentIdChanged() { root.syncSelection(); }
	}

	Keys.onPressed: function(event) {
		if (event.key === Qt.Key_M) {
			event.accepted = true;
			Theme.toggleMode();
		}
	}

	KeyList {
		id: themeList
		Layout.fillWidth: true
		implicitHeight: Math.min(contentHeight, Config.menu.widgetWidth)
		highlight: Item {}
		model: Theme.themeIds
		onActivated: function(index) {
			Theme.setTheme(Theme.themeIds[index]);
		}

		delegate: Rectangle {
			id: row
			required property string modelData
			required property int index

			readonly property var theme: Theme.themes[modelData]
			readonly property bool isActive: modelData === Theme.currentId

			width: themeList.width
			implicitHeight: rowLayout.implicitHeight + Config.layout.paddingSmall * 2
			radius: Config.layout.radiusInner
			color: ListView.isCurrentItem ? Colors.selection : (rowMouse.containsMouse ? Colors.surfaceHover : "transparent")

			MouseArea {
				id: rowMouse
				anchors.fill: parent
				hoverEnabled: true
				cursorShape: Qt.PointingHandCursor
				onEntered: themeList.currentIndex = row.index
				onClicked: Theme.setTheme(row.modelData)
			}

			RowLayout {
				id: rowLayout
				anchors.fill: parent
				anchors.margins: Config.layout.paddingSmall
				spacing: Config.layout.spacing

				Rectangle {
					Layout.preferredWidth: 44
					Layout.preferredHeight: 30
					radius: Config.layout.radiusSmall
					color: row.theme.palette.background
					border.width: Config.layout.borderWidth
					border.color: row.theme.palette.border

					Column {
						anchors.fill: parent
						anchors.margins: 5
						spacing: 6

						Rectangle {
							width: parent.width * 0.7
							height: 4
							radius: 2
							color: row.theme.palette.text
						}

						Row {
							spacing: 3
							Repeater {
								model: [row.theme.palette.accent, row.theme.palette.success, row.theme.palette.critical]
								Rectangle {
									required property color modelData
									width: 6
									height: 6
									radius: 3
									color: modelData
								}
							}
						}
					}
				}

				ColumnLayout {
					Layout.fillWidth: true
					spacing: 2

					Text {
						Layout.fillWidth: true
						text: row.theme.metadata.name
						color: Colors.text
						font { family: Fonts.text; pixelSize: Fonts.textSize; weight: Font.DemiBold }
					}

					Text {
						Layout.fillWidth: true
						text: row.theme.metadata.mode
						color: Colors.textMuted
						font { family: Fonts.text; pixelSize: Fonts.textSizeXSmall }
					}
				}

				Text {
					visible: row.isActive
					text: "Active"
					color: Colors.success
					font { family: Fonts.text; pixelSize: Fonts.textSizeSmall }
				}
			}
		}
	}
}
