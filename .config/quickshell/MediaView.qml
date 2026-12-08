import Quickshell
import Quickshell.Widgets
import QtQuick

// Now playing (MPRIS: firefox, mpd via mpd-mpris, …) with controls
Column {
    id: root
    property bool active: false
    readonly property var p: MediaState.player

    width: 320
    spacing: 14

    function fmt(s) {
        s = Math.max(0, Math.floor(s));
        const m = Math.floor(s / 60), r = s % 60;
        return m + ":" + (r < 10 ? "0" : "") + r;
    }

    // MPRIS doesn't push position updates, so poke it while visible
    Timer {
        running: root.active && (root.p?.isPlaying ?? false)
        interval: 1000
        repeat: true
        onTriggered: root.p.positionChanged()
    }

    // ── player switcher (only if there's more than one) ──
    Row {
        visible: MediaState.players.length > 1
        spacing: 6

        Repeater {
            model: MediaState.players
            delegate: Rectangle {
                required property var modelData
                readonly property bool current: modelData === root.p
                implicitWidth: chip.implicitWidth + 18
                implicitHeight: 22
                radius: 11
                color: current ? Qt.rgba(1, 0.24, 0.6, 0.16) : "transparent"
                border.width: 1
                border.color: current ? Theme.pink : Theme.border

                Text {
                    id: chip
                    anchors.centerIn: parent
                    text: MediaState.niceName(parent.modelData)
                    color: parent.current ? Theme.pink : Theme.fgSoft
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize - 2
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: MediaState.pinned = parent.modelData
                }
            }
        }
    }

    // ── nothing playing ──
    Column {
        visible: !root.p
        spacing: 4
        Text {
            text: "nothing playing"
            color: Theme.fg
            font.family: Theme.font
            font.pixelSize: Theme.fontSize + 1
            font.bold: true
        }
        Text {
            width: root.width
            wrapMode: Text.Wrap
            text: "start something in firefox or ncmpcpp."
            color: Theme.fgSoft
            font.family: Theme.font
            font.pixelSize: Theme.fontSize - 1
        }
    }

    // ── track ──
    Row {
        visible: !!root.p
        spacing: 14

        ClippingRectangle {
            width: 68
            height: 68
            radius: 12
            color: Theme.raised

            Image {
                id: art
                anchors.fill: parent
                source: root.p?.trackArtUrl ?? ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                sourceSize.width: 136
                sourceSize.height: 136
                visible: status === Image.Ready
            }
            Text {
                anchors.centerIn: parent
                visible: art.status !== Image.Ready
                text: Theme.icon(0xF0387)
                color: Theme.pink
                font.family: Theme.font
                font.pixelSize: 28
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: root.width - 82
            spacing: 3

            Text {
                width: parent.width
                text: root.p?.trackTitle || "unknown track"
                elide: Text.ElideRight
                color: Theme.fg
                font.family: Theme.font
                font.pixelSize: Theme.fontSize + 1
                font.bold: true
            }
            Text {
                width: parent.width
                visible: text !== ""
                text: root.p?.trackArtist ?? ""
                elide: Text.ElideRight
                color: Theme.fgSoft
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
            }
            Text {
                width: parent.width
                visible: text !== ""
                text: root.p?.trackAlbum ?? ""
                elide: Text.ElideRight
                color: Theme.muted
                font.family: Theme.font
                font.pixelSize: Theme.fontSize - 2
            }
        }
    }

    // ── progress ──
    Column {
        visible: !!root.p && root.p.lengthSupported && root.p.length > 0
        width: root.width
        spacing: 4

        Item {
            id: track
            width: parent.width
            height: 12
            readonly property real frac: root.p && root.p.length > 0
                ? Math.max(0, Math.min(1, root.p.position / root.p.length)) : 0

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 3
                radius: 1.5
                color: Theme.raised
            }
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width * track.frac
                height: 3
                radius: 1.5
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: Theme.purple }
                    GradientStop { position: 1.0; color: Theme.pink }
                }
            }
            Rectangle {
                x: parent.width * track.frac - width / 2
                anchors.verticalCenter: parent.verticalCenter
                width: 7
                height: 7
                rotation: 45
                color: Theme.cyan
            }
            MouseArea {
                anchors.fill: parent
                enabled: root.p?.canSeek ?? false
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: mouse => root.p.position = mouse.x / width * root.p.length
            }
        }

        Item {
            width: parent.width
            height: 14
            Text {
                text: root.fmt(root.p?.position ?? 0)
                color: Theme.fgSoft
                font.family: Theme.font
                font.pixelSize: Theme.fontSize - 2
            }
            Text {
                anchors.right: parent.right
                text: root.fmt(root.p?.length ?? 0)
                color: Theme.fgSoft
                font.family: Theme.font
                font.pixelSize: Theme.fontSize - 2
            }
        }
    }

    // ── controls ──
    Row {
        visible: !!root.p
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 20

        IconButton {
            anchors.verticalCenter: parent.verticalCenter
            glyph: 0xF04AE
            enabled: root.p?.canGoPrevious ?? false
            onClicked: root.p.previous()
        }
        IconButton {
            anchors.verticalCenter: parent.verticalCenter
            size: 42
            primary: true
            glyph: root.p?.isPlaying ? 0xF03E4 : 0xF040A
            enabled: root.p?.canTogglePlaying ?? false
            onClicked: root.p.togglePlaying()
        }
        IconButton {
            anchors.verticalCenter: parent.verticalCenter
            glyph: 0xF04AD
            enabled: root.p?.canGoNext ?? false
            onClicked: root.p.next()
        }
    }
}
