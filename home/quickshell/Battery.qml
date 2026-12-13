import QtQuick
import "."

StatusItem {
    id: root
    property int capacity: -1
    property string state: ""
    readonly property bool hasBattery: capacity >= 0
    readonly property bool charging: state === "Charging" || state === "Full"
    readonly property bool low: hasBattery && capacity < 20
    readonly property bool saver: BatterySaver.active

    visible: hasBattery
    glyphWidth: Math.round((24 + (saver ? 9 : 0)) * Theme.glyphScale)
    Behavior on glyphWidth { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOut } }
    label: capacity + "%"
    sample: "100%"
    labelColor: low ? Theme.red : hovered ? Theme.bright : Theme.text
    onClicked: BatterySaver.toggle()

    Item {
        id: body
        width: 24
        height: 14
        anchors.verticalCenter: parent.verticalCenter
        scale: Theme.glyphScale
        transformOrigin: Item.Left

        Rectangle {
            x: 1; y: 1
            width: 20; height: 12
            color: "transparent"
            border.color: root.low ? Theme.red : Theme.text
            border.width: 1.5
        }
        Rectangle {
            x: 3.5; y: 3.5
            height: 7
            width: Math.max(1, 15 * Math.max(0, Math.min(1, root.capacity / 100)))
            color: root.low ? Theme.red : root.charging ? Theme.green : Theme.text
            Behavior on width { NumberAnimation { duration: Theme.durSlow; easing.type: Theme.easeOut } }
            Behavior on color { ColorAnimation { duration: Theme.durMed } }
        }
        Rectangle {
            x: 22; y: 4.5
            width: 1.8; height: 5
            color: root.low ? Theme.red : Theme.text
        }
    }

    Rectangle {
        x: Math.round(28 * Theme.glyphScale)
        anchors.verticalCenter: parent.verticalCenter
        width: 5
        height: 5
        color: Theme.accent
        opacity: root.saver ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeInOut } }
    }

    Poll {
        interval: 10000
        slow: root.saver
        slowInterval: 60000
        command: ["sh", "-c", "for d in /sys/class/power_supply/*; do [ -f $d/capacity ] && cat $d/capacity $d/status && break; done"]
        onLine: l => {
            const s = l.trim()
            const n = parseInt(s, 10)
            if (!isNaN(n)) { if (n !== root.capacity) root.capacity = n }
            else if (s !== root.state) root.state = s
        }
    }
}
