pragma Singleton
import QtQuick

QtObject {
    readonly property color base:    "#121a24"
    readonly property color surface: "#1a2533"
    readonly property color raised:  "#273648"
    readonly property color track:   "#2e4058"
    readonly property color sep:     "#24324a"
    readonly property color hover:   "#213044"
    readonly property color ink:     "#080c12"

    readonly property color text:   "#8fa6bf"
    readonly property color bright: "#e8eef2"
    readonly property color muted:  "#5a7089"

    readonly property color accent: "#aebcf0"
    readonly property color green:  "#8fc7b0"
    readonly property color red:    "#e0948a"

    readonly property int pillHeight: 42
    readonly property int dotSize:    36
    readonly property int shadow:     2
    readonly property int cardShadow: 3
    readonly property real stroke:    1.5
    readonly property int pillPad:    11
    readonly property int pillGap:    12
    readonly property int widgetGap:  8
    readonly property int cardRadius: 14
    readonly property int barMargin:  8
    readonly property int barHeight:  pillHeight + shadow

    readonly property string font:     "Fredoka"
    readonly property string fontIcon: "tabler-icons"
    readonly property int fontSize:   13
    readonly property int fontSizeSm: 12
    readonly property int barFontSize: 17
    readonly property int iconSize:   28
    readonly property real glyphScale: iconSize / 20

    readonly property string iBrain:     ""
    readonly property string iCoffee:    ""
    readonly property string iVolume:    ""
    readonly property string iVolume1:   ""
    readonly property string iVolumeOff: ""
    readonly property string iWifi:      ""
    readonly property string iWifiOff:   ""
    readonly property string iWired:     ""
    readonly property string iEject:     ""
    readonly property string iPlay:      ""
    readonly property string iLeaf:      ""
    readonly property string iSearch:    ""
    readonly property string iX:         ""
    readonly property string iSun:       ""

    readonly property int durFast: 150
    readonly property int durMed:  280
    readonly property int durSlow: 480
    readonly property int easeOut:    Easing.OutCubic
    readonly property int easeInOut:  Easing.InOutQuad
    readonly property int easeSpring: Easing.OutBack
    readonly property real overshoot: 1.4
}
