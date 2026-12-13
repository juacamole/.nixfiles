import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import "."

PanelWindow {
    id: view
    property string label: ""
    property real value: 0
    property bool bright: false
    property bool shown: false
    readonly property bool muted: !bright && Audio.muted

    function appear(): void { shown = true; hideTimer.restart() }
    function showVolume(): void {
        bright = false
        value = Audio.muted ? 0 : Audio.volume
        label = Audio.muted ? "muted" : Math.round(Audio.volume * 100) + "%"
        appear()
    }
    function showBrightness(): void {
        bright = true
        brightnessQuery.running = true
        appear()
    }

    anchors { bottom: true }
    margins { bottom: 64 }
    implicitWidth: 240
    implicitHeight: 40
    color: "transparent"
    visible: shown || card.opacity > 0

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.exclusionMode: ExclusionMode.Ignore

    Slab {
        id: card
        anchors.fill: parent
        opacity: view.shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeInOut } }
        transform: Translate {
            y: view.shown ? 0 : 4
            Behavior on y { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOut } }
        }

        Glyph {
            id: icon
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            kind: view.bright ? "sun" : "speaker"
            on: !view.muted
            slashed: view.muted
            color: view.muted ? Theme.red : Theme.text
        }

        Label {
            id: pct
            mono: true
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            width: 44
            horizontalAlignment: Text.AlignRight
            text: view.label
        }

        Rectangle {
            anchors.left: icon.right
            anchors.leftMargin: 12
            anchors.right: pct.left
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            height: 3
            color: Theme.line

            Rectangle {
                width: parent.width * Math.max(0, Math.min(1, view.value))
                height: parent.height
                color: Theme.accent
                Behavior on width { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOut } }
            }
        }
    }

    Timer {
        id: hideTimer
        interval: 1600
        onTriggered: view.shown = false
    }

    Process {
        id: brightnessQuery
        command: ["brightnessctl", "-m"]
        stdout: SplitParser {
            onRead: line => {
                const parts = line.split(",")
                if (parts.length < 4) return
                view.value = parseInt(parts[3], 10) / 100
                view.label = Math.round(view.value * 100) + "%"
            }
        }
    }
}
