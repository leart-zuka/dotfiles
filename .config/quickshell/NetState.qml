pragma Singleton
import Quickshell
import Quickshell.Networking
import QtQuick

// Wi-fi state via Quickshell's NetworkManager backend
Singleton {
    id: root

    readonly property var device: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property bool enabled: Networking.wifiEnabled

    // connected first, then saved networks, then by signal
    readonly property var networks: device
        ? device.networks.values
            .filter(n => n.name !== "")
            .sort((a, b) => (b.connected - a.connected)
                         || (b.known - a.known)
                         || (b.signalStrength - a.signalStrength))
        : []

    readonly property var active: networks.find(n => n.connected) ?? null
    readonly property bool connected: active !== null
    readonly property bool busy: networks.some(n => n.stateChanging)
    readonly property bool scanning: device?.scannerEnabled ?? false

    readonly property string icon: !enabled ? Theme.icon(0xF05AA)          // wifi-off
                                 : !active  ? Theme.icon(0xF092F)          // empty fan
                                 : signalIcon(active.signalStrength)

    function signalIcon(s) {
        const glyphs = [0xF092F, 0xF091F, 0xF0922, 0xF0925, 0xF0928];
        return Theme.icon(glyphs[Math.max(1, Math.min(4, Math.ceil(s * 4)))]);
    }

    function setEnabled(on) { Networking.wifiEnabled = on }
    function setScanning(on) { if (device) device.scannerEnabled = on }
}
