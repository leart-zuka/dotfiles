import Quickshell.Networking
import QtQuick

Rectangle {
    id: row
    required property var modelData
    property var center                    // the ControlCenter (shared expand/error state)

    readonly property var net: modelData
    readonly property bool open: center ? center.expanded === net.name : false
    readonly property bool failedHere: center ? center.failed === net.name : false

    readonly property int sec: net.security
    readonly property bool isOpenNet: sec === WifiSecurityType.Open || sec === WifiSecurityType.Owe
    readonly property bool pskCapable: sec === WifiSecurityType.WpaPsk
                                    || sec === WifiSecurityType.Wpa2Psk
                                    || sec === WifiSecurityType.Sae
    readonly property bool needsPassword: !net.known && !isOpenNet
    readonly property bool showPassword: open && !net.connected && pskCapable && (needsPassword || failedHere)
    readonly property bool showEnterpriseHint: open && !net.connected && !pskCapable && !isOpenNet && !net.known

    implicitHeight: content.implicitHeight + 16
    radius: 10
    color: net.connected ? Qt.rgba(1, 0.24, 0.6, 0.10)
         : hover.hovered || open ? Theme.raised : "transparent"
    border.width: net.connected ? 1 : 0
    border.color: Qt.rgba(1, 0.24, 0.6, 0.4)
    Behavior on color { ColorAnimation { duration: 120 } }

    HoverHandler { id: hover }

    Connections {
        target: row.net
        function onConnectionFailed(reason) {
            row.center.failed = row.net.name;
            row.center.expanded = row.net.name;
            row.center.failText = reason === ConnectionFailReason.NoSecrets
                ? (row.pskCapable ? "wrong password?" : "needs credentials. set it up with nmtui")
                : "couldn't connect: " + ConnectionFailReason.toString(reason).toLowerCase();
        }
    }

    function activate() {
        if (net.stateChanging) return;
        if (net.connected || needsPassword) {
            center.failed = "";
            center.expanded = open ? "" : net.name;
            return;
        }
        center.failed = "";
        center.expanded = "";
        net.connect();                      // saved or open network
    }

    Column {
        id: content
        x: 10
        y: 8
        width: row.width - 20
        spacing: 8

        // main line
        Item {
            width: parent.width
            height: 20

            Text {
                id: sig
                anchors.verticalCenter: parent.verticalCenter
                text: NetState.signalIcon(row.net.signalStrength)
                color: row.net.connected ? Theme.pink : Theme.fg
                font.family: Theme.font
                font.pixelSize: 16
            }

            Text {
                anchors {
                    left: sig.right; leftMargin: 10
                    right: tail.left; rightMargin: 8
                    verticalCenter: parent.verticalCenter
                }
                text: row.net.name
                elide: Text.ElideRight
                color: Theme.fg
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
                font.bold: row.net.connected
            }

            Row {
                id: tail
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                spacing: 6

                Text {
                    visible: row.net.stateChanging
                    text: "connecting…"
                    color: Theme.cyan
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize - 2
                    SequentialAnimation on opacity {
                        running: row.net.stateChanging
                        loops: Animation.Infinite
                        alwaysRunToEnd: true
                        NumberAnimation { to: 0.4; duration: 500 }
                        NumberAnimation { to: 1.0; duration: 500 }
                    }
                }
                Text {
                    visible: row.net.connected && !row.net.stateChanging
                    text: "connected"
                    color: Theme.pink
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize - 2
                }
                Text {
                    visible: !row.isOpenNet && !row.net.connected && !row.net.stateChanging
                    text: Theme.icon(0xF033E)
                    color: row.net.known ? Theme.muted : Theme.fgSoft
                    font.family: Theme.font
                    font.pixelSize: 13
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: row.activate()
            }
        }

        // connected -> actions
        Row {
            visible: row.open && row.net.connected
            spacing: 8
            ActionButton {
                text: "disconnect"
                onClicked: { row.net.disconnect(); row.center.expanded = ""; }
            }
            ActionButton {
                text: "forget"
                accent: Theme.pink
                onClicked: { row.net.forget(); row.center.expanded = ""; }
            }
        }

        // new (or rejected) password
        PasswordField {
            width: parent.width
            visible: row.showPassword
            onSubmitted: pw => {
                row.center.failed = "";
                row.net.connectWithPsk(pw);
            }
        }

        Text {
            width: parent.width
            visible: row.showPassword && !row.failedHere
            text: "enter to connect"
            color: Theme.muted
            font.family: Theme.font
            font.pixelSize: Theme.fontSize - 2
        }

        Text {
            width: parent.width
            visible: row.failedHere
            wrapMode: Text.Wrap
            text: row.center.failText
            color: Theme.pink
            font.family: Theme.font
            font.pixelSize: Theme.fontSize - 2
        }

        Text {
            width: parent.width
            visible: row.showEnterpriseHint
            wrapMode: Text.Wrap
            text: "enterprise network (eduroam etc.). set it up once with nmtui, after that it connects from here."
            color: Theme.fgSoft
            font.family: Theme.font
            font.pixelSize: Theme.fontSize - 2
        }
    }
}
