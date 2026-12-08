import QtQuick

// Small outlined text button
Rectangle {
    id: root
    property alias text: label.text
    property color accent: Theme.fg
    signal clicked()

    implicitWidth: label.implicitWidth + 22
    implicitHeight: 26
    radius: height / 2
    color: hover.hovered ? Theme.raised : "transparent"
    border.width: 1
    border.color: hover.hovered ? root.accent : Theme.border
    Behavior on border.color { ColorAnimation { duration: 120 } }

    Text {
        id: label
        anchors.centerIn: parent
        color: root.accent
        font.family: Theme.font
        font.pixelSize: Theme.fontSize - 1
    }

    HoverHandler { id: hover }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
