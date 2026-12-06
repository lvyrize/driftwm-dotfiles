import QtQuick

// One line of the Welcome guide: key caps (or an icon) on the left, what it does on the right.
Item {
    id: r
    property var keys: []        // e.g. ["Super", "Q"]
    property string icon: ""     // or a Lucide icon name instead of keys
    property string text: ""
    readonly property int lead: 160
    width: parent ? parent.width : 0
    height: Math.max(30, desc.implicitHeight + 10)

    Row {
        id: caps
        visible: r.icon === ""
        spacing: 4
        y: 4
        Repeater {
            model: r.keys
            Rectangle {
                required property string modelData
                height: 22
                width: Math.max(22, cap.implicitWidth + 14)
                radius: 6
                color: Theme.c(0.08)
                border.width: 1
                border.color: Theme.c(0.14)
                T { id: cap; anchors.centerIn: parent; small: true; bold: true; text: parent.modelData }
            }
        }
    }
    Icon {
        visible: r.icon !== ""
        name: r.icon
        size: 16
        x: 3
        y: 7
    }
    Text {
        id: desc
        x: r.icon !== "" ? 34 : r.lead
        y: 6
        width: r.width - x
        text: r.text
        color: Theme.cream
        opacity: 0.82
        font.family: Theme.font
        font.pixelSize: 13
        font.weight: Font.Medium
        wrapMode: Text.WordWrap
        lineHeight: 1.15
        renderType: Text.QtRendering
    }
}
