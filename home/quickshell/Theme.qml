pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root

    readonly property string stateDir:
        (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/kuan-theme"
    property string mode: "dark"
    readonly property bool dark: mode !== "light"

    function toggle(): void { toggleProc.running = true }

    FileView {
        id: modeFile
        path: root.stateDir + "/mode"
        watchChanges: true
        blockLoading: true
        onFileChanged: reload()
        onLoaded: {
            const m = text().trim()
            if ((m === "dark" || m === "light") && m !== root.mode) root.mode = m
        }
    }

    Process { id: toggleProc; command: ["theme", "toggle"] }

    readonly property color base:    dark ? "#131518" : "#ffffff"
    readonly property color surface: dark ? "#17191d" : "#f7f8fa"
    readonly property color raised:  dark ? "#222529" : "#dfe1e5"
    readonly property color line:    dark ? "#2c3035" : "#ebecf0"
    readonly property color track:   line
    readonly property color sep:     line
    readonly property color hover:   raised
    readonly property color ink:     line

    readonly property color text:   dark ? "#9c988f" : "#6c707e"
    readonly property color bright: dark ? "#ddd6c6" : "#080808"
    readonly property color muted:  dark ? "#5c5f65" : "#a8adbd"

    readonly property color accent: dark ? "#8ea5a6" : "#3574f0"
    readonly property color green:  dark ? "#95a88c" : "#208a3c"
    readonly property color red:    dark ? "#c48b82" : "#db3b4b"

    readonly property int barHeight:  30
    readonly property int pillHeight: barHeight
    readonly property int dotSize:    22
    readonly property int shadow:     0
    readonly property int cardShadow: 0
    readonly property real stroke:    1
    readonly property int pillPad:    12
    readonly property int pillGap:    14
    readonly property int widgetGap:  8
    readonly property int cardRadius: 0
    readonly property int barMargin:  0

    readonly property string font:     "Inter"
    readonly property string fontMono: "Maple Mono NF"
    readonly property int fontSize:   13
    readonly property int fontSizeSm: 12
    readonly property int barFontSize: 13
    readonly property int iconSize:   16
    readonly property real glyphScale: iconSize / 20

    readonly property int durFast: 90
    readonly property int durMed:  140
    readonly property int durSlow: 200
    readonly property int easeOut:    Easing.OutCubic
    readonly property int easeInOut:  Easing.InOutQuad
    readonly property int easeSpring: Easing.OutCubic
    readonly property real overshoot: 0
}
