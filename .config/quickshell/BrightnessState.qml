pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Screen backlight via brightnessctl. The kernel emits a udev "change" event
// whenever the backlight is written (your brightness keys, this bar, anything),
// so we listen for those instead of polling.
Singleton {
    id: root
    property real level: 0            // 0..1
    property bool available: false    // false on machines without a backlight
    property bool pending: false

    function refresh() {
        if (read.running) pending = true;
        else read.running = true;
    }

    // step in percent, e.g. +5 / -5. Never goes below 1% so the panel stays on.
    function nudge(step) {
        Quickshell.execDetached(["brightnessctl", "-c", "backlight", "-n", "1", "set",
                                 Math.abs(step) + "%" + (step > 0 ? "+" : "-")]);
        level = Math.max(0.01, Math.min(1, level + step / 100));   // feels instant; udev corrects it
    }

    Process {
        id: read
        // output: device,class,current,percent%,max
        command: ["brightnessctl", "-m", "-c", "backlight", "info"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const f = text.trim().split("\n")[0].split(",");
                const cur = parseInt(f[2]), max = parseInt(f[4]);
                root.available = f.length >= 5 && max > 0;
                if (root.available) root.level = cur / max;
            }
        }
        onRunningChanged: if (!running && root.pending) { root.pending = false; running = true; }
    }

    Process {
        id: watcher
        command: ["udevadm", "monitor", "--udev", "--subsystem-match=backlight"]
        running: true
        stdout: SplitParser { onRead: data => { if (data.includes(" change ")) debounce.restart(); } }
        onRunningChanged: if (!running) restart.start()
    }

    Timer { id: debounce; interval: 40; onTriggered: root.refresh() }
    Timer { id: restart; interval: 5000; onTriggered: watcher.running = true }

    // fallback poll if udevadm isn't available for some reason
    Timer {
        interval: 2000
        repeat: true
        running: !watcher.running
        onTriggered: root.refresh()
    }
}
