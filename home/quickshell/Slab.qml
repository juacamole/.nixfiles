import QtQuick
import "."

Rectangle {
    color: Theme.surface
    border.color: Theme.line
    border.width: Theme.stroke
    Behavior on color { ColorAnimation { duration: Theme.durFast } }
}
