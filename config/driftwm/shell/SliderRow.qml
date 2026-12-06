import QtQuick

Item {
    id: r
    property string icon
    property real value
    property bool showValue: true
    signal moved(real v)
    width: parent ? parent.width : 0
    height: 18
    Icon { name: r.icon; size: 14; anchors.verticalCenter: parent.verticalCenter }
    Slide {
        x: 24
        width: parent.width - 24 - (r.showValue ? 34 : 4)
        anchors.verticalCenter: parent.verticalCenter
        value: r.value
        onMoved: v => r.moved(v)
    }
    T {
        visible: r.showValue
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        text: Math.round(r.value * 100)
    }
}
