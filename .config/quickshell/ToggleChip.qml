import QtQuick

// Icon toggle (wi-fi on/off, airplane mode)
Rectangle {
    id: root
    property int glyph
    property real glyphRotation: 0
    property bool on: false
    property color accent: Theme.cyan
    signal toggled()

    implicitWidth: 38
    implicitHeight: 28
    radius: height / 2
    color: on ? Qt.rgba(accent.r, accent.g, accent.b, 0.16)
              : hover.hovered ? Theme.raised : "transparent"
    border.width: 1
    border.color: on ? accent : Theme.border
    Behavior on color { ColorAnimation { duration: 150 } }
    Behavior on border.color { ColorAnimation { duration: 150 } }

    Text {
        anchors.centerIn: parent
        text: Theme.icon(root.glyph)
        rotation: root.glyphRotation
        color: root.on ? root.accent : Theme.fgSoft
        font.family: Theme.font
        font.pixelSize: 15
    }

    HoverHandler { id: hover }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
