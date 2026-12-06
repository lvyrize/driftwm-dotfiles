import QtQuick

Rectangle {
    width: 9; height: 20
    color: "transparent"
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined
    Rectangle { anchors.centerIn: parent; width: 1; height: 20; color: Theme.c(0.15) }
}
