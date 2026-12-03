// A glyph in the status row with its value beside it, always visible.
import QtQuick
import "."

Item {
    id: root
    property string label: ""
    // The widest label this item shows; fixes the width so values never
    // shift their neighbours.
    property string sample: ""
    // Caps free text such as an SSID.
    property int maxLabelWidth: 120
    property int glyphWidth: Theme.iconSize
    property color labelColor: hovered ? Theme.bright : Theme.text
    readonly property bool hovered: mouse.containsMouse

    signal clicked()
    signal rightClicked()
    signal wheel(var event)

    default property alias glyph: glyphSlot.data

    TextMetrics {
        id: metrics
        font.family: Theme.fontMono
        font.pixelSize: Theme.barFontSize
        text: root.sample
    }
    readonly property real labelWidth: label.length === 0 ? 0
        : sample.length > 0 ? Math.ceil(metrics.advanceWidth)
        : Math.min(Math.ceil(value.implicitWidth), maxLabelWidth)

    implicitWidth: glyphWidth + (labelWidth > 0 ? 6 + labelWidth : 0)
    implicitHeight: Theme.barHeight

    Item {
        id: glyphSlot
        width: root.glyphWidth
        height: parent.height
    }

    Text {
        id: value
        x: root.glyphWidth + 6
        width: root.labelWidth
        anchors.verticalCenter: parent.verticalCenter
        visible: root.label.length > 0
        text: root.label
        elide: Text.ElideRight
        color: root.labelColor
        font.family: Theme.fontMono
        font.pixelSize: Theme.barFontSize
        renderType: Text.NativeRendering
        Behavior on color { ColorAnimation { duration: Theme.durFast } }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: m => m.button === Qt.RightButton ? root.rightClicked() : root.clicked()
        onWheel: event => root.wheel(event)
    }
}
