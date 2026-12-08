import Quickshell
import Quickshell.Wayland
import QtQuick

// Dropdown card that hangs below the bar. Content sizes the card.
PanelWindow {
    id: root
    property bool shown: false
    property int side: 0              // -1 left, 0 centre, 1 right
    property real offset: 0           // distance from the screen edge (left/right only)
    property int padding: 16
    default property alias content: body.data
    signal dismissed()

    visible: shown || card.opacity > 0
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "jinx-popout"
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    anchors { top: true; left: side < 0; right: side > 0 }
    margins {
        top: Theme.gap * 2 + Theme.pillHeight
        left: side < 0 ? offset : 0
        right: side > 0 ? offset : 0
    }
    implicitWidth: card.implicitWidth
    implicitHeight: card.implicitHeight

    Rectangle {
        id: card
        implicitWidth: body.childrenRect.width + root.padding * 2
        implicitHeight: body.childrenRect.height + root.padding * 2
        width: implicitWidth
        height: implicitHeight
        radius: 16
        color: Theme.surface
        border.width: 1
        border.color: Theme.border

        opacity: root.shown ? 1 : 0
        y: root.shown ? 0 : -10
        Behavior on opacity { NumberAnimation { duration: 150 } }
        Behavior on y { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

        // thin pink -> cyan accent along the top
        Rectangle {
            anchors { top: parent.top; horizontalCenter: parent.horizontalCenter }
            width: parent.width - 2 * parent.radius
            height: 1
            opacity: 0.8
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: Theme.pink }
                GradientStop { position: 0.5; color: Theme.purple }
                GradientStop { position: 1.0; color: Theme.cyan }
            }
        }

        Item {
            id: body
            x: root.padding
            y: root.padding
            focus: true
            Keys.onEscapePressed: root.dismissed()
        }
    }
}
