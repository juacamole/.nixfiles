import QtQuick
import "."

Item {
    id: root
    property bool detailed: false
    property var now: new Date()

    implicitWidth: row.implicitWidth
    implicitHeight: Theme.barHeight

    Timer {
        interval: root.detailed ? 1000 : 5000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.now = new Date()
    }
    onDetailedChanged: now = new Date()

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 10
        Label {
            mono: true
            color: Theme.text
            text: root.detailed ? Qt.formatDateTime(root.now, "dd.MM.yyyy")
                : ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"][root.now.getDay()] + " " + Qt.formatDateTime(root.now, "dd")
        }
        Label {
            mono: true
            text: Qt.formatDateTime(root.now, root.detailed ? "HH:mm:ss" : "HH:mm")
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.detailed = !root.detailed
    }
}
