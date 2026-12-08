import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick

Scope {
    id: root
    required property var modelData

    // which popout is open on this screen: "", "media", "calendar" or "control"
    property string popout: ""
    function toggle(name) { popout = popout === name ? "" : name }

    // click anywhere outside the bar/popouts -> close
    HyprlandFocusGrab {
        windows: [bar, mediaPop, calendarPop, controlPop]
        active: root.popout !== ""
        onCleared: root.popout = ""
    }

    PanelWindow {
        id: bar
        screen: root.modelData
        anchors { top: true; left: true; right: true }
        margins { top: Theme.gap; left: Theme.edge; right: Theme.edge }
        implicitHeight: Theme.pillHeight
        color: "transparent"
        WlrLayershell.namespace: "jinx-bar"

        // ── left: workspaces + crackle ──
        Row {
            id: leftGroup
            anchors { left: parent.left; verticalCenter: parent.verticalCenter }
            spacing: Theme.gap

            Pill {
                clickable: false
                padding: 6
                Workspaces { anchors.verticalCenter: parent.verticalCenter }
            }

            Pill {
                id: cracklePill
                padding: 10
                active: root.popout === "media"
                onClicked: root.toggle("media")
                Crackle {
                    anchors.verticalCenter: parent.verticalCenter
                    energy: MediaState.playing ? 1 : 0.15
                }
            }
        }

        // ── centre: date + time ──
        Pill {
            anchors.centerIn: parent
            padding: 14
            active: root.popout === "calendar"
            onClicked: root.toggle("calendar")
            Clock { anchors.verticalCenter: parent.verticalCenter }
        }

        // ── right: wifi / brightness / volume / battery ──
        Pill {
            id: statusPill
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            padding: 13
            spacing: 12
            clip: true                      // the airplane flies in from the pill's edge
            active: root.popout === "control"
            onClicked: root.toggle("control")

            NetIndicator        { anchors.verticalCenter: parent.verticalCenter }
            BrightnessIndicator { anchors.verticalCenter: parent.verticalCenter; expanded: statusPill.hovered }
            VolumeIndicator     { anchors.verticalCenter: parent.verticalCenter; expanded: statusPill.hovered }
            BatteryIndicator { anchors.verticalCenter: parent.verticalCenter; expanded: statusPill.hovered }
        }
    }

    // ── popouts ──
    Popout {
        id: mediaPop
        screen: root.modelData
        shown: root.popout === "media"
        side: -1
        offset: Theme.edge + leftGroup.x + cracklePill.x
        onDismissed: root.popout = ""
        MediaView { active: mediaPop.shown }
    }

    Popout {
        id: calendarPop
        screen: root.modelData
        shown: root.popout === "calendar"
        side: 0
        onDismissed: root.popout = ""
        onShownChanged: if (shown) calendar.reset()
        CalendarView { id: calendar }
    }

    Popout {
        id: controlPop
        screen: root.modelData
        shown: root.popout === "control"
        side: 1
        offset: Theme.edge
        onDismissed: root.popout = ""
        ControlCenter { active: controlPop.shown }
    }
}
