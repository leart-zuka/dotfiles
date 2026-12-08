import Quickshell
import Quickshell.Hyprland
import QtQuick

// Roman numerals, only for workspaces that exist. Hyprland drops empty
// workspaces as soon as you leave them, so this is "has windows" + the
// one you're currently on.
Item {
    id: root
    implicitWidth: row.implicitWidth
    implicitHeight: Theme.pillHeight - 8

    function roman(n) {
        const table = [[1000, "M"], [900, "CM"], [500, "D"], [400, "CD"], [100, "C"], [90, "XC"],
                       [50, "L"], [40, "XL"], [10, "X"], [9, "IX"], [5, "V"], [4, "IV"], [1, "I"]];
        let out = "";
        for (const [value, numeral] of table)
            while (n >= value) { out += numeral; n -= value; }
        return out;
    }

    function cycle(dir) {
        const target = dir > 0 ? "e+1" : "e-1";
        Hyprland.dispatch(Hyprland.usingLua
            ? `hl.dsp.focus({ workspace = "${target}" })`
            : `workspace ${target}`);
    }

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Repeater {
            model: ScriptModel {
                values: Hyprland.workspaces.values
                    .filter(w => w.id > 0)              // skip special workspaces
                    .sort((a, b) => a.id - b.id)
            }

            delegate: Item {
                id: ws
                required property var modelData
                readonly property bool focused: modelData.focused
                readonly property bool urgent: modelData.urgent

                implicitWidth: Math.max(label.implicitWidth + 16, height)
                implicitHeight: root.implicitHeight

                Rectangle {
                    anchors.fill: parent
                    radius: height / 2
                    color: Theme.pink
                    opacity: ws.focused ? 0.18 : 0
                    Behavior on opacity { NumberAnimation { duration: 160 } }
                }

                Text {
                    id: label
                    anchors.centerIn: parent
                    text: root.roman(ws.modelData.id)
                    color: ws.focused ? Theme.pink : ws.urgent ? Theme.cyan : Theme.fg
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize
                    font.letterSpacing: 0.5
                    Behavior on color { ColorAnimation { duration: 160 } }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: ws.modelData.activate()
                }
            }
        }
    }

    // scroll to cycle through existing workspaces
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        onWheel: wheel => root.cycle(wheel.angleDelta.y > 0 ? -1 : 1)
    }
}
