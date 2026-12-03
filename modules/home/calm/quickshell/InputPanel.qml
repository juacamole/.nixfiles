// Fn+F3: trackpad, disable-while-typing and Ctrl+click in one place, with
// their state. Keys 1-3 toggle, Esc closes; it works without a pointer. The
// `input-toggles` script owns the state. Both looks ship this file; keep the
// two copies identical (it uses only Theme properties both define).
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import "."

Scope {
    id: root

    property var on: ({ touchpad: false, dwt: false, ctrlclick: false })
    readonly property var rows: [
        { key: "touchpad",  label: "Trackpad",                   note: "Fn+F4" },
        { key: "dwt",       label: "Disable while typing",       note: "" },
        { key: "ctrlclick", label: "Ctrl+click is right click",  note: "" }
    ]

    function open(): void   { statusProc.running = true; win.shown = true; keys.forceActiveFocus() }
    function close(): void  { win.shown = false }
    function toggle(): void { win.shown ? close() : open() }
    function flip(i): void {
        if (i < 0 || i >= rows.length || toggleProc.running) return
        toggleProc.command = ["input-toggles", rows[i].key]
        toggleProc.running = true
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
                else if (event.key >= Qt.Key_1 && event.key <= Qt.Key_3) root.flip(event.key - Qt.Key_1)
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

            // Clicks on the card must not reach the close-on-click backdrop.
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

                Text {
                    Layout.topMargin: 6
                    Layout.leftMargin: 8
                    text: "1-3 toggle · Esc close"
                    color: Theme.muted
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSizeSm
                    renderType: Text.NativeRendering
                }
            }
        }
    }
}
