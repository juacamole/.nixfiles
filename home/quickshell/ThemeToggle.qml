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
