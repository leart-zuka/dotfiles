pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Airplane mode = every wifi and bluetooth radio is rfkill-blocked
// (what the Framework's airplane key does). Watches `rfkill event`.
Singleton {
    id: root
    property bool airplane: false
    property bool settled: false      // false until the first real reading

    function setAirplane(on) {
        Quickshell.execDetached(["rfkill", on ? "block" : "unblock", "all"]);
    }

    Process {
        id: watcher
        command: ["rfkill", "event"]
        running: true
        stdout: SplitParser { onRead: debounce.restart() }
        onRunningChanged: if (!running) restart.start()
    }

    Timer { id: restart; interval: 5000; onTriggered: watcher.running = true }
    Timer { id: debounce; interval: 120; onTriggered: query.running = true }

    // fallback poll if the watcher isn't running for some reason
    Timer {
        interval: 4000
        repeat: true
        running: !watcher.running
        onTriggered: query.running = true
    }

    Process {
        id: query
        command: ["rfkill", "--noheadings", "--raw", "--output", "TYPE,SOFT,HARD"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const rows = text.trim().split("\n").filter(l => l).map(l => l.trim().split(/\s+/));
                const blocked = r => r[1] === "blocked" || r[2] === "blocked";
                const wlan = rows.filter(r => r[0] === "wlan");
                const bt = rows.filter(r => r[0] === "bluetooth");
                root.airplane = wlan.length > 0 && wlan.every(blocked) && bt.every(blocked);
                root.settled = true;
            }
        }
    }
}
