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

    readonly property color base:    dark ? Colors.darkBase : Colors.lightBase
    readonly property color surface: dark ? Colors.darkSurface : Colors.lightSurface
    readonly property color raised:  dark ? Colors.darkRaised : Colors.lightRaised
    readonly property color line:    dark ? Colors.darkLine : Colors.lightLine
    readonly property color track:   line
    readonly property color sep:     line
    readonly property color hover:   raised
    readonly property color ink:     line

    readonly property color text:   dark ? Colors.darkText : Colors.lightText
    readonly property color bright: dark ? Colors.darkBright : Colors.lightBright
    readonly property color muted:  dark ? Colors.darkMuted : Colors.lightMuted

    readonly property color accent: dark ? Colors.darkAccent : Colors.lightAccent
    readonly property color green:  dark ? Colors.darkShellGreen : Colors.lightShellGreen
    readonly property color red:    dark ? Colors.darkShellRed : Colors.lightShellRed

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
