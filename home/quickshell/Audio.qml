pragma Singleton
import QtQuick
import Quickshell.Services.Pipewire

Item {
    id: root
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property real volume: sink && sink.audio ? sink.audio.volume : 0
    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false

    PwObjectTracker { objects: [ root.sink ] }
}
