pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import qs.services

Singleton {
	id: root
	
	readonly property bool overlayOpen: activeModal === ShellState.Modal.Overlay
	readonly property bool menuOpen: overlayOpen && activeWidget === ShellState.Widget.Menu
	readonly property bool widgetOpen: overlayOpen && activeWidget !== ShellState.Widget.Menu
	readonly property bool launcherOpen: activeModal === ShellState.Modal.Launcher
	readonly property bool centeredWidget: centeredWidgets.includes(activeWidget)
	readonly property var centeredWidgets: [ ShellState.Widget.Wallpaper, ShellState.Widget.Todo ]

	enum Modal { Closed, Overlay, Launcher }
	enum Widget { Menu, Wifi, Bluetooth, Power, Battery, Theme, Wallpaper, Alerts, Media, Stats, Volume, Brightness, Clock, Todo }

	property int activeModal: ShellState.Modal.Closed
	property int activeWidget: ShellState.Widget.Menu

	readonly property var widgetMap: ({
		"wifi": ShellState.Widget.Wifi,
		"bluetooth": ShellState.Widget.Bluetooth,
		"bt": ShellState.Widget.Bluetooth,
		"power": ShellState.Widget.Power,
		"battery": ShellState.Widget.Battery,
		"bat": ShellState.Widget.Battery,
		"theme": ShellState.Widget.Theme,
		"wallpaper": ShellState.Widget.Wallpaper,
		"wall": ShellState.Widget.Wallpaper,
		"alerts": ShellState.Widget.Alerts,
		"notifications": ShellState.Widget.Alerts,
		"media": ShellState.Widget.Media,
		"stats": ShellState.Widget.Stats,
		"todo": ShellState.Widget.Todo,
	})

	function toggle(modal) {
		if (modal === ShellState.Modal.Overlay && widgetOpen) {
			activeWidget = ShellState.Widget.Menu;
			return;
		}
		if (modal === activeModal) {
			close();
		} else {
			activeModal = modal;
			activeWidget = ShellState.Widget.Menu;
		}
	}
	function openWidget(widget) {
		activeModal = ShellState.Modal.Overlay;
		activeWidget = widget;
	}
	function close() {
		activeModal = ShellState.Modal.Closed;
		activeWidget = ShellState.Widget.Menu;
	}

  GlobalShortcut {
    name: "toggle-overlay"
    onPressed: { root.toggle(ShellState.Modal.Overlay) }
  }
  GlobalShortcut {
    name: "toggle-launcher"
    onPressed: { root.toggle(ShellState.Modal.Launcher) }
  }

	IpcHandler {
		target: "wisp"

		function toggleOverlay(): void { root.toggle(ShellState.Modal.Overlay) }
		function toggleLauncher(): void { root.toggle(ShellState.Modal.Launcher) }
		function openWidget(widgetName: string): void {
			const w = root.widgetMap[widgetName.toLowerCase()];
			if (w !== undefined) {
				root.openWidget(w);
			}
		}
		function close(): void { root.close() }
		function toggleTheme(): void { Theme.toggleMode() }
		function setTheme(themeName: string): void { Theme.setTheme(themeName) }
		function toggleDnd(): void { StateStore.dnd = !StateStore.dnd }
	}
}


