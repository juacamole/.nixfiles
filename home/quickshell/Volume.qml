import QtQuick
import Quickshell.Io
import "."

StatusItem {
    id: root
    label: Audio.muted ? "muted" : Math.round(Audio.volume * 100) + "%"
    sample: "muted"
    onClicked: wpctl.exec(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"])
    onWheel: event => wpctl.exec(["wpctl", "set-volume", "-l", "1", "@DEFAULT_AUDIO_SINK@", event.angleDelta.y > 0 ? "5%+" : "5%-"])

    Glyph {
        anchors.centerIn: parent
        kind: "speaker"
        on: !Audio.muted
        slashed: Audio.muted
        color: Audio.muted ? Theme.red : Audio.volume <= 0.005 ? Theme.muted : Theme.text
    }

    Process { id: wpctl }
}
