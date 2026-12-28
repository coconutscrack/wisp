pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.components.ui

PanelWindow {
	id: root

	enum Kind { Volume, Brightness }
	property int kind: SliderPopup.Kind.Volume
	property bool open: false
	readonly property var sources: [
		{
			icon: Audio.icon,
			iconColor: Audio.muted ? Colors.critical : Colors.text,
			fillColor: Audio.muted ? Colors.textMuted : Colors.text,
			value: Audio.volume,
			label: Audio.muted ? "mute" : Math.round(Audio.volume * 100) + "%"
		},
		{
			icon: Backlight.icon,
			iconColor: Colors.text,
			fillColor: Colors.text,
			value: Backlight.brightness,
			label: Math.round(Backlight.brightness * 100) + "%"
		}
	]
	readonly property var current: sources[kind]

	mask: Region {}
	visible: root.open
	color: "transparent"
	exclusionMode: ExclusionMode.Ignore
	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
	WlrLayershell.namespace: "wisp-slider-popup"
	anchors.bottom: true
	margins.bottom: Config.popup.margin
	implicitWidth: Config.popup.sliderWidth
	implicitHeight: Config.popup.pillHeight

	function show(newKind) {
		kind = newKind;
		open = true;
		hideTimer.restart();
	}

	Connections {
		target: Audio
		function onVolumeKeyPressed() {
			root.show(SliderPopup.Kind.Volume);
		}
	}

	Connections {
		target: Backlight
		function onBrightnessKeyPressed() {
			root.show(SliderPopup.Kind.Brightness);
		}
	}

	Timer {
		id: hideTimer
		interval: Config.popup.timeout
		onTriggered: root.open = false
	}

	PopupSurface {
		anchors.fill: parent
		padding: Config.layout.paddingSmall

		SliderRow {
			anchors.fill: parent
			icon: root.current.icon
			iconColor: root.current.iconColor
			fillColor: root.current.fillColor
			value: root.current.value
			label: root.current.label
		}
	}
}
