import QtQuick

// Compact floating control bar used by the wallpaper picker
Rectangle {
    default property alias content: row.data
    anchors.horizontalCenter: parent.horizontalCenter
    width: row.implicitWidth + 10
    height: 40
    radius: 16
    color: Theme.k(0.82)
    border.width: 1
    border.color: Theme.c(0.13)
    z: 200
    Row {
        id: row
        anchors.centerIn: parent
        spacing: 4
    }
}
