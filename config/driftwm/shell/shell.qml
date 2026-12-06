//@ pragma UseQApplication
//@ pragma Env QT_QUICK_BACKEND=software
// drift shell: island bar + panels + notifications for driftwm
import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    Variants {
        model: Quickshell.screens
        Bar {}
    }

    // qs -p ~/.config/driftwm/shell ipc call island open ntf
    IpcHandler {
        target: "island"
        function open(p: string): void { Ui.toggle(p) }
        function close(): void { Ui.panel = "" }
        function sides(): void { Ui.setSides(!Ui.sides) }
    }

    // start the background services right away
    Component.onCompleted: [Notifs.dnd, Sys.cpu, Weather.temp, Spots.current]
}
