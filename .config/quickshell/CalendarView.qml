import Quickshell
import QtQuick

// Month view. Scroll or use the arrows to change month, click the month
// name to jump back to today. (Google Calendar hookup can slot in later.)
Column {
    id: root
    spacing: 12

    readonly property int cell: 36
    readonly property int weekCol: 30
    width: weekCol + 7 * cell

    SystemClock { id: clock; precision: SystemClock.Minutes }

    property int viewYear: 2000
    property int viewMonth: 0
    function reset() { const d = new Date(); viewYear = d.getFullYear(); viewMonth = d.getMonth(); }
    function shift(n) { const d = new Date(viewYear, viewMonth + n, 1); viewYear = d.getFullYear(); viewMonth = d.getMonth(); }
    Component.onCompleted: reset()

    readonly property int firstDow: Theme.locale.firstDayOfWeek % 7      // JS numbering, 0 = Sunday
    readonly property var days: {
        const first = new Date(viewYear, viewMonth, 1);
        const offset = (first.getDay() - firstDow + 7) % 7;
        const out = [];
        for (let i = 0; i < 42; i++) out.push(new Date(viewYear, viewMonth, 1 - offset + i));
        return out;
    }

    function sameDay(a, b) {
        return a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate();
    }
    function isoWeek(d) {
        const t = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()));
        const wd = t.getUTCDay() || 7;
        t.setUTCDate(t.getUTCDate() + 4 - wd);
        const y0 = new Date(Date.UTC(t.getUTCFullYear(), 0, 1));
        return Math.ceil(((t - y0) / 86400000 + 1) / 7);
    }

    // ── today ──
    Column {
        spacing: 2
        Text {
            text: clock.date.toLocaleString(Theme.locale, "dddd")
            color: Theme.pink
            font.family: Theme.font
            font.pixelSize: Theme.fontSize
        }
        Text {
            text: clock.date.toLocaleString(Theme.locale, "d MMMM yyyy")
            color: Theme.fg
            font.family: Theme.font
            font.pixelSize: 20
            font.bold: true
        }
    }

    Rectangle { width: parent.width; height: 1; color: Theme.border }

    // ── month switcher ──
    Item {
        width: parent.width
        height: 28

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: new Date(root.viewYear, root.viewMonth, 1).toLocaleString(Theme.locale, "MMMM yyyy")
            color: Theme.fg
            font.family: Theme.font
            font.pixelSize: Theme.fontSize + 1
            font.bold: true

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.reset()
            }
        }

        Row {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            spacing: 2
            IconButton { size: 28; glyph: 0xF0141; onClicked: root.shift(-1) }
            IconButton { size: 28; glyph: 0xF0142; onClicked: root.shift(1) }
        }
    }

    // ── grid ──
    Column {
        spacing: 2

        Row {
            Item { width: root.weekCol; height: 20 }
            Repeater {
                model: 7
                Text {
                    required property int index
                    width: root.cell
                    horizontalAlignment: Text.AlignHCenter
                    text: Theme.locale.dayName((root.firstDow + index) % 7, Locale.ShortFormat).slice(0, 2)
                    color: Theme.fgSoft
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize - 2
                }
            }
        }

        Repeater {
            model: 6
            Row {
                id: week
                required property int index

                Text {
                    width: root.weekCol
                    height: 32
                    verticalAlignment: Text.AlignVCenter
                    text: root.isoWeek(root.days[week.index * 7 + (1 - root.firstDow + 7) % 7])
                    color: Theme.muted
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize - 3
                }

                Repeater {
                    model: 7
                    Item {
                        required property int index
                        readonly property var day: root.days[week.index * 7 + index]
                        readonly property bool inMonth: day.getMonth() === root.viewMonth
                        readonly property bool today: root.sameDay(day, clock.date)
                        readonly property bool weekend: day.getDay() === 0 || day.getDay() === 6

                        width: root.cell
                        height: 32

                        Rectangle {
                            anchors.centerIn: parent
                            width: 28
                            height: 28
                            radius: 14
                            color: Theme.pink
                            visible: parent.today
                        }
                        Text {
                            anchors.centerIn: parent
                            text: parent.day.getDate()
                            color: parent.today ? Theme.ink
                                 : !parent.inMonth ? Theme.muted
                                 : parent.weekend ? Theme.cyan : Theme.fg
                            font.family: Theme.font
                            font.pixelSize: Theme.fontSize
                            font.bold: parent.today
                        }
                    }
                }
            }
        }

        // scroll over the grid to flip months
        WheelHandler {
            onWheel: event => root.shift(event.angleDelta.y > 0 ? -1 : 1)
        }
    }
}
