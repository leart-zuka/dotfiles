pragma Singleton
import Quickshell
import QtQuick

// Jinx palette: zaun-night black, hot pink, blue-braid cyan, shimmer purple
Singleton {
    // surfaces
    readonly property color pill:      "#e60e0c16"
    readonly property color pillHover: "#f21b1628"
    readonly property color surface:   "#f50e0c16"   // popouts
    readonly property color raised:    "#221c32"     // rows, inputs, tracks inside popouts
    readonly property color border:    "#2e2742"

    // text: everything you need to *read* is fg or fgSoft
    readonly property color fg:     "#f4f0fa"
    readonly property color fgSoft: "#c9c1dc"
    readonly property color muted:  "#6e6585"        // decoration / out-of-month days only
    readonly property color ink:    "#140d18"        // text on pink

    readonly property color pink:   "#ff3d9a"
    readonly property color cyan:   "#33e1ed"
    readonly property color purple: "#9d4edd"

    readonly property string font: "Mononoki Nerd Font"
    readonly property int fontSize: 13

    readonly property int pillHeight: 30
    readonly property int gap: 6       // between pills, and bar <-> screen top
    readonly property int edge: 10     // bar <-> screen sides

    // Day/month names follow your LC_TIME (de_DE -> "Mo", "Dez").
    // Use Qt.locale("en_GB") for English names with 24h time and Monday-first weeks.
    readonly property var locale: Qt.locale("en_GB")

    // Nerd Font (Material Design) glyph from its codepoint
    function icon(cp) { return String.fromCodePoint(cp) }
}
