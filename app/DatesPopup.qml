import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

PanelWindow {
    id: root
    property bool open: false
    property bool active: false
    property bool adding: false
    property bool waiting: true
    readonly property bool loaded: Dates.ready || Dates.error !== ""
    readonly property bool windowHere: (Hyprland.focusedWorkspace?.toplevels.values.length ?? 0) > 0

    function toggle() {
        if (open && active) return close()
        open = true
        active = true
    }
    function close() {
        open = false
        active = false
    }
    function save() {
        if (words.text.trim() === "") return words.forceActiveFocus()
        if (!calendar.picked) return calendar.forceActiveFocus()
        if (!Dates.add(calendar.picked.getMonth() + 1, calendar.picked.getDate(), words.text)) return
        words.clear()
        calendar.reset()
        adding = false
    }
    function dateText(left) {
        const today = Dates.today
        return Qt.formatDate(new Date(today.getFullYear(), today.getMonth(), today.getDate() + left, 12), "dddd, d MMMM yyyy")
    }

    function popUpIfDue() {
        if (!waiting || !loaded || !windowHere) return
        waiting = false
        if (Dates.items.length > 0 || Dates.error !== "") open = true
    }
    function focusFirst() {
        if (adding) words.forceActiveFocus()
        else closer.forceActiveFocus()
    }

    onWaitingChanged: popUpIfDue()
    onLoadedChanged: popUpIfDue()
    onWindowHereChanged: popUpIfDue()
    onBackingWindowVisibleChanged: if (backingWindowVisible && active) focusFirst()
    onActiveChanged: if (active) focusFirst()
    onAddingChanged: {
        if (adding) {
            active = true
            calendar.showPicked()
        }
        if (active) focusFirst()
    }
    onOpenChanged: {
        Dates.deleted = []
        if (!open) return
        waiting = false
        adding = Dates.ready && Dates.items.length === 0
    }

    visible: open || card.opacity > 0
    screen: Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    exclusiveZone: 0
    color: "transparent"
    mask: Region { item: root.active ? outside : card }
    WlrLayershell.namespace: "days-left"
    WlrLayershell.layer: active ? WlrLayer.Overlay : WlrLayer.Top
    WlrLayershell.keyboardFocus: active ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    MouseArea {
        id: outside
        anchors.fill: parent
        enabled: root.active
        onClicked: root.close()
    }

    Rectangle {
        anchors { fill: card; topMargin: 4; bottomMargin: -4 }
        radius: card.radius
        opacity: card.opacity
        color: Qt.alpha("#000000", 0.3)
    }
    Rectangle {
        id: card
        anchors { right: parent.right; bottom: parent.bottom; rightMargin: 10; bottomMargin: root.open ? 10 : -30 }
        width: 420
        height: body.implicitHeight + 36
        opacity: root.open ? 1 : 0
        radius: Math.min(16, Theme.radius + 2)
        color: Theme.mist
        border.width: 1
        border.color: Qt.alpha(Theme.slate, 0.18)
        Behavior on opacity { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Behavior on anchors.bottomMargin { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
        Keys.onEscapePressed: {
            if (root.adding && Dates.items.length > 0) root.adding = false
            else root.close()
        }

        MouseArea { anchors.fill: parent; onPressed: if (root.open) root.active = true }

        Column {
            id: body
            anchors { top: parent.top; left: parent.left; right: parent.right; margins: 18 }
            spacing: 12

            ErrorText { message: Dates.error; width: parent.width }
            Text {
                visible: Dates.ready && !root.adding && list.count === 0
                text: "No dates yet"
                color: Theme.steel
                font { family: Theme.textFont; pixelSize: 14 }
            }

            ListView {
                id: list
                visible: !root.adding && count > 0
                width: parent.width
                height: Math.min(contentHeight, root.height - 200)
                clip: true
                spacing: 4
                boundsBehavior: Flickable.StopAtBounds
                activeFocusOnTab: true
                model: ScriptModel { objectProp: "id"; values: Dates.upcoming }
                onCountChanged: if (count === 0 && root.active && !root.adding) closer.forceActiveFocus()
                Accessible.role: Accessible.List
                Accessible.name: "Dates"
                onActiveFocusChanged: if (activeFocus) positionViewAtIndex(currentIndex, ListView.Contain)
                function deleteCurrent() {
                    if (!currentItem) return
                    const top = currentItem.y - contentY
                    const shown = top + currentItem.height > 0 && top < height
                    positionViewAtIndex(currentIndex, ListView.Contain)
                    if (shown) Dates.remove(currentItem.modelData.id)
                }
                Keys.onDeletePressed: event => { if (!event.isAutoRepeat) deleteCurrent() }
                ScrollMark { view: list }
                delegate: Rectangle {
                    id: entry
                    required property var modelData
                    readonly property int days: Dates.daysLeft(modelData)
                    readonly property bool focusedRow: ListView.isCurrentItem && list.activeFocus
                    width: list.width
                    focus: ListView.isCurrentItem
                    height: Math.max(58, about.height + 14)
                    radius: 8
                    color: hover.hovered || focusedRow ? Qt.alpha(Theme.sakura, 0.22) : "transparent"
                    Accessible.role: Accessible.ListItem
                    Accessible.name: modelData.text + ", " + amount.text + " " + unit.text + ", " + when.text
                    HoverHandler { id: hover }

                    Column {
                        id: number
                        width: 100
                        anchors.verticalCenter: parent.verticalCenter
                        Text {
                            id: amount
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            text: entry.days < 0 ? "?" : entry.days === 0 ? "Today" : entry.days === 1 ? "Tomorrow" : entry.days
                            color: entry.days <= 7 ? Theme.accentText : Theme.slate
                            font { family: Theme.textFont; pixelSize: entry.days > 1 ? 28 : 18; weight: Font.Bold }
                        }
                        Text {
                            id: unit
                            visible: entry.days > 1
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            text: visible ? "days left" : ""
                            color: Theme.steel
                            font { family: Theme.textFont; pixelSize: 12 }
                        }
                    }
                    Column {
                        id: about
                        anchors { left: number.right; leftMargin: 12; right: bin.left; rightMargin: 6; verticalCenter: parent.verticalCenter }
                        spacing: 2
                        Text {
                            width: parent.width
                            text: entry.modelData.text
                            textFormat: Text.PlainText
                            wrapMode: Text.Wrap
                            color: Theme.slate
                            font { family: Theme.textFont; pixelSize: 17 }
                        }
                        Text {
                            id: when
                            width: parent.width
                            wrapMode: Text.Wrap
                            text: entry.days < 0 ? "Can't read this date. Delete it and add it again." : root.dateText(entry.days)
                            color: Theme.slate
                            font { family: Theme.textFont; pixelSize: 15 }
                        }
                    }
                    IconButton {
                        id: bin
                        anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        lit: entry.focusedRow
                        glyph: 0xF0A7A
                        label: "Delete"
                        onClicked: Dates.remove(entry.modelData.id)
                    }
                }
            }

            TextButton {
                visible: !root.adding && Dates.deleted.length > 0
                width: parent.width
                elide: Text.ElideRight
                text: "Undo delete: " + (Dates.deleted[Dates.deleted.length - 1]?.item.text ?? "")
                onClicked: {
                    Dates.undoDelete()
                    if (Dates.deleted.length === 0) list.forceActiveFocus()
                }
            }

            Rectangle {
                visible: root.adding
                width: parent.width
                height: 38
                radius: Math.min(8, Theme.radius)
                color: "transparent"
                border.width: words.activeFocus ? 2 : 1
                border.color: words.activeFocus ? Theme.accentText : Theme.steel
                TextInput {
                    id: words
                    anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    activeFocusOnTab: true
                    color: Theme.slate
                    selectionColor: Theme.accentText
                    selectedTextColor: Theme.mist
                    font { family: Theme.textFont; pixelSize: 15 }
                    Accessible.role: Accessible.EditableText
                    Accessible.name: "What is this day?"
                    onAccepted: root.save()
                    Text {
                        anchors.fill: parent
                        verticalAlignment: Text.AlignVCenter
                        visible: words.text === "" && words.preeditText === ""
                        text: "What is this day? Like Mom's birthday"
                        color: Theme.steel
                        font: words.font
                    }
                }
            }
            Calendar {
                id: calendar
                visible: root.adding
                width: parent.width
                Keys.onReturnPressed: root.save()
                Keys.onEnterPressed: root.save()
            }

            Row {
                spacing: 20
                TextButton {
                    visible: root.adding
                    selected: true
                    text: !calendar.picked ? "Pick the date above" : words.text.trim() === "" ? "Type what the day is"
                        : "Save, every year on " + Qt.formatDate(calendar.picked, "d MMMM")
                    onClicked: root.save()
                }
                TextButton { visible: !root.adding && Dates.ready; text: "Add a date"; onClicked: root.adding = true }
                TextButton { id: closer; visible: !root.adding; text: "Close"; onClicked: root.close() }
                TextButton {
                    visible: root.adding
                    text: Dates.items.length > 0 ? "Back" : "Close"
                    onClicked: Dates.items.length > 0 ? root.adding = false : root.close()
                }
            }
        }
    }
}
