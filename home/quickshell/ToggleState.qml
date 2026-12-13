import QtQuick
import Quickshell.Io
import "."

Item {
    id: root
    required property string command
    property bool active: false

    function toggle(): void { toggleProc.running = true }
    function refresh(): void { status.running = true }

    Poll {
        id: status
        interval: 30000
        command: [root.command, "status"]
        onLine: l => {
            const next = l.trim() === "on"
            if (root.active !== next) root.active = next
        }
    }

    Process {
        id: toggleProc
        command: [root.command, "toggle"]
        onExited: status.running = true
    }
}
