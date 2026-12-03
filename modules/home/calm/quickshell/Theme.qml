pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Flat and quiet: one surface colour, 1px rules, no shadows or rounding, one
// muted accent. Ink and IntelliJ Light, mirrored from ../palette.nix; change both
// together. `theme` writes the mode file and this follows it.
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
        // A rewrite can be read half-done; ignore anything but a known mode.
        onLoaded: {
            const m = text().trim()
            if ((m === "dark" || m === "light") && m !== root.mode) root.mode = m
        }
    }

    Process { id: toggleProc; command: ["theme", "toggle"] }

    // Surfaces
    readonly property color base:    dark ? "#131518" : "#ffffff"   // desktop, overlay fills
    readonly property color surface: dark ? "#17191d" : "#f7f8fa"   // bar, cards, panels
    readonly property color raised:  dark ? "#222529" : "#dfe1e5"   // hover, selection
    readonly property color line:    dark ? "#2c3035" : "#ebecf0"   // 1px rules and outlines
    readonly property color track:   line
    readonly property color sep:     line
    readonly property color hover:   raised
    readonly property color ink:     line

    // Text
    readonly property color text:   dark ? "#9c988f" : "#6c707e"    // labels, icons at rest
    readonly property color bright: dark ? "#ddd6c6" : "#080808"    // values, emphasis
    readonly property color muted:  dark ? "#5c5f65" : "#a8adbd"    // off, disabled

    // Accents
    readonly property color accent: dark ? "#8ea5a6" : "#3574f0"    // focus, "on"
    readonly property color green:  dark ? "#95a88c" : "#208a3c"    // running, charging
    readonly property color red:    dark ? "#c48b82" : "#db3b4b"    // muted, low battery, errors

    // Geometry
    readonly property int barHeight:  30
    readonly property int pillHeight: barHeight
    readonly property int dotSize:    22
    readonly property int shadow:     0
    readonly property int cardShadow: 0
    readonly property real stroke:    1
    readonly property int pillPad:    12
    readonly property int pillGap:    14     // between status items
    readonly property int widgetGap:  8
    readonly property int cardRadius: 0
    readonly property int barMargin:  0

    // Type
    readonly property string font:     "Inter"
    readonly property string fontMono: "Maple Mono NF"
    readonly property int fontSize:   13
    readonly property int fontSizeSm: 12
    readonly property int barFontSize: 13
    readonly property int iconSize:   16
    // Drawn glyphs (RAM ring, battery) are authored for a 20px icon.
    readonly property real glyphScale: iconSize / 20

    // Motion: short and plain, nothing overshoots.
    readonly property int durFast: 90
    readonly property int durMed:  140
    readonly property int durSlow: 200
    readonly property int easeOut:    Easing.OutCubic
    readonly property int easeInOut:  Easing.InOutQuad
    readonly property int easeSpring: Easing.OutCubic
    readonly property real overshoot: 0
}
