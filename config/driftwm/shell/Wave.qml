import QtQuick

// Little animated waveform for "now playing"
Row {
    id: w
    property bool playing: true
    property int barHeight: 16
    spacing: 2.5
    height: barHeight
    Repeater {
        model: [1100, 900, 1300, 1000, 1200]
        Rectangle {
            id: bar
            required property int modelData
            required property int index
            width: 3
            radius: 1.5
            color: Theme.accent
            anchors.verticalCenter: parent.verticalCenter
            height: w.barHeight * 0.3
            SequentialAnimation on height {
                running: w.playing && w.visible
                loops: Animation.Infinite
                PauseAnimation { duration: bar.index * 130 }
                NumberAnimation { to: w.barHeight; duration: bar.modelData / 2; easing.type: Easing.InOutSine }
                NumberAnimation { to: w.barHeight * 0.25; duration: bar.modelData / 2; easing.type: Easing.InOutSine }
            }
        }
    }
}
