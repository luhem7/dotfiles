import QtQuick
import Quickshell.Io
import qs.components

// Polls `iw` because Quickshell.Networking only supports NetworkManager, and
// WiFi here is managed by iwd.
BarButton {
	id: root

	property var link: null

	function parse(text) {
		const field = re => text.match(re)?.[1] ?? "";
		const freq = parseFloat(field(/^\s*freq: (\S+)/m));
		if (!freq) return null;
		return {
			ssid: field(/^\s*SSID: (.*)$/m),
			band: freq < 3000 ? "2.4 GHz" : freq < 5925 ? "5 GHz" : "6 GHz",
			signal: field(/^\s*signal: (.*)$/m),
			rate: field(/^\s*rx bitrate: ([\d.]+)/m),
		};
	}

	text: link ? Icons.wifi : Icons.wifiOff
	textColor: link ? Theme.green : Theme.textMuted
	onClicked: iw.running = true

	Process {
		id: iw
		command: ["iw", "dev", "wlan0", "link"]
		stdout: StdioCollector {
			id: out
			onStreamFinished: root.link = root.parse(out.text)
		}
	}

	Timer {
		interval: 5000
		running: true
		repeat: true
		triggeredOnStart: true
		onTriggered: iw.running = true
	}

	HoverPopup {
		target: root
		show: root.hovered

		Label { text: root.link ? `${root.link.ssid} · ${root.link.band}` : "WiFi not connected" }
		Label {
			visible: root.link !== null
			text: [root.link?.signal, root.link?.rate && `${Math.round(root.link.rate)} Mbit/s`].filter(Boolean).join(" · ")
			color: Theme.textMuted
		}
	}
}
