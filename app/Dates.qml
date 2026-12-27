pragma Singleton
import QtQuick
import Quickshell
import "dates.mjs" as Logic

Singleton {
    property alias items: file.items
    property alias ready: file.ready
    property alias error: file.error
    property alias deleted: file.deleted
    readonly property string day: Qt.formatDate(clock.date, "yyyy-MM-dd")
    readonly property var today: new Date(day + "T12:00:00")
    readonly property var upcoming: Logic.upcoming(items, today)

    function daysLeft(item) { return Logic.daysLeft(item, today) }
    function add(month, day, text) { return file.save(items => Logic.add(items, month, day, text)) }
    function remove(id) { file.remove(id) }
    function undoDelete() { file.undoDelete() }

    SystemClock { id: clock; precision: SystemClock.Minutes }
    ListFile {
        id: file
        path: "days-left/dates.txt"
        parse: Logic.parse
        serialize: Logic.serialize
    }
}
