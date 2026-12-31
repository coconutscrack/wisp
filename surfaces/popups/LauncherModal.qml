pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.components.ui
import "../../utils/fuzzysort.mjs" as Fuzzysort

PanelWindow {
	id: root

	readonly property var filteredApps: {
		const displayableApps = [...DesktopEntries.applications.values].filter(app => !app.noDisplay);
		const query = searchField.text.trim();
		if (query.length === 0) return displayableApps.sort((a, b) => a.name.localeCompare(b.name));
		return Fuzzysort.default.go(query, displayableApps, {
			keys: [
				"name",
				"genericName",
				app => (app.keywords ?? []).join(" ")
			],
			threshold: 0.2
		}).map(r => r.obj);
	}

	function launch(app) {
		if (!app) return;
		if (app.runInTerminal) {
			Quickshell.execDetached(["kitty", "-e", ...app.command]);
		} else {
			app.execute();
		}
		ShellState.close();
	}

	anchors {
		top: true
		right: true
		bottom: true
		left: true
	}

	color: "transparent"
	visible: ShellState.launcherOpen
	exclusionMode: ExclusionMode.Ignore
	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.keyboardFocus: root.visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
	WlrLayershell.namespace: "wisp-launcher"

	Shortcut {
		sequence: "Escape"
		enabled: root.visible
		onActivated: ShellState.close()
	}

	MouseArea {
		anchors.fill: parent
		onClicked: ShellState.close()
	}

	MouseArea {
		anchors.fill: surface
	}

	onVisibleChanged: {
		if (visible) {
			searchField.clear();
			appList.currentIndex = 0;
			Qt.callLater(() => searchField.focusInput());
		}
	}

	WidgetShell {
		id: surface
		focus: true
		Window.onActiveChanged: if (Window.active && root.visible) searchField.focusInput()
		bodyPadding: Config.layout.paddingSmall
		anchors.horizontalCenter: parent.horizontalCenter
		anchors.top: parent.top
		anchors.topMargin: Math.round(parent.height * 0.22)
		width: Config.menu.centeredWidth
		hints: [{ icon: Icons.arrowUpDown, label: "nav" }, { icon: Icons.enter, label: "open" }]

		headerContent: RowLayout {
			Layout.fillWidth: true
			Layout.margins: Config.layout.padding
			spacing: Config.layout.spacing

			TextField {
				id: searchField

		    Keys.onPressed: function(event) {
		      switch (event.key) {
		        case Qt.Key_Up:
		        case Qt.Key_Backtab:
		        	event.accepted = true;
		        	appList.decrementCurrentIndex();
		          break
		        case Qt.Key_Down:
		        case Qt.Key_Tab:
		        event.accepted = true;
		        	appList.incrementCurrentIndex();
		          break
		      }
		    }

		    flat: true
				Layout.fillWidth: true
				icon: Icons.search
				placeholder: "Search apps..."
				onTextChanged: appList.currentIndex = 0;
				onAccepted: root.launch(root.filteredApps[appList.currentIndex]);
				onCancelled: ShellState.close()
			}

			Rectangle {
				color: Colors.surface
				radius: Config.layout.radiusSmall				
				implicitWidth: countText.implicitWidth + Config.layout.padding
				implicitHeight: countText.implicitHeight + Config.layout.paddingSmall

				Text {
					id: countText

					text: root.filteredApps.length
					anchors.centerIn: parent
					color: Colors.textMuted
					font.family: Fonts.text
					font.pixelSize: Fonts.textSizeSmall
				}
			}
		}

		KeyList {
			id: appList
			Layout.fillWidth: true
			model: root.filteredApps
			emptyText: "No matching apps"

			delegate: Item {
				id: app
				required property DesktopEntry modelData
				required property int index

				width: appList.width
				height: Config.layout.rowHeight
				MouseArea {
					anchors.fill: parent
					hoverEnabled: true
					onEntered: appList.currentIndex = app.index
					onClicked: root.launch(app.modelData)
				}

				RowLayout {
					anchors.fill: parent
					anchors.margins: Config.layout.paddingSmall
					spacing: Config.layout.spacing

					Rectangle {
						// Layout.preferredWidth: Fonts.textIconSize + Config.layout.paddingSmall
						// Layout.preferredHeight: Fonts.textIconSize + Config.layout.paddingSmall
						Layout.fillHeight: true
						Layout.preferredWidth: height
						color: Colors.surface
						radius: Config.layout.radiusSmall
						border.width: Config.layout.borderWidth
						border.color: app.ListView.isCurrentItem ? Colors.accent : Colors.border
						Text {
							anchors.centerIn: parent
							text: app.modelData.name.charAt(0).toUpperCase();
							font.pixelSize: Fonts.textSizeSmall
							font.family: Fonts.text
							font.weight: Font.DemiBold
							color: app.ListView.isCurrentItem ? Colors.text : Colors.textMuted
						}
					}

					Text {
						text: modelData.name
						Layout.fillWidth: true
						elide: Text.ElideRight
						color: Colors.text
						font.family: Fonts.text
						font.pixelSize: Fonts.textSize
					}
				}
			}
		}
	}
}
