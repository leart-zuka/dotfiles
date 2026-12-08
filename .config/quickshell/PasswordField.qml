import QtQuick

Rectangle {
    id: root
    property bool reveal: false
    signal submitted(string text)

    implicitHeight: 34
    radius: 9
    color: Theme.raised
    border.width: 1
    border.color: input.activeFocus ? Theme.pink : Theme.border
    Behavior on border.color { ColorAnimation { duration: 120 } }

    function focusInput() { input.forceActiveFocus() }
    onVisibleChanged: if (visible) focusInput()

    TextInput {
        id: input
        anchors {
            left: parent.left; right: eye.left
            verticalCenter: parent.verticalCenter
            leftMargin: 12; rightMargin: 6
        }
        clip: true
        color: Theme.fg
        selectionColor: Theme.pink
        selectedTextColor: Theme.ink
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
        echoMode: root.reveal ? TextInput.Normal : TextInput.Password
        passwordCharacter: "•"
        onAccepted: if (text.length >= 8) root.submitted(text)

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: input.text.length === 0
            text: "password"
            color: Theme.muted
            font: input.font
        }
    }

    Text {
        id: eye
        anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
        text: Theme.icon(root.reveal ? 0xF0209 : 0xF0208)
        color: Theme.fgSoft
        font.family: Theme.font
        font.pixelSize: 15

        MouseArea {
            anchors.fill: parent
            anchors.margins: -4
            cursorShape: Qt.PointingHandCursor
            onClicked: root.reveal = !root.reveal
        }
    }
}
