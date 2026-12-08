import Quickshell.Services.UPower
import QtQuick

// Slim drawn battery. Cyan + pulsing while charging, pink + pulsing when low.
// Percentage slides out when you hover the pill.
Row {
    id: root
    property bool expanded: false
    spacing: 5

    readonly property var dev: UPower.displayDevice
    readonly property real pct: dev?.percentage ?? 0              // 0..1
    readonly property bool charging: dev?.state === UPowerDeviceState.Charging
    readonly property bool plugged: charging || dev?.state === UPowerDeviceState.FullyCharged
    readonly property bool low: pct <= 0.15 && !plugged

    visible: dev?.isPresent ?? false

    Item {
        anchors.verticalCenter: parent.verticalCenter
        width: 23
        height: 12

        Rectangle {
            id: body
            y: 0.5
            width: 20
            height: 11
            radius: 3.5
            color: "transparent"
            border.width: 1.5
            border.color: root.low ? Theme.pink : Theme.fg
            opacity: 0.9
        }

        Rectangle {
            x: 21
            anchors.verticalCenter: body.verticalCenter
            width: 2
            height: 5
            radius: 1
            color: body.border.color
            opacity: 0.9
        }

        Rectangle {
            x: 3
            y: 3.5
            width: Math.max(1.5, 14 * root.pct)
            height: 5
            radius: 1.5
            color: root.low ? Theme.pink : root.plugged ? Theme.cyan : Theme.fg
            Behavior on width { NumberAnimation { duration: 400 } }
            Behavior on color { ColorAnimation { duration: 300 } }

            SequentialAnimation on opacity {
                running: root.charging || root.low
                loops: Animation.Infinite
                alwaysRunToEnd: true
                NumberAnimation { to: 0.35; duration: 900; easing.type: Easing.InOutSine }
                NumberAnimation { to: 1.0;  duration: 900; easing.type: Easing.InOutSine }
            }
        }
    }

    Reveal {
        anchors.verticalCenter: parent.verticalCenter
        shown: root.expanded
        text: Math.round(root.pct * 100) + "%"
        color: root.low ? Theme.pink : Theme.fg
    }
}
