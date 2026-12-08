import Quickshell
import QtQuick

ShellRoot {
    // one bar (plus its popouts) per monitor
    Variants {
        model: Quickshell.screens
        Bar {}
    }
}
