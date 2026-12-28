pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
	property alias theme: stateJson.theme
	property alias wallpaper: stateJson.wallpaper
	property alias dnd: stateJson.dnd

	FileView {
		path: Quickshell.statePath("state.json")

		watchChanges: true
		onFileChanged: reload()
		onAdapterUpdated: writeAdapter()

		blockLoading: true
		atomicWrites: true

		onLoadFailed: function(error) {
			if (error === FileViewError.FileNotFound) {
				writeAdapter();
			}
		}

		JsonAdapter {
			id: stateJson
			property string theme: "vesper-oled"
			property string wallpaper: ""
			property bool dnd: false
		}
	}
}
