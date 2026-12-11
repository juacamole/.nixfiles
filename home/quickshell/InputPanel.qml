import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import "."

Scope {
    id: root

    property var on: ({ touchpad: false, dwt: false, ctrlclick: false, paste: false })
    readonly property var rows: [
        { key: "touchpad",  label: "Trackpad",                   note: "Fn+F4" },
        { key: "dwt",       label: "Disable while typing",       note: "" },
        { key: "ctrlclick", label: "Ctrl+click is right click",  note: "" },
        { key: "paste",     label: "Three-finger tap pastes",    note: "" }
    ]

    property int light: 0
    property int lightWanted: -1

    function open(): void   { statusProc.running = true; lightProc.running = true; win.shown = true; keys.forceActiveFocus() }
    function close(): void  { win.shown = false }
    function toggle(): void { win.shown ? close() : open() }
    function flip(i): void {
        if (i < 0 || i >= rows.length || toggleProc.running) return
        toggleProc.command = ["input-toggles", rows[i].key]
        toggleProc.running = true
    }
    function setLight(v): void {
        light = Math.max(0, Math.min(100, Math.round(v)))
        if (lightSet.running) { lightWanted = light; return }
        lightSet.command = ["brightnessctl", "-q", "-d", "kbd_backlight", "set", light + "%"]
        lightSet.running = true
    }

    Process {
        id: statusProc
        command: ["input-toggles", "status"]
        stdout: SplitParser {
            onRead: line => {
                const next = {}
                for (const pair of line.trim().split(" ")) {
                    const kv = pair.split("=")
                    next[kv[0]] = kv[1] === "1"
                }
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
            command = ["brightnessctl", "-q", "-d", "kbd_backlight", "set", root.lightWanted + "%"]
            root.lightWanted = -1
            running = true
        }
    }

    PanelWindow {
        id: win
        property bool shown: false

        visible: shown || card.opacity > 0
        color: "transparent"
        anchors { top: true; left: true; right: true; bottom: true }
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        WlrLayershell.exclusionMode: ExclusionMode.Ignore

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
            id: card
            anchors.centerIn: parent
            width: 380
            height: column.implicitHeight + 24
            radius: Theme.cardRadius
            shadow: Theme.cardShadow
            opacity: win.shown ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeInOut } }

            MouseArea { anchors.fill: parent }

            ColumnLayout {
                id: column
                anchors.fill: parent
                anchors.margins: 12
                spacing: 2

                Text {
                    Layout.bottomMargin: 6
                    Layout.leftMargin: 8
                    text: "Input"
                    color: Theme.muted
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSizeSm
                    renderType: Text.NativeRendering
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
                        radius: Theme.cardRadius > 0 ? 8 : 0
                        color: hover.containsMouse ? Theme.hover : "transparent"

                        MouseArea {
                            id: hover
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: root.flip(row.index)
                        }

                        Text {
                            id: num
                            anchors.left: parent.left
                            anchors.leftMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            width: 16
                            text: row.index + 1
                            color: Theme.muted
                            font.family: Theme.font
                            font.pixelSize: Theme.fontSize
                            renderType: Text.NativeRendering
                        }

                        Text {
                            anchors.left: num.right
                            anchors.leftMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            text: row.modelData.label
                            color: Theme.bright
                            font.family: Theme.font
                            font.pixelSize: Theme.fontSize
                            renderType: Text.NativeRendering
                        }

                        Text {
                            anchors.right: stateText.left
                            anchors.rightMargin: 12
                            anchors.verticalCenter: parent.verticalCenter
                            text: row.modelData.note
                            color: Theme.muted
                            font.family: Theme.font
                            font.pixelSize: Theme.fontSizeSm
                            renderType: Text.NativeRendering
                        }

                        Text {
                            id: stateText
                            anchors.right: parent.right
                            anchors.rightMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            width: 28
                            horizontalAlignment: Text.AlignRight
                            text: row.active ? "on" : "off"
                            color: row.active ? Theme.accent : Theme.muted
                            font.family: Theme.font
                            font.pixelSize: Theme.fontSize
                            renderType: Text.NativeRendering
                        }
                    }
                }

                Item {
                    Layout.fillWidth: true
                    Layout.topMargin: 4
                    height: 36

                    Text {
                        id: lightLabel
                        anchors.left: parent.left
                        anchors.leftMargin: 32
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Keyboard light"
                        color: Theme.bright
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize
                        renderType: Text.NativeRendering
                    }

                    Text {
                        id: lightValue
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        width: 40
                        horizontalAlignment: Text.AlignRight
                        text: root.light + "%"
                        color: root.light > 0 ? Theme.accent : Theme.muted
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize
                        renderType: Text.NativeRendering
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
                            radius: Theme.cardRadius > 0 ? 4 : 0
                            color: Theme.track
                            border.color: Theme.ink
                            border.width: 1

                            Rectangle {
                                x: 1; y: 1
                                height: parent.height - 2
                                width: Math.max(0, (parent.width - 2) * root.light / 100)
                                radius: Theme.cardRadius > 0 ? 3 : 0
                                color: Theme.text
                            }
                        }

                        Rectangle {
                            width: 14; height: 14
                            radius: Theme.cardRadius > 0 ? 7 : 0
                            anchors.verticalCenter: parent.verticalCenter
                            x: root.light / 100 * parent.width - width / 2
                            color: Theme.bright
                            border.color: Theme.ink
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

                Text {
                    Layout.topMargin: 6
                    Layout.leftMargin: 8
                    text: "1-4 toggle · ←→ light · Esc close"
                    color: Theme.muted
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSizeSm
                    renderType: Text.NativeRendering
                }
            }
        }
    }
}
