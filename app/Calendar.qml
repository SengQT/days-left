import QtQuick
import "dates.mjs" as Logic

FocusScope {
    id: root
    property var picked: null
    property var shown: new Date()
    readonly property int year: shown.getFullYear()
    readonly property int month: shown.getMonth()
    readonly property int firstDay: Qt.locale().firstDayOfWeek
    readonly property int offset: (new Date(year, month, 1, 12).getDay() - firstDay + 7) % 7
    readonly property real cell: width / 7

    function reset() {
        picked = null
        shown = new Date()
    }
    function pick(date) {
        picked = date
        shown = date
    }
    function showPicked() { shown = picked ?? new Date() }
    function inShown(date) { return date !== null && date.getFullYear() === year && date.getMonth() === month }
    function step(days) {
        if (inShown(picked)) return pick(new Date(year, month, picked.getDate() + days, 12))
        const now = new Date()
        pick(new Date(year, month, inShown(now) ? now.getDate() : 1, 12))
    }
    function turn(months) {
        shown = new Date(year, month + months, 1, 12)
    }

    implicitHeight: grid.y + grid.height
    activeFocusOnTab: true
    Accessible.role: Accessible.Table
    Accessible.name: picked ? Qt.formatDate(picked, "d MMMM") : "Pick the date"
    Keys.onLeftPressed: step(-1)
    Keys.onRightPressed: step(1)
    Keys.onUpPressed: step(-7)
    Keys.onDownPressed: step(7)
    Keys.onPressed: event => {
        if (event.key !== Qt.Key_PageUp && event.key !== Qt.Key_PageDown) return
        turn(event.key === Qt.Key_PageUp ? -1 : 1)
        event.accepted = true
    }

    Rectangle {
        anchors { fill: parent; margins: -6 }
        visible: root.activeFocus
        radius: 8
        color: "transparent"
        border { width: 2; color: Theme.accentText }
    }
    IconButton { glyph: 0xF0141; label: "Month before"; onClicked: root.turn(-1) }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatDate(root.shown, "MMMM yyyy")
        color: Theme.slate
        font { family: Theme.textFont; pixelSize: 15; weight: Font.Bold }
    }
    IconButton { anchors.right: parent.right; glyph: 0xF0142; label: "Next month"; onClicked: root.turn(1) }

    Row {
        y: 30
        Repeater {
            model: 7
            Text {
                required property int index
                width: root.cell
                horizontalAlignment: Text.AlignHCenter
                text: Qt.locale().dayName((root.firstDay + index) % 7, Locale.ShortFormat)
                color: Theme.steel
                font { family: Theme.textFont; pixelSize: 12 }
            }
        }
    }
    Grid {
        id: grid
        y: 52
        columns: 7
        height: 6 * 32
        Repeater {
            model: root.offset + Logic.daysInMonth(root.year, root.month + 1)
            Rectangle {
                id: box
                required property int index
                readonly property int day: index - root.offset + 1
                readonly property bool chosen: root.inShown(root.picked) && root.picked.getDate() === day
                width: root.cell
                height: 32
                radius: Math.min(8, Theme.radius)
                color: chosen ? Theme.accentText : over.containsMouse && day > 0 ? Qt.alpha(Theme.sakura, 0.25) : "transparent"
                Text {
                    anchors.centerIn: parent
                    visible: box.day > 0
                    text: box.day
                    color: box.chosen ? Theme.mist : Theme.slate
                    font { family: Theme.textFont; pixelSize: 14; weight: box.chosen ? Font.Bold : Font.Normal }
                }
                MouseArea {
                    id: over
                    anchors.fill: parent
                    enabled: box.day > 0
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.pick(new Date(root.year, root.month, box.day, 12))
                }
            }
        }
    }
}
