import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Notifications
import "."

Scope {
    id: root

    property var live: []
    property var history: []
    readonly property int historyLimit: 50
    property var lastAdded: null

    function toggle(): void { centerWin.visible = !centerWin.visible }

    Connections {
        target: Dnd
        function onHistoryRequested() { root.toggle() }
    }

    function hide(notif): void { live = live.filter(n => n && n !== notif) }

    function forget(notif): void {
        hide(notif)
        history = history.filter(n => n && n !== notif)
    }

    function dismiss(notif): void {
        forget(notif)
        if (notif && notif.dismiss) notif.dismiss()
    }

    function clearAll(): void {
        const all = history.slice()
        live = []
        history = []
        all.forEach(n => { if (n && n.dismiss) n.dismiss() })
    }

    NotificationServer {
        actionsSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        imageSupported: true
        keepOnReload: false

        onNotification: notif => {
            notif.tracked = true
            notif.closed.connect(() => root.forget(notif))
            const kept = [notif, ...root.history.filter(n => n)]
            kept.slice(root.historyLimit).forEach(n => { n.tracked = false })
            root.history = kept.slice(0, root.historyLimit)

            if (notif.urgency !== NotificationUrgency.Critical && Dnd.active) {
                Dnd.held++
                return
            }

            root.lastAdded = notif
            root.live = [notif, ...root.live.filter(n => n)]
            if (notif.urgency === NotificationUrgency.Critical) return
            expireTimer.createObject(root, { notif: notif, interval: notif.expireTimeout > 0 ? notif.expireTimeout : 5000 })
        }
    }

    Component {
        id: expireTimer
        Timer {
            property var notif
            running: true
            onTriggered: { root.hide(notif); destroy() }
        }
    }

    PanelWindow {
        visible: root.live.length > 0
        color: "transparent"
        anchors { top: true; right: true }
        margins { top: Theme.barHeight + 9; right: 8 }
        implicitWidth: 340
        implicitHeight: stack.implicitHeight
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.exclusionMode: ExclusionMode.Ignore

        ColumnLayout {
            id: stack
            anchors.fill: parent
            spacing: 8

            Repeater {
                model: root.live
                delegate: NotificationCard {}
            }
        }
    }

    PanelWindow {
        id: centerWin
        visible: false
        color: "transparent"
        anchors { top: true; right: true; bottom: true }
        margins { top: Theme.barHeight + 1 }
        implicitWidth: 360
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.exclusionMode: ExclusionMode.Ignore

        Slab {
            anchors.fill: parent

            Item {
                id: header
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 14
                height: 24

                Label {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.history.length > 0 ? "notifications · " + root.history.length : "no notifications"
                    color: Theme.muted
                    font.pixelSize: Theme.fontSizeSm
                }

                Label {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.history.length > 0
                    text: "clear all"
                    color: clearMouse.containsMouse ? Theme.bright : Theme.text
                    font.pixelSize: Theme.fontSizeSm

                    MouseArea {
                        id: clearMouse
                        anchors.fill: parent
                        anchors.margins: -6
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.clearAll()
                    }
                }
            }

            ListView {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: header.bottom
                anchors.bottom: parent.bottom
                anchors.margins: 14
                anchors.topMargin: 10
                spacing: 8
                clip: true
                model: root.history
                delegate: NotificationCard { width: ListView.view.width }
            }
        }
    }

    component NotificationCard: Slab {
        id: card
        required property var modelData
        readonly property var notif: modelData

        Layout.fillWidth: true
        Layout.preferredHeight: implicitHeight
        implicitHeight: col.implicitHeight + 28
        border.color: notif?.urgency === NotificationUrgency.Critical ? Theme.red : Theme.line

        transform: Translate { id: slide }
        Component.onCompleted: {
            if (notif === root.lastAdded) {
                root.lastAdded = null
                enter.start()
            }
        }
        ParallelAnimation {
            id: enter
            NumberAnimation { target: card; property: "opacity"; from: 0; to: 1; duration: Theme.durMed; easing.type: Theme.easeInOut }
            NumberAnimation { target: slide; property: "x"; from: 8; to: 0; duration: Theme.durMed; easing.type: Theme.easeOut }
        }

        Column {
            id: col
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 14
            spacing: 6

            Item {
                width: parent.width
                height: 20

                Label {
                    anchors.left: parent.left
                    anchors.right: closeBtn.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: (card.notif?.appName || "notification").toLowerCase()
                    color: Theme.muted
                    font.pixelSize: Theme.fontSizeSm
                    elide: Text.ElideRight
                }

                Button {
                    id: closeBtn
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 20
                    height: 20
                    text: "×"
                    font.pixelSize: 14
                    idle: "transparent"
                    hover: Theme.raised
                    textColor: Theme.text
                    hoverTextColor: Theme.text
                    border.width: 0
                    onClicked: root.dismiss(card.notif)
                }
            }

            Label {
                width: parent.width
                text: card.notif?.summary ?? ""
                font.weight: Font.DemiBold
                wrapMode: Text.WordWrap
            }

            Label {
                visible: text.length > 0
                width: parent.width
                text: card.notif?.body ?? ""
                color: Theme.text
                font.pixelSize: 12
                wrapMode: Text.WordWrap
                textFormat: card.notif?.hasBodyMarkup ? Text.RichText : Text.PlainText
            }

            Row {
                spacing: 6
                visible: (card.notif?.actions?.length ?? 0) > 0

                Repeater {
                    model: card.notif?.actions ?? []
                    delegate: Button {
                        required property var modelData
                        text: modelData?.text ?? ""
                        onClicked: {
                            if (modelData.identifier === "toggle-saver") BatterySaver.toggle()
                            else if (modelData.invoke) modelData.invoke()
                            root.dismiss(card.notif)
                        }
                    }
                }
            }
        }
    }

    component Button: Slab {
        id: btn
        property alias text: label.text
        property alias font: label.font
        property color idle: Theme.raised
        property color hover: Theme.accent
        property color textColor: Theme.bright
        property color hoverTextColor: Theme.base
        signal clicked()

        height: 24
        width: label.implicitWidth + 20
        color: mouse.containsMouse ? hover : idle

        Label {
            id: label
            anchors.centerIn: parent
            color: mouse.containsMouse ? btn.hoverTextColor : btn.textColor
            font.pixelSize: 11
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.clicked()
        }
    }
}
