// The one surface style: a flat face with a 1px rule.
import QtQuick
import "."

Item {
    id: root
    property color color: Theme.surface
    property color borderColor: Theme.line
    property real radius: 0
    property int shadow: 0

    default property alias content: face.data

    Rectangle {
        id: face
        anchors.fill: parent
        radius: root.radius
        color: root.color
        border.color: root.borderColor
        border.width: Theme.stroke
        Behavior on color { ColorAnimation { duration: Theme.durFast } }
    }
}
