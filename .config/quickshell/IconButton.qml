import QtQuick

Rectangle {
    id: root
    property int glyph
    property bool primary: false       // filled pink circle
    property int size: 32
    property real glyphRotation: 0
    signal clicked()

    width: size
    height: size
    radius: size / 2
    color: primary ? Theme.pink : hover.hovered && enabled ? Theme.raised : "transparent"
    opacity: enabled ? 1 : 0.35
    Behavior on color { ColorAnimation { duration: 120 } }

    Text {
        anchors.centerIn: parent
        text: Theme.icon(root.glyph)
        rotation: root.glyphRotation
        color: root.primary ? Theme.ink : Theme.fg
        font.family: Theme.font
        font.pixelSize: Math.round(root.size * 0.55)
    }

    HoverHandler { id: hover }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
