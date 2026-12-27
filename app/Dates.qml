pragma Singleton
import QtQuick
import Quickshell
import "dates.mjs" as Logic

Singleton {
    id: root
    property alias items: file.items
    property alias ready: file.ready
    property alias error: file.error
    property alias deleted: file.deleted
    property var today: new Date()
    readonly property var upcoming: Logic.upcoming(items, today)

    function add(month, day, text) { return file.save(Logic.add(items, month, day, text)) }
    function remove(id) { file.remove(id) }
    function undoDelete() { file.undoDelete() }

    ListFile {
        id: file
        name: "dates.txt"
        parse: Logic.parse
        serialize: Logic.serialize
    }
}
