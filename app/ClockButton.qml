import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: root
    signal clicked()

    screen: Quickshell.screens[0]
    anchors { bottom: true; right: true }
    margins { bottom: 10; right: 10 }
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: 212
    implicitHeight: 57
    color: "transparent"
    WlrLayershell.namespace: "days-left-clock"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    Rectangle {
        anchors.fill: parent
        radius: 18
        color: area.containsMouse ? Qt.alpha(Theme.sakura, 0.22) : "transparent"
        Accessible.role: Accessible.Button
        Accessible.name: "Important dates"
        Accessible.onPressAction: root.clicked()
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked()
        }
    }
}
