import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "."

Overlay {
    id: root

    property var on: ({})
    readonly property var rows: [
        { key: "touchpad",  label: "Trackpad",                  note: "Fn+F4" },
        { key: "dwt",       label: "Disable while typing",      note: "" },
        { key: "ctrlclick", label: "Ctrl+click is right click", note: "" },
        { key: "paste",     label: "Three-finger tap pastes",   note: "" }
    ]

    property int light: 0
    property int lightWanted: -1

    function open(): void   { statusProc.running = true; lightProc.running = true; shown = true; keys.forceActiveFocus() }
    function close(): void  { shown = false }
    function toggle(): void { shown ? close() : open() }
    function flip(i): void {
        if (i < 0 || i >= rows.length || toggleProc.running) return
        toggleProc.command = ["input-toggles", rows[i].key]
        toggleProc.running = true
    }
    function setLight(v): void {
        light = Math.max(0, Math.min(100, Math.round(v)))
        if (lightSet.running) { lightWanted = light; return }
        lightSet.exec(["brightnessctl", "-q", "-d", "kbd_backlight", "set", light + "%"])
    }

    Process {
        id: statusProc
        command: ["input-toggles", "status"]
        stdout: SplitParser {
            onRead: line => {
                const next = {}
                for (const pair of line.trim().split(" ")) next[pair.split("=")[0]] = pair.endsWith("=1")
                root.on = next
            }
        }
    }

    Process {
        id: toggleProc
        onExited: statusProc.running = true
    }

    Process {
        id: lightProc
        command: ["brightnessctl", "-m", "-d", "kbd_backlight"]
        stdout: SplitParser {
            onRead: line => {
                const f = line.trim().split(",")
                if (f.length >= 5 && Number(f[4]) > 0) root.light = Math.round(100 * Number(f[2]) / Number(f[4]))
            }
        }
    }

    Process {
        id: lightSet
        onExited: {
            if (root.lightWanted < 0) return
            const v = root.lightWanted
            root.lightWanted = -1
            exec(["brightnessctl", "-q", "-d", "kbd_backlight", "set", v + "%"])
        }
    }

    MouseArea { anchors.fill: parent; onClicked: root.close() }

    Item {
        id: keys
        focus: true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) root.close()
            else if (event.key >= Qt.Key_1 && event.key <= Qt.Key_4) root.flip(event.key - Qt.Key_1)
            else if (event.key === Qt.Key_Left) root.setLight(root.light - 10)
            else if (event.key === Qt.Key_Right) root.setLight(root.light + 10)
            else return
            event.accepted = true
        }
    }

    Slab {
        anchors.centerIn: parent
        width: 380
        height: column.implicitHeight + 24
        opacity: root.fade

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            id: column
            anchors.fill: parent
            anchors.margins: 12
            spacing: 2

            Label {
                Layout.bottomMargin: 6
                Layout.leftMargin: 8
                text: "Input"
                color: Theme.muted
                font.pixelSize: Theme.fontSizeSm
            }

            Repeater {
                model: root.rows

                Rectangle {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool active: root.on[modelData.key] === true

                    Layout.fillWidth: true
                    height: 36
                    color: hover.containsMouse ? Theme.raised : "transparent"

                    MouseArea {
                        id: hover
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.flip(row.index)
                    }

                    Label {
                        id: num
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16
                        text: row.index + 1
                        color: Theme.muted
                    }

                    Label {
                        anchors.left: num.right
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.label
                    }

                    Label {
                        anchors.right: stateText.left
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.note
                        color: Theme.muted
                        font.pixelSize: Theme.fontSizeSm
                    }

                    Label {
                        id: stateText
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        width: 28
                        horizontalAlignment: Text.AlignRight
                        text: row.active ? "on" : "off"
                        color: row.active ? Theme.accent : Theme.muted
                    }
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.topMargin: 4
                height: 36

                Label {
                    id: lightLabel
                    anchors.left: parent.left
                    anchors.leftMargin: 32
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Keyboard light"
                }

                Label {
                    id: lightValue
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    width: 40
                    horizontalAlignment: Text.AlignRight
                    text: root.light + "%"
                    color: root.light > 0 ? Theme.accent : Theme.muted
                }

                Item {
                    anchors.left: lightLabel.right
                    anchors.leftMargin: 16
                    anchors.right: lightValue.left
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    height: 14

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 7
                        color: Theme.line
                        border.color: Theme.line

                        Rectangle {
                            x: 1; y: 1
                            height: parent.height - 2
                            width: Math.max(0, (parent.width - 2) * root.light / 100)
                            color: Theme.text
                        }
                    }

                    Rectangle {
                        width: 14; height: 14
                        anchors.verticalCenter: parent.verticalCenter
                        x: root.light / 100 * parent.width - width / 2
                        color: Theme.bright
                        border.color: Theme.line
                        border.width: Theme.stroke
                    }

                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -6
                        cursorShape: Qt.PointingHandCursor
                        preventStealing: true
                        function pick(mx) { root.setLight(100 * Math.max(0, Math.min(1, (mx - 6) / (width - 12)))) }
                        onPressed: m => pick(m.x)
                        onPositionChanged: m => { if (pressed) pick(m.x) }
                    }
                }
            }

            Label {
                Layout.topMargin: 6
                Layout.leftMargin: 8
                text: "1-4 toggle · ←→ light · Esc close"
                color: Theme.muted
                font.pixelSize: Theme.fontSizeSm
            }
        }
    }
}
