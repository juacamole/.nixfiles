// Coffee cup: bright while the laptop is kept awake (idle-lock off).
import QtQuick
import "."

StatusItem {
    id: root
    readonly property bool awake: !IdleLock.active
    onClicked: IdleLock.toggle()

    Glyph {
        anchors.centerIn: parent
        kind: "cup"
        on: root.awake
        color: root.awake ? Theme.bright : Theme.muted
    }
}
