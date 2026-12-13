import QtQuick
import Quickshell.Io
import "."

StatusItem {
    id: root
    property string state: "disconnected"
    property string ssid: ""

    label: state.startsWith("wifi") ? ssid : state === "wired" ? "wired" : "offline"
    onClicked: picker.running = true

    Glyph {
        anchors.centerIn: parent
        kind: "wifi"
        on: root.state !== "disconnected"
        slashed: !on
        color: on ? Theme.text : Theme.muted
    }

    Process {
        id: picker
        command: ["kitty", "--class", "net-picker", "-e", "gazelle"]
    }

    Poll {
        id: poll
        interval: 4000
        slow: BatterySaver.active
        slowInterval: 15000
        command: ["nmcli", "-t", "-f", "TYPE,STATE,CONNECTION", "device"]
        property string nextState
        property string nextSsid
        onStarted: { nextState = "disconnected"; nextSsid = "" }
        onLine: l => {
            const [type, state, conn] = l.split(":")
            if (state !== "connected") return
            if (type === "wifi") { nextState = "wifi:" + conn; nextSsid = conn }
            else if (type === "ethernet" && nextState === "disconnected") nextState = "wired"
        }
        onExited: {
            if (root.state !== nextState) root.state = nextState
            if (root.ssid !== nextSsid) root.ssid = nextSsid
        }
    }
}
