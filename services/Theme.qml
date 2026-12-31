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
		Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "color-scheme", Theme.current.metadata.mode === "dark" ? "prefer-dark" : "prefer-light"])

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
		},
		"mono-oled": {
			"metadata": {
				"name": "Mono OLED",
				"mode": "dark",
			},
			"palette": {
			  "background":    "#000000",
			  "surface":       "#141414",
			  "surfaceHover":  "#1F1F1F",
			  "selection":     "#262626",
			  "border":        "#262626",
			  "borderFocused": "#EAEAEA",
			  "textMuted":     "#808080",
			  "text":          "#EAEAEA",
			  "accent":        "#B8B8B8",
			  "success":       "#A3BE8C",
			  "warning":       "#EBCB8B",
			  "critical":      "#BF616A",
			  "shadow":        "#000000",
			  "alpha":         1,
			  "overlayAlpha":  0.5,
			}
		},
		"gruvbox-dark": {
			"metadata": {
				"name": "Gruvbox Dark",
				"mode": "dark",
				"pair": "gruvbox-light",
			},
			"palette": {
			  "background":    "#1D2021",
			  "surface":       "#282828",
			  "surfaceHover":  "#3C3836",
			  "selection":     "#504945",
			  "border":        "#504945",
			  "borderFocused": "#EBDBB2",
			  "textMuted":     "#928374",
			  "text":          "#EBDBB2",
			  "accent":        "#FE8019",
			  "success":       "#B8BB26",
			  "warning":       "#FABD2F",
			  "critical":      "#FB4934",
			  "shadow":        "#1D2021",
			  "alpha":         1,
			  "overlayAlpha":  0.5,
			}
		},
		"gruvbox-light": {
			"metadata": {
				"name": "Gruvbox Light",
				"mode": "light",
				"pair": "gruvbox-dark",
			},
			"palette": {
			  "background":    "#F9F5D7",
			  "surface":       "#FBF1C7",
			  "surfaceHover":  "#EBDBB2",
			  "selection":     "#D5C4A1",
			  "border":        "#D5C4A1",
			  "borderFocused": "#3C3836",
			  "textMuted":     "#928374",
			  "text":          "#3C3836",
			  "accent":        "#AF3A03",
			  "success":       "#79740E",
			  "warning":       "#B57614",
			  "critical":      "#9D0006",
			  "shadow":        "#3C3836",
			  "alpha":         1,
			  "overlayAlpha":  0.35,
			}
		},
		"kanagawa-wave": {
			"metadata": {
				"name": "Kanagawa Wave",
				"mode": "dark",
				"pair": "kanagawa-lotus",
			},
			"palette": {
			  "background":    "#1F1F28",
			  "surface":       "#2A2A37",
			  "surfaceHover":  "#363646",
			  "selection":     "#223249",
			  "border":        "#54546D",
			  "borderFocused": "#DCD7BA",
			  "textMuted":     "#727169",
			  "text":          "#DCD7BA",
			  "accent":        "#7E9CD8",
			  "success":       "#98BB6C",
			  "warning":       "#E6C384",
			  "critical":      "#FF5D62",
			  "shadow":        "#16161D",
			  "alpha":         1,
			  "overlayAlpha":  0.5,
			}
		},
		"kanagawa-lotus": {
			"metadata": {
				"name": "Kanagawa Lotus",
				"mode": "light",
				"pair": "kanagawa-wave",
			},
			"palette": {
			  "background":    "#F2ECBC",
			  "surface":       "#E7DBA0",
			  "surfaceHover":  "#E4D794",
			  "selection":     "#D5CEA3",
			  "border":        "#D5CEA3",
			  "borderFocused": "#545464",
			  "textMuted":     "#43436C",
			  "text":          "#545464",
			  "accent":        "#4D699B",
			  "success":       "#6F894E",
			  "warning":       "#DE9800",
			  "critical":      "#C84053",
			  "shadow":        "#545464",
			  "alpha":         1,
			  "overlayAlpha":  0.35,
			}
		},
		"rose-pine": {
			"metadata": {
				"name": "Rosé Pine",
				"mode": "dark",
				"pair": "rose-pine-dawn",
			},
			"palette": {
			  "background":    "#191724",
			  "surface":       "#1F1D2E",
			  "surfaceHover":  "#26233A",
			  "selection":     "#26233A",
			  "border":        "#403D52",
			  "borderFocused": "#EBBCBA",
			  "textMuted":     "#908CAA",
			  "text":          "#E0DEF4",
			  "accent":        "#EBBCBA",
			  "success":       "#9CCFD8",
			  "warning":       "#F6C177",
			  "critical":      "#EB6F92",
			  "shadow":        "#191724",
			  "alpha":         1,
			  "overlayAlpha":  0.5,
			}
		},
		"rose-pine-dawn": {
			"metadata": {
				"name": "Rosé Pine Dawn",
				"mode": "light",
				"pair": "rose-pine",
			},
			"palette": {
			  "background":    "#FAF4ED",
			  "surface":       "#FFFAF3",
			  "surfaceHover":  "#F2E9E1",
			  "selection":     "#F2E9E1",
			  "border":        "#DFDAD9",
			  "borderFocused": "#D7827E",
			  "textMuted":     "#797593",
			  "text":          "#464261",
			  "accent":        "#D7827E",
			  "success":       "#56949F",
			  "warning":       "#EA9D34",
			  "critical":      "#B4637A",
			  "shadow":        "#464261",
			  "alpha":         1,
			  "overlayAlpha":  0.35,
			}
		},
		"everforest-dark": {
			"metadata": {
				"name": "Everforest Dark",
				"mode": "dark",
				"pair": "everforest-light",
			},
			"palette": {
			  "background":    "#272E33",
			  "surface":       "#2E383C",
			  "surfaceHover":  "#374145",
			  "selection":     "#414B50",
			  "border":        "#495156",
			  "borderFocused": "#D3C6AA",
			  "textMuted":     "#859289",
			  "text":          "#D3C6AA",
			  "accent":        "#A7C080",
			  "success":       "#A7C080",
			  "warning":       "#DBBC7F",
			  "critical":      "#E67E80",
			  "shadow":        "#1E2326",
			  "alpha":         1,
			  "overlayAlpha":  0.5,
			}
		},
		"everforest-light": {
			"metadata": {
				"name": "Everforest Light",
				"mode": "light",
				"pair": "everforest-dark",
			},
			"palette": {
			  "background":    "#FFFBEF",
			  "surface":       "#F8F5E4",
			  "surfaceHover":  "#F2EFDF",
			  "selection":     "#EDEADA",
			  "border":        "#EDEADA",
			  "borderFocused": "#5C6A72",
			  "textMuted":     "#939F91",
			  "text":          "#5C6A72",
			  "accent":        "#8DA101",
			  "success":       "#8DA101",
			  "warning":       "#DFA000",
			  "critical":      "#F85552",
			  "shadow":        "#5C6A72",
			  "alpha":         1,
			  "overlayAlpha":  0.35,
			}
		},
		"catppuccin-mocha": {
			"metadata": {
				"name": "Catppuccin Mocha",
				"mode": "dark",
				"pair": "catppuccin-latte",
			},
			"palette": {
			  "background":    "#1E1E2E",
			  "surface":       "#313244",
			  "surfaceHover":  "#45475A",
			  "selection":     "#45475A",
			  "border":        "#45475A",
			  "borderFocused": "#B4BEFE",
			  "textMuted":     "#A6ADC8",
			  "text":          "#CDD6F4",
			  "accent":        "#CBA6F7",
			  "success":       "#A6E3A1",
			  "warning":       "#F9E2AF",
			  "critical":      "#F38BA8",
			  "shadow":        "#11111B",
			  "alpha":         1,
			  "overlayAlpha":  0.5,
			}
		},
		"catppuccin-latte": {
			"metadata": {
				"name": "Catppuccin Latte",
				"mode": "light",
				"pair": "catppuccin-mocha",
			},
			"palette": {
			  "background":    "#EFF1F5",
			  "surface":       "#CCD0DA",
			  "surfaceHover":  "#BCC0CC",
			  "selection":     "#BCC0CC",
			  "border":        "#BCC0CC",
			  "borderFocused": "#7287FD",
			  "textMuted":     "#6C6F85",
			  "text":          "#4C4F69",
			  "accent":        "#8839EF",
			  "success":       "#40A02B",
			  "warning":       "#DF8E1D",
			  "critical":      "#D20F39",
			  "shadow":        "#4C4F69",
			  "alpha":         1,
			  "overlayAlpha":  0.35,
			}
		}
	})
}
