// One flat strip: workspaces and allam left, clock centred, toggles and
// status right.
import QtQuick
import Quickshell
import Quickshell.Wayland
import "."

PanelWindow {
    id: root
    property var modelData
    screen: modelData

    anchors { top: true; left: true; right: true }
    implicitHeight: Theme.barHeight + 1
    color: Theme.surface

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.exclusionMode: ExclusionMode.Auto
    WlrLayershell.namespace: "kuan-bar"

    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: Theme.line
    }

    Item {
        anchors.fill: parent
        anchors.bottomMargin: 1
        anchors.leftMargin: 8
        anchors.rightMargin: 14

        Row {
            anchors.left: parent.left
            height: parent.height
            spacing: 10

            Workspaces {}
            Rule {}
            AllamWidget {}
        }

        // Anchored to the centre, not laid out, so the side clusters cannot push it.
        Clock { anchors.centerIn: parent }

        Row {
            anchors.right: parent.right
            height: parent.height
            spacing: Theme.pillGap

            // What you switch: focus aids first.
            DndToggle {}
            IdleLockToggle {}
            ThemeToggle {}
            Rule {}
            // What you read.
            Memory {}
            Volume {}
            Network {}
            Battery {} // self-hides when no battery
        }
    }

    component Rule: Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 1
        height: 14
        color: Theme.line
    }
}
