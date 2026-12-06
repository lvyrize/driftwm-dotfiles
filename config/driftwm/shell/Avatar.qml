import QtQuick

// Letter avatar: round for notifications, rounded square for apps
Rectangle {
    id: a
    property string label: ""
    property int size: 28
    property bool square: false
    width: size
    height: size
    radius: square ? 6 : size / 2
    color: Theme.accent
    Text {
        anchors.centerIn: parent
        text: (a.label || "?").charAt(0).toUpperCase()
        color: Theme.accentText
        font.family: Theme.font
        renderType: Text.QtRendering
        font.pixelSize: a.size * 0.45
        font.weight: Font.Bold
    }
}
