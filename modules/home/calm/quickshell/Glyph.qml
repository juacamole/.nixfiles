// A line icon in a 14px box: one outline, an optional fill for "on", an
// optional slash for "off". Drawn, not a font, so every icon shares one
// stroke weight.
import QtQuick
import QtQuick.Shapes
import "."

Item {
    id: root
    property string kind
    property color color: Theme.text
    property bool on: false
    property bool slashed: false

    implicitWidth: 14
    implicitHeight: 14

    readonly property var outlines: ({
        speaker:  "M2 5.5 H5 L9 2.5 V11.5 L5 8.5 H2 Z",
        wifi:     "M7 12 L0.5 6.5 A8.5 8.5 0 0 1 13.5 6.5 Z",
        cup:      "M2 4 V9.5 A2.5 2.5 0 0 0 4.5 12 H7 A2.5 2.5 0 0 0 9.5 9.5 V4 Z M9.5 5.5 H10.5 A2 2 0 0 1 10.5 9.5 H9.5",
        bell:     "M3 10 V6.5 A4 4 0 0 1 11 6.5 V10 Z M1.5 10 H12.5 M5.5 12.5 H8.5",
        contrast: "M7 1.5 A5.5 5.5 0 0 1 7 12.5 A5.5 5.5 0 0 1 7 1.5 Z",
        chip:     "M2 2 H12 V12 H2 Z",
        sun:      "M7 3.5 A3.5 3.5 0 0 1 7 10.5 A3.5 3.5 0 0 1 7 3.5 Z",
        play:     "M4 2.5 L11.5 7 L4 11.5 Z",
        stop:     "M3 3 H11 V11 H3 Z"
    })
    readonly property var fills: ({
        speaker:  "M2 5.5 H5 L9 2.5 V11.5 L5 8.5 H2 Z",
        wifi:     "M7 12 L0.5 6.5 A8.5 8.5 0 0 1 13.5 6.5 Z",
        cup:      "M2 7 H9.5 V9.5 A2.5 2.5 0 0 1 7 12 H4.5 A2.5 2.5 0 0 1 2 9.5 Z",
        contrast: "M7 1.5 A5.5 5.5 0 0 1 7 12.5 Z",
        chip:     "M5 5 H9 V9 H5 Z",
        sun:      "M7 3.5 A3.5 3.5 0 0 1 7 10.5 A3.5 3.5 0 0 1 7 3.5 Z",
        play:     "M4 2.5 L11.5 7 L4 11.5 Z",
        stop:     "M3 3 H11 V11 H3 Z"
    })

    Shape {
        anchors.centerIn: parent
        width: 14
        height: 14
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeWidth: -1
            fillColor: root.on ? root.color : "transparent"
            PathSvg { path: root.fills[root.kind] || "" }
        }
        ShapePath {
            strokeColor: root.color
            strokeWidth: 1.4
            fillColor: "transparent"
            joinStyle: ShapePath.MiterJoin
            capStyle: ShapePath.FlatCap
            PathSvg { path: root.outlines[root.kind] || "" }
        }
        ShapePath {
            strokeColor: root.slashed ? root.color : "transparent"
            strokeWidth: 1.4
            fillColor: "transparent"
            capStyle: ShapePath.FlatCap
            PathSvg { path: "M1.5 12.5 L12.5 1.5" }
        }
    }
}
