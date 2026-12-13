import QtQuick
import Quickshell
import Quickshell.Wayland
import "."

PanelWindow {
    id: root
    property bool shown: false
    property real fade: shown ? 1 : 0
    Behavior on fade { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeInOut } }

    visible: shown || fade > 0
    color: "transparent"
    anchors { top: true; left: true; right: true; bottom: true }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
}
