import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import Quickshell.Io
import "."

Scope {
    id: root

    function showVolume(): void {
        view.label = root.muted ? "muted"
            : Math.round(root.volume * 100) + "%"
        view.value = root.muted ? 0 : root.volume
        view.kind = "vol"
        view.appear()
    }
    function showBrightness(): void {
        brightnessQuery.running = true
        view.kind = "bright"
        view.appear()
    }

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property real volume: sink && sink.audio ? sink.audio.volume : 0
    readonly property bool muted:  sink && sink.audio ? sink.audio.muted  : false

    PwObjectTracker { objects: [ root.sink ] }

    PanelWindow {
        id: view
        property string label: ""
        property real value: 0
        property string kind: "vol"
        property bool shown: false

        function appear(): void {
            shown = true
            hideTimer.restart()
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
            width: parent.width - shadow
            height: parent.height - shadow
            shadow: Theme.cardShadow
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
                kind: view.kind === "bright" ? "sun" : "speaker"
                on: !(view.kind === "vol" && root.muted)
                slashed: view.kind === "vol" && root.muted
                color: view.kind === "vol" && root.muted ? Theme.red : Theme.text
            }

            Text {
                id: pct
                anchors.right: parent.right
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                width: 44
                horizontalAlignment: Text.AlignRight
                text: view.label
                color: Theme.bright
                font.family: Theme.fontMono
                renderType: Text.NativeRendering
                font.pixelSize: Theme.fontSize
            }

            Rectangle {
                anchors.left: icon.right
                anchors.leftMargin: 12
                anchors.right: pct.left
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                height: 3
                color: Theme.track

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
    }

    Process {
        // brightnessctl -m prints "device,class,current,percent%,max".
        id: brightnessQuery
        command: ["brightnessctl", "-m"]
        stdout: SplitParser {
            onRead: line => {
                const parts = line.split(",")
                if (parts.length < 4) return
                const pctStr = parts[3].replace("%", "")
                const pct = parseInt(pctStr, 10) / 100
                view.value = pct
                view.label = Math.round(pct * 100) + "%"
            }
        }
    }
}
