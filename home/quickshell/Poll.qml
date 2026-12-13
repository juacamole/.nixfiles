import QtQuick
import Quickshell.Io
import "."

Process {
    id: root
    property int interval: 5000
    property int slowInterval: interval
    property bool slow: false
    signal line(string text)

    stdout: SplitParser { onRead: l => root.line(l) }

    property Timer timer: Timer {
        interval: root.slow ? root.slowInterval : root.interval
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.running = true
    }
}
