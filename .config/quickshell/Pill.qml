import QtQuick

// A floating rounded island. Children are laid out in a centred Row.
Rectangle {
    id: root
    default property alias content: row.data
    property alias spacing: row.spacing
    property int padding: 12
    property bool active: false        // its popout is open
    property bool clickable: true
    readonly property bool hovered: hover.hovered
    signal clicked()

    implicitWidth: row.implicitWidth + padding * 2
    implicitHeight: Theme.pillHeight
    radius: height / 2
    color: hovered && clickable ? Theme.pillHover : Theme.pill
    border.width: 1
    border.color: active ? Theme.pink : Theme.border

    Behavior on color { ColorAnimation { duration: 120 } }
    Behavior on border.color { ColorAnimation { duration: 160 } }

    HoverHandler { id: hover }

    MouseArea {
        anchors.fill: parent
        enabled: root.clickable
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8
    }
}
