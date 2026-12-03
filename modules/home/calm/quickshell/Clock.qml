import QtQuick
import "."

// Click for the date and seconds.
Item {
    id: root
    property bool detailed: false

    readonly property var days: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    property var _now: new Date()
    readonly property string dayText: days[_now.getDay()] + " " + Qt.formatDateTime(_now, "dd")
    readonly property string timeText: Qt.formatDateTime(_now, "HH:mm")
    readonly property string dateText: Qt.formatDateTime(_now, "dd.MM.yyyy")
    readonly property string secText: Qt.formatDateTime(_now, "HH:mm:ss")

    readonly property int gap: 10
    readonly property string leftText: detailed ? dateText : dayText
    readonly property string rightText: detailed ? secText : timeText

    implicitWidth: row.implicitWidth
    implicitHeight: Theme.barHeight

    Timer {
        interval: root.detailed ? 1000 : 5000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root._now = new Date()
    }
    onDetailedChanged: _now = new Date()

    // A monospace face keeps every width fixed, so the row never jitters.
    Row {
        id: row
        anchors.centerIn: parent
        spacing: root.gap
        ClockText { text: root.leftText; color: Theme.text }
        ClockText { text: root.rightText; color: Theme.bright }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.detailed = !root.detailed
    }

    component ClockText: Text {
        font.family: Theme.fontMono
        font.pixelSize: Theme.barFontSize
        renderType: Text.NativeRendering
    }
}
