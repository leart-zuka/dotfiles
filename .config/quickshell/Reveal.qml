import QtQuick

// Small label that slides open when `shown` (used for % on hover)
Text {
    id: root
    property bool shown: false

    width: shown ? implicitWidth : 0
    visible: width > 0.5
    clip: true
    color: Theme.fg
    font.family: Theme.font
    font.pixelSize: Theme.fontSize - 1
    Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
}
