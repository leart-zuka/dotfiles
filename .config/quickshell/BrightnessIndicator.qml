import QtQuick

// Scroll = brightness. Left click falls through to the pill.
// Hidden on machines without a backlight (e.g. the desktop).
Row {
    id: root
    property bool expanded: false
    spacing: 5
    visible: BrightnessState.available

    readonly property real level: BrightnessState.level

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: Theme.icon(root.level < 0.34 ? 0xF00DE        // small sun
                       : root.level < 0.67 ? 0xF00DF        // half sun
                       : 0xF00E0)                          // full sun
        color: Theme.fg
        font.family: Theme.font
        font.pixelSize: 16

        MouseArea {
            anchors.fill: parent
            anchors.margins: -5
            acceptedButtons: Qt.NoButton
            onWheel: wheel => BrightnessState.nudge(wheel.angleDelta.y > 0 ? 5 : -5)
        }
    }

    Reveal {
        anchors.verticalCenter: parent.verticalCenter
        shown: root.expanded
        text: Math.round(root.level * 100) + "%"
    }
}
