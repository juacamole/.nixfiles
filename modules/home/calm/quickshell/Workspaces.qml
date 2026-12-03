import QtQuick
import Quickshell
import Quickshell.Hyprland
import "."

Row {
    id: root
    height: Theme.barHeight
    readonly property int focusedId: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : -1

    // All ten slots always exist and dead ones collapse, so delegates are never recreated.
    Repeater {
        model: 10
        delegate: Item {
            id: slot
            required property int index
            readonly property int wsId: index + 1
            readonly property bool alive:
                Hyprland.workspaces.values.some(w => w.id === slot.wsId)
            readonly property bool focused: root.focusedId === wsId

            width: alive ? Theme.dotSize : 0
            height: Theme.barHeight
            clip: true
            Behavior on width { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOut } }

            Text {
                anchors.centerIn: parent
                text: slot.wsId === 10 ? "0" : slot.wsId.toString()
                color: slot.focused || mouse.containsMouse ? Theme.bright : Theme.muted
                font.family: Theme.fontMono
                font.pixelSize: Theme.barFontSize
                renderType: Text.NativeRendering
                Behavior on color { ColorAnimation { duration: Theme.durFast } }
            }

            // The focused workspace is marked by a rule under its number.
            Rectangle {
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                width: 12
                height: 2
                color: Theme.accent
                opacity: slot.focused ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Hyprland.dispatch(`workspace ${slot.wsId}`)
            }
        }
    }
}
