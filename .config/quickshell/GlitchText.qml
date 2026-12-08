import QtQuick

// Text with a faint pink/cyan chromatic split that twitches every few seconds
Item {
    id: root
    property string text
    property int pixelSize: Theme.fontSize
    property bool bold: true
    property bool glitchy: true
    property real split: 0.6
    property real jitter: 0

    implicitWidth: main.implicitWidth
    implicitHeight: main.implicitHeight

    Text {
        text: root.text
        font: main.font
        color: Theme.cyan
        opacity: 0.5
        x: -root.split - root.jitter
        y: root.jitter * 0.3
    }
    Text {
        text: root.text
        font: main.font
        color: Theme.pink
        opacity: 0.5
        x: root.split + root.jitter
        y: -root.jitter * 0.3
    }
    Text {
        id: main
        text: root.text
        color: Theme.fg
        font.family: Theme.font
        font.pixelSize: root.pixelSize
        font.bold: root.bold
    }

    Timer {
        running: root.glitchy
        repeat: true
        interval: 6000
        onTriggered: {
            interval = 4000 + Math.random() * 8000
            glitch.restart()
        }
    }

    SequentialAnimation {
        id: glitch
        NumberAnimation { target: root; property: "jitter"; to: 3;   duration: 40 }
        NumberAnimation { target: root; property: "jitter"; to: -2;  duration: 40 }
        NumberAnimation { target: root; property: "jitter"; to: 1.5; duration: 30 }
        NumberAnimation { target: root; property: "jitter"; to: 0;   duration: 70 }
    }
}
