pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

Singleton {
	id: root

	readonly property int cpuPercent: statFile.cpuPercent
	readonly property int memPercent: memFile.memPercent
	readonly property real memUsedGb: memFile.memUsedGb
	readonly property real memTotalGb: memFile.memTotalGb
	readonly property int tempC: tempFile.tempC

	Timer {
		interval: 10000
		repeat: true
		running: ShellState.overlayOpen
		triggeredOnStart: true
		onTriggered: {
			statFile.reload();
			memFile.reload();
			if (thermalZone.path.length > 0) tempFile.reload();
		}
	}

	FileView {
		id: statFile

		property int cpuPercent: 0
		property real prevTotal: 0
		property real prevIdle: 0

		preload: true
		path: "/proc/stat"
		onLoaded: {
			const firstLine = statFile.text().split("\n")[0] ?? "";
			const cols = firstLine.trim().split(/\s+/).slice(1).map(Number);
			if (cols.length < 5) return;

			const total = cols.reduce((sum, v) => sum + v, 0);
			const idle = cols[3] + cols[4];
			if (prevTotal > 0 && total > prevTotal) {
				cpuPercent = Math.round((1 - (idle - prevIdle) / (total - prevTotal)) * 100);
			}
			prevTotal = total;
			prevIdle = idle;
		}
	}

	FileView {
		id: memFile

		property int memPercent: 0
		property real memUsedGb: 0
		property real memTotalGb: 0

		preload: false
		path: "/proc/meminfo"
		onLoaded: {
			const content = memFile.text();
			const totalMatch = content.match(/MemTotal:\s+(\d+)/);
			const availMatch = content.match(/MemAvailable:\s+(\d+)/);
			if (!totalMatch || !availMatch) return;

			const totalKb = parseInt(totalMatch[1], 10);
			const availKb = parseInt(availMatch[1], 10);
			const usedKb = Math.max(0, totalKb - availKb);
			memPercent = totalKb > 0 ? Math.round((usedKb / totalKb) * 100) : 0;
			memTotalGb = totalKb / 1048576;
			memUsedGb = usedKb / 1048576;
		}
	}

	Process {
		id: thermalZone

		property string path: ""
		running: true
		command: [
			"sh", "-c",
			'for t in x86_pkg_temp k10temp TCPU; do for z in /sys/class/thermal/thermal_zone*; do [ "$(cat "$z/type" 2>/dev/null)" = "$t" ] && echo "$z/temp" && exit 0; done; done; echo /sys/class/thermal/thermal_zone0/temp'
		]
		stdout: StdioCollector {
			onStreamFinished: thermalZone.path = this.text.trim()
		}
	}

	FileView {
		id: tempFile

		property int tempC: 0

		preload: false
		path: thermalZone.path
		onLoaded: {
			const raw = parseInt(tempFile.text(), 10);
			if (!isNaN(raw)) tempC = Math.round(raw / 1000);
		}
	}
}
