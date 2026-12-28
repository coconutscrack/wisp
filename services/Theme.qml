pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import qs.services

Singleton {
	readonly property string currentId: themes[StateStore.theme] ? StateStore.theme : "vesper-oled"
	readonly property var current: themes[currentId]
	readonly property bool isDark: current.metadata.mode === "dark"
	readonly property var themeIds: Object.keys(themes)

	// Sync system theme on theme change and on launch
	onCurrentChanged: syncSystem();
	Component.onCompleted: syncSystem()

	function setTheme(id) {
		if (themes[id] === undefined) return;
		StateStore.theme = id;
	}
	function toggleMode() {
		setTheme(current.metadata.pair);
	}
	function syncSystem() {
		const p = Theme.current.palette

		// Set hyprland active_border and inactive_border properties
		Quickshell.execDetached(["hyprctl", "eval", `hl.config({general = {col = {active_border = "${p.borderFocused}", inactive_border = "${p.border}"}}})`])

		// Set GNOME color scheme
		Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "color-scheme", isDark ? "prefer-dark" : "prefer-light"])

		// Set hyprlock colors
		hyprlockTheme.setText([
			`$bg = ${rgb(p.background)}`,
			`$surface = ${rgb(p.surface)}`,
			`$border = ${rgb(p.border)}`,
			`$text = ${rgb(p.text)}`,
			`$textMuted = ${rgb(p.textMuted)}`,
			`$textMutedHex = ${p.textMuted.slice(1)}`,
			`$accent = ${rgb(p.accent)}`,
			`$critical = ${rgb(p.critical)}`,
		].join("\n") + "\n")
	}
	function rgb(hex) {
		return "rgb(" + hex.slice(1) + ")";
	}

	FileView {
		id: hyprlockTheme

		path: Quickshell.env("HOME") + "/.config/hypr/wisp-theme.conf"
		preload: false
		atomicWrites: true
	}

	readonly property var themes: ({
		"vesper-oled": {
			"metadata": {
				"name": "Vesper OLED",
				"mode": "dark",
				"pair": "vesper-light",
			},
			"palette": {
			  "background":    "#000000",
			  "surface":       "#1A1A1A",
			  "surfaceHover":  "#222222",
			  "selection":     "#2E2E2E",
			  "border":        "#2E2E2E",
			  "borderFocused": "#FFC799",
			  "textMuted":     "#8B8B8B",
			  "text":          "#FFC799",
			  "accent":        "#B98557",
			  "success":       "#8DA287",
			  "warning":       "#C9A15B",
			  "critical":      "#BF6F5E",
			  "shadow":        "#000000",
			  "alpha":         1,
			  "overlayAlpha":  0.5,
			},
		},
		"vesper-dark": {
			"metadata": {
				"name": "Vesper Dark",
				"mode": "dark",
				"pair": "vesper-light",
			},
			"palette": {
			  "background":    "#101010",
			  "surface":       "#1C1C1C",
			  "surfaceHover":  "#252525",
			  "selection":     "#303030",
			  "border":        "#2E2E2E",
			  "borderFocused": "#FFC799",
			  "textMuted":     "#8B8B8B",
			  "text":          "#FFC799",
			  "accent":        "#B98557",
			  "success":       "#8DA287",
			  "warning":       "#C9A15B",
			  "critical":      "#BF6F5E",
			  "shadow":        "#000000",
			  "alpha":         1,
			  "overlayAlpha":  0.5,
			},
		},
		"vesper-light": {
			"metadata": {
				"name": "Vesper Light",
				"mode": "light",
				"pair": "vesper-oled",
			},
			"palette": {
			  "background":    "#F5EFE6",
			  "surface":       "#EBE2D6",
			  "surfaceHover":  "#E4DACB",
			  "selection":     "#DDD3C5",
			  "border":        "#DDD3C5",
			  "borderFocused": "#B86B2F",
			  "textMuted":     "#6E655D",
			  "text":          "#231E1A",
			  "accent":        "#B86B2F",
			  "success":       "#3E6B4C",
			  "warning":       "#9E6F21",
			  "critical":      "#A64335",
			  "shadow":        "#231E1A",
			  "alpha":         1,
			  "overlayAlpha":  0.35,
			}
		}
	})
}
