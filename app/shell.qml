//@ pragma Env QT_QUICK_BACKEND=software
import Quickshell
import Quickshell.Io

ShellRoot {
    IpcHandler {
        target: "theme"
        function reload(): void { Theme.reload() }
    }
    IpcHandler {
        target: "dates"
        function toggle(): void { dates.toggle() }
        function welcome(): void { dates.waiting = true }
    }
    DatesPopup { id: dates }
    ClockButton {
        visible: dates.windowHere
        onClicked: dates.open ? dates.close() : dates.toggle()
    }
}
