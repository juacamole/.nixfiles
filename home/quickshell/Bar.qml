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

        Clock { anchors.centerIn: parent }

        Row {
            anchors.right: parent.right
            height: parent.height
            spacing: Theme.pillGap

            StatusItem {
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
            StatusItem {
                onClicked: IdleLock.toggle()
                Glyph {
                    anchors.centerIn: parent
                    kind: "cup"
                    on: !IdleLock.active
                    color: IdleLock.active ? Theme.muted : Theme.bright
                }
            }
            StatusItem {
                onClicked: Theme.toggle()
                Glyph { anchors.centerIn: parent; kind: "contrast"; on: true }
            }
            Rule {}
            Memory {}
            Volume {}
            Network {}
            Battery {}
        }
    }

    component Rule: Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 1
        height: 14
        color: Theme.line
    }
}
