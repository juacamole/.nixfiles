import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "."

ShellRoot {
    id: root

    readonly property string title:   Quickshell.env("KUAN_ASKPASS_TITLE") || "password"
    readonly property string prompt:  Quickshell.env("KUAN_ASKPASS_PROMPT") || ""
    readonly property string command: Quickshell.env("KUAN_ASKPASS_COMMAND") || ""
    readonly property bool retry:     Quickshell.env("KUAN_ASKPASS_RETRY") === "1"
    readonly property string out:     Quickshell.env("KUAN_ASKPASS_OUT") || ""
    property bool shown: false

    function submit(): void {
        if (root.out.length > 0) reply.setText(entry.text)
        Qt.quit()
    }

    FileView {
        id: reply
        path: root.out
        blockWrites: true
        atomicWrites: false
        printErrors: false
    }

    Component.onCompleted: shown = true

    FloatingWindow {
        id: win
        title: "kuan-askpass"
        color: "transparent"
        implicitWidth: panel.width
        implicitHeight: panel.height
        minimumSize: Qt.size(implicitWidth, implicitHeight)
        maximumSize: Qt.size(implicitWidth, implicitHeight)
        onClosed: Qt.quit()

        Slab {
            id: panel
            width: 460
            height: body.implicitHeight + 36
            opacity: root.shown ? 1 : 0
            scale: root.shown ? 1 : 0.96
            Behavior on opacity { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeInOut } }
            Behavior on scale { NumberAnimation { duration: Theme.durMed; easing.type: Theme.easeOut } }

            ColumnLayout {
                id: body
                anchors.fill: parent
                anchors.margins: 18
                spacing: 12

                Label {
                    text: root.title
                    font.pixelSize: Theme.fontSize + 4
                    font.weight: Font.Medium
                }

                Label {
                    Layout.fillWidth: true
                    visible: root.prompt.length > 0
                    text: root.prompt
                    color: Theme.text
                    wrapMode: Text.WrapAnywhere
                }

                Rectangle {
                    Layout.fillWidth: true
                    visible: root.command.length > 0
                    implicitHeight: commandText.implicitHeight + 16
                    color: Theme.base
                    border.width: Theme.stroke
                    border.color: Theme.line

                    Label {
                        id: commandText
                        anchors.fill: parent
                        anchors.margins: 8
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        verticalAlignment: Text.AlignVCenter
                        text: root.command
                        font.pixelSize: Theme.fontSizeSm
                        wrapMode: Text.WrapAnywhere
                        maximumLineCount: 6
                        elide: Text.ElideRight
                    }
                }

                Label {
                    visible: root.retry
                    text: "Wrong password, try again."
                    color: Theme.red
                    font.pixelSize: Theme.fontSizeSm
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 40
                    color: Theme.base
                    border.width: Theme.stroke
                    border.color: entry.activeFocus ? Theme.accent : Theme.line
                    Behavior on border.color { ColorAnimation { duration: Theme.durMed } }

                    TextInput {
                        id: entry
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        anchors.rightMargin: 16
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password
                        passwordCharacter: "•"
                        color: Theme.bright
                        font.family: Theme.font
                        font.pixelSize: 14
                        focus: true
                        clip: true
                        Component.onCompleted: forceActiveFocus()

                        Keys.onEscapePressed: Qt.quit()
                        Keys.onReturnPressed: root.submit()
                        Keys.onEnterPressed:  root.submit()
                    }

                    Label {
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        verticalAlignment: Text.AlignVCenter
                        text: "Password"
                        color: Theme.muted
                        font.pixelSize: 14
                        visible: entry.text.length === 0
                    }
                }

                Label {
                    Layout.alignment: Qt.AlignRight
                    text: "enter  confirm     esc  cancel"
                    color: Theme.muted
                    font.pixelSize: Theme.fontSizeSm
                }
            }
        }
    }
}
