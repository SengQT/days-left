import QtQuick
import Quickshell

ShellRoot {
    id: root
    property bool failed: false
    property Item list: null
    property var steps: [
        () => {
            popup.open = true
            popup.active = true
            popup.adding = false
            check("it starts hidden and slides in", card().opacity < 0.5)
            list = find(popup.contentItem, item => item.highlightMoveDuration !== undefined)
        },
        () => {
            check("it is fully open", card().opacity === 1 && card().anchors.bottomMargin === 10)
            const input = find(popup.contentItem, item => item.maximumLength !== undefined)
            input.text = "a".repeat(250)
            check("a long name is kept whole", input.text.length === 250)
            input.clear()
            Dates.remove(Dates.items[0].id)
            check("the first delete after an edit by hand works", Dates.items.length === 39)
            const undo = find(popup.contentItem, item => String(item.text).startsWith("Undo delete"))
            undo.forceActiveFocus()
            undo.clicked()
            check("undo brings the date back", Dates.items.length === 40 && Dates.deleted.length === 0)
            check("the list has the keyboard after the last undo", list.activeFocus)
        },
        () => {
            list.currentIndex = 0
            list.positionViewAtEnd()
            list.deleteCurrent()
            check("Delete leaves a date out of sight alone", Dates.items.length === 40)
            check("it shows that date first", list.contentY <= list.currentItem.y)
            list.deleteCurrent()
            check("the next Delete removes it", Dates.items.length === 39)
            popup.close()
        },
        () => {
            check("it closes completely", card().opacity === 0 && !popup.visible)
            console.log(failed ? "popup: FAILED" : "popup: ok")
            Qt.quit()
        }
    ]

    function find(item, matches) {
        if (matches(item)) return item
        for (const child of item.children) {
            const found = find(child, matches)
            if (found) return found
        }
        return null
    }
    function card() { return find(popup.contentItem, item => item.activeFocusOnTab === false && item.radius > 0 && item.width === 420 && item.children.length > 1) }
    function check(name, passed) {
        if (passed) return
        failed = true
        console.log("FAIL:", name, "| dates:", Dates.items.length, "| scrolled:", list?.contentY)
    }

    DatesPopup { id: popup; waiting: false }
    Timer {
        interval: 600
        running: Dates.ready
        repeat: true
        onTriggered: {
            const step = root.steps[0]
            root.steps = root.steps.slice(1)
            step()
        }
    }
}
