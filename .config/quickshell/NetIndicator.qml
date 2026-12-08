import QtQuick

// Wi-fi strength icon. When airplane mode turns on, a little plane flies in
// from the left edge of the pill and parks here; when it turns off it
// flies away to the right and the wi-fi icon comes back.
Item {
    id: root
    implicitWidth: 18
    implicitHeight: 18
    readonly property bool airplane: RadioState.airplane

    Text {
        id: wifi
        anchors.centerIn: parent
        text: NetState.icon
        color: NetState.busy ? Theme.cyan : NetState.connected ? Theme.fg : Theme.fgSoft
        font.family: Theme.font
        font.pixelSize: 16
        Behavior on color { ColorAnimation { duration: 200 } }
    }

    // contrail
    Rectangle {
        id: trail
        visible: plane.visible
        width: 0
        height: 1.5
        radius: 1
        x: plane.x + 3 - width
        y: plane.y + plane.height / 2
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 1.0; color: Theme.pink }
        }
    }

    Text {
        id: plane
        property real bob: 0
        readonly property real restX: (root.width - width) / 2
        visible: false
        x: restX
        y: (root.height - height) / 2 + bob
        text: Theme.icon(0xF001D)
        rotation: 45                 // the glyph points north-east; this makes it fly right
        color: Theme.pink
        font.family: Theme.font
        font.pixelSize: 15
    }

    SequentialAnimation {
        id: flyIn
        ScriptAction { script: { flyOut.stop(); plane.x = -44; plane.bob = 0; trail.width = 0; plane.visible = true } }
        ParallelAnimation {
            NumberAnimation { target: plane; property: "x"; to: plane.restX; duration: 1100; easing.type: Easing.OutCubic }
            SequentialAnimation {             // wifi icon ducks out as the plane arrives
                PauseAnimation { duration: 180 }
                ParallelAnimation {
                    NumberAnimation { target: wifi; property: "opacity"; to: 0; duration: 220 }
                    NumberAnimation { target: wifi; property: "scale"; to: 0.3; duration: 220; easing.type: Easing.InBack }
                }
            }
            SequentialAnimation {
                NumberAnimation { target: trail; property: "width"; to: 26; duration: 350; easing.type: Easing.OutQuad }
                NumberAnimation { target: trail; property: "width"; to: 0; duration: 750; easing.type: Easing.InQuad }
            }
            SequentialAnimation {
                NumberAnimation { target: plane; property: "bob"; to: -3; duration: 360; easing.type: Easing.InOutSine }
                NumberAnimation { target: plane; property: "bob"; to: 2; duration: 380; easing.type: Easing.InOutSine }
                NumberAnimation { target: plane; property: "bob"; to: 0; duration: 360; easing.type: Easing.InOutSine }
            }
        }
    }

    SequentialAnimation {
        id: flyOut
        ScriptAction { script: flyIn.stop() }
        ParallelAnimation {
            NumberAnimation { target: plane; property: "x"; to: root.width + 140; duration: 750; easing.type: Easing.InCubic }
            NumberAnimation { target: plane; property: "bob"; to: -5; duration: 750; easing.type: Easing.InQuad }
            NumberAnimation { target: trail; property: "width"; to: 34; duration: 500 }
            SequentialAnimation {             // wifi pops back once the plane has left
                PauseAnimation { duration: 350 }
                ParallelAnimation {
                    NumberAnimation { target: wifi; property: "opacity"; to: 1; duration: 250 }
                    NumberAnimation { target: wifi; property: "scale"; to: 1; duration: 350; easing.type: Easing.OutBack }
                }
            }
        }
        ScriptAction { script: { plane.visible = false; plane.bob = 0; trail.width = 0 } }
    }

    // e.g. a monitor plugged in while airplane mode is already on
    function snap() {
        flyIn.stop(); flyOut.stop();
        plane.x = plane.restX; plane.bob = 0; trail.width = 0;
        plane.visible = airplane;
        wifi.opacity = airplane ? 0 : 1;
        wifi.scale = airplane ? 0.3 : 1;
    }

    // e.g. a monitor plugged in while airplane mode is already on
    Component.onCompleted: snap()

    onAirplaneChanged: {
        if (!RadioState.settled) { snap(); return; }   // startup: no show, just put it there
        airplane ? flyIn.restart() : flyOut.restart();
    }
}
