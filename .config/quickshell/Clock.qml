import Quickshell
import QtQuick

Row {
    spacing: 10

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: clock.date.toLocaleString(Theme.locale, "ddd d MMM")
        color: Theme.fg
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 4; height: 4
        rotation: 45
        color: Theme.pink
    }

    GlitchText {
        anchors.verticalCenter: parent.verticalCenter
        text: clock.date.toLocaleString(Theme.locale, "HH:mm")
    }

}
