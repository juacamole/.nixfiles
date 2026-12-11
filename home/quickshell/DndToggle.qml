import QtQuick
import "."

StatusItem {
    id: root
    label: Dnd.active && Dnd.held > 0 ? Dnd.held.toString() : ""
    labelColor: Theme.accent
    onClicked: Dnd.toggle()
    onRightClicked: Dnd.historyRequested()

    Glyph {
        anchors.centerIn: parent
        kind: "bell"
        slashed: Dnd.active
        color: Dnd.active ? Theme.accent : Theme.text
    }
}
