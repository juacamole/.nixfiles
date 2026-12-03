// Do-not-disturb. Notifications reads it; the bell and `qsctl notifications dnd` flip it.
pragma Singleton
import QtQuick

QtObject {
    property bool active: false
    property int held: 0

    signal historyRequested()

    function toggle(): void {
        active = !active
        if (!active) held = 0
    }
}
