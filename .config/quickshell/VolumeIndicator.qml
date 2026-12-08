import Quickshell.Services.Pipewire
import QtQuick

// Scroll = volume, middle click = mute. Left click falls through to the pill.
Row {
    id: root
    property bool expanded: false
    spacing: 5

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property real vol: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false

    PwObjectTracker { objects: root.sink ? [root.sink] : [] }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: Theme.icon(root.muted || root.vol < 0.01 ? 0xF0581
                       : root.vol < 0.34 ? 0xF057F
                       : root.vol < 0.67 ? 0xF0580 : 0xF057E)
        color: root.muted ? Theme.fgSoft : Theme.fg
        font.family: Theme.font
        font.pixelSize: 16

        MouseArea {
            anchors.fill: parent
            anchors.margins: -5
            acceptedButtons: Qt.MiddleButton
            onClicked: if (root.sink) root.sink.audio.muted = !root.muted
            onWheel: wheel => {
                if (!root.sink) return;
                const step = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
                root.sink.audio.volume = Math.max(0, Math.min(1, root.vol + step));
            }
        }
    }

    Reveal {
        anchors.verticalCenter: parent.verticalCenter
        shown: root.expanded
        text: root.muted ? "muted" : Math.round(root.vol * 100) + "%"
    }
}
