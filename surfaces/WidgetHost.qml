pragma ComponentBehavior: Bound

import QtQuick
import qs.config
import qs.services
import qs.components.ui
import qs.components.widgets

FocusScope {
	id: root

	implicitWidth: loader.item ? loader.item.implicitWidth : Config.menu.widgetWidth
	implicitHeight: loader.item ? loader.item.implicitHeight : 0

	readonly property var meta: {
		switch (ShellState.activeWidget) {
			case ShellState.Widget.Wifi:      return { title: "Wi-Fi",     icon: Icons.wifi };
			case ShellState.Widget.Bluetooth: return { title: "Bluetooth", icon: Icons.bluetooth };
			case ShellState.Widget.Battery:   return { title: "Battery",   icon: Icons.battery };
			case ShellState.Widget.Power:     return { title: "Power",     icon: Icons.power };
			case ShellState.Widget.Theme:     return { title: "Theme",     icon: Icons.palette };
			case ShellState.Widget.Wallpaper: return { title: "Wallpaper", icon: Icons.image };
			case ShellState.Widget.Todo:      return { title: "Todo",      icon: Icons.todo };
			case ShellState.Widget.Alerts:    return { title: "Alerts",    icon: Icons.bell };
			case ShellState.Widget.Media:     return { title: "Media",     icon: Icons.music };
			case ShellState.Widget.Stats:     return { title: "Stats",     icon: Icons.cpu };
			default:                          return { title: "",          icon: "" };
		}
	}

	function focusWidget() {
		if (loader.item && typeof loader.item.focusContent === "function") {
			loader.item.focusContent();
		} else if (loader.item) {
			loader.item.forceActiveFocus();
		} else {
			root.forceActiveFocus();
		}
	}

	Loader {
		id: loader

		anchors.fill: parent
		active: ShellState.widgetOpen
		sourceComponent: {
			switch (ShellState.activeWidget) {
				case ShellState.Widget.Wifi:      return wifiComponent;
				case ShellState.Widget.Bluetooth: return bluetoothComponent;
				case ShellState.Widget.Battery:   return batteryComponent;
				case ShellState.Widget.Power:     return powerComponent;
				case ShellState.Widget.Theme:     return themeComponent;
				case ShellState.Widget.Alerts:    return alertsComponent;
				case ShellState.Widget.Stats:     return statsComponent;
				default:                          return placeholderComponent;
			}
		}
		onLoaded: Qt.callLater(() => root.focusWidget())
	}

	Component {
		id: wifiComponent
		WifiWidget {}
	}

	Component {
		id: bluetoothComponent
		BluetoothWidget {}
	}

	Component {
		id: batteryComponent
		BatteryWidget {}
	}

	Component {
		id: powerComponent
		PowerWidget {}
	}

	Component {
		id: themeComponent
		ThemeWidget {}
	}

	Component {
		id: alertsComponent
		AlertsWidget {}
	}

	Component {
		id: statsComponent
		StatsWidget {}
	}

	Component {
		id: placeholderComponent

		WidgetShell {
			title: root.meta.title
			icon: root.meta.icon
			hints: [{ key: "Super+,", label: "menu" }]

			Text {
				text: "Coming soon..."
				color: Colors.textMuted
				font.family: Fonts.text
				font.pixelSize: Fonts.textSize
			}
		}
	}
}
