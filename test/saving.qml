import QtQuick
import Quickshell

ShellRoot {
    id: root
    property bool started: Dates.ready
    property bool failed: false

    function check(name, passed) {
        if (passed) return
        failed = true
        console.log("FAIL:", name, "| list:", texts(), "| error:", Dates.error)
    }
    function texts() { return Dates.upcoming.map(item => item.text).join() }
    function run() {
        const today = Dates.today
        const month = today.getMonth() + 1
        for (const name of ["a", "b", "c", "d", "e"]) check("add " + name, Dates.add(month, today.getDate(), name))
        check("the same day keeps its order", texts() === "a,b,c,d,e")
        check("today is 0 days left", Dates.daysLeft(Dates.items[0]) === 0)
        Dates.remove(Dates.items[1].id)
        Dates.remove(Dates.items[1].id)
        check("two deletes", texts() === "a,d,e")
        Dates.undoDelete()
        Dates.undoDelete()
        check("both come back in place", texts() === "a,b,c,d,e")
        console.log(failed ? "saving: FAILED" : "saving: ok")
        Qt.quit()
    }
    onStartedChanged: if (started) run()
    Component.onCompleted: if (started) run()
}
