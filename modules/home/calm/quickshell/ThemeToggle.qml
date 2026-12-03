// Half-filled circle: flips light and dark.
import QtQuick
import "."

StatusItem {
    onClicked: Theme.toggle()

    Glyph {
        anchors.centerIn: parent
        kind: "contrast"
        on: true
    }
}
