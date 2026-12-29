pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

Singleton {
	id: root

	readonly property string user: Quickshell.env("USER")
	readonly property string wm: Quickshell.env("XDG_CURRENT_DESKTOP")
	readonly property string hostname: hostnameFile.hostname
	readonly property string distro: osReleaseFile.distro
	readonly property string kernel: kernelFile.kernel

	readonly property int cpuPercent: statFile.cpuPercent
	readonly property int memPercent: memFile.memPercent
	readonly property real memUsedGb: memFile.memUsedGb
	readonly property real memTotalGb: memFile.memTotalGb
	readonly property int tempC: tempFile.tempC
	readonly property string loadAvg: loadFile.loadAvg
	readonly property int diskPercent: diskProc.diskPercent
	readonly property real diskUsedGb: diskProc.diskUsedGb
	readonly property real diskTotalGb: diskProc.diskTotalGb

	function refresh() {
		statFile.reload();
		memFile.reload();
		if (thermalZone.path.length > 0) tempFile.reload();
		if (ShellState.overlayOpen && ShellState.activeWidget === ShellState.Widget.Stats) {
			loadFile.reload();
			if (!diskProc.running) diskProc.running = true;
		}
	}

	Timer {
		interval: 2000
		repeat: true
		running: ShellState.menuOpen || (ShellState.overlayOpen && ShellState.activeWidget === ShellState.Widget.Stats)
		triggeredOnStart: true
		onTriggered: root.refresh()
	}

	FileView {
		id: hostnameFile
		property string hostname: ""
		preload: true
		path: "/etc/hostname"
		onLoaded: hostname = hostnameFile.text().trim()
	}

	FileView {
		id: osReleaseFile
		property string distro: ""
		preload: true
		path: "/etc/os-release"
		onLoaded: {
			const match = osReleaseFile.text().match(/^PRETTY_NAME="?([^"\n]+)"?/m);
			if (match) distro = match[1];
		}
	}

	FileView {
		id: kernelFile
		property string kernel: ""
		preload: true
		path: "/proc/sys/kernel/osrelease"
		onLoaded: kernel = kernelFile.text().trim()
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

	FileView {
		id: loadFile

		property string loadAvg: ""

		preload: false
		path: "/proc/loadavg"
		onLoaded: {
			const parts = loadFile.text().trim().split(/\s+/);
			if (parts.length >= 3) loadAvg = parts[0] + " " + parts[1] + " " + parts[2];
		}
	}

	Process {
		id: diskProc

		property int diskPercent: 0
		property real diskUsedGb: 0
		property real diskTotalGb: 0

		running: false
		command: ["df", "-B1", "/"]
		stdout: StdioCollector {
			onStreamFinished: {
				const lines = this.text.trim().split("\n");
				if (lines.length < 2) return;
				const cols = lines[1].trim().split(/\s+/);
				if (cols.length < 5) return;
				const totalB = Number(cols[1]);
				const usedB = Number(cols[2]);
				const pct = parseInt(cols[4], 10);
				if (!isNaN(totalB)) diskProc.diskTotalGb = totalB / 1073741824;
				if (!isNaN(usedB)) diskProc.diskUsedGb = usedB / 1073741824;
				if (!isNaN(pct)) diskProc.diskPercent = pct;
			}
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

		preload: true
		path: thermalZone.path
		onLoaded: {
			const raw = parseInt(tempFile.text(), 10);
			if (!isNaN(raw)) tempC = Math.round(raw / 1000);
		}
	}
}
