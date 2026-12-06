import QtQuick

Rectangle {
    id: c
    default property alias content: col.data
    property int pad: 10
    width: parent ? parent.width : 0
    implicitHeight: col.implicitHeight + 18
    radius: 12
    color: Theme.c(0.05)
    Column {
        id: col
        x: c.pad
        y: 9
        width: c.width - c.pad * 2
        spacing: 6
    }
}
