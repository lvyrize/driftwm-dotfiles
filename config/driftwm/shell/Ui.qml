pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Panel state + persistent settings (settings.json).
Singleton {
    id: root
    property string panel: ""          // "", vol, sys, cal, ntf, tray, settings
    property int calOffset: 0
    readonly property bool sides: cfg.sides
    readonly property alias cfg: cfg

    // settings, read anywhere as Ui.cfg.<name>
    readonly property bool clock24: cfg.clock24
    readonly property bool dockMusic: cfg.dockMusic
    readonly property bool trackTitle: cfg.trackTitle
    readonly property bool scrollVolume: cfg.scrollVolume

    function toggle(p) {
        if (p === "cal") calOffset = 0
        panel = panel === p ? "" : p
    }
    function setSides(v) { cfg.sides = v }
    function set(k, v) { cfg[k] = v }

    // theme: a preset name, or "wallpaper" (matugen)
    function setTheme(name, mode, scheme) {
        cfg.theme = name
        if (mode) cfg.themeMode = mode
        if (scheme) cfg.themeScheme = scheme
        Quickshell.execDetached([Quickshell.shellDir + "/bin/theme.py", cfg.theme, cfg.themeMode, cfg.themeScheme])
    }

    FileView {
        path: Quickshell.shellDir + "/settings.json"
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: err => { if (err === FileViewError.FileNotFound) writeAdapter() }
        JsonAdapter {
            id: cfg
            property bool sides: true
            property string theme: "cream"
            property string themeMode: "dark"
            property string themeScheme: "scheme-tonal-spot"
            property bool clock24: true
            property bool dockMusic: true
            property bool trackTitle: true
            property bool scrollVolume: true
            property string asciiSize: "fine"     // ASCII wallpaper letters: fine, small, medium, large
        }
    }
}
