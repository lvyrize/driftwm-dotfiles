import QtQuick

// A row of choices, one selected. options: [[label, value], ...]
Row {
    id: s
    property var options: []
    property string value
    signal picked(string v)
    spacing: 2
    Repeater {
        model: s.options
        SidePill {
            required property var modelData
            text: modelData[0]
            on: modelData[1] === s.value
            onClicked: s.picked(modelData[1])
        }
    }
}
