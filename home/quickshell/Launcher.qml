import QtQuick
import QtQuick.Layouts
import Quickshell
import "."

Overlay {
    id: root

    function open(): void  { shown = true; entry.text = ""; entry.forceActiveFocus() }
    function close(): void { shown = false }
    function toggle(): void { shown ? close() : open() }

    Rectangle {
        anchors.fill: parent
        color: Theme.base
        opacity: root.fade * 0.6
        MouseArea { anchors.fill: parent; onClicked: root.close() }
    }

    Slab {
        anchors.centerIn: parent
        width: 520
        height: 380
        opacity: root.fade

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 8

            Rectangle {
                Layout.fillWidth: true
                height: 36
                color: Theme.base
                border.width: Theme.stroke
                border.color: entry.activeFocus ? Theme.accent : Theme.line
                Behavior on border.color { ColorAnimation { duration: Theme.durMed } }

                TextInput {
                    id: entry
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.bright
                    font.family: Theme.font
                    font.pixelSize: 14
                    focus: true
                    clip: true

                    onTextChanged: list.currentIndex = 0
                    Keys.onEscapePressed: root.close()
                    Keys.onDownPressed:   list.incrementCurrentIndex()
                    Keys.onUpPressed:     list.decrementCurrentIndex()
                    Keys.onReturnPressed: list.launchCurrent()
                    Keys.onEnterPressed:  list.launchCurrent()
                }

                Label {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    verticalAlignment: Text.AlignVCenter
                    text: "Search…"
                    color: Theme.muted
                    font.pixelSize: 14
                    visible: entry.text.length === 0
                }
            }

            ListView {
                id: list
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                keyNavigationWraps: true

                highlight: Rectangle { color: Theme.raised }
                highlightMoveDuration: 0
                highlightMoveVelocity: -1
                highlightResizeDuration: 0
                highlightResizeVelocity: -1

                model: DesktopEntries.applications.values
                    .filter(e => !e.noDisplay && e.name.toLowerCase().includes(entry.text.toLowerCase()))
                    .sort((a, b) => a.name.localeCompare(b.name))

                function launchCurrent(): void {
                    const item = model[currentIndex]
                    if (!item) return
                    item.execute()
                    root.close()
                }

                delegate: Item {
                    id: card
                    required property var modelData
                    required property int index
                    width: ListView.view.width
                    height: 32

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 10

                        Label {
                            Layout.fillWidth: true
                            text: card.modelData.name
                            color: card.ListView.isCurrentItem ? Theme.bright : Theme.text
                            elide: Text.ElideRight
                            Behavior on color { ColorAnimation { duration: Theme.durFast } }
                        }
                        Label {
                            text: card.modelData.genericName || ""
                            color: Theme.muted
                            font.pixelSize: 11
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: list.currentIndex = card.index
                        onClicked: { list.currentIndex = card.index; list.launchCurrent() }
                    }
                }
            }
        }
    }
}
