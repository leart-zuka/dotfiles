import Quickshell
import QtQuick

// Wi-fi dashboard: toggles, network list, inline password entry
Column {
    id: root
    property bool active: false           // popout is open

    property string expanded: ""          // network row that's open
    property string failed: ""            // network whose last attempt failed
    property string failText: ""

    width: 310
    spacing: 12

    onActiveChanged: {
        NetState.setScanning(active);
        if (!active) { expanded = ""; failed = ""; }
    }

    // ── header ──
    Item {
        width: parent.width
        height: 28

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1
            Text {
                text: RadioState.airplane ? "airplane mode"
                    : !NetState.enabled ? "wi-fi off"
                    : NetState.active ? NetState.active.name : "not connected"
                color: Theme.fg
                font.family: Theme.font
                font.pixelSize: Theme.fontSize + 1
                font.bold: true
            }
            Text {
                visible: NetState.enabled && !RadioState.airplane
                text: NetState.scanning ? "scanning…" : "wi-fi"
                color: Theme.fgSoft
                font.family: Theme.font
                font.pixelSize: Theme.fontSize - 2
            }
        }

        Row {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            spacing: 6

            ToggleChip {
                glyph: NetState.enabled ? 0xF05A9 : 0xF05AA
                on: NetState.enabled && !RadioState.airplane
                onToggled: NetState.setEnabled(!NetState.enabled)
            }
            ToggleChip {
                glyph: 0xF001D
                glyphRotation: 45
                accent: Theme.pink
                on: RadioState.airplane
                onToggled: RadioState.setAirplane(!RadioState.airplane)
            }
        }
    }

    Rectangle { width: parent.width; height: 1; color: Theme.border }

    // ── empty states ──
    Text {
        width: parent.width
        visible: text !== ""
        wrapMode: Text.Wrap
        color: Theme.fgSoft
        font.family: Theme.font
        font.pixelSize: Theme.fontSize - 1
        text: RadioState.airplane ? "all radios are off. press the airplane key again or tap the plane."
            : !NetState.enabled ? "wi-fi is turned off."
            : !NetState.device ? "no wi-fi device found (is NetworkManager running?)"
            : NetState.networks.length === 0 ? "looking for networks…"
            : ""
    }

    // ── network list ──
    Flickable {
        id: list
        visible: NetState.enabled && !RadioState.airplane && NetState.networks.length > 0
        width: parent.width
        height: Math.min(contentHeight, 340)
        contentHeight: col.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: col
            width: list.width
            spacing: 4

            Repeater {
                model: ScriptModel { values: NetState.networks }
                NetworkRow { center: root; width: col.width }
            }
        }
    }
}
