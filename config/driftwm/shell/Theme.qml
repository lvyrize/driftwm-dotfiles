pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Colours come from theme.json (written by bin/theme.py: a preset or the wallpaper via matugen).
// "cream" is the foreground and "ink" the background, whatever the theme actually is.
Singleton {
    property color cream: th.fg
    property color ink: th.bg
    // highlights (active buttons, toggles, sliders); presets use the foreground, matugen its primary
    property color accent: th.accent !== "" ? th.accent : th.fg
    property color accentText: th.accentText !== "" ? th.accentText : th.bg
    readonly property bool light: th.light
    readonly property string name: th.name
    readonly property string iconDir: th.iconDir !== "" ? "file://" + th.iconDir : Quickshell.shellDir + "/icons"
    readonly property string font: "Iosevka NF"
    readonly property int barHeight: 38          // the dock strip; windows start 6px below it
    readonly property int morph: 550             // island grow/shrink time
    readonly property var curve: [0.32, 0.72, 0, 1, 1, 1]   // smooth, Apple-like, no overshoot
    function c(a) { return Qt.rgba(cream.r, cream.g, cream.b, a) }
    function k(a) { return Qt.rgba(ink.r, ink.g, ink.b, a) }

    Behavior on cream { ColorAnimation { duration: 600; easing.type: Easing.InOutQuad } }
    Behavior on ink { ColorAnimation { duration: 600; easing.type: Easing.InOutQuad } }
    Behavior on accent { ColorAnimation { duration: 600; easing.type: Easing.InOutQuad } }
    Behavior on accentText { ColorAnimation { duration: 600; easing.type: Easing.InOutQuad } }

    FileView {
        path: Quickshell.shellDir + "/theme.json"
        watchChanges: true
        onFileChanged: reload()
        JsonAdapter {
            id: th
            property string name: "cream"
            property string fg: "#fdf5c9"
            property string bg: "#0c0c0a"
            property string accent: ""
            property string accentText: ""
            property bool light: false
            property string iconDir: ""
        }
    }
}
