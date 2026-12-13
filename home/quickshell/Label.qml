import QtQuick
import "."

Text {
    property bool mono: false
    color: Theme.bright
    font.family: mono ? Theme.fontMono : Theme.font
    font.pixelSize: Theme.fontSize
    renderType: Text.NativeRendering
}
