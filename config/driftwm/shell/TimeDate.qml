import QtQuick

// The time, crossfading to the date while hovered. Fixed width so the dock never jumps.
Item {
    property bool hover: false
    property date now
    width: Math.max(tdTime.implicitWidth, tdDate.implicitWidth)
    height: 20
    T {
        id: tdTime
        anchors.centerIn: parent
        bold: true; font.pixelSize: 15; font.features: { "tnum": 1 }
        text: Qt.formatDateTime(parent.now, Ui.clock24 ? "HH:mm" : "h:mm")
        opacity: parent.hover ? 0 : 1
        Behavior on opacity { NumberAnimation { duration: 320; easing.type: Easing.InOutQuad } }
    }
    T {
        id: tdDate
        anchors.centerIn: parent
        font.pixelSize: 13; font.weight: Font.DemiBold
        text: Qt.formatDate(parent.now, "ddd d MMM")
        opacity: parent.hover ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 320; easing.type: Easing.InOutQuad } }
    }
}
